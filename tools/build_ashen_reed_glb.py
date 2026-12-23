"""
World-Class Bespoke 3D Naval-Architecture GLB Generator for "The Ashen Reed"
(Iron Ward Age-of-Sail Aether-Galleon — matching concept_art/11_ashen_reed_galleon_3q.png).

Produces a multi-material, high-poly (~60K+ triangles), 2K PBR-textured glTF 2.0 binary (.glb)
using real CC0 Poly Haven PBR textures (oak planks, forged metal plate, woven linen) with:
  - True lofted curved galleon hull (authentic tumblehome, sweeping sheer, carved bow & stern)
  - Genuinely HOLLOW iron-ribbed lower keel bay cradling a faceted glowing First Marrow crystal core
  - Ornate cantilevered stern captain's gallery with warm glowing mullioned leaded windows & stern lanterns
  - Planked main/forecastle/poop decks, stairs, spoked helm wheel, hatches, deck barrels, rope coils
  - 12 recessed broadside gunports with hinged lids & ringed cast-iron cannons + bow anchors
  - Sweeping scroll figurehead, curved beakhead rails, tapered bowsprit & dolphin-striker
  - Twin tapered masts, fighting-top crow's nests, 4 yardarms, mizzen lateen gaff, organically
    pleated furled canvas sails, and full 3D ratline shroud ladders + catenary standing rigging.

Coordinate convention (Godot 4.7.2):
  - Bow faces -Z, Stern at +Z, Starboard +X, Port -X, Up +Y.
  - Centered around Y = 0 (keel at ~-3.6m, main deck at ~+1.0m, mainmast peak at ~+15.6m).
"""

import io
import json
import math
import os
import struct
import numpy as np
from PIL import Image

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEX_DIR = os.path.join(REPO, "assets/textures")
VALEN_TEX = os.path.join(TEX_DIR, "valen")
OUT_GLB = os.path.join(REPO, "assets/props/valen/ashen_reed_galleon.glb")


# ---------------------------------------------------------------------------
# Hull Parametric Curves (Bow Z = -9.6, Stern Z = +8.8)
# ---------------------------------------------------------------------------
Z_BOW = -9.6
Z_STERN = 8.8
Z_LEN = Z_STERN - Z_BOW  # 18.4m hull body


def z_to_t(z: float) -> float:
    return float(np.clip((z - Z_BOW) / Z_LEN, 0.0, 1.0))


def hull_half_beam(t: float) -> float:
    """Half-width at the main wale (widest point ~2.92m amidships)."""
    if t <= 0.0:
        return 0.06
    if t >= 1.0:
        return 2.05
    # Sharp curved bow swelling smoothly to full beam around t=0.45, gently narrowing to stately stern
    bow_curve = math.pow(math.sin(min(t / 0.48, 1.0) * math.pi * 0.5), 0.72)
    stern_taper = 1.0 - 0.30 * math.pow(max(0.0, (t - 0.48) / 0.52), 1.65)
    return max(0.06, 2.92 * bow_curve * stern_taper)


def hull_deck_y(t: float) -> float:
    """Deck sheer line: rises at forecastle bow, dips amidships, rises to elevated poop deck."""
    base = 0.85
    bow_rise = 0.85 * math.pow(max(0.0, (0.34 - t) / 0.34), 1.8)
    stern_rise = 1.65 * math.pow(max(0.0, (t - 0.52) / 0.48), 1.55)
    return base + bow_rise + stern_rise


def hull_rail_y(t: float) -> float:
    """Top of bulwark gunwale rail."""
    bulwark_h = 0.92 + 0.35 * math.pow(max(0.0, (t - 0.62) / 0.38), 1.4) + 0.25 * math.pow(max(0.0, (0.25 - t) / 0.25), 1.5)
    return hull_deck_y(t) + bulwark_h


def hull_keel_y(t: float) -> float:
    """Bottom keel line rising steeply at the curved forefoot bow and subtly at the stern skeg."""
    if t < 0.22:
        u = (0.22 - t) / 0.22
        return -3.45 + 3.95 * math.pow(u, 2.05)
    if t > 0.86:
        u = (t - 0.86) / 0.14
        return -3.45 + 1.45 * math.pow(u, 1.8)
    # Slight graceful rocker curve along keel
    return -3.45 + 0.12 * math.sin(t * math.pi)


def hull_bay_cutout_y(t: float) -> float:
    """Lower edge of upper hull wood planking (lifts smoothly over the open hollow keel bay!)."""
    z = Z_BOW + t * Z_LEN
    # Open hollow bay spans Z = -3.3 to Z = +4.6
    if -3.3 < z < 4.6:
        s = (z - (-3.3)) / (4.6 - (-3.3))  # 0..1 across bay
        arch = math.sin(s * math.pi)
        return -0.55 - 0.35 * (1.0 - math.pow(arch, 0.55))
    return hull_keel_y(t)


def hull_section_x(t: float, y: float) -> float:
    """Authentic galleon cross-section half-width at (t, y) with rounded bilge and upper tumblehome."""
    hb = hull_half_beam(t)
    yk = hull_keel_y(t)
    yd = hull_deck_y(t)
    yr = hull_rail_y(t)
    y_wale = yd - 0.25  # widest breadth just below deck
    if y <= yk:
        return 0.08
    if y <= y_wale:
        u = (y - yk) / max(y_wale - yk, 0.15)
        # Rounded wineglass bilge profile
        return max(0.08, hb * math.pow(math.sin(u * math.pi * 0.5), 0.58))
    else:
        u = min((y - y_wale) / max(yr - y_wale, 0.15), 1.3)
        # Authentic galleon tumblehome: slopes gracefully inward above the wale
        return max(0.08, hb * (1.0 - 0.16 * math.pow(u, 1.25)))


