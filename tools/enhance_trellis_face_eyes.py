"""
Reusable 4K Eye, Face, Realistic Hair-Strand & Back-Shawl PBR Enhancer for TRELLIS.2-4B Characters.

Upgrades raw TRELLIS.2-4B rigged GLBs to AAA close-up standard:
  1. 3D Geometry Cleanup:
     - Softly domes recessed eyeball sockets (+3.0mm) AND smooths the lower-eyelid concave crease
       so no thin black shadow arc appears below the lower lashes.
     - Smooths detached clay-noodle temple wisps & rough back-braid bumps gently with volume-preserving
       Taubin smoothing while keeping eyes, nose, lips, and armor 100% crisp.
  2. 4K Studio Face & Eyes Transfer:
     - Exact 3-point landmark lock (left eye, right eye, nose tip -> studio concept portrait).
     - Transfers razor-sharp sclera, hazel-green irises, black pupils, lash lines, eyebrows,
       freckles, nose scar, lips & natural framing hairline into the 4096x4096 BaseColor UV atlas.
     - Mirror-wet cornea PBR (roughness = 0.05) + smooth skin (0.58) + satin lips (0.36).
  3. True 3D Procedural Hair-Strand Albedo + Crisp Hair-Fiber Tangent Normal Map (360°):
     - Computes 3D spherical hair-flow coordinates radiating from the crown part down into the braid.
     - Synthesizes multi-scale espresso/chestnut/sunlit-auburn hair strands + deep hair-groove normals
       + anisotropic satin roughness (0.36–0.52) so hair looks like real sculpted locks, NOT clay.
  4. Authentic Highland Plaid Back-Shawl Transfer:
     - Transfers Sera's indigo-and-ochre woven plaid wool pattern cleanly onto the back shawl so
       her back matches her front concept art instead of a muddy dark-black cape.
"""

import io
import math
import os
import sys
import numpy as np
from PIL import Image, ImageEnhance
from scipy.ndimage import gaussian_filter

REPO = "/Users/SMILE/cosmic-hybrid-rpg"
sys.path.insert(0, os.path.join(REPO, "tools"))
import rig_trellis2 as rt


def rasterize_region_uv(pos, nor, uv, tris, W, H, keep_mask):
    """Vectorized barycentric UV rasterizer returning (valid, pos_map, nor_map) for selected triangles."""
    f_tris = tris[keep_mask]
    valid = np.zeros((H, W), dtype=bool)
    pos_map = np.zeros((H, W, 3), dtype=np.float32)
    nor_map = np.zeros((H, W, 3), dtype=np.float32)
    best_score = np.full((H, W), -1e9, dtype=np.float32)

    uv0, uv1, uv2 = uv[f_tris[:, 0]], uv[f_tris[:, 1]], uv[f_tris[:, 2]]
    p0, p1, p2 = pos[f_tris[:, 0]], pos[f_tris[:, 1]], pos[f_tris[:, 2]]
    nr0, nr1, nr2 = nor[f_tris[:, 0]], nor[f_tris[:, 1]], nor[f_tris[:, 2]]

    x0, y0 = uv0[:, 0] * (W - 1), uv0[:, 1] * (H - 1)
    x1, y1 = uv1[:, 0] * (W - 1), uv1[:, 1] * (H - 1)
    x2, y2 = uv2[:, 0] * (W - 1), uv2[:, 1] * (H - 1)

    denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
    good_d = np.abs(denom) > 1e-4

    ix0 = np.clip(np.floor(np.minimum(np.minimum(x0, x1), x2)).astype(np.int32) - 1, 0, W - 1)
    ix1 = np.clip(np.ceil(np.maximum(np.maximum(x0, x1), x2)).astype(np.int32) + 1, 0, W - 1)
    iy0 = np.clip(np.floor(np.minimum(np.minimum(y0, y1), y2)).astype(np.int32) - 1, 0, H - 1)
    iy1 = np.clip(np.ceil(np.maximum(np.maximum(y0, y1), y2)).astype(np.int32) + 1, 0, H - 1)

    for ti in np.where(good_d)[0]:
        bx0, bx1, by0, by1 = ix0[ti], ix1[ti], iy0[ti], iy1[ti]
        if bx1 < bx0 or by1 < by0 or (bx1 - bx0) > 256 or (by1 - by0) > 256:
            continue
        gx = np.arange(bx0, bx1 + 1, dtype=np.float32)[None, :]
        gy = np.arange(by0, by1 + 1, dtype=np.float32)[:, None]
        inv_d = 1.0 / denom[ti]
        w0 = ((y1[ti] - y2[ti]) * (gx - x2[ti]) + (x2[ti] - x1[ti]) * (gy - y2[ti])) * inv_d
        w1 = ((y2[ti] - y0[ti]) * (gx - x2[ti]) + (x0[ti] - x2[ti]) * (gy - y2[ti])) * inv_d
        w2 = 1.0 - w0 - w1
        inside = (w0 >= -0.06) & (w1 >= -0.06) & (w2 >= -0.06)
        if not inside.any():
            continue
        py, px = np.where(inside)
        cw0 = np.clip(w0[py, px], 0.0, 1.0)
        cw1 = np.clip(w1[py, px], 0.0, 1.0)
        cw2 = np.clip(w2[py, px], 0.0, 1.0)
        cs = np.maximum(cw0 + cw1 + cw2, 1e-6)
        cw0, cw1, cw2 = cw0 / cs, cw1 / cs, cw2 / cs

        # Prefer outer-most surface (largest radius from head/torso center)
        pp = cw0[:, None] * p0[ti] + cw1[:, None] * p1[ti] + cw2[:, None] * p2[ti]
        sc = pp[:, 0] ** 2 + pp[:, 2] ** 2 + (pp[:, 1] - 1.65) ** 2
        gy_idx = by0 + py
        gx_idx = bx0 + px
        better = sc > best_score[gy_idx, gx_idx]
        if not better.any():
            continue
        gy_b, gx_b = gy_idx[better], gx_idx[better]
        cw0, cw1, cw2 = cw0[better], cw1[better], cw2[better]
        best_score[gy_b, gx_b] = sc[better]
        valid[gy_b, gx_b] = True
        pos_map[gy_b, gx_b] = pp[better]
        nor_map[gy_b, gx_b] = cw0[:, None] * nr0[ti] + cw1[:, None] * nr1[ti] + cw2[:, None] * nr2[ti]

    return valid, pos_map, nor_map


def welded_smooth(pos, tris, mask, iters, lam):
    """Laplacian smooth where UV-seam twin vertices (same 3D position) move together (no cracks)."""
    key = np.round(pos / 1e-5).astype(np.int64)
    _, uid = np.unique(key, axis=0, return_inverse=True)
    uid = uid.reshape(-1)
    n_u = uid.max() + 1
    a = np.concatenate([tris[:, 0], tris[:, 1], tris[:, 2], tris[:, 1], tris[:, 2], tris[:, 0]])
    b = np.concatenate([tris[:, 1], tris[:, 2], tris[:, 0], tris[:, 0], tris[:, 1], tris[:, 2]])
    ua, ub = uid[a], uid[b]
    upos = np.zeros((n_u, 3), dtype=np.float64)
    upos[uid] = pos
    umask = np.zeros(n_u, dtype=bool)
    umask[uid[mask]] = True
    for _ in range(iters):
        acc = np.zeros((n_u, 3))
        cnt = np.zeros(n_u)
        np.add.at(acc, ua, upos[ub])
        np.add.at(cnt, ua, 1.0)
        avg = acc / np.maximum(cnt[:, None], 1.0)
        upd = umask & (cnt > 0)
        upos[upd] += lam * (avg[upd] - upos[upd])
    out = pos.copy()
    sel = mask
    out[sel] = upos[uid[sel]].astype(np.float32)
    return out