# ---------------------------------------------------------------------------
# Multi-Material Mesh Builder (Pure NumPy -> Godot-Native GLB 2.0)
# ---------------------------------------------------------------------------
class MeshBuilder:
    def __init__(self, mat_names):
        self.mat_names = mat_names
        self.pos = {m: [] for m in mat_names}
        self.nor = {m: [] for m in mat_names}
        self.uv = {m: [] for m in mat_names}
        self.idx = {m: [] for m in mat_names}
        self.vcount = {m: 0 for m in mat_names}

    def add_mesh(self, mat: str, pts, nors, uvs, tris):
        pts = np.asarray(pts, dtype=np.float32)
        nors = np.asarray(nors, dtype=np.float32)
        uvs = np.asarray(uvs, dtype=np.float32)
        tris = np.asarray(tris, dtype=np.uint32) + self.vcount[mat]
        self.pos[mat].append(pts)
        self.nor[mat].append(nors)
        self.uv[mat].append(uvs)
        self.idx[mat].append(tris.reshape(-1))
        self.vcount[mat] += len(pts)

    def add_loft(self, mat: str, rings, u_scale=0.35, v_scale=0.35, closed_ring=False, flip=False, smooth=True):
        """
        rings: array (R, C, 3) of 3D cross-section points.
        Generates smooth (or flat) quad-strip mesh with arc-length UVs.
        """
        rings = np.asarray(rings, dtype=np.float64)
        R, C, _ = rings.shape
        if closed_ring:
            rings = np.concatenate([rings, rings[:, :1, :]], axis=1)
            C += 1

        # Arc-length UVs
        u = np.zeros((R, C), dtype=np.float64)
        v = np.zeros((R, C), dtype=np.float64)
        for r in range(1, R):
            seg = np.linalg.norm(rings[r] - rings[r - 1], axis=1)
            u[r] = u[r - 1] + seg * u_scale
        for c in range(1, C):
            seg = np.linalg.norm(rings[:, c] - rings[:, c - 1], axis=1)
            v[:, c] = v[:, c - 1] + seg * v_scale

        pts = rings.reshape(-1, 3)
        uvs = np.stack([u, v], axis=-1).reshape(-1, 2)

        tris = []
        for r in range(R - 1):
            for c in range(C - 1):
                i00 = r * C + c
                i10 = (r + 1) * C + c
                i11 = (r + 1) * C + (c + 1)
                i01 = r * C + (c + 1)
                if not flip:
                    tris.append([i00, i10, i11])
                    tris.append([i00, i11, i01])
                else:
                    tris.append([i00, i11, i10])
                    tris.append([i00, i01, i11])
        tris = np.asarray(tris, dtype=np.uint32)

        if smooth:
            nors = np.zeros_like(pts)
            e1 = pts[tris[:, 1]] - pts[tris[:, 0]]
            e2 = pts[tris[:, 2]] - pts[tris[:, 0]]
            fn = np.cross(e1, e2)
            for k in range(3):
                np.add.at(nors, tris[:, k], fn)
            lens = np.linalg.norm(nors, axis=1, keepdims=True)
            nors = nors / np.maximum(lens, 1e-8)
            self.add_mesh(mat, pts, nors, uvs, tris)
        else:
            self._add_flat_triangles(mat, pts, uvs, tris)

    def _add_flat_triangles(self, mat, pts, uvs, tris):
        p0 = pts[tris[:, 0]]
        p1 = pts[tris[:, 1]]
        p2 = pts[tris[:, 2]]
        fn = np.cross(p1 - p0, p2 - p0)
        fn = fn / np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-8)
        flat_pts = np.stack([p0, p1, p2], axis=1).reshape(-1, 3)
        flat_uvs = np.stack([uvs[tris[:, 0]], uvs[tris[:, 1]], uvs[tris[:, 2]]], axis=1).reshape(-1, 2)
        flat_nors = np.repeat(fn, 3, axis=0)
        flat_tris = np.arange(len(flat_pts), dtype=np.uint32).reshape(-1, 3)
        self.add_mesh(mat, flat_pts, flat_nors, flat_uvs, flat_tris)

    def add_box(self, mat: str, center, size, rot_deg=(0.0, 0.0, 0.0), uv_scale=0.5):
        cx, cy, cz = center
        sx, sy, sz = size
        hx, hy, hz = sx * 0.5, sy * 0.5, sz * 0.5
        # 6 faces with exact outward normals & planar UVs
        faces = [
            # (+X)
            ([(hx, -hy, hz), (hx, -hy, -hz), (hx, hy, -hz), (hx, hy, hz)], (1, 0, 0), (sz, sy)),
            # (-X)
            ([(-hx, -hy, -hz), (-hx, -hy, hz), (-hx, hy, hz), (-hx, hy, -hz)], (-1, 0, 0), (sz, sy)),
            # (+Y)
            ([(-hx, hy, hz), (hx, hy, hz), (hx, hy, -hz), (-hx, hy, -hz)], (0, 1, 0), (sx, sz)),
            # (-Y)
            ([(-hx, -hy, -hz), (hx, -hy, -hz), (hx, -hy, hz), (-hx, -hy, hz)], (0, -1, 0), (sx, sz)),
            # (+Z)
            ([(-hx, -hy, hz), (hx, -hy, hz), (hx, hy, hz), (-hx, hy, hz)], (0, 0, 1), (sx, sy)),
            # (-Z)
            ([(hx, -hy, -hz), (-hx, -hy, -hz), (-hx, hy, -hz), (hx, hy, -hz)], (0, 0, -1), (sx, sy)),
        ]
        R = euler_xyz_mat(*rot_deg)
        pts, nors, uvs, tris = [], [], [], []
        base = 0
        for verts, n, (wu, hv) in faces:
            for k, v in enumerate(verts):
                p = R @ np.array(v, dtype=np.float64) + np.array([cx, cy, cz])
                pts.append(p)
                nors.append(R @ np.array(n, dtype=np.float64))
            uvs.extend([(0, 0), (wu * uv_scale, 0), (wu * uv_scale, hv * uv_scale), (0, hv * uv_scale)])
            tris.append([base, base + 1, base + 2])
            tris.append([base, base + 2, base + 3])
            base += 4
        self.add_mesh(mat, pts, nors, uvs, tris)

    def add_tube(self, mat: str, path_pts, radii, segs=10, cap_start=True, cap_end=True, uv_scale=0.6):
        """Sweeps a smooth circular tube with variable radius along 3D polyline path_pts."""
        pts = np.asarray(path_pts, dtype=np.float64)
        N = len(pts)
        if np.isscalar(radii):
            rads = np.full(N, float(radii), dtype=np.float64)
        else:
            rads = np.asarray(radii, dtype=np.float64)

        # Parallel transport frames along polyline (avoids twist artifacts!)
        tangents = np.zeros((N, 3))
        tangents[0] = pts[1] - pts[0]
        tangents[-1] = pts[-1] - pts[-2]
        for i in range(1, N - 1):
            tangents[i] = pts[i + 1] - pts[i - 1]
        tangents /= np.maximum(np.linalg.norm(tangents, axis=1, keepdims=True), 1e-8)

        # Initial normal
        ref = np.array([0.0, 1.0, 0.0]) if abs(tangents[0, 1]) < 0.92 else np.array([1.0, 0.0, 0.0])
        n0 = np.cross(tangents[0], ref)
        n0 /= np.maximum(np.linalg.norm(n0), 1e-8)

        normals = np.zeros((N, 3))
        binormals = np.zeros((N, 3))
        normals[0] = n0
        binormals[0] = np.cross(tangents[0], n0)
        for i in range(1, N):
            prev_n = normals[i - 1]
            # Project prev_n perpendicular to new tangent
            nn = prev_n - np.dot(prev_n, tangents[i]) * tangents[i]
            ln = np.linalg.norm(nn)
            if ln < 1e-6:
                ref = np.array([0.0, 1.0, 0.0]) if abs(tangents[i, 1]) < 0.92 else np.array([1.0, 0.0, 0.0])
                nn = np.cross(tangents[i], ref)
                ln = np.linalg.norm(nn)
            normals[i] = nn / max(ln, 1e-8)
            binormals[i] = np.cross(tangents[i], normals[i])

        angles = np.linspace(0.0, 2.0 * math.pi, segs, endpoint=False)
        rings = np.zeros((N, segs, 3), dtype=np.float64)
        for i in range(N):
            for j, a in enumerate(angles):
                rings[i, j] = pts[i] + rads[i] * (math.cos(a) * normals[i] + math.sin(a) * binormals[i])

        # tangent x (+d/da) points inward, so flip=True guarantees 100% outward-facing normals & CCW winding!
        self.add_loft(mat, rings, u_scale=uv_scale, v_scale=uv_scale, closed_ring=True, flip=True, smooth=True)

        # End caps
        if cap_start and rads[0] > 1e-4:
            self._add_cap(mat, pts[0], rings[0], -tangents[0], flip=True)
        if cap_end and rads[-1] > 1e-4:
            self._add_cap(mat, pts[-1], rings[-1], tangents[-1], flip=False)

    def _add_cap(self, mat, center, ring, normal, flip=False):
        segs = len(ring)
        pts = np.vstack([center[None, :], ring])
        nors = np.tile(normal[None, :], (segs + 1, 1))
        uvs = np.zeros((segs + 1, 2), dtype=np.float32)
        tris = []
        for i in range(segs):
            j = (i + 1) % segs
            if not flip:
                tris.append([0, i + 1, j + 1])
            else:
                tris.append([0, j + 1, i + 1])
        self.add_mesh(mat, pts, nors, uvs, tris)

    def add_cylinder(self, mat: str, p0, p1, r0, r1=None, segs=10, cap=True, uv_scale=0.6):
        if r1 is None:
            r1 = r0
        p0 = np.asarray(p0, dtype=np.float64)
        p1 = np.asarray(p1, dtype=np.float64)
        if np.linalg.norm(p1 - p0) < 1e-5:
            return
        mid = 0.5 * (p0 + p1)
        self.add_tube(mat, [p0, mid, p1], [r0, 0.5 * (r0 + r1), r1], segs=segs, cap_start=cap, cap_end=cap, uv_scale=uv_scale)

    def add_catenary_rope(self, mat: str, p0, p1, sag=0.25, radius=0.032, steps=12, segs=6):
        p0 = np.asarray(p0, dtype=np.float64)
        p1 = np.asarray(p1, dtype=np.float64)
        pts = []
        for i in range(steps + 1):
            s = i / steps
            p = (1.0 - s) * p0 + s * p1
            p[1] -= math.sin(s * math.pi) * sag
            pts.append(p)
        self.add_tube(mat, pts, radius, segs=segs, cap_start=False, cap_end=False, uv_scale=1.5)

    def add_crystal_shard(self, mat: str, center, axis, length, radius, facets=6, taper_tip=0.35):
        """Sharp flat-shaded doubly-terminated hexagonal crystal prism (for First Marrow Core!)."""
        c = np.asarray(center, dtype=np.float64)
        ax = np.asarray(axis, dtype=np.float64)
        ax /= max(np.linalg.norm(ax), 1e-8)
        ref = np.array([0.0, 1.0, 0.0]) if abs(ax[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
        u = np.cross(ax, ref)
        u /= max(np.linalg.norm(u), 1e-8)
        v = np.cross(ax, u)

        half_l = length * 0.5
        body_l = half_l * (1.0 - taper_tip)
        tip_top = c + ax * half_l
        tip_bot = c - ax * half_l

        ang = np.linspace(0.0, 2.0 * math.pi, facets, endpoint=False)
        ring_top = [c + ax * body_l + radius * (math.cos(a) * u + math.sin(a) * v) for a in ang]
        ring_bot = [c - ax * body_l + radius * 0.92 * (math.cos(a + 0.12) * u + math.sin(a + 0.12) * v) for a in ang]

        pts = [tip_bot, tip_top] + ring_bot + ring_top
        pts = np.asarray(pts, dtype=np.float64)
        uvs = [[0.5, 0.0], [0.5, 1.0]]
        for i in range(facets):
            uvs.append([i / float(facets), 0.25])
        for i in range(facets):
            uvs.append([i / float(facets), 0.75])
        uvs = np.asarray(uvs, dtype=np.float64)
        tris = []
        for i in range(facets):
            j = (i + 1) % facets
            bi, bj = 2 + i, 2 + j
            ti, tj = 2 + facets + i, 2 + facets + j
            # Bottom pyramid
            tris.append([0, bj, bi])
            # Body quad
            tris.append([bi, bj, tj])
            tris.append([bi, tj, ti])
            # Top pyramid
            tris.append([1, ti, tj])
        self._add_flat_triangles(mat, pts, uvs, np.asarray(tris, dtype=np.uint32))

    def add_furled_sail(self, mat_sail: str, mat_rope: str, p0, p1, max_rad=0.44, cinch_count=6):
        """Organically sculpted furled canvas sail bundled beneath a yardarm with cinched rope gaskets."""
        p0 = np.asarray(p0, dtype=np.float64)
        p1 = np.asarray(p1, dtype=np.float64)
        axis = p1 - p0
        length = np.linalg.norm(axis)
        ax = axis / max(length, 1e-8)
        up = np.array([0.0, 1.0, 0.0])
        fwd = np.cross(ax, up)
        fwd /= max(np.linalg.norm(fwd), 1e-8)
        down_vec = np.cross(fwd, ax)  # perpendicular down

        N = 48
        C = 14
        rings = np.zeros((N, C, 3), dtype=np.float64)
        angles = np.linspace(0.0, 2.0 * math.pi, C, endpoint=False)
        for i in range(N):
            s = i / (N - 1)
            # Taper softly at ends, bulge organically between rope cinches
            end_env = math.sin(s * math.pi) ** 0.35
            bulge = 0.62 + 0.38 * abs(math.sin(s * cinch_count * math.pi))
            r_local = max_rad * end_env * bulge
            # Gentle gravity droop between cinches
            sag_y = -0.26 * abs(math.sin(s * cinch_count * math.pi)) * end_env - 0.14 * math.sin(s * math.pi)
            center = p0 + axis * s + np.array([0.0, sag_y - r_local * 0.35, 0.0])
            for j, a in enumerate(angles):
                # Creased cloth cross-section (slightly flattened & pleated like real rolled heavy linen!)
                pleat = 1.0 + 0.14 * math.cos(3.0 * a + s * 9.0) + 0.08 * math.sin(5.0 * a)
                rx = r_local * 0.92 * pleat * math.cos(a)
                ry = r_local * 1.15 * pleat * math.sin(a)
                rings[i, j] = center + rx * fwd + ry * down_vec
        self.add_loft(mat_sail, rings, u_scale=0.8, v_scale=0.8, closed_ring=True, flip=False, smooth=True)

        # Rope lashing gasket rings at every cinch point!
        for k in range(1, cinch_count):
            s = k / cinch_count
            c_pt = p0 + axis * s + np.array([0.0, -0.14 * math.sin(s * math.pi) - max_rad * 0.18, 0.0])
            r_band = max_rad * 0.62 * (math.sin(s * math.pi) ** 0.35) + 0.035
            ring_pts = []
            for j in range(13):
                a = j * 2.0 * math.pi / 12.0
                ring_pts.append(c_pt + r_band * (math.cos(a) * fwd + math.sin(a) * down_vec))
            self.add_tube(mat_rope, ring_pts, 0.032, segs=6, cap_start=False, cap_end=False)


def euler_xyz_mat(rx_deg, ry_deg, rz_deg):
    rx, ry, rz = math.radians(rx_deg), math.radians(ry_deg), math.radians(rz_deg)
    cx, sx = math.cos(rx), math.sin(rx)
    cy, sy = math.cos(ry), math.sin(ry)
    cz, sz = math.cos(rz), math.sin(rz)
    Rx = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rz = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Ry @ Rx @ Rz


# ---------------------------------------------------------------------------
# Ship Component Builders
# ---------------------------------------------------------------------------
def build_hull_and_decks(mb: MeshBuilder):
    """Build swept curved oak hull with hollow iron-ribbed keel bay, inner bulwarks, decks, and transom."""
    # 1. Upper hull outer shell (sweeps continuously from bow to stern above the keel bay cutout!)
    nz = 46
    ny = 14
    zs = np.linspace(Z_BOW, Z_STERN, nz)
    for side in (-1.0, 1.0):
        rings_outer = np.zeros((nz, ny, 3), dtype=np.float64)
        rings_inner = np.zeros((nz, 6, 3), dtype=np.float64)
        for i, z in enumerate(zs):
            t = z_to_t(z)
            y_bot = hull_bay_cutout_y(t)
            y_top = hull_rail_y(t)
            y_deck = hull_deck_y(t)
            ys = np.linspace(y_bot, y_top, ny)
            for j, y in enumerate(ys):
                x = hull_section_x(t, y) * side
                rings_outer[i, j] = [x, y, z]
            # Inner bulwark wall (from deck level up to rail, inset by 0.24m)
            ys_in = np.linspace(y_deck - 0.10, y_top, 6)
            for j, y in enumerate(ys_in):
                x = max(0.04, hull_section_x(t, y) - 0.24) * side
                rings_inner[i, j] = [x, y, z]

        # Outer shell (flip winding on port side so normals always point outward!)
        mb.add_loft("OakHull", rings_outer, u_scale=0.68, v_scale=0.95, flip=(side < 0), smooth=True)
        # Inner bulwark wall (normals point inward toward deck!)
        mb.add_loft("DarkTimber", rings_inner, u_scale=0.65, v_scale=0.85, flip=(side > 0), smooth=True)

        # Thick sculpted timber gunwale caprail crowning the bulwark!
        cap_pts = []
        for i, z in enumerate(zs):
            t = z_to_t(z)
            y_top = hull_rail_y(t)
            x_mid = max(0.05, hull_section_x(t, y_top) - 0.12) * side
            cap_pts.append([x_mid, y_top + 0.04, z])
        mb.add_tube("DarkTimber", cap_pts, 0.16, segs=8, cap_start=True, cap_end=True)

        # 3 Curved horizontal rubbing strakes (wales) sweeping organically along the sheer!
        for w_off, w_rad in [(0.15, 0.10), (-0.42, 0.12), (-1.02, 0.10)]:
            wale_pts = []
            for i, z in enumerate(zs):
                t = z_to_t(z)
                yw = hull_deck_y(t) + w_off
                if yw < hull_bay_cutout_y(t) + 0.12:
                    continue
                xw = (hull_section_x(t, yw) + 0.05) * side
                wale_pts.append([xw, yw, z])
            if len(wale_pts) >= 4:
                mb.add_tube("DarkTimber", wale_pts, w_rad, segs=6)

        # Lower wooden arch coaming framing the open keel bay cutout!
        coaming_pts = []
        for z in np.linspace(-3.5, 4.8, 22):
            t = z_to_t(z)
            yc = hull_bay_cutout_y(t)
            xc = (hull_section_x(t, yc) + 0.04) * side
            coaming_pts.append([xc, yc, z])
        mb.add_tube("DarkTimber", coaming_pts, 0.14, segs=8)

    # 2. Solid underside belly hull at BOW (Z = -9.6 .. -3.2) and STERN (Z = +4.5 .. +8.8)
    for z_a, z_b in [(-9.5, -3.2), (4.5, 8.75)]:
        sub_zs = np.linspace(z_a, z_b, 12)
        rings = np.zeros((len(sub_zs), 11, 3), dtype=np.float64)
        for i, z in enumerate(sub_zs):
            t = z_to_t(z)
            yk = hull_keel_y(t)
            yc = hull_bay_cutout_y(t) + 0.05
            for j in range(11):
                s = (j - 5) / 5.0  # -1..+1 port to starboard
                y = yk + (yc - yk) * abs(s)
                x = hull_section_x(t, y) * np.sign(s) if abs(s) > 1e-4 else 0.0
                rings[i, j] = [x, y, z]
        mb.add_loft("OakHull", rings, u_scale=0.68, v_scale=0.85, flip=False, smooth=True)

    # 3. Bulkhead caps closing fore & aft ends of the hollow keel bay (dark weathered timber + iron trim!)
    for z_wall, flip_n in [(-3.25, False), (4.55, True)]:
        t = z_to_t(z_wall)
        yk = hull_keel_y(t)
        yd = hull_deck_y(t) - 0.1
        # Curved bulkhead plate matching hull cross-section
        ys = np.linspace(yk + 0.1, yd, 8)
        rings = np.zeros((len(ys), 9, 3), dtype=np.float64)
        for i, y in enumerate(ys):
            hb = max(0.12, hull_section_x(t, y) - 0.10)
            for j, s in enumerate(np.linspace(-1.0, 1.0, 9)):
                rings[i, j] = [hb * s, y, z_wall]
        mb.add_loft("DarkTimber", rings, u_scale=0.65, v_scale=0.65, flip=flip_n, smooth=False)

    # 4. Stern transom back wall (Z = Z_STERN = +8.8)
    t_st = 1.0
    ys = np.linspace(hull_keel_y(t_st), hull_rail_y(t_st) + 0.35, 10)
    rings = np.zeros((len(ys), 11, 3), dtype=np.float64)
    for i, y in enumerate(ys):
        hb = hull_section_x(t_st, min(y, hull_rail_y(t_st)))
        for j, s in enumerate(np.linspace(-1.0, 1.0, 11)):
            # Graceful stern arch curvature
            z_curve = Z_STERN + 0.32 * (1.0 - s * s)
            rings[i, j] = [hb * s, y, z_curve]
    mb.add_loft("OakHull", rings, u_scale=0.72, v_scale=0.85, flip=True, smooth=True)

    # 5. Planked Walkable Decks (Main Deck + Raised Forecastle + Elevated Poop/Quarterdeck!)
    def add_deck_surface(z_start, z_end, y_offset=0.0):
        dzs = np.linspace(z_start, z_end, 16)
        rings = np.zeros((len(dzs), 9, 3), dtype=np.float64)
        for i, z in enumerate(dzs):
            t = z_to_t(z)
            yd = hull_deck_y(t) + y_offset
            hb = max(0.08, hull_section_x(t, yd) - 0.16)
            for j, s in enumerate(np.linspace(-1.0, 1.0, 9)):
                # Authentic subtle deck camber (slightly arched in middle to drain rain!)
                camber = 0.10 * (1.0 - s * s)
                rings[i, j] = [hb * s, yd + camber, z]
        mb.add_loft("DeckPlanks", rings, u_scale=0.42, v_scale=0.42, flip=True, smooth=True)

    add_deck_surface(Z_BOW + 0.35, 4.1, 0.0)         # Main + forecastle deck
    add_deck_surface(3.9, Z_STERN - 0.05, 0.42)      # Elevated poop / captain's quarterdeck

    # 6. Heavy Forged-Iron Keel Spine + Curved Iron Hull Ribs + Open Keel Bay Arched Ribcage!
    keel_pts = []
    for z in np.linspace(Z_BOW + 0.5, Z_STERN - 0.4, 26):
        t = z_to_t(z)
        keel_pts.append([0.0, hull_keel_y(t) - 0.14, z])
    mb.add_tube("ForgedIron", keel_pts, 0.28, segs=8)

    # 5 Heavy Arched Iron Structural Ribs cradling the Open First Marrow Keel Bay (and rising up the hull!)
    for z_rib in [-2.75, -1.25, 0.35, 1.95, 3.65]:
        t = z_to_t(z_rib)
        yk = hull_keel_y(t) - 0.12
        yr = hull_rail_y(t) + 0.02
        # Continuous dramatic iron rib sweeping from port gunwale -> down under keel -> up to starboard gunwale!
        pts_rib = []
        # Port side going down
        for y in np.linspace(yr, yk + 0.25, 10):
            x = -(hull_section_x(t, y) + 0.10)
            pts_rib.append([x, y, z_rib])
        pts_rib.append([0.0, yk, z_rib])
        # Starboard side going up
        for y in np.linspace(yk + 0.25, yr, 10):
            x = (hull_section_x(t, y) + 0.10)
            pts_rib.append([x, y, z_rib])
        mb.add_tube("ForgedIron", pts_rib, 0.16, segs=8)
        # Forged iron rivet bolt heads along each arched keel rib!
        for pt in pts_rib[1:-1:2]:
            sign_x = 1.0 if pt[0] >= 0 else -1.0
            if abs(pt[0]) > 0.35:
                mb.add_box("AgedBronze", (pt[0] + sign_x * 0.11, pt[1], pt[2]), (0.07, 0.08, 0.08))

    # Secondary structural iron hull straps fore and aft
    for z_strap in [-6.8, -4.6, 5.6, 7.2]:
        t = z_to_t(z_strap)
        yk = hull_keel_y(t)
        yr = hull_rail_y(t)
        for side in (-1.0, 1.0):
            pts_s = []
            for y in np.linspace(yk + 0.3, yr, 8):
                pts_s.append([(hull_section_x(t, y) + 0.06) * side, y, z_strap])
            mb.add_tube("ForgedIron", pts_s, 0.095, segs=6)

    # Curved Carved Wooden Rudder + Forged Iron Pintle Straps under the stern!
    mb.add_box("DarkTimber", (0.0, -1.65, Z_STERN + 0.42), (0.28, 2.35, 1.05), rot_deg=(-8.0, 0.0, 0.0))
    mb.add_box("DarkTimber", (0.0, -2.55, Z_STERN + 0.62), (0.26, 0.95, 1.35), rot_deg=(-4.0, 0.0, 0.0))
    for ry in [-0.95, -1.65, -2.35]:
        mb.add_box("ForgedIron", (0.0, ry, Z_STERN + 0.28), (0.36, 0.12, 0.92))


def build_first_marrow_core(mb: MeshBuilder):
    """Sculpted faceted glowing pale-blue First Marrow crystalline cluster suspended in the hollow keel!"""
    # Forged-iron containment collars at fore & aft ends of the crystal bay
    for z_col in [-2.25, 3.45]:
        ring_pts = []
        for i in range(17):
            a = i * 2.0 * math.pi / 16.0
            ring_pts.append([math.cos(a) * 1.15, -1.92 + math.sin(a) * 0.95, z_col])
        mb.add_tube("ForgedIron", ring_pts, 0.11, segs=8)
        # 4 iron containment struts anchoring collar to hull & keel
        for ang_deg in [45, 135, 225, 315]:
            a = math.radians(ang_deg)
            p_in = [math.cos(a) * 1.10, -1.92 + math.sin(a) * 0.90, z_col]
            p_out = [math.cos(a) * 1.85, -1.92 + math.sin(a) * 1.45, z_col]
            mb.add_cylinder("ForgedIron", p_in, p_out, 0.075, 0.09, segs=6)

    # Central massive multifaceted First Marrow crystal core
    mb.add_crystal_shard("FirstMarrowCore", (0.0, -1.90, 0.60), (0.02, 0.04, 1.0), length=5.3, radius=1.18, facets=7, taper_tip=0.34)
    # 12 interlocking secondary faceted crystal spires erupting organically around the main shard!
    shards = [
        ((0.45, -1.65, -0.35), (0.38, 0.32, -0.86), 2.9, 0.56, 6),
        ((-0.48, -1.72, -0.15), (-0.42, 0.25, -0.87), 2.8, 0.54, 6),
        ((0.52, -2.08, 1.35), (0.45, -0.22, 0.86), 2.7, 0.52, 6),
        ((-0.50, -2.02, 1.45), (-0.44, -0.18, 0.88), 2.9, 0.55, 6),
        ((0.05, -1.32, 0.45), (0.12, 0.72, -0.68), 2.1, 0.46, 5),
        ((-0.12, -2.42, 0.75), (-0.15, -0.68, 0.72), 2.2, 0.48, 5),
        ((0.78, -1.85, 0.55), (0.85, 0.20, 0.48), 1.9, 0.42, 6),
        ((-0.78, -1.88, 0.65), (-0.86, 0.15, -0.48), 1.9, 0.42, 6),
        ((0.35, -1.48, 1.85), (0.35, 0.48, 0.80), 2.1, 0.44, 6),
        ((-0.38, -2.25, -0.85), (-0.36, -0.45, -0.82), 2.2, 0.44, 6),
        ((0.0, -1.92, -1.55), (0.05, -0.10, -0.99), 2.4, 0.52, 6),
        ((0.0, -1.88, 2.65), (-0.05, 0.12, 0.99), 2.4, 0.52, 6),
    ]
    for ctr, ax, ln, rd, fac in shards:
        mb.add_crystal_shard("FirstMarrowCore", ctr, ax, ln, rd, facets=fac, taper_tip=0.40)


def build_bow_figurehead_and_bowsprit(mb: MeshBuilder):
    """Curved stempost, gilded scroll figurehead, ornate beakhead rails, tapered bowsprit & anchors."""
    # Curved stempost sweeping forward from bow forefoot up into figurehead scroll
    stem_pts = [
        [0.0, -2.8, -6.5],
        [0.0, -1.6, -8.2],
        [0.0, -0.1, -9.4],
        [0.0, 1.25, -10.35],
        [0.0, 2.35, -10.95],
        [0.0, 2.95, -10.85],
        [0.0, 3.05, -10.42],
        [0.0, 2.75, -10.22],
    ]
    stem_r = [0.28, 0.26, 0.25, 0.24, 0.22, 0.19, 0.16, 0.13]
    mb.add_tube("DarkTimber", stem_pts, stem_r, segs=10)
    # Bronze ornamental trim wrapping the scroll figurehead
    mb.add_tube("AgedBronze", stem_pts[4:], [0.24, 0.21, 0.18, 0.15], segs=10)

    # Ornate curved beakhead cheek rails (port & starboard)
    for side in (-1.0, 1.0):
        for y_off, r_rail in [(0.0, 0.11), (0.55, 0.09)]:
            rail_pts = [
                [side * 1.65, 2.35 + y_off, -7.5],
                [side * 1.15, 2.20 + y_off, -8.9],
                [side * 0.55, 2.25 + y_off, -10.1],
                [side * 0.16, 2.55 + y_off, -10.75],
            ]
            mb.add_tube("DarkTimber", rail_pts, r_rail, segs=8)
        # Curved timber stanchions between upper & lower beakhead rails
        for sz, sx, sy in [(-8.2, 1.42, 2.28), (-9.3, 0.92, 2.22), (-10.2, 0.45, 2.32)]:
            mb.add_cylinder("DarkTimber", [side * sx, sy, sz], [side * sx, sy + 0.55, sz], 0.06, 0.06, segs=6)

    # Long Tapered Bowsprit + Jibboom Extension (pointing forward & upward at 22 deg!)
    bsp_start = np.array([0.0, 2.15, -7.8])
    bsp_mid = np.array([0.0, 3.65, -11.6])
    bsp_tip = np.array([0.0, 5.25, -15.6])
    mb.add_tube("DarkTimber", [bsp_start, bsp_mid, bsp_tip], [0.28, 0.22, 0.10], segs=12)

    # Forged-iron hoop bands along bowsprit
    for s in [0.22, 0.42, 0.58, 0.78]:
        p = bsp_start + (bsp_tip - bsp_start) * s
        r = 0.28 * (1.0 - s) + 0.10 * s + 0.035
        d = (bsp_tip - bsp_start) / np.linalg.norm(bsp_tip - bsp_start)
        mb.add_cylinder("ForgedIron", p - d * 0.10, p + d * 0.10, r, r, segs=12)

    # Spritsail cross-yard & downward martingale (dolphin-striker) spar
    mb.add_cylinder("DarkTimber", [-2.1, 3.60, -11.7], [2.1, 3.60, -11.7], 0.075, 0.075, segs=8)
    mb.add_cylinder("DarkTimber", [0.0, 3.55, -11.65], [0.0, 1.95, -11.95], 0.08, 0.05, segs=8)
    # Bobstay chain & martingale stays
    mb.add_catenary_rope("ForgedIron", [0.0, 0.45, -9.7], [0.0, 3.50, -11.6], sag=0.18, radius=0.045)
    mb.add_catenary_rope("HempRope", [0.0, 1.98, -11.95], bsp_tip, sag=0.10, radius=0.032)

    # Heavy Forged-Iron Bower Anchors lashed at port & starboard bow!
    for side in (-1.0, 1.0):
        ax, ay, az = side * 2.18, 1.45, -6.65
        # Anchor wooden stock + iron shank + curved flukes
        mb.add_box("DarkTimber", (ax, ay + 0.35, az), (0.16, 0.16, 1.05), rot_deg=(0, 0, side * 12))
        mb.add_cylinder("ForgedIron", [ax, ay + 0.42, az], [ax, ay - 0.95, az + 0.12], 0.075, 0.085, segs=8)
        fluke_pts = [
            [ax, ay - 0.65, az - 0.48],
            [ax, ay - 0.98, az - 0.12],
            [ax, ay - 0.95, az + 0.12],
            [ax, ay - 0.92, az + 0.36],
            [ax, ay - 0.58, az + 0.65],
        ]
        mb.add_tube("ForgedIron", fluke_pts, 0.075, segs=6)


def build_gunports_and_cannons(mb: MeshBuilder):
    """12 recessed broadside gunports with hinged wooden lids & protruding ringed iron cannons."""
    gun_zs = [-5.0, -3.2, -1.4, 0.4, 2.2, 4.0]
    for z in gun_zs:
        t = z_to_t(z)
        gy = hull_deck_y(t) - 0.35
        gx = hull_section_x(t, gy)
        for side in (-1.0, 1.0):
            # Dark recessed gunport frame
            mb.add_box("DarkTimber", (side * (gx + 0.02), gy, z), (0.20, 0.62, 0.64))
            # Hinged open port lid tilted upward
            mb.add_box("DarkTimber", (side * (gx + 0.22), gy + 0.36, z), (0.48, 0.07, 0.56), rot_deg=(0.0, 0.0, side * 28.0))
            # Cast-iron cannon barrel protruding cleanly from the port!
            p0 = [side * (gx - 0.20), gy - 0.03, z]
            p1 = [side * (gx + 0.68), gy + 0.02, z]
            mb.add_cylinder("ForgedIron", p0, p1, 0.135, 0.095, segs=10)
            # Muzzle reinforcement ring
            p_m0 = [side * (gx + 0.58), gy + 0.015, z]
            p_m1 = [side * (gx + 0.69), gy + 0.02, z]
            mb.add_cylinder("ForgedIron", p_m0, p_m1, 0.12, 0.115, segs=10)


def build_stern_captain_cabin_and_deck_details(mb: MeshBuilder):
    """Ornate cantilevered mullioned stern cabin, glowing amber leaded glass, brass lanterns, helm & stairs."""
    # 1. Cantilevered Port & Starboard Quarter-Galleries (3 warm glowing arched window bays per side!)
    for side in (-1.0, 1.0):
        # Gallery housing box cantilevered cleanly off stern hull sides (Z = +5.6 .. +8.4, Y = +1.85 .. +3.35)
        gx_hull = hull_section_x(z_to_t(7.0), 2.5)
        gx = side * (gx_hull + 0.24)
        # Main cabin timber frame + warm glowing leaded glass core
        mb.add_box("DarkTimber", (gx, 2.55, 7.05), (0.62, 1.48, 2.85))
        mb.add_box("WarmCabinGlass", (gx + side * 0.12, 2.55, 7.05), (0.46, 1.05, 2.48))
        # Vertical carved timber window mullions separating 3 glowing bays
        for mz in [5.72, 6.38, 7.05, 7.72, 8.38]:
            mb.add_box("DarkTimber", (gx + side * 0.34, 2.55, mz), (0.12, 1.46, 0.12))
        # Horizontal mullions + upper & lower molded cornices
        mb.add_box("DarkTimber", (gx + side * 0.34, 2.55, 7.05), (0.10, 0.09, 2.86))
        mb.add_box("DarkTimber", (gx + side * 0.12, 3.32, 7.05), (0.82, 0.22, 3.05))
        mb.add_box("DarkTimber", (gx + side * 0.08, 1.76, 7.05), (0.74, 0.20, 2.95))
        # Curved leaded copper/iron gallery roof crest!
        roof_pts = [
            [gx - side * 0.15, 3.55, 5.55],
            [gx + side * 0.05, 3.62, 7.05],
            [gx - side * 0.15, 3.55, 8.55],
        ]
        mb.add_tube("ForgedIron", roof_pts, 0.28, segs=8)
        # Ornate carved underside corbel brackets
        for cz in [5.95, 7.05, 8.15]:
            mb.add_box("AgedBronze", (gx - side * 0.06, 1.45, cz), (0.48, 0.46, 0.18), rot_deg=(0, 0, side * 32))

    # 2. Full-Width Curved Stern Transom Gallery Windows (5 tall warm amber leaded bays!)
    z_tr = Z_STERN + 0.36
    mb.add_box("DarkTimber", (0.0, 2.65, z_tr), (4.15, 1.48, 0.42))
    mb.add_box("WarmCabinGlass", (0.0, 2.65, z_tr + 0.12), (3.75, 1.08, 0.26))
    for mx in np.linspace(-1.92, 1.92, 6):
        mb.add_box("DarkTimber", (mx, 2.65, z_tr + 0.24), (0.13, 1.48, 0.14))
    mb.add_box("DarkTimber", (0.0, 2.65, z_tr + 0.24), (4.18, 0.10, 0.12))
    mb.add_box("DarkTimber", (0.0, 3.42, z_tr + 0.10), (4.45, 0.24, 0.56))
    mb.add_box("DarkTimber", (0.0, 1.88, z_tr + 0.10), (4.35, 0.22, 0.50))

    # Ornate Scalloped Stern Taffrail Crest crowning the poop deck!
    crest_pts = [
        [-2.05, 3.85, Z_STERN + 0.18],
        [-1.15, 4.35, Z_STERN + 0.28],
        [0.0, 4.72, Z_STERN + 0.34],
        [1.15, 4.35, Z_STERN + 0.28],
        [2.05, 3.85, Z_STERN + 0.18],
    ]
    mb.add_tube("DarkTimber", crest_pts, 0.18, segs=8)
    mb.add_tube("AgedBronze", [[p[0], p[1] + 0.12, p[2] + 0.04] for p in crest_pts], 0.075, segs=6)
    # Sculpted Iron Ward Winged-Keel & Compass-Rose Bronze Stern Crest (replaces plain medallion!)
    cz_em = Z_STERN + 0.36
    cy_em = 4.10
    # Central bronze shield boss + concentric beveled rings
    mb.add_cylinder("AgedBronze", [0.0, cy_em, cz_em - 0.10], [0.0, cy_em, cz_em + 0.08], 0.34, 0.26, segs=12)
    mb.add_cylinder("ForgedIron", [0.0, cy_em, cz_em + 0.05], [0.0, cy_em, cz_em + 0.12], 0.18, 0.12, segs=10)
    # 8 radial compass-star bronze rays + sweeping sculpted wing scrolls!
    for k in range(8):
        a = k * math.pi * 0.25
        r_len = 0.56 if k % 2 == 0 else 0.42
        mb.add_cylinder("AgedBronze", [0.0, cy_em, cz_em + 0.02], [math.cos(a) * r_len, cy_em + math.sin(a) * r_len, cz_em + 0.04], 0.045, 0.015, segs=6)
    for side in (-1.0, 1.0):
        wing = [
            [side * 0.35, cy_em + 0.08, cz_em + 0.02],
            [side * 0.85, cy_em + 0.22, cz_em - 0.02],
            [side * 1.38, cy_em + 0.06, cz_em - 0.08],
            [side * 1.65, cy_em - 0.14, cz_em - 0.12],
        ]
        mb.add_tube("AgedBronze", wing, [0.08, 0.065, 0.05, 0.03], segs=6)
    # Ornate arched transom eyebrows above every stern window!
    for mx in np.linspace(-1.54, 1.54, 5):
        mb.add_box("AgedBronze", (mx, 3.24, z_tr + 0.24), (0.64, 0.09, 0.10))

    # 3. Twin Octagonal Wrought-Iron & Bronze Stern Lanterns with Glowing Amber Cores!
    for side in (-1.0, 1.0):
        lx, ly, lz = side * 1.98, 4.42, Z_STERN + 0.18
        # Curved iron bracket arm
        mb.add_cylinder("ForgedIron", [lx, ly - 0.65, lz - 0.10], [lx, ly - 0.22, lz + 0.05], 0.055, 0.055, segs=6)
        # Base cup & hexagonal brass cupola cap
        mb.add_cylinder("AgedBronze", [lx, ly - 0.24, lz + 0.05], [lx, ly - 0.10, lz + 0.05], 0.16, 0.24, segs=8)
        mb.add_cylinder("WarmCabinGlass", [lx, ly - 0.10, lz + 0.05], [lx, ly + 0.38, lz + 0.05], 0.20, 0.24, segs=8)
        mb.add_cylinder("AgedBronze", [lx, ly + 0.38, lz + 0.05], [lx, ly + 0.66, lz + 0.05], 0.28, 0.04, segs=8)
        # Vertical lantern cage mullions
        for k in range(4):
            a = k * math.pi * 0.5 + 0.4
            mb.add_cylinder("ForgedIron",
                            [lx + math.cos(a) * 0.22, ly - 0.12, lz + 0.05 + math.sin(a) * 0.22],
                            [lx + math.cos(a) * 0.25, ly + 0.40, lz + 0.05 + math.sin(a) * 0.25],
                            0.025, 0.025, segs=4)

    # 4. Quarterdeck Break Bulkhead, Twin Stairs, Captain's Door, Ship's Helm Wheel & Deck Props!
    # Forward bulkhead of captain's cabin (Z = 3.95)
    mb.add_box("DarkTimber", (0.0, 2.05, 3.95), (4.65, 1.55, 0.28))
    mb.add_box("OakHull", (0.0, 1.88, 3.80), (1.05, 1.55, 0.10))  # Captain's cabin door
    mb.add_cylinder("AgedBronze", [0.0, 2.15, 3.74], [0.0, 2.15, 3.84], 0.22, 0.22, segs=12)  # Brass door porthole
    # Poop deck front wooden balustrade railing
    mb.add_box("DarkTimber", (0.0, 3.55, 4.02), (4.65, 0.12, 0.14))
    for bx in np.linspace(-2.1, 2.1, 11):
        if abs(bx) > 1.35:
            continue
        mb.add_cylinder("DarkTimber", [bx, 2.85, 4.02], [bx, 3.55, 4.02], 0.045, 0.045, segs=6)
    # Twin side wooden staircases leading up from main deck (Z=2.4..3.9) to poop deck!
    for side in (-1.0, 1.0):
        for si in range(6):
            frac = si / 5.0
            sy = 1.25 + frac * 1.45
            sz = 2.45 + frac * 1.45
            mb.add_box("OakHull", (side * 1.78, sy, sz), (0.85, 0.12, 0.30))
        mb.add_cylinder("DarkTimber", [side * 1.36, 1.95, 2.45], [side * 1.36, 3.55, 3.95], 0.055, 0.055, segs=6)

    # Spoked Captain's Ship Helm Wheel on the Poop Deck (Z = 6.35)!
    wh_y, wh_z = 3.65, 6.35
    mb.add_box("DarkTimber", (0.0, 3.22, wh_z + 0.32), (0.58, 0.85, 0.56))  # Binnacle pedestal
    mb.add_cylinder("AgedBronze", [0.0, 3.68, wh_z + 0.32], [0.0, 3.92, wh_z + 0.32], 0.20, 0.16, segs=10)  # Compass dome
    mb.add_cylinder("ForgedIron", [0.0, wh_y, wh_z - 0.12], [0.0, wh_y, wh_z + 0.25], 0.06, 0.06, segs=8)
    # Wheel rim + 8 spokes!
    rim_pts = [[math.cos(a) * 0.54, wh_y + math.sin(a) * 0.54, wh_z] for a in np.linspace(0, 2 * math.pi, 17)]
    mb.add_tube("DarkTimber", rim_pts, 0.052, segs=6)
    for k in range(8):
        a = k * math.pi * 0.25
        mb.add_cylinder("DarkTimber", [0.0, wh_y, wh_z], [math.cos(a) * 0.72, wh_y + math.sin(a) * 0.72, wh_z], 0.032, 0.026, segs=6)

    # Slatted Main Deck Cargo Grating Hatch (Z = -1.0)
    mb.add_box("DarkTimber", (0.0, 1.08, -1.0), (2.25, 0.24, 2.65))
    for gx in np.linspace(-0.85, 0.85, 7):
        mb.add_box("OakHull", (gx, 1.21, -1.0), (0.09, 0.06, 2.35))
    for gz in np.linspace(-2.0, 0.0, 7):
        mb.add_box("OakHull", (0.0, 1.21, gz), (2.05, 0.06, 0.09))

    # Deck Oak Barrels & Coiled Hemp Ropes for rich lived-in clutter!
    for bx, by, bz in [(-1.85, 1.48, 0.85), (-1.92, 1.48, 1.55), (1.82, 1.48, -0.65), (-1.45, 3.25, 7.45), (1.55, 3.25, 7.25)]:
        mb.add_cylinder("OakHull", [bx, by - 0.42, bz], [bx, by + 0.42, bz], 0.30, 0.30, segs=10)
        for hy in [-0.24, 0.24]:
            mb.add_cylinder("ForgedIron", [bx, by + hy - 0.03, bz], [bx, by + hy + 0.03, bz], 0.315, 0.315, segs=10)
    for rx, ry, rz in [(-1.65, 1.15, -5.2), (1.65, 1.15, -5.0), (1.75, 1.15, 1.4)]:
        for r_ring, dy in [(0.38, 0.0), (0.28, 0.07), (0.18, 0.13)]:
            coil = [[rx + math.cos(a) * r_ring, ry + dy, rz + math.sin(a) * r_ring] for a in np.linspace(0, 2 * math.pi, 13)]
            mb.add_tube("HempRope", coil, 0.048, segs=6)


def build_masts_sails_and_rigging(mb: MeshBuilder):
    """Twin tall tapered masts, crow's nests, 4 yardarms, mizzen gaff, pleated furled sails & full ratline rigging."""
    masts = [
        # (name, z_pos, deck_y, lower_top_y, peak_y, base_r, lower_yard_y, lower_yard_span, upper_yard_y, upper_yard_span)
        ("fore", -3.9, 1.05, 8.6, 13.6, 0.32, 6.6, 8.4, 10.6, 5.8),
        ("main", 1.75, 1.00, 9.8, 15.6, 0.36, 7.4, 9.6, 11.9, 6.6),
    ]

    mast_tops = {}
    for name, mz, dy, y_nest, y_peak, r0, y_ly, span_l, y_uy, span_u in masts:
        mast_tops[name] = (mz, y_nest, y_peak)

        # Lower mast + upper topmast (stepped authentically at the fighting top!)
        mb.add_cylinder("DarkTimber", [0.0, dy - 0.4, mz], [0.0, y_nest + 0.6, mz], r0, r0 * 0.66, segs=12)
        mb.add_cylinder("DarkTimber", [0.0, y_nest + 0.2, mz - 0.14], [0.0, y_peak, mz - 0.14], r0 * 0.56, r0 * 0.22, segs=10)
        # Bronze finial truck crowning mast peak
        mb.add_cylinder("AgedBronze", [0.0, y_peak, mz - 0.14], [0.0, y_peak + 0.38, mz - 0.14], 0.14, 0.03, segs=8)

        # Forged-iron mast strengthening hoops
        for hy in np.linspace(dy + 1.1, y_nest - 0.6, 6):
            frac = (hy - dy) / max(y_nest - dy, 1.0)
            hr = r0 * (1.0 - 0.34 * frac) + 0.028
            mb.add_cylinder("ForgedIron", [0.0, hy - 0.06, mz], [0.0, hy + 0.06, mz], hr, hr, segs=12)

        # Detailed Slatted Wooden Fighting Top (Crow's Nest!)
        nw = 1.95 if name == "main" else 1.68
        nd = 1.45 if name == "main" else 1.25
        mb.add_box("OakHull", (0.0, y_nest, mz), (nw, 0.14, nd))
        # Supporting trestle knees underneath fighting top
        for kx in [-nw * 0.34, nw * 0.34]:
            mb.add_box("DarkTimber", (kx, y_nest - 0.32, mz), (0.14, 0.68, 0.14), rot_deg=(0, 0, -28 if kx < 0 else 28))
        # Fighting top rim guardrail & posts
        mb.add_box("DarkTimber", (0.0, y_nest + 0.48, mz + nd * 0.46), (nw, 0.10, 0.10))
        mb.add_box("DarkTimber", (-nw * 0.48, y_nest + 0.48, mz), (0.10, 0.10, nd))
        mb.add_box("DarkTimber", (nw * 0.48, y_nest + 0.48, mz), (0.10, 0.10, nd))
        for px in [-nw * 0.46, 0.0, nw * 0.46]:
            for pz in [-nd * 0.44, nd * 0.44]:
                mb.add_cylinder("DarkTimber", [px, y_nest + 0.06, mz + pz], [px, y_nest + 0.48, mz + pz], 0.04, 0.04, segs=6)

        # Upper topmast crosstrees
        y_ct = y_nest + (y_peak - y_nest) * 0.56
        mb.add_box("DarkTimber", (0.0, y_ct, mz - 0.14), (nw * 0.68, 0.10, 0.22))
        mb.add_box("DarkTimber", (0.0, y_ct, mz - 0.14), (0.22, 0.10, nd * 0.62))

        # Horizontal Tapered Yardarms + Iron Truss Collars + Organically Furled Pleated Sails!
        for yy, sp, yrad, srad, ncinch in [
            (y_ly, span_l, 0.16, 0.42, 6),
            (y_uy, span_u, 0.12, 0.32, 5),
        ]:
            yz = mz - 0.34
            # Tapered yard (thick in middle, tapered gracefully to yardarm tips!)
            pts_y = [[-sp * 0.5, yy, yz], [0.0, yy, yz], [sp * 0.5, yy, yz]]
            mb.add_tube("DarkTimber", pts_y, [yrad * 0.52, yrad, yrad * 0.52], segs=10)
            # Forged-iron mast truss collar
            mb.add_cylinder("ForgedIron", [0.0, yy, yz], [0.0, yy, mz], 0.13, 0.15, segs=8)
            # Organically sculpted furled canvas sail bundled below the yard!
            mb.add_furled_sail("CanvasSail", "HempRope", [-sp * 0.44, yy - 0.12, yz], [sp * 0.44, yy - 0.12, yz], max_rad=srad, cinch_count=ncinch)
            # Yard lifts from topmast down to yard tips!
            mb.add_catenary_rope("HempRope", [0.0, min(yy + 3.2, y_peak - 0.3), mz - 0.14], [-sp * 0.46, yy, yz], sag=0.14, radius=0.026)
            mb.add_catenary_rope("HempRope", [0.0, min(yy + 3.2, y_peak - 0.3), mz - 0.14], [sp * 0.46, yy, yz], sag=0.14, radius=0.026)

        # 3D Spiderweb Shroud Ladders (Ratlines!) climbing from hull channel boards to fighting top!
        t_m = z_to_t(mz)
        y_chan = hull_rail_y(t_m) - 0.25
        x_chan = hull_section_x(t_m, y_chan) + 0.22
        for side in (-1.0, 1.0):
            # Hull channel board jutting out to spread the shrouds
            mb.add_box("DarkTimber", (side * (x_chan + 0.10), y_chan, mz + 0.45), (0.48, 0.14, 2.65))
            n_shrouds = 5
            bot_pts = []
            top_pts = []
            for si in range(n_shrouds):
                frac = si / (n_shrouds - 1)
                bz = mz - 0.55 + frac * 2.05
                tz = mz - 0.35 + frac * 0.85
                bp = np.array([side * (x_chan + 0.26), y_chan + 0.06, bz])
                tp = np.array([side * (nw * 0.44), y_nest - 0.04, tz])
                bot_pts.append(bp)
                top_pts.append(tp)
                # Deadeye block at channel board
                mb.add_cylinder("DarkTimber", bp - [0, 0.08, 0], bp + [0, 0.12, 0], 0.095, 0.095, segs=8)
                # Shroud cable
                mb.add_cylinder("HempRope", bp, tp, 0.036, 0.030, segs=6)

            # Horizontal ratline ladder rungs laced across all 5 shrouds!
            n_rungs = 11
            for ri in range(1, n_rungs):
                s = ri / n_rungs
                p_left = bot_pts[0] * (1.0 - s) + top_pts[0] * s
                p_right = bot_pts[-1] * (1.0 - s) + top_pts[-1] * s
                mb.add_cylinder("HempRope", p_left, p_right, 0.020, 0.020, segs=5)

            # Upper topmast shrouds (fighting top -> crosstrees)
            for si in range(3):
                frac = si / 2.0
                bp = np.array([side * (nw * 0.45), y_nest + 0.10, mz - 0.32 + frac * 0.64])
                tp = np.array([side * 0.28, y_ct, mz - 0.25 + frac * 0.24])
                mb.add_cylinder("HempRope", bp, tp, 0.026, 0.022, segs=5)
                if si == 2:
                    # Add 5 upper ratline rungs
                    bp0 = np.array([side * (nw * 0.45), y_nest + 0.10, mz - 0.32])
                    tp0 = np.array([side * 0.28, y_ct, mz - 0.25])
                    for ri in range(1, 6):
                        s = ri / 6.0
                        mb.add_cylinder("HempRope", bp0 * (1 - s) + tp0 * s, bp * (1 - s) + tp * s, 0.016, 0.016, segs=4)

    # Sweeping Mizzen Lateen Gaff Spar + Furled Aft Sail extending dramatically over the stern!
    gaff_p0 = np.array([0.0, 5.6, 2.15])
    gaff_p1 = np.array([0.0, 10.6, 9.65])
    mb.add_cylinder("DarkTimber", gaff_p0, gaff_p1, 0.14, 0.075, segs=8)
    mb.add_furled_sail("CanvasSail", "HempRope", gaff_p0 + [0, -0.1, 0.6], gaff_p1 - [0, 0.25, 0.45], max_rad=0.34, cinch_count=5)

    # Heroic Flowing Iron Ward Masthead Pennant Streamer waving from the Mainmast Peak!
    mm_z_p, _, mm_peak_p = mast_tops["main"]
    pen_n = 18
    pen_rings = np.zeros((pen_n, 4, 3), dtype=np.float64)
    for i in range(pen_n):
        s = i / (pen_n - 1)
        pz = (mm_z_p - 0.14) + s * 4.8
        px = 0.28 * math.sin(s * math.pi * 2.2) * s
        py_mid = (mm_peak_p - 0.25) - 0.35 * s + 0.12 * math.cos(s * math.pi * 2.5) * s
        half_h = 0.34 * (1.0 - 0.85 * s)
        for j, f in enumerate([-1.0, -0.33, 0.33, 1.0]):
            pen_rings[i, j] = [px, py_mid + half_h * f, pz]
    mb.add_loft("PennantCloth", pen_rings, u_scale=0.6, v_scale=0.6, flip=False, smooth=True)

    # Sweeping Catenary Standing Rigging (Forestays, Mainstays, Topmast Stays & Backstays!)
    fm_z, fm_nest, fm_peak = mast_tops["fore"]
    mm_z, mm_nest, mm_peak = mast_tops["main"]
    stays = [
        # Bowsprit -> Foremast stays (classic sweeping bow triangle silhouette!)
        ([0.0, 3.70, -11.6], [0.0, fm_nest + 0.2, fm_z - 0.2], 0.30, 0.042),
        ([0.0, 5.18, -15.4], [0.0, fm_peak - 0.35, fm_z - 0.14], 0.42, 0.032),
        ([0.0, 4.45, -13.6], [0.0, fm_nest + 2.8, fm_z - 0.14], 0.35, 0.030),
        # Foremast -> Mainmast stays
        ([0.0, 2.2, fm_z + 0.3], [0.0, mm_nest + 0.2, mm_z - 0.2], 0.32, 0.045),
        ([0.0, fm_nest + 0.3, fm_z], [0.0, mm_nest + 3.2, mm_z - 0.14], 0.36, 0.032),
        ([0.0, fm_peak - 0.3, fm_z - 0.14], [0.0, mm_peak - 0.3, mm_z - 0.14], 0.38, 0.028),
        # Mainmast -> Mizzen gaff & Stern backstays!
        ([0.0, mm_peak - 0.35, mm_z - 0.14], gaff_p1, 0.32, 0.028),
        ([0.0, mm_nest + 0.2, mm_z], gaff_p1, 0.28, 0.028),
        ([-1.95, 3.85, Z_STERN], [0.0, mm_peak - 0.4, mm_z - 0.14], 0.42, 0.030),
        ([1.95, 3.85, Z_STERN], [0.0, mm_peak - 0.4, mm_z - 0.14], 0.42, 0.030),
        ([-1.95, 3.85, Z_STERN], gaff_p1, 0.25, 0.026),
        ([1.95, 3.85, Z_STERN], gaff_p1, 0.25, 0.026),
    ]
    for p0, p1, sag, rad in stays:
        mb.add_catenary_rope("HempRope", p0, p1, sag=sag, radius=rad, steps=14, segs=6)


# ---------------------------------------------------------------------------
# GLB 2.0 Exporter with Embedded Real 2K Poly Haven PBR Textures
# ---------------------------------------------------------------------------
def load_resized_jpg_bytes(path, max_sz=1024, quality=88):
    im = Image.open(path).convert("RGB")
    if max(im.size) > max_sz:
        im.thumbnail((max_sz, max_sz), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, optimize=True)
    return buf.getvalue()


def make_mr_jpg_bytes(rough_path, metallic_val=0.0, max_sz=1024):
    """glTF 2.0 metallicRoughnessTexture: G = Roughness, B = Metallic."""
    im = Image.open(rough_path).convert("L")
    if max(im.size) > max_sz:
        im.thumbnail((max_sz, max_sz), Image.Resampling.LANCZOS)
    g = np.asarray(im, dtype=np.uint8)
    b = np.full_like(g, int(np.clip(metallic_val * 255.0, 0, 255)))
    r = np.zeros_like(g)
    rgb = np.stack([r, g, b], axis=-1)
    buf = io.BytesIO()
    Image.fromarray(rgb, mode="RGB").save(buf, format="JPEG", quality=88, optimize=True)
    return buf.getvalue()


def make_weathered_ship_oak_jpg(diff_path, max_sz=1024):
    """Enhance real Poly Haven oak planks with shipwright dark pitch caulking seams, weathered driftwood tone & iron treenails."""
    im = Image.open(diff_path).convert("RGB")
    if max(im.size) > max_sz:
        im.thumbnail((max_sz, max_sz), Image.Resampling.LANCZOS)
    arr = np.asarray(im, dtype=np.float32) / 255.0
    h, w, _ = arr.shape
    # Desaturate slightly & shift toward aged weathered highland oak (matches 11_ashen_reed_galleon_3q.png!)
    lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
    arr = arr * 0.68 + lum[..., None] * 0.32
    arr[..., 0] *= 0.90
    arr[..., 1] *= 0.80
    arr[..., 2] *= 0.68
    # Add horizontal tarred caulking plank seams (8 planks per tile) + subtle per-plank tone variation
    n_planks = 8
    ph = h // n_planks
    rng = np.random.default_rng(17)
    for k in range(n_planks):
        y0 = k * ph
        y1 = h if k == n_planks - 1 else (k + 1) * ph
        tone = float(rng.uniform(0.84, 1.12))
        arr[y0:y1] *= tone
        # Dark pitch caulk seam line (4px) + slight bevel highlight
        arr[y0:min(y0 + 4, h)] *= 0.28
        arr[min(y0 + 4, h):min(y0 + 7, h)] *= 1.12
        # Staggered vertical plank butt-joint & twin iron nail studs
        bx = int(((k * 317 + 120) % (w - 40)) + 20)
        arr[y0:y1, max(0, bx - 2):min(w, bx + 2)] *= 0.32
        for ny_off in [int(ph * 0.28), int(ph * 0.72)]:
            ny = min(y0 + ny_off, h - 4)
            for dx in [-10, 10]:
                nx = np.clip(bx + dx, 3, w - 4)
                arr[ny - 2:ny + 3, nx - 2:nx + 3] *= 0.25
    u8 = np.clip(arr * 255.0, 0, 255).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(u8, mode="RGB").save(buf, format="JPEG", quality=90, optimize=True)
    return buf.getvalue()


def make_leaded_amber_glass_jpg(sz=512):
    """Rich candlelit amber leaded ship-cabin window glass (diamond lead cames + warm hearth center glow!)."""
    yy, xx = np.mgrid[0:sz, 0:sz].astype(np.float32) / float(sz)
    # Warm radial candle glow per pane (tiled 2x2)
    u = (xx * 2.0) % 1.0
    v = (yy * 2.0) % 1.0
    dist = np.sqrt((u - 0.5) ** 2 + (v - 0.55) ** 2) * 1.65
    glow = np.clip(1.0 - dist * 0.78, 0.18, 1.0) ** 1.3
    # Diamond iron leadwork lattice
    d1 = np.abs(((xx * 6.0 + yy * 6.0) % 1.0) - 0.5)
    d2 = np.abs(((xx * 6.0 - yy * 6.0) % 1.0) - 0.5)
    lead = ((d1 < 0.045) | (d2 < 0.045) | (u < 0.04) | (u > 0.96) | (v < 0.04) | (v > 0.96)).astype(np.float32)
    # Subtle glass waviness
    wave = 0.92 + 0.08 * np.sin(xx * 28.0) * np.cos(yy * 24.0)
    r = glow * wave * 1.00 * (1.0 - lead * 0.85) + lead * 0.08
    g = glow * wave * 0.64 * (1.0 - lead * 0.88) + lead * 0.06
    b = glow * wave * 0.18 * (1.0 - lead * 0.90) + lead * 0.05
    rgb = np.clip(np.stack([r, g, b], axis=-1) * 255.0, 0, 255).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(rgb, mode="RGB").save(buf, format="JPEG", quality=92, optimize=True)
    return buf.getvalue()


def make_marrow_crystal_jpg(sz=512):
    """Deep sapphire-to-electric-ice crystalline vein texture so every crystal facet sparkles with depth!"""
    yy, xx = np.mgrid[0:sz, 0:sz].astype(np.float32) / float(sz)
    # Crystalline internal fracture veins + glowing ice-blue core gradient
    v1 = np.abs(np.sin(xx * 18.0 + yy * 11.0 + np.sin(yy * 9.0) * 1.2))
    v2 = np.abs(np.cos(xx * 13.0 - yy * 21.0))
    vein = np.clip(1.0 - np.minimum(v1, v2) * 3.5, 0.0, 1.0) ** 2.0
    grad = 0.45 + 0.55 * np.sin(yy * math.pi)
    r = np.clip(0.10 + 0.25 * grad + 0.55 * vein, 0.0, 1.0)
    g = np.clip(0.38 + 0.40 * grad + 0.35 * vein, 0.0, 1.0)
    b = np.clip(0.62 + 0.32 * grad + 0.20 * vein, 0.0, 1.0)
    rgb = np.clip(np.stack([r, g, b], axis=-1) * 255.0, 0, 255).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(rgb, mode="RGB").save(buf, format="JPEG", quality=92, optimize=True)
    return buf.getvalue()


def export_glb(mb: MeshBuilder, out_path: str):
    bin_chunks = []
    buffer_views = []
    accessors = []
    images = []
    textures = []
    samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]

    def add_bv(raw_bytes, target=None):
        offset = sum(len(c) for c in bin_chunks)
        pad = (4 - (len(raw_bytes) % 4)) % 4
        bin_chunks.append(raw_bytes + b"\x00" * pad)
        bv = {"buffer": 0, "byteOffset": offset, "byteLength": len(raw_bytes)}
        if target is not None:
            bv["target"] = target
        buffer_views.append(bv)
        return len(buffer_views) - 1

    def add_acc(arr, comp_type, acc_type, target=None, include_minmax=False):
        bv_idx = add_bv(arr.tobytes(), target=target)
        acc = {"bufferView": bv_idx, "componentType": comp_type, "count": int(len(arr)), "type": acc_type}
        if include_minmax:
            acc["min"] = [float(x) for x in arr.min(axis=0)]
            acc["max"] = [float(x) for x in arr.max(axis=0)]
        accessors.append(acc)
        return len(accessors) - 1

    def add_tex(img_bytes, mime="image/jpeg"):
        bv_idx = add_bv(img_bytes)
        img_idx = len(images)
        images.append({"bufferView": bv_idx, "mimeType": mime})
        tex_idx = len(textures)
        textures.append({"sampler": 0, "source": img_idx})
        return tex_idx

    # Load real Poly Haven PBR textures + custom weathered shipwright & leaded-glass maps!
    oak_hull_diff = add_tex(make_weathered_ship_oak_jpg(os.path.join(VALEN_TEX, "oak_wood_planks_diff.jpg"), 1024))
    oak_diff = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "oak_wood_planks_diff.jpg"), 1024))
    oak_nor = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "oak_wood_planks_nor.jpg"), 1024))
    oak_mr = add_tex(make_mr_jpg_bytes(os.path.join(VALEN_TEX, "oak_wood_planks_rough.jpg"), 0.0, 1024))

    metal_diff = add_tex(load_resized_jpg_bytes(os.path.join(TEX_DIR, "metal_plate_02_diffuse.jpg"), 1024))
    metal_nor = add_tex(load_resized_jpg_bytes(os.path.join(TEX_DIR, "metal_plate_02_nor_gl.jpg"), 1024))
    metal_mr = add_tex(make_mr_jpg_bytes(os.path.join(TEX_DIR, "metal_plate_02_rough.jpg"), 0.85, 1024))

    linen_diff = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "rough_linen_diff.jpg"), 1024))
    linen_nor = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "rough_linen_nor.jpg"), 1024))

    glass_tex = add_tex(make_leaded_amber_glass_jpg(512))
    crystal_tex = add_tex(make_marrow_crystal_jpg(512))

    materials = [
        {   # 0: OakHull (weathered caulked shipwright oak planking!)
            "name": "OakHull",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.84, 0.76, 0.68, 1.0],
                "baseColorTexture": {"index": oak_hull_diff},
                "metallicFactor": 0.05,
                "roughnessFactor": 0.86,
                "metallicRoughnessTexture": {"index": oak_mr},
            },
            "normalTexture": {"index": oak_nor, "scale": 1.65},
            "doubleSided": True,
        },
        {   # 1: DarkTimber (deep seasoned walnut-oak trim, wales, masts & frames)
            "name": "DarkTimber",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.36, 0.27, 0.20, 1.0],
                "baseColorTexture": {"index": oak_diff},
                "metallicFactor": 0.06,
                "roughnessFactor": 0.84,
                "metallicRoughnessTexture": {"index": oak_mr},
            },
            "normalTexture": {"index": oak_nor, "scale": 1.45},
            "doubleSided": True,
        },
        {   # 2: DeckPlanks (sun-weathered caulked deck planks)
            "name": "DeckPlanks",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.76, 0.68, 0.58, 1.0],
                "baseColorTexture": {"index": oak_hull_diff},
                "metallicFactor": 0.02,
                "roughnessFactor": 0.90,
                "metallicRoughnessTexture": {"index": oak_mr},
            },
            "normalTexture": {"index": oak_nor, "scale": 1.35},
            "doubleSided": True,
        },
        {   # 3: ForgedIron (dark Null-Iron riveted hull ribs, keel spine & cannons)
            "name": "ForgedIron",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.24, 0.26, 0.29, 1.0],
                "baseColorTexture": {"index": metal_diff},
                "metallicFactor": 0.90,
                "roughnessFactor": 0.44,
                "metallicRoughnessTexture": {"index": metal_mr},
            },
            "normalTexture": {"index": metal_nor, "scale": 1.35},
        },
        {   # 4: AgedBronze (antique hammered bronze crests, figurehead scroll & lantern caps)
            "name": "AgedBronze",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.78, 0.62, 0.34, 1.0],
                "baseColorTexture": {"index": metal_diff},
                "metallicFactor": 0.86,
                "roughnessFactor": 0.34,
                "metallicRoughnessTexture": {"index": metal_mr},
            },
            "normalTexture": {"index": metal_nor, "scale": 1.1},
        },
        {   # 5: CanvasSail (warm aged parchment canvas — zero cool blue shadow cast!)
            "name": "CanvasSail",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.94, 0.85, 0.68, 1.0],
                "baseColorTexture": {"index": linen_diff},
                "metallicFactor": 0.0,
                "roughnessFactor": 0.93,
            },
            "normalTexture": {"index": linen_nor, "scale": 1.15},
            "doubleSided": True,
        },
        {   # 6: HempRope (tarred weathered hemp rigging & ratlines)
            "name": "HempRope",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.58, 0.47, 0.33, 1.0],
                "baseColorTexture": {"index": linen_diff},
                "metallicFactor": 0.0,
                "roughnessFactor": 0.95,
            },
            "normalTexture": {"index": linen_nor, "scale": 1.1},
        },
        {   # 7: WarmCabinGlass (candlelit leaded amber glass with diamond cames!)
            "name": "WarmCabinGlass",
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 0.92, 0.78, 1.0],
                "baseColorTexture": {"index": glass_tex},
                "metallicFactor": 0.12,
                "roughnessFactor": 0.18,
            },
            "emissiveTexture": {"index": glass_tex},
            "emissiveFactor": [1.0, 0.82, 0.55],
        },
        {   # 8: FirstMarrowCore (faceted glowing deep-sapphire-to-ice-cyan crystalline Aether-Core!)
            "name": "FirstMarrowCore",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.72, 0.94, 1.0, 1.0],
                "baseColorTexture": {"index": crystal_tex},
                "metallicFactor": 0.18,
                "roughnessFactor": 0.12,
            },
            "emissiveTexture": {"index": crystal_tex},
            "emissiveFactor": [0.42, 0.78, 1.0],
        },
        {   # 9: PennantCloth (Iron Ward deep highland indigo masthead pennant!)
            "name": "PennantCloth",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.22, 0.30, 0.46, 1.0],
                "baseColorTexture": {"index": linen_diff},
                "metallicFactor": 0.0,
                "roughnessFactor": 0.90,
            },
            "normalTexture": {"index": linen_nor, "scale": 0.9},
            "doubleSided": True,
        },
    ]

    primitives = []
    total_verts = 0
    total_tris = 0
    all_mins = []
    all_maxs = []

    for m_idx, m_name in enumerate(mb.mat_names):
        if not mb.pos[m_name]:
            continue
        P = np.vstack(mb.pos[m_name]).astype(np.float32)
        N = np.vstack(mb.nor[m_name]).astype(np.float32)
        N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-8)
        U = np.vstack(mb.uv[m_name]).astype(np.float32)
        I = np.concatenate(mb.idx[m_name]).astype(np.uint32)

        all_mins.append(P.min(axis=0))
        all_maxs.append(P.max(axis=0))
        total_verts += len(P)
        total_tris += len(I) // 3

        p_acc = add_acc(P, 5126, "VEC3", target=34962, include_minmax=True)
        n_acc = add_acc(N, 5126, "VEC3", target=34962)
        u_acc = add_acc(U, 5126, "VEC2", target=34962)
        i_acc = add_acc(I, 5125, "SCALAR", target=34963)
        primitives.append({
            "attributes": {"POSITION": p_acc, "NORMAL": n_acc, "TEXCOORD_0": u_acc},
            "indices": i_acc,
            "material": m_idx,
        })

    bin_bytes = b"".join(bin_chunks)
    gltf = {
        "asset": {"version": "2.0", "generator": "CosmicHybridRPG-AshenReed-WorldClassShipBuilder"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": "TheAshenReed", "mesh": 0}],
        "meshes": [{"name": "AshenReedGalleonMesh", "primitives": primitives}],
        "materials": materials,
        "textures": textures,
        "images": images,
        "samplers": samplers,
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": len(bin_bytes)}],
    }

    json_bytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    while len(json_bytes) % 4 != 0:
        json_bytes += b" "
    bin_buf = bytearray(bin_bytes)
    while len(bin_buf) % 4 != 0:
        bin_buf.append(0)
    total_len = 12 + 8 + len(json_bytes) + 8 + len(bin_buf)

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total_len))
        f.write(struct.pack("<I4s", len(json_bytes), b"JSON"))
        f.write(json_bytes)
        f.write(struct.pack("<I4s", len(bin_buf), b"BIN\x00"))
        f.write(bin_buf)

    mn = np.min(all_mins, axis=0)
    mx = np.max(all_maxs, axis=0)
    dims = mx - mn
    print(f"[SUCCESS] Built {out_path}")
    print(f"  Materials: {len(primitives)} | Verts: {total_verts:,} | Tris: {total_tris:,} | Size: {os.path.getsize(out_path)/1e6:.2f} MB")
    print(f"  Bounds: X=[{mn[0]:.2f}, {mx[0]:.2f}], Y=[{mn[1]:.2f}, {mx[1]:.2f}], Z=[{mn[2]:.2f}, {mx[2]:.2f}] -> ({dims[0]:.2f} x {dims[1]:.2f} x {dims[2]:.2f}m)")


def main():
    mats = [
        "OakHull", "DarkTimber", "DeckPlanks", "ForgedIron",
        "AgedBronze", "CanvasSail", "HempRope", "WarmCabinGlass", "FirstMarrowCore", "PennantCloth",
    ]
    mb = MeshBuilder(mats)
    build_hull_and_decks(mb)
    build_first_marrow_core(mb)
    build_bow_figurehead_and_bowsprit(mb)
    build_gunports_and_cannons(mb)
    build_stern_captain_cabin_and_deck_details(mb)
    build_masts_sails_and_rigging(mb)
    export_glb(mb, OUT_GLB)


if __name__ == "__main__":
    main()