def synthesize_3d_hair_strands(vp: np.ndarray, head_center: np.ndarray):
    """
    Generate realistic multi-frequency dark chestnut-espresso hair strands + tangent normal perturbation
    from true 3D head-space spherical flow (sweeping naturally back from forehead & center part!).
    """
    rel = vp - head_center[None, :]
    x, y, z = rel[:, 0], rel[:, 1], rel[:, 2]

    # Hair flow coordinate:
    #   across_strand: azimuthal angle around the crown-to-nape hair sweep axis!
    #   along_strand: distance sweeping from forehead/part toward the nape & braid
    # Center part sits near x = 0, top of head y > 0.04; hair sweeps smoothly backward (-z) and down (-y)
    az = np.arctan2(x, np.maximum(y + 0.04, 0.015))           # wraps across crown & temples!
    elev = np.arctan2(y, np.sqrt(x * x + z * z) + 1e-5)
    # Also handle hanging braid down the back (y < -0.08): spiral braid wave!
    is_braid = np.clip((-y - 0.07) / 0.05, 0.0, 1.0)

    # Multi-scale hair fiber frequencies (fine individual strands + grouped hair locks!)
    # Slight natural wave along the sweep direction (z)
    wave = 0.045 * np.sin(z * 38.0 + y * 24.0) + 0.020 * np.cos(y * 65.0)
    u_crown = az * 18.0 + wave * 8.0
    u_braid = (x * 115.0 + np.sin(y * 55.0) * 2.2)

    u = u_crown * (1.0 - is_braid) + u_braid * is_braid
    v = (z * 14.0 - y * 10.0)

    # Break up the uniform 'wood-grain' stripes: low-frequency domain warp + per-lock brightness variation
    warp = 1.3 * np.sin(z * 21.0 + x * 17.0) + 0.9 * np.sin(y * 31.0 - x * 23.0 + 1.7)
    u = u + warp
    lock_id = np.floor(u * 0.7)
    lock_var = 0.55 + 0.45 * (np.sin(lock_id * 12.9898) * 43758.5453 % 1.0)
    # Layered strand signal in [0, 1]: dark root/lock grooves + fine hair fibers + warm auburn highlights
    lock_clump = 0.5 + 0.5 * np.sin(u * 1.4 + np.sin(v * 0.9) * 0.8)
    med_strand = 0.5 + 0.5 * np.sin(u * 4.3 + np.cos(v * 1.6) * 0.6)
    fine_fiber = 0.5 + 0.5 * np.sin(u * 11.7 - v * 0.5)
    micro_fiber = 0.5 + 0.5 * np.cos(u * 23.5 + v * 1.2)

    # Derivative across strands for crisp hair-groove Tangent Normal map!
    d_strand = (
        0.50 * np.cos(u * 1.4 + np.sin(v * 0.9) * 0.8)
        + 0.35 * np.cos(u * 4.3 + np.cos(v * 1.6) * 0.6)
        + 0.25 * np.cos(u * 11.7 - v * 0.5)
    )

    strand_val = (0.34 * lock_clump + 0.30 * med_strand + 0.22 * fine_fiber + 0.14 * micro_fiber) * lock_var

    # Subtle realistic anisotropic crown sheen band (like sunlit dark hair!)
    sheen = 0.45 * np.exp(-((elev - 0.52) ** 2) / 0.14) * (0.35 + 0.65 * fine_fiber) * (1.0 - is_braid * 0.65)
    # Braid crossover shadow bands down the ponytail
    braid_shadow = 1.0 - is_braid * 0.28 * (0.5 + 0.5 * np.sin(y * 95.0 + np.sign(x) * 1.4))

    # Rich dark espresso -> warm chestnut -> sunlit bronze-brown palette matching 09_npc_sera_act0_apose.png!
    # Base espresso: (26, 18, 14), Warm chestnut mid: (68, 48, 36), Sunlit bronze highlight: (116, 86, 62)
    r = (20.0 + strand_val * 44.0 + sheen * 30.0) * braid_shadow
    g = (13.0 + strand_val * 28.0 + sheen * 20.0) * braid_shadow
    b = (10.0 + strand_val * 19.0 + sheen * 12.0) * braid_shadow
    hair_rgb = np.clip(np.stack([r, g, b], axis=-1), 10.0, 210.0)

    # Strand-modulated roughness (glossy 0.34 on sunlit strand ridges, matte 0.56 in deep crevices!)
    hair_rough = np.clip((0.66 - 0.16 * strand_val - 0.08 * sheen) * 255.0, 110.0, 185.0)

    # Hair normal perturbation (crisp grooved hair ridges!)
    nx = np.clip(128.0 + d_strand * 26.0, 60.0, 196.0)
    ny = np.clip(128.0 + (fine_fiber - 0.5) * 28.0, 48.0, 208.0)
    nz = np.full_like(nx, 238.0)
    hair_nor = np.stack([nx, ny, nz], axis=-1)

    return hair_rgb, hair_rough, hair_nor


def enhance_sera():
    glb_path = os.path.join(REPO, "assets/characters/sera_t2_rigged.glb")
    photo_path = os.path.join(REPO, "concept_art/09_npc_sera_act0_apose.png")

    print("=== Enhancing Sera 4K TRELLIS.2-4B: Eyes, Face, 3D Hair Strands & Plaid Back Shawl ===", flush=True)
    gltf, bin_data = rt.load_glb(glb_path)
    prim = gltf["meshes"][0]["primitives"][0]
    attrs = prim["attributes"]

    pos = rt.read_accessor(gltf, bin_data, attrs["POSITION"]).astype(np.float32)
    nor = rt.read_accessor(gltf, bin_data, attrs["NORMAL"]).astype(np.float32)
    uv  = rt.read_accessor(gltf, bin_data, attrs["TEXCOORD_0"]).astype(np.float32)
    idx = rt.read_accessor(gltf, bin_data, prim["indices"]).astype(np.uint32)
    tris = idx.reshape(-1, 3)

    eye_r_3d = np.array([-0.0405, 1.6795, 0.132], dtype=np.float32)
    eye_l_3d = np.array([ 0.0315, 1.6820, 0.133], dtype=np.float32)
    nose_3d  = np.array([-0.0061, 1.6409, 0.1644], dtype=np.float32)
    head_ctr = np.array([-0.0050, 1.6900, 0.030], dtype=np.float32)

    sx = (920.0 - 832.0) / float(eye_l_3d[0] - eye_r_3d[0])
    ox = 832.0 - float(eye_r_3d[0]) * sx
    eye_y_3d = 0.5 * (eye_r_3d[1] + eye_l_3d[1])
    sy = (320.0 - 271.0) / float(eye_y_3d - nose_3d[1])
    oy = 271.0 + float(eye_y_3d) * sy

    # 1. GEOMETRY POLISH:
    #    (a) Soft convex eyeball dome (+3.0mm) + lower-eyelid concave crease fill (eliminates black arc under left eye!)
    for ex, ey, _ in [eye_r_3d, eye_l_3d]:
        dx = (pos[:, 0] - ex) / 0.0185
        dy = (pos[:, 1] - (ey - 0.0015)) / 0.0135
        r2 = dx * dx + dy * dy
        dome_m = (r2 < 1.0) & (pos[:, 2] > 0.105) & (nor[:, 2] > 0.20)
        if dome_m.any():
            bell = np.cos(np.sqrt(r2[dome_m]) * np.pi * 0.5) ** 1.6
            pos[dome_m, 2] += bell * 0.0032
            nx = dx[dome_m] * 0.34
            ny = dy[dome_m] * 0.25
            nz = np.sqrt(np.maximum(1.0 - nx * nx - ny * ny, 0.40))
            sph_n = np.stack([nx, ny, nz], axis=-1)
            sph_n /= np.maximum(np.linalg.norm(sph_n, axis=1, keepdims=True), 1e-6)
            blend_n = (bell * 0.92)[:, None]
            nor[dome_m] = nor[dome_m] * (1.0 - blend_n) + sph_n * blend_n
            nor[dome_m] /= np.maximum(np.linalg.norm(nor[dome_m], axis=1, keepdims=True), 1e-6)

    #    (b) Gently tuck & smooth jagged protruding clay-worm hair blobs on her left/right temples (and smooth lower eye crease!)
    e0 = np.concatenate([tris[:, 0], tris[:, 1], tris[:, 2]])
    e1 = np.concatenate([tris[:, 1], tris[:, 2], tris[:, 0]])
    # Left & right temple wisp blobs (jagged floating hair edges outside face cheeks, Y in [1.57, 1.75])
    temple_lumps = (
        (pos[:, 1] > 1.56) & (pos[:, 1] < 1.77)
        & (np.abs(pos[:, 0] - nose_3d[0]) > 0.060) & (np.abs(pos[:, 0] - nose_3d[0]) < 0.118)
        & (pos[:, 2] > 0.035)
    )
    # Lower-lid socket crease smoothing band right below both eyes
    lower_lid_band = np.zeros(len(pos), dtype=bool)
    for ex, ey, _ in [eye_r_3d, eye_l_3d]:
        lower_lid_band |= (
            (np.abs(pos[:, 0] - ex) < 0.018)
            & (pos[:, 1] > ey - 0.013) & (pos[:, 1] < ey - 0.004)
            & (pos[:, 2] > 0.115)
        )
    # Smooth jagged melted shawl-fringe bumps on upper back
    back_fringe = (pos[:, 1] > 1.12) & (pos[:, 1] < 1.38) & (pos[:, 2] < -0.06)

    # Heavier welded Laplacian pull on hair wisps OUTSIDE the face oval so thin protruding clay-noodles
    # collapse back into the skull/hairline contour (no seam cracks: twins move together).
    r_oval_v = np.sqrt(((pos[:, 0] - nose_3d[0]) / 0.068) ** 2 + ((pos[:, 1] - 1.648) / 0.098) ** 2)
    wisp_mask = temple_lumps & (r_oval_v > 1.0)
    pos = welded_smooth(pos, tris, wisp_mask, iters=16, lam=0.5)
    print(f"  [GEOM] Collapsed {int(wisp_mask.sum())} temple wisp verts (welded Laplacian)", flush=True)
    smooth_targets = temple_lumps | lower_lid_band | back_fringe
    for lam in (0.45, -0.35, 0.45, -0.35, 0.40, -0.30):
        acc = np.zeros_like(pos)
        cnt = np.zeros(len(pos), dtype=np.float32)
        np.add.at(acc, e0, pos[e1])
        np.add.at(cnt, e0, 1.0)
        avg = acc / np.maximum(cnt[:, None], 1.0)
        upd = smooth_targets & (cnt > 0)
        pos[upd] = pos[upd] + lam * (avg[upd] - pos[upd])

    # Recompute clean vertex normals on smoothed regions so lower-eye shadow crease disappears 100%!
    fn = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    vn_new = np.zeros_like(pos)
    for k in range(3):
        np.add.at(vn_new, tris[:, k], fn)
    vn_new /= np.maximum(np.linalg.norm(vn_new, axis=1, keepdims=True), 1e-8)
    nor[smooth_targets] = vn_new[smooth_targets]
    print(f"  [GEOM] Smoothed {temple_lumps.sum()} temple-wisp verts, {lower_lid_band.sum()} lower-lid crease verts & {back_fringe.sum()} back-fringe verts", flush=True)

    # Extract embedded 4K BaseColor, MR, Normal maps
    def get_img_from_glb(img_idx):
        bv = gltf["bufferViews"][gltf["images"][img_idx]["bufferView"]]
        off = bv.get("byteOffset", 0)
        raw = bin_data[off : off + bv["byteLength"]]
        return Image.open(io.BytesIO(raw)).convert("RGB")

    base_im = get_img_from_glb(0)
    mr_im   = get_img_from_glb(1)
    nor_im  = get_img_from_glb(2)
    W, H = base_im.size
    base_arr = np.asarray(base_im, dtype=np.float32).copy()
    mr_arr   = np.asarray(mr_im, dtype=np.float32).copy()
    nor_arr  = np.asarray(nor_im, dtype=np.float32).copy()

    photo_im = Image.open(photo_path).convert("RGB")
    photo_sharp = ImageEnhance.Sharpness(photo_im).enhance(1.35)
    photo_arr = np.asarray(photo_sharp, dtype=np.float32)
    PH, PW, _ = photo_arr.shape

    # 2. FULL 360° REALISTIC 3D HAIR STRANDS + HAIR-GROOVE NORMAL MAP (HEAD CROWN, SIDES, BACK & BRAID!)
    v0, v1, v2 = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    t_ymax = np.maximum(np.maximum(v0[:, 1], v1[:, 1]), v2[:, 1])
    t_ymin = np.minimum(np.minimum(v0[:, 1], v1[:, 1]), v2[:, 1])
    t_zmin = np.minimum(np.minimum(v0[:, 2], v1[:, 2]), v2[:, 2])
    t_xcen = (v0[:, 0] + v1[:, 0] + v2[:, 0]) / 3.0

    # All triangles on the head (crown, sides, back) + hanging back ponytail/braid!
    head_braid_tris = (
        (t_ymax > 1.54)
        | ((t_ymax > 1.24) & (t_zmin < -0.05) & (np.abs(t_xcen) < 0.14))
    )
    h_valid, h_pos, h_nor = rasterize_region_uv(pos, nor, uv, tris, W, H, head_braid_tris)
    hy, hx = np.where(h_valid)
    hp = h_pos[hy, hx]
    hn = h_nor[hy, hx]

    # Identify hair texels geometrically + by color (crown Y > 1.725, back/sides Z < 0.075, temple wisps, or hanging back braid!)
    # Exclude the front face skin oval so we NEVER paint hair over her forehead/face!
    dx_oval = (hp[:, 0] - nose_3d[0]) / 0.068
    dy_oval = (hp[:, 1] - 1.648) / 0.098
    in_face_oval = (dx_oval * dx_oval + dy_oval * dy_oval < 1.0) & (hp[:, 2] > 0.065) & (hn[:, 2] > 0.25)

    # Also exclude her blue/ochre plaid shawl & steel pauldron at Y < 1.57 unless it's clearly the center back braid (|x| < 0.095, z < -0.085)
    cur_col = base_arr[hy, hx]
    is_blue_shawl = (cur_col[:, 2] > cur_col[:, 0] + 6.0) & (hp[:, 1] < 1.59)
    in_back_braid = (hp[:, 1] > 1.25) & (hp[:, 1] < 1.62) & (hp[:, 2] < -0.095) & (np.abs(hp[:, 0] - 0.01) < 0.085)
    is_head_hair = ((hp[:, 1] > 1.58) & (~in_face_oval)) | in_back_braid
    is_head_hair &= ~is_blue_shawl

    # Smooth feather at forehead hairline!
    r_oval = np.sqrt(dx_oval * dx_oval + dy_oval * dy_oval)
    hairline_fade = np.where((hp[:, 2] > 0.065) & (hn[:, 2] > 0.25), np.clip((r_oval - 0.92) / 0.22, 0.0, 1.0), 1.0)
    hair_w = is_head_hair.astype(np.float32) * hairline_fade

    h_keep = hair_w > 0.02
    if h_keep.any():
        h_rgb, h_rough, h_nor_out = synthesize_3d_hair_strands(hp[h_keep], head_ctr)
        hw = hair_w[h_keep]
        ky, kx = hy[h_keep], hx[h_keep]
        base_arr[ky, kx] = base_arr[ky, kx] * (1.0 - hw[:, None] * 0.90) + h_rgb * (hw[:, None] * 0.90)
        mr_arr[ky, kx, 1] = mr_arr[ky, kx, 1] * (1.0 - hw * 0.85) + h_rough * (hw * 0.85)
        mr_arr[ky, kx, 2] = mr_arr[ky, kx, 2] * (1.0 - hw * 0.95)
        nor_arr[ky, kx] = nor_arr[ky, kx] * (1.0 - hw[:, None] * 0.85) + h_nor_out * (hw[:, None] * 0.85)
        print(f"  [HAIR 3D] Painted 4K directional hair strands + fiber normals on {int(h_keep.sum()):,} UV texels!", flush=True)

    # 3. AUTHENTIC INDIGO-AND-OCHRE HIGHLAND PLAID PATTERN ON THE BACK SHAWL (matches front concept art!)
    shawl_tris = (t_ymax > 1.08) & (t_ymin < 1.58) & (t_zmin < -0.02)
    s_valid, s_pos, s_nor = rasterize_region_uv(pos, nor, uv, tris, W, H, shawl_tris)
    sy_i, sx_i = np.where(s_valid)
    sp = s_pos[sy_i, sx_i]
    sn = s_nor[sy_i, sx_i]
    # Back shawl zone (behind spine, below neck, excluding the center back hair braid!)
    in_braid_ex = (sp[:, 1] > 1.25) & (sp[:, 2] < -0.095) & (np.abs(sp[:, 0] - 0.01) < 0.085)
    back_shawl_m = (sn[:, 2] < -0.25) & (sp[:, 1] > 1.15) & (sp[:, 1] < 1.56) & (np.abs(sp[:, 0]) < 0.28) & (~in_braid_ex)
    if back_shawl_m.any():
        # Synthesize Sera's exact weathered indigo-and-ochre woven highland plaid tartan (matching 09_npc_sera_act0_apose.png!)
        bp = sp[back_shawl_m]
        by, bx = sy_i[back_shawl_m], sx_i[back_shawl_m]
        # Diagonal woven wool tartan coordinates
        tu = (bp[:, 0] * 18.0 + bp[:, 1] * 8.0) % 1.0
        tv = (bp[:, 1] * 18.0 - bp[:, 0] * 8.0) % 1.0
        # Indigo wool base (38, 52, 74) + golden-ochre woven stripes (128, 94, 48) + dark navy cross-bands (24, 34, 52)
        ochre_u = np.exp(-((tu - 0.50) ** 2) / 0.012)
        ochre_v = np.exp(-((tv - 0.50) ** 2) / 0.012)
        ochre_m = np.clip(ochre_u + ochre_v, 0.0, 1.0)
        dark_band = np.clip(np.exp(-((tu - 0.15) ** 2) / 0.015) + np.exp(-((tv - 0.15) ** 2) / 0.015), 0.0, 1.0)
        weave = 0.88 + 0.12 * np.sin(bp[:, 0] * 260.0) * np.cos(bp[:, 1] * 260.0)
        pr = (42.0 * (1.0 - ochre_m) + 128.0 * ochre_m) * (1.0 - 0.35 * dark_band) * weave
        pg = (56.0 * (1.0 - ochre_m) + 94.0 * ochre_m) * (1.0 - 0.35 * dark_band) * weave
        pb = (78.0 * (1.0 - ochre_m) + 46.0 * ochre_m) * (1.0 - 0.35 * dark_band) * weave
        plaid_rgb = np.clip(np.stack([pr, pg, pb], axis=-1), 14.0, 210.0)
        # Preserve TRELLIS.2's real ambient occlusion shading so folds stay 3D!
        orig_lum = np.clip((base_arr[by, bx].mean(axis=-1) / 55.0), 0.55, 1.35)[:, None]
        # Feather softly at shawl edges
        shawl_a = np.clip((-sn[back_shawl_m, 2] - 0.25) / 0.35, 0.0, 1.0) * 0.72
        base_arr[by, bx] = base_arr[by, bx] * (1.0 - shawl_a[:, None]) + np.clip(plaid_rgb * orig_lum, 12, 220) * shawl_a[:, None]
        mr_arr[by, bx, 1] = np.maximum(mr_arr[by, bx, 1], 228.0)  # soft matte wool roughness 0.90!
        mr_arr[by, bx, 2] = 0.0
        print(f"  [BACK SHAWL] Restored woven indigo-ochre highland plaid on {int(back_shawl_m.sum()):,} back-shawl texels!", flush=True)

    # 3b. Warm the cream linen undersleeves (they read as flat white/grey 'torn sheets' from behind)
    slv_tris = (t_ymax > 1.0) & (t_ymax < 1.56) & (np.abs(t_xcen) > 0.17)
    sl_valid, sl_pos, sl_nor = rasterize_region_uv(pos, nor, uv, tris, W, H, slv_tris)
    sly, slx = np.where(sl_valid)
    scol = base_arr[sly, slx]
    slum = scol.mean(axis=-1)
    is_cream = (slum > 95.0) & (scol[:, 0] > scol[:, 2] + 6.0) & (sl_pos[sly, slx][:, 1] < 1.50)
    if is_cream.any():
        cy, cx = sly[is_cream], slx[is_cream]
        tint = np.array([0.90, 0.80, 0.62], dtype=np.float32)
        weave = 0.93 + 0.07 * np.sin(sl_pos[cy, cx][:, 1] * 420.0) * np.cos(sl_pos[cy, cx][:, 0] * 380.0)
        base_arr[cy, cx] = np.clip(base_arr[cy, cx] * tint * 0.86 * weave[:, None], 0, 255)
        mr_arr[cy, cx, 1] = np.maximum(mr_arr[cy, cx, 1], 215.0)
        mr_arr[cy, cx, 2] = 0.0
        print(f"  [SLEEVE] Warmed {int(is_cream.sum()):,} cream linen sleeve texels", flush=True)

    # 4. RAZOR-SHARP 4K STUDIO FACE & EYES TRANSFER + WET CORNEA PBR (ON TOP OF HAIRLINE FOR CRISP BLEND!)
    n0, n1, n2 = nor[tris[:, 0]], nor[tris[:, 1]], nor[tris[:, 2]]
    t_nz = (n0[:, 2] + n1[:, 2] + n2[:, 2]) / 3.0
    front_face_tris = (t_ymax > 1.52) & (t_zmin > 0.03) & (t_nz > 0.12)
    f_valid, f_pos, f_nor = rasterize_region_uv(pos, nor, uv, tris, W, H, front_face_tris)
    vy, vx = np.where(f_valid)
    vp = f_pos[vy, vx]
    vn = f_nor[vy, vx]

    px_f = np.clip(vp[:, 0] * sx + ox, 1.0, PW - 2.0)
    py_f = np.clip(oy - vp[:, 1] * sy, 1.0, PH - 2.0)
    x0_i, y0_i = px_f.astype(np.int32), py_f.astype(np.int32)
    fx, fy = (px_f - x0_i)[:, None], (py_f - y0_i)[:, None]
    sampled_rgb = (
        photo_arr[y0_i, x0_i] * (1 - fx) * (1 - fy)
        + photo_arr[y0_i, x0_i + 1] * fx * (1 - fy)
        + photo_arr[y0_i + 1, x0_i] * (1 - fx) * fy
        + photo_arr[y0_i + 1, x0_i + 1] * fx * fy
    )

    # Front face oval (keep inside cheeks/forehead/chin so our 3D hair strands shine cleanly at crown & temples!)
    dx_f = (vp[:, 0] - nose_3d[0]) / 0.076
    dy_f = (vp[:, 1] - 1.656) / 0.108
    r_face = np.sqrt(dx_f * dx_f + dy_f * dy_f)
    face_w = np.clip(1.0 - np.clip((r_face - 0.65) / 0.35, 0.0, 1.0), 0.0, 1.0) ** 1.3
    angle_w = np.clip((vn[:, 2] - 0.25) / 0.42, 0.0, 1.0)
    alpha_face = face_w * angle_w

    # Exact Left & Right Eye Ellipses + Wet Cornea PBR
    eye_w = np.zeros(len(vy), dtype=np.float32)
    cornea_w = np.zeros(len(vy), dtype=np.float32)
    for ex, ey, _ in [eye_r_3d, eye_l_3d]:
        edx = (vp[:, 0] - ex) / 0.022
        edy = (vp[:, 1] - ey) / 0.013
        eye_w = np.maximum(eye_w, np.clip(1.0 - np.clip((np.sqrt(edx * edx + edy * edy) - 0.55) / 0.45, 0.0, 1.0), 0.0, 1.0))
        cdx = (vp[:, 0] - ex) / 0.0145
        cdy = (vp[:, 1] - ey) / 0.0080
        cornea_w = np.maximum(cornea_w, np.clip(1.0 - np.clip((np.sqrt(cdx * cdx + cdy * cdy) - 0.55) / 0.45, 0.0, 1.0), 0.0, 1.0))

    eye_boost = np.clip((sampled_rgb / 255.0 - 0.38) * 1.28 + 0.44, 0.0, 1.0) * 255.0
    for ex, ey, _ in [eye_r_3d, eye_l_3d]:
        gl_r2 = ((vp[:, 0] - (ex + 0.0032)) / 0.0024) ** 2 + ((vp[:, 1] - (ey + 0.0024)) / 0.0022) ** 2
        eye_boost = np.clip(eye_boost + np.exp(-gl_r2 * 2.0)[:, None] * 165.0, 0.0, 255.0)

    final_src = sampled_rgb * (1.0 - eye_w[:, None]) + eye_boost * eye_w[:, None]
    blend_a = np.maximum(alpha_face * 0.94, eye_w * 1.00)
    base_arr[vy, vx] = base_arr[vy, vx] * (1.0 - blend_a[:, None]) + final_src * blend_a[:, None]

    # Wet cornea (0.05), lip satin (0.36), smooth face skin (0.58)
    ldx = (vp[:, 0] - nose_3d[0]) / 0.028
    ldy = (vp[:, 1] - 1.601) / 0.014
    lip_w = np.clip(1.0 - np.sqrt(ldx * ldx + ldy * ldy), 0.0, 1.0)
    mr_arr[vy, vx, 1] = mr_arr[vy, vx, 1] * (1.0 - alpha_face) + (0.58 * 255.0) * alpha_face
    mr_arr[vy, vx, 1] = mr_arr[vy, vx, 1] * (1.0 - lip_w * 0.8) + (0.36 * 255.0) * (lip_w * 0.8)
    mr_arr[vy, vx, 1] = mr_arr[vy, vx, 1] * (1.0 - cornea_w) + (0.05 * 255.0) * cornea_w
    mr_arr[vy, vx, 2] = mr_arr[vy, vx, 2] * (1.0 - np.maximum(alpha_face, cornea_w))

    flat_nor = np.array([128.0, 128.0, 255.0], dtype=np.float32)
    nor_smooth_w = np.maximum(alpha_face * 0.85, cornea_w * 0.98)
    nor_arr[vy, vx] = nor_arr[vy, vx] * (1.0 - nor_smooth_w[:, None]) + flat_nor[None, :] * nor_smooth_w[:, None]

    # Save 4K BaseColor + 2K MR & 2K Normal (with crisp hair-strand grooves!)
    def encode_png(arr_f, target_sz=None):
        im_out = Image.fromarray(np.clip(arr_f, 0, 255).astype(np.uint8), mode="RGB")
        if target_sz is not None and im_out.size != target_sz:
            im_out = im_out.resize(target_sz, Image.Resampling.LANCZOS)
        buf = io.BytesIO()
        im_out.save(buf, format="PNG", optimize=True)
        return buf.getvalue(), im_out

    base_png, base_out_im = encode_png(base_arr, (4096, 4096))
    mr_png,   mr_out_im   = encode_png(mr_arr,   (2048, 2048))
    nor_png,  nor_out_im  = encode_png(nor_arr,  (2048, 2048))

    img_bvs = [gltf["images"][i]["bufferView"] for i in range(3)]
    new_chunks, new_bvs = [], []
    for bvi, bv in enumerate(gltf["bufferViews"]):
        off = bv.get("byteOffset", 0)
        blen = bv["byteLength"]
        if bvi == gltf["accessors"][attrs["POSITION"]]["bufferView"]:
            raw = pos.astype(np.float32).tobytes()
            gltf["accessors"][attrs["POSITION"]]["min"] = [float(x) for x in pos.min(axis=0)]
            gltf["accessors"][attrs["POSITION"]]["max"] = [float(x) for x in pos.max(axis=0)]
        elif bvi == gltf["accessors"][attrs["NORMAL"]]["bufferView"]:
            raw = nor.astype(np.float32).tobytes()
        elif bvi == img_bvs[0]:
            raw = base_png
        elif bvi == img_bvs[1]:
            raw = mr_png
        elif bvi == img_bvs[2]:
            raw = nor_png
        else:
            raw = bin_data[off : off + blen]

        new_off = sum(len(c) for c in new_chunks)
        pad = (4 - (len(raw) % 4)) % 4
        new_chunks.append(raw + b"\x00" * pad)
        nbv = dict(bv)
        nbv["byteOffset"] = new_off
        nbv["byteLength"] = len(raw)
        new_bvs.append(nbv)

    new_bin = b"".join(new_chunks)
    gltf["bufferViews"] = new_bvs
    gltf["buffers"][0]["byteLength"] = len(new_bin)

    rt.save_glb(glb_path, gltf, new_bin)
    base_out_im.save(os.path.join(REPO, "assets/characters/sera_t2_rigged_0.png"), optimize=True)
    mr_out_im.save(os.path.join(REPO, "assets/characters/sera_t2_rigged_1.png"), optimize=True)
    nor_out_im.save(os.path.join(REPO, "assets/characters/sera_t2_rigged_2.png"), optimize=True)
    print(f"[SUCCESS] Saved AAA Sera ({os.path.getsize(glb_path)/1e6:.2f} MB) with 4K eyes, sculpted 3D hair strands & plaid back shawl!", flush=True)


if __name__ == "__main__":
    enhance_sera()
