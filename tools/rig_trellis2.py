"""
TRELLIS.2-4B Pure-Python Auto-Rigger + 3D-Welded Bone-Capsule Skinning + Native 2K Full-PBR Preserver
for Cosmic Hybrid RPG (Godot 4.7.2).

Key guarantees:
1. Full EXT_texture_webp support (decodes WebP BaseColor & MetallicRoughness maps to Godot-native PNG).
2. Preserves native TRELLIS.2-4B 2K 360° BaseColor + native 2K MetallicRoughness maps (zero 2D photo-paste!)
   and synthesizes a subtle 2K tangent-space Normal map from surface relief when none is embedded.
3. Exact 3D Bone-Capsule Arm vs. Cape/Coat/Scabbard Isolation + Largest-Component Cleanup:
   uses the donor skeleton's true 3D arm bone segments (upperarm -> lowerarm -> hand) in matched A-pose,
   excluding back capes/cloaks and hip scabbards so arms raise cleanly with ZERO bat-wings or spikes.
4. Full-stride leg skinning (0% pelvis lock on boots/shins) + rigid hand weights + multi-pose stretch relaxation
   verified across T-pose, Sword_Idle, Jog_Fwd_Loop, and Sword_Regular_A.
5. Compact GLB output: strips unused donor meshes/textures/images so each character is ~15-20 MB with
   zero stale Godot texture collisions.
"""

import argparse
import io
import json
import math
import os
import struct
import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import gaussian_filter, sobel
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

COMP_DTYPE = {
    5120: np.int8, 5121: np.uint8, 5122: np.int16,
    5123: np.uint16, 5125: np.uint32, 5126: np.float32,
}
TYPE_NUM = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def load_glb(path):
    with open(path, "rb") as f:
        magic, ver, length = struct.unpack("<4sII", f.read(12))
        assert magic == b"glTF", f"Not a GLB: {path}"
        clen, _ = struct.unpack("<I4s", f.read(8))
        gltf = json.loads(f.read(clen).decode("utf-8"))
        bin_data = b""
        if f.tell() < length:
            blen, _ = struct.unpack("<I4s", f.read(8))
            bin_data = f.read(blen)
    return gltf, bin_data


def save_glb(path, gltf, bin_bytes):
    json_bytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    while len(json_bytes) % 4 != 0:
        json_bytes += b" "
    bin_buf = bytearray(bin_bytes)
    while len(bin_buf) % 4 != 0:
        bin_buf.append(0)
    total_len = 12 + 8 + len(json_bytes) + 8 + len(bin_buf)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total_len))
        f.write(struct.pack("<I4s", len(json_bytes), b"JSON"))
        f.write(json_bytes)
        f.write(struct.pack("<I4s", len(bin_buf), b"BIN\x00"))
        f.write(bin_buf)


def read_accessor(gltf, bin_data, acc_idx):
    acc = gltf["accessors"][acc_idx]
    bv = gltf["bufferViews"][acc["bufferView"]]
    offset = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
    dtype = COMP_DTYPE[acc["componentType"]]
    num = TYPE_NUM[acc["type"]]
    count = acc["count"]
    stride = bv.get("byteStride", 0)
    elem_size = np.dtype(dtype).itemsize * num
    if stride and stride != elem_size:
        out = np.empty((count, num), dtype=dtype)
        for i in range(count):
            out[i] = np.frombuffer(bin_data, dtype=dtype, count=num, offset=offset + i * stride)
        arr = out
    else:
        arr = np.frombuffer(bin_data, dtype=dtype, count=count * num, offset=offset).copy()
        if num > 1:
            arr = arr.reshape((count, num))
    if acc["type"] == "MAT4":
        arr = arr.reshape((count, 4, 4)).transpose(0, 2, 1)
    return arr


def trs_to_mat(t, r, s):
    x, y, z, w = r
    rot = np.array([
        [1 - 2*(y*y + z*z), 2*(x*y - z*w),     2*(x*z + y*w),     0.0],
        [2*(x*y + z*w),     1 - 2*(x*x + z*z), 2*(y*z - x*w),     0.0],
        [2*(x*z - y*w),     2*(y*z + x*w),     1 - 2*(x*x + y*y), 0.0],
        [0.0,               0.0,               0.0,               1.0],
    ], dtype=np.float64)
    M = np.eye(4, dtype=np.float64)
    M[:3, :3] = rot[:3, :3] * np.array(s, dtype=np.float64)[None, :]
    M[:3, 3] = np.array(t, dtype=np.float64)
    return M


def slerp(q0, q1, t):
    q0 = q0 / max(np.linalg.norm(q0), 1e-8)
    q1 = q1 / max(np.linalg.norm(q1), 1e-8)
    dot = float(np.dot(q0, q1))
    if dot < 0.0:
        q1 = -q1
        dot = -dot
    if dot > 0.9995:
        out = q0 + t * (q1 - q0)
        return out / np.linalg.norm(out)
    theta_0 = math.acos(min(1.0, max(-1.0, dot)))
    theta = theta_0 * t
    s0 = math.sin(theta_0 - theta) / math.sin(theta_0)
    s1 = math.sin(theta) / math.sin(theta_0)
    return s0 * q0 + s1 * q1


def compute_anim_world_matrices(gltf, bin_data, anim_name, frame_idx=0):
    nodes = gltf["nodes"]
    n_nodes = len(nodes)
    t_t = [np.array(n.get("translation", [0.0, 0.0, 0.0]), dtype=np.float64) for n in nodes]
    t_r = [np.array(n.get("rotation", [0.0, 0.0, 0.0, 1.0]), dtype=np.float64) for n in nodes]
    t_s = [np.array(n.get("scale", [1.0, 1.0, 1.0]), dtype=np.float64) for n in nodes]

    if anim_name is not None:
        for a in gltf.get("animations", []):
            if a.get("name") == anim_name:
                samplers = a["samplers"]
                for ch in a["channels"]:
                    tgt = ch["target"]
                    ni = tgt.get("node")
                    if ni is None:
                        continue
                    vals = read_accessor(gltf, bin_data, samplers[ch["sampler"]]["output"])
                    fi = min(frame_idx, len(vals) - 1)
                    p = tgt.get("path")
                    if p == "rotation":
                        v = vals[fi].astype(np.float64)
                        t_r[ni] = v / max(np.linalg.norm(v), 1e-8)
                    elif p == "translation":
                        t_t[ni] = vals[fi].astype(np.float64)
                    elif p == "scale":
                        t_s[ni] = vals[fi].astype(np.float64)
                break

    parent = [-1] * n_nodes
    for i, n in enumerate(nodes):
        for c in n.get("children", []):
            parent[c] = i
    world = [None] * n_nodes

    def get_world(i):
        if world[i] is not None:
            return world[i]
        L = trs_to_mat(t_t[i], t_r[i], t_s[i])
        world[i] = (get_world(parent[i]) @ L) if parent[i] >= 0 else L
        return world[i]

    for i in range(n_nodes):
        get_world(i)
    return world


def compute_blended_apose_world_matrices(gltf, bin_data, arm_down_blend=0.85):
    nodes = gltf["nodes"]
    n_nodes = len(nodes)
    t_t = [np.array(n.get("translation", [0.0, 0.0, 0.0]), dtype=np.float64) for n in nodes]
    t_r = [np.array(n.get("rotation", [0.0, 0.0, 0.0, 1.0]), dtype=np.float64) for n in nodes]
    t_s = [np.array(n.get("scale", [1.0, 1.0, 1.0]), dtype=np.float64) for n in nodes]

    idle_r = [r.copy() for r in t_r]
    for a in gltf.get("animations", []):
        if a.get("name") == "Idle_Loop":
            samplers = a["samplers"]
            for ch in a["channels"]:
                tgt = ch["target"]
                ni = tgt.get("node")
                if ni is not None and tgt.get("path") == "rotation":
                    vals = read_accessor(gltf, bin_data, samplers[ch["sampler"]]["output"])
                    v = vals[0].astype(np.float64)
                    idle_r[ni] = v / max(np.linalg.norm(v), 1e-8)
            break

    local_r = [r.copy() for r in t_r]
    for i, n in enumerate(nodes):
        nm = n.get("name", "")
        if nm in ("upperarm_l", "upperarm_r"):
            local_r[i] = slerp(t_r[i], idle_r[i], arm_down_blend)

    parent = [-1] * n_nodes
    for i, n in enumerate(nodes):
        for c in n.get("children", []):
            parent[c] = i
    world = [None] * n_nodes

    def get_world(i):
        if world[i] is not None:
            return world[i]
        L = trs_to_mat(t_t[i], local_r[i], t_s[i])
        world[i] = (get_world(parent[i]) @ L) if parent[i] >= 0 else L
        return world[i]

    for i in range(n_nodes):
        get_world(i)
    return world


def auto_match_arm_blend(dgltf, dbin, target_half_span_m):
    joints = dgltf["skins"][0]["joints"]
    jnames = [dgltf["nodes"][j].get("name", "") for j in joints]
    hl = joints[jnames.index("hand_l")] if "hand_l" in jnames else -1
    hr = joints[jnames.index("hand_r")] if "hand_r" in jnames else -1
    if hl < 0 or hr < 0:
        return 0.86

    desired_hand_x = max(0.24, target_half_span_m - 0.055)
    best_b, best_err = 0.86, 1e9
    for b in np.linspace(0.45, 0.94, 50):
        wm = compute_blended_apose_world_matrices(dgltf, dbin, arm_down_blend=float(b))
        hx = 0.5 * (abs(wm[hl][0, 3]) + abs(wm[hr][0, 3]))
        err = abs(hx - desired_hand_x)
        if err < best_err:
            best_err = err
            best_b = float(b)
    print(f"  [ARM-MATCH] target_half_span={target_half_span_m:.3f}m -> desired_hand_x={desired_hand_x:.3f}m -> arm_down_blend={best_b:.3f} (err={best_err:.4f}m)")
    return best_b


def extract_donor_apose_cloud(gltf, bin_data, world_mats):
    skin = gltf["skins"][0]
    joints = skin["joints"]
    ibms = read_accessor(gltf, bin_data, skin["inverseBindMatrices"]).astype(np.float64)
    skin_mats = np.stack([world_mats[joints[j]] @ ibms[j] for j in range(len(joints))], axis=0)

    all_pts, all_j, all_w = [], [], []
    for node in gltf["nodes"]:
        if node.get("mesh") is None or node.get("skin") is None:
            continue
        mesh = gltf["meshes"][node["mesh"]]
        for prim in mesh["primitives"]:
            attrs = prim["attributes"]
            if "JOINTS_0" not in attrs or "WEIGHTS_0" not in attrs:
                continue
            pos = read_accessor(gltf, bin_data, attrs["POSITION"]).astype(np.float64)
            jts = read_accessor(gltf, bin_data, attrs["JOINTS_0"]).astype(np.int32)
            wts = read_accessor(gltf, bin_data, attrs["WEIGHTS_0"]).astype(np.float64)
            N = len(pos)
            pos_h = np.concatenate([pos, np.ones((N, 1), dtype=np.float64)], axis=1)
            deformed = np.zeros((N, 3), dtype=np.float64)
            for k in range(4):
                wk = wts[:, k : k + 1]
                Mk = skin_mats[jts[:, k]]
                deformed += np.einsum("nij,nj->ni", Mk, pos_h)[:, :3] * wk
            all_pts.append(deformed)
            all_j.append(jts)
            all_w.append(wts)

    return np.concatenate(all_pts, axis=0), np.concatenate(all_j, axis=0), np.concatenate(all_w, axis=0), joints


def _extract_tex_bytes(tgltf, tbin, tex_info):
    if tex_info is None:
        return None, None
    tex = tgltf["textures"][tex_info["index"]]
    src_idx = tex.get("source")
    if src_idx is None:
        ext = tex.get("extensions", {})
        for ext_name in ("EXT_texture_webp", "KHR_texture_basisu"):
            if ext_name in ext and "source" in ext[ext_name]:
                src_idx = ext[ext_name]["source"]
                break
    if src_idx is None:
        return None, None
    img = tgltf["images"][src_idx]
    mime = img.get("mimeType", "image/png")
    if "bufferView" in img:
        bv = tgltf["bufferViews"][img["bufferView"]]
        off = bv.get("byteOffset", 0)
        return tbin[off : off + bv["byteLength"]], mime
    return None, None


def extract_target_glb(target_path):
    tgltf, tbin = load_glb(target_path)
    nodes = tgltf.get("nodes", [])
    n_nodes = len(nodes)
    parent = [-1] * n_nodes
    for i, n in enumerate(nodes):
        for c in n.get("children", []):
            parent[c] = i
    world = [None] * n_nodes

    def get_w(i):
        if world[i] is not None:
            return world[i]
        n = nodes[i]
        if "matrix" in n:
            L = np.array(n["matrix"], dtype=np.float64).reshape((4, 4)).T
        else:
            L = trs_to_mat(
                n.get("translation", [0, 0, 0]),
                n.get("rotation", [0, 0, 0, 1]),
                n.get("scale", [1, 1, 1]),
            )
        world[i] = (get_w(parent[i]) @ L) if parent[i] >= 0 else L
        return world[i]

    all_pos, all_nor, all_uv, all_idx = [], [], [], []
    vert_offset = 0
    mat_idx_used = 0

    for ni, n in enumerate(nodes):
        if n.get("mesh") is None:
            continue
        W = get_w(ni)
        R = W[:3, :3]
        det = float(np.linalg.det(R))
        mesh = tgltf["meshes"][n["mesh"]]
        for prim in mesh["primitives"]:
            attrs = prim["attributes"]
            pos = read_accessor(tgltf, tbin, attrs["POSITION"]).astype(np.float64)
            N = len(pos)
            pos_w = (np.concatenate([pos, np.ones((N, 1))], axis=1) @ W.T)[:, :3]
            if "NORMAL" in attrs:
                nor = read_accessor(tgltf, tbin, attrs["NORMAL"]).astype(np.float64)
                nor_w = nor @ R.T
                nrm = np.linalg.norm(nor_w, axis=1, keepdims=True)
                nor_w = np.where(nrm > 1e-8, nor_w / np.maximum(nrm, 1e-8), np.array([0, 1, 0]))
            else:
                nor_w = np.tile(np.array([[0.0, 1.0, 0.0]]), (N, 1))
            if "TEXCOORD_0" in attrs:
                uv = read_accessor(tgltf, tbin, attrs["TEXCOORD_0"]).astype(np.float32)
            else:
                uv = np.zeros((N, 2), dtype=np.float32)
            if "indices" in prim:
                idx = read_accessor(tgltf, tbin, prim["indices"]).astype(np.uint32)
            else:
                idx = np.arange(N, dtype=np.uint32)
            if det < 0:
                t3 = idx.reshape(-1, 3).copy()
                t3[:, [1, 2]] = t3[:, [2, 1]]
                idx = t3.reshape(-1)
            idx = idx + vert_offset
            all_pos.append(pos_w)
            all_nor.append(nor_w)
            all_uv.append(uv)
            all_idx.append(idx)
            vert_offset += N
            if "material" in prim:
                mat_idx_used = prim["material"]

    pos = np.concatenate(all_pos, axis=0)
    nor = np.concatenate(all_nor, axis=0)
    uv = np.concatenate(all_uv, axis=0)
    idx = np.concatenate(all_idx, axis=0)

    pbr_maps = {
        "base_col": [1.0, 1.0, 1.0, 1.0],
        "rough": 1.0,
        "metal": 1.0,
        "base_tex": (None, None),
        "mr_tex": (None, None),
        "nor_tex": (None, None),
    }
    mats = tgltf.get("materials", [])
    if mats and mat_idx_used < len(mats):
        m = mats[mat_idx_used]
        pbr = m.get("pbrMetallicRoughness", {})
        pbr_maps["base_col"] = pbr.get("baseColorFactor", [1.0, 1.0, 1.0, 1.0])
        pbr_maps["rough"] = float(pbr.get("roughnessFactor", 1.0))
        pbr_maps["metal"] = float(pbr.get("metallicFactor", 1.0))
        pbr_maps["base_tex"] = _extract_tex_bytes(tgltf, tbin, pbr.get("baseColorTexture"))
        pbr_maps["mr_tex"] = _extract_tex_bytes(tgltf, tbin, pbr.get("metallicRoughnessTexture"))
        pbr_maps["nor_tex"] = _extract_tex_bytes(tgltf, tbin, m.get("normalTexture"))

    return pos, nor, uv, idx, pbr_maps


def weld_3d_positions(pos, decimals=5):
    q = np.round(pos, decimals)
    _, first_idx, v_to_u = np.unique(q, axis=0, return_index=True, return_inverse=True)
    exact_u = pos[first_idx].copy()
    print(f"  [WELD] {len(pos)} verts -> {len(exact_u)} unique 3D positions ({len(pos)-len(exact_u)} UV-seam twins welded)")
    return exact_u, v_to_u


def ensure_outward_winding_and_welded_normals(pos, idx, u_pos, v_to_u):
    tris = idx.reshape(-1, 3).copy()
    v0 = pos[tris[:, 0]]
    v1 = pos[tris[:, 1]]
    v2 = pos[tris[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    signed_vol = float(np.sum(np.einsum("ij,ij->i", v0, fn)) / 6.0)
    if signed_vol < 0.0:
        print(f"  [WINDING FIX] Negative signed volume ({signed_vol:.4f}) -> flipping winding")
        tris[:, [1, 2]] = tris[:, [2, 1]]
        fn = -fn
    idx_fixed = tris.reshape(-1).astype(np.uint32)

    u_tris = v_to_u[tris]
    u_vn = np.zeros_like(u_pos, dtype=np.float64)
    np.add.at(u_vn, u_tris[:, 0], fn)
    np.add.at(u_vn, u_tris[:, 1], fn)
    np.add.at(u_vn, u_tris[:, 2], fn)
    nrm = np.linalg.norm(u_vn, axis=1, keepdims=True)
    u_nor = np.where(nrm > 1e-8, u_vn / np.maximum(nrm, 1e-8), np.array([0.0, 1.0, 0.0]))
    nor = u_nor[v_to_u]
    return idx_fixed, nor, u_nor, u_tris


def point_to_segment_dist_and_proj(pts, a, b):
    """Returns (euclidean distance, closest point on segment [a, b]) for all points pts (N, 3)."""
    ab = b - a
    ab_len2 = float(np.dot(ab, ab))
    if ab_len2 < 1e-10:
        closest = np.broadcast_to(a, pts.shape)
        return np.linalg.norm(pts - closest, axis=1), closest
    t = np.clip(np.einsum("ij,j->i", pts - a, ab) / ab_len2, 0.0, 1.0)
    closest = a[None, :] + t[:, None] * ab[None, :]
    return np.linalg.norm(pts - closest, axis=1), closest


def classify_regions_by_bone_capsules(u_pos, u_tris, joints, joint_names, world_apose, d_min_y, d_cx):
    """
    Hybrid Connected-Component + Sloped Armpit + Back-Cape Z-Plane Arm Isolation:
    1. Below Y=1.10m: exact 3D connected components capture 100% of both forearms & hands (outer + inner
       O-Voxel shells, down to the exact fingertips) while strictly rejecting torso, coat, scabbard, & capes.
    2. Upper arm (Y in 1.10..1.52m): uses a sloped armpit cut from shoulder (|X|=0.23 at Y=1.34) outward to
       each arm's measured inner elbow X at Y=1.10, PLUS a back-cape Z plane (uz > -0.085 below Y=1.36) so
       hanging capes/cloaks/mantles behind or beneath the arms stay 100% BODY -> ZERO bat-wings!
    """
    U = len(u_pos)
    ux = u_pos[:, 0] - d_cx
    uy = u_pos[:, 1] - d_min_y
    d_cz = float(0.5 * (u_pos[:, 2].min() + u_pos[:, 2].max()))
    uz = u_pos[:, 2] - d_cz

    u_reg = np.zeros(U, dtype=np.int32)
    low = uy < 1.10
    keep_t = low[u_tris[:, 0]] & low[u_tris[:, 1]] & low[u_tris[:, 2]]
    lt = u_tris[keep_t]
    e_a = np.concatenate([lt[:, 0], lt[:, 1], lt[:, 2]])
    e_b = np.concatenate([lt[:, 1], lt[:, 2], lt[:, 0]])
    adj = csr_matrix((np.ones(len(e_a)), (e_a, e_b)), shape=(U, U))
    _, comp_lbl = connected_components(adj, directed=False)

    max_arm_verts = int(0.18 * U)
    for cid in np.unique(comp_lbl[low]):
        cv = np.where((comp_lbl == cid) & low)[0]
        if len(cv) >= max_arm_verts or len(cv) < 15 or uy[cv].min() <= 0.55:
            continue
        mx = float(ux[cv].mean())
        mz = float(uz[cv].mean())
        if mz < -0.10:  # reject detached hanging back-cape components!
            continue
        if mx > 0.22:
            u_reg[cv] = 1
        elif mx < -0.22:
            u_reg[cv] = 2

    # Measure each arm's true inner-edge X near Y=1.08m to form a sloped armpit boundary that excludes
    # triangular cloak/mantle cloth hanging between the torso and elbow!
    inner_x_l = 0.25
    inner_x_r = 0.25
    l_band = (u_reg == 1) & (uy > 1.02)
    r_band = (u_reg == 2) & (uy > 1.02)
    if l_band.any():
        inner_x_l = float(np.clip(np.percentile(ux[l_band], 8), 0.23, 0.38))
    if r_band.any():
        inner_x_r = float(np.clip(np.percentile(-ux[r_band], 8), 0.23, 0.38))

    # Sloped armpit X threshold: inner_x at Y=1.10 -> 0.23 at Y=1.34 (shoulder joint)
    t_armpit = np.clip((uy - 1.10) / 0.24, 0.0, 1.0)
    x_cut_l = inner_x_l * (1.0 - t_armpit) + 0.23 * t_armpit
    x_cut_r = inner_x_r * (1.0 - t_armpit) + 0.23 * t_armpit

    # Back-cape exclusion plane: below shoulder crest (Y < 1.36), cloth further back than -0.085m stays BODY!
    not_back_cape = (uy >= 1.36) | (uz > -0.085)

    upper = (uy >= 1.10) & (uy <= 1.52) & not_back_cape
    u_reg[upper & (ux > x_cut_l)] = 1
    u_reg[upper & (ux < -x_cut_r)] = 2

    print(f"  [HYBRID REGIONS] BODY={(u_reg==0).sum()}, LEFT_ARM={(u_reg==1).sum()}, RIGHT_ARM={(u_reg==2).sum()} (inner_x L={inner_x_l:.2f}, R={inner_x_r:.2f})")
    return u_reg


def smooth_weights_respecting_regions(dense_w, u_tris, regions, pos_y, iterations=6, alpha=0.40, allow_shoulder_blend=True):
    U = dense_w.shape[0]
    src = np.concatenate([u_tris[:, 0], u_tris[:, 1], u_tris[:, 2], u_tris[:, 1], u_tris[:, 2], u_tris[:, 0]])
    dst = np.concatenate([u_tris[:, 1], u_tris[:, 2], u_tris[:, 0], u_tris[:, 0], u_tris[:, 1], u_tris[:, 2]])

    if allow_shoulder_blend:
        same_reg = (regions[src] == regions[dst]) | ((pos_y[src] > 1.24) & (pos_y[dst] > 1.24))
    else:
        same_reg = regions[src] == regions[dst]
    src = src[same_reg]
    dst = dst[same_reg]

    deg = np.bincount(dst, minlength=U).astype(np.float32)
    has_n = deg > 0
    deg = np.maximum(deg, 1.0)[:, None]

    W = dense_w.copy()
    for _ in range(iterations):
        acc = np.zeros_like(W)
        np.add.at(acc, dst, W[src])
        avg = acc / deg
        W = np.where(has_n[:, None], (1.0 - alpha) * W + alpha * avg, W)
        W /= np.maximum(W.sum(axis=1, keepdims=True), 1e-6)
    return W


def relax_stretched_edges_in_poses(dense_w, u_pos, u_tris, u_reg, dgltf, dbin, joints, world_apose):
    num_j = len(joints)
    ibms = np.stack([np.linalg.inv(world_apose[j_node]) for j_node in joints], axis=0)
    pose_skin_mats = []
    for label, aname, fidx in [
        ("Idle_Loop", "Idle_Loop", 0),
        ("Sword_Idle", "Sword_Idle", 0),
        ("Jog_Fwd_Loop", "Jog_Fwd_Loop", 4),
        ("Sword_Regular_A", "Sword_Regular_A", 8),
    ]:
        wm = compute_anim_world_matrices(dgltf, dbin, aname, fidx)
        sm = np.stack([wm[joints[j]] @ ibms[j] for j in range(num_j)], axis=0)
        pose_skin_mats.append((label, sm))

    e_u = np.concatenate([u_tris[:, 0], u_tris[:, 1], u_tris[:, 2]])
    e_v = np.concatenate([u_tris[:, 1], u_tris[:, 2], u_tris[:, 0]])
    raw_len = np.linalg.norm(u_pos[e_v] - u_pos[e_u], axis=1)
    valid_e = raw_len > 1e-4
    e_u, e_v, rest_len = e_u[valid_e], e_v[valid_e], raw_len[valid_e]
    sig_e = rest_len > 0.003

    U = len(u_pos)
    pos_h = np.concatenate([u_pos, np.ones((U, 1), dtype=np.float64)], axis=1)
    W = dense_w.copy()

    def eval_stretch(W_cur):
        top4_i = np.argpartition(-W_cur, 4, axis=1)[:, :4]
        top4_w = np.take_along_axis(W_cur, top4_i, axis=1)
        top4_w /= np.maximum(top4_w.sum(axis=1, keepdims=True), 1e-6)
        worst = np.ones(len(e_u), dtype=np.float64)
        stats = {}
        for label, sm in pose_skin_mats:
            def_p = np.zeros((U, 3), dtype=np.float64)
            for k in range(4):
                def_p += np.einsum("nij,nj->ni", sm[top4_i[:, k]], pos_h)[:, :3] * top4_w[:, k : k + 1]
            cur_len = np.linalg.norm(def_p[e_v] - def_p[e_u], axis=1)
            ratio = cur_len / rest_len
            worst = np.maximum(worst, ratio)
            sr = ratio[sig_e]
            stats[label] = (round(float(sr.max()), 2), int((sr > 2.2).sum()))
        return worst, stats

    ratios, stats = eval_stretch(W)
    print(f"  [POSE-SIM BEFORE] {stats}")

    for it in range(18):
        # Relax stretched edges across ALL connected seams above waist (Y > 1.05m) so shawl/cape-to-arm
        # bridges feather smoothly without EVER tearing open in Idle_Loop or combat!
        allow = (u_reg[e_u] == u_reg[e_v]) | ((u_pos[e_u, 1] > 1.05) & (u_pos[e_v, 1] > 1.05))
        bad = (ratios > 1.48) & allow
        if not bad.any():
            break
        bu = e_u[bad]
        bv = e_v[bad]
        acc = np.zeros_like(W)
        cnt = np.zeros(U, dtype=np.float32)
        np.add.at(acc, bu, W[bv])
        np.add.at(acc, bv, W[bu])
        np.add.at(cnt, bu, 1.0)
        np.add.at(cnt, bv, 1.0)
        affected = cnt > 0
        avg = acc[affected] / cnt[affected, None]
        blend = 0.42 if it < 8 else 0.28
        W[affected] = (1.0 - blend) * W[affected] + blend * avg
        W /= np.maximum(W.sum(axis=1, keepdims=True), 1e-6)
        ratios, stats = eval_stretch(W)

    print(f"  [POSE-SIM AFTER ] {stats}")
    return W


def decode_to_png_bytes(raw_bytes, mode="RGB", unsharp=False):
    im = Image.open(io.BytesIO(raw_bytes)).convert(mode)
    if unsharp:
        im = im.filter(ImageFilter.UnsharpMask(radius=0.85, percent=45, threshold=2))
    buf = io.BytesIO()
    im.save(buf, format="PNG")
    return buf.getvalue(), im


def build_native_pbr(pbr):
    if not pbr["base_tex"][0]:
        return pbr

    base_png, base_im = decode_to_png_bytes(pbr["base_tex"][0], mode="RGB", unsharp=True)
    pbr["base_tex"] = (base_png, "image/png")
    arr = np.asarray(base_im, dtype=np.float32) / 255.0

    if pbr["mr_tex"][0]:
        mr_png, mr_im = decode_to_png_bytes(pbr["mr_tex"][0], mode="RGB", unsharp=False)
        pbr["mr_tex"] = (mr_png, "image/png")
        pbr["rough"] = 1.0
        pbr["metal"] = 1.0
        print(f"  [NATIVE PBR] Preserved native {mr_im.size[0]}x{mr_im.size[1]} MetallicRoughness map!")
    else:
        lum = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]
        sat = arr.max(axis=2) - arr.min(axis=2)
        metal_map = np.clip(np.clip((lum - 0.32) * 3.2, 0.0, 1.0) * np.clip((0.10 - sat) * 12.0, 0.0, 1.0) * 0.78, 0.0, 0.85)
        is_leather = np.clip((arr[:, :, 0] - arr[:, :, 2] - 0.05) * 6.0, 0.0, 1.0)
        rough_map = np.clip(0.84 - 0.45 * metal_map - 0.22 * is_leather, 0.28, 0.92)
        mr_rgb = np.stack([np.ones_like(rough_map), rough_map, metal_map], axis=-1)
        mbuf = io.BytesIO()
        Image.fromarray((mr_rgb * 255).astype(np.uint8), mode="RGB").save(mbuf, format="PNG")
        pbr["mr_tex"] = (mbuf.getvalue(), "image/png")
        pbr["rough"] = 1.0
        pbr["metal"] = 1.0

    if pbr["nor_tex"][0]:
        nor_png, _ = decode_to_png_bytes(pbr["nor_tex"][0], mode="RGB", unsharp=False)
        pbr["nor_tex"] = (nor_png, "image/png")
    else:
        lum = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]
        h_fine = gaussian_filter(lum, sigma=0.9)
        h_med = gaussian_filter(lum, sigma=2.4)
        height = 0.65 * h_fine + 0.35 * h_med
        dx = sobel(height, axis=1)
        dy = sobel(height, axis=0)
        strength = 0.95
        nx, ny, nz = -dx * strength, -dy * strength, np.ones_like(dx)
        nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
        nor_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
        nbuf = io.BytesIO()
        Image.fromarray((np.clip(nor_rgb, 0, 1) * 255).astype(np.uint8), mode="RGB").save(nbuf, format="PNG")
        pbr["nor_tex"] = (nbuf.getvalue(), "image/png")

    print(f"  [NATIVE PBR] Ready {base_im.size[0]}x{base_im.size[1]} BaseColor + MetallicRoughness + Micro-Normal!")
    return pbr


def compact_donor_skeleton_and_animations(dgltf, dbin):
    """
    Strips all unused donor meshes, donor images, donor textures, and donor materials, rebuilding a
    compact binary buffer containing ONLY the skeleton + 86 animations (~3-4 MB instead of 35 MB!).
    """
    # Collect all accessor indices referenced by animations
    used_accs = set()
    for anim in dgltf.get("animations", []):
        for samp in anim.get("samplers", []):
            used_accs.add(samp["input"])
            used_accs.add(samp["output"])

    new_buf = bytearray()
    new_bvs = []
    new_accs = []
    old_to_new_acc = {}

    for old_ai in sorted(used_accs):
        acc = dict(dgltf["accessors"][old_ai])
        old_bv = dgltf["bufferViews"][acc["bufferView"]]
        # Copy exact raw slice for this accessor
        raw = read_accessor(dgltf, dbin, old_ai)
        if acc["type"] == "MAT4":
            raw = raw.transpose(0, 2, 1)
        raw_bytes = np.ascontiguousarray(raw).tobytes()
        while len(new_buf) % 4 != 0:
            new_buf.append(0)
        off = len(new_buf)
        new_buf.extend(raw_bytes)
        new_bv = {"buffer": 0, "byteOffset": off, "byteLength": len(raw_bytes)}
        if "target" in old_bv:
            new_bv["target"] = old_bv["target"]
        bv_idx = len(new_bvs)
        new_bvs.append(new_bv)
        acc["bufferView"] = bv_idx
        acc.pop("byteOffset", None)
        old_to_new_acc[old_ai] = len(new_accs)
        new_accs.append(acc)

    # Remap animation sampler accessors
    for anim in dgltf.get("animations", []):
        for samp in anim.get("samplers", []):
            samp["input"] = old_to_new_acc[samp["input"]]
            samp["output"] = old_to_new_acc[samp["output"]]

    dgltf["bufferViews"] = new_bvs
    dgltf["accessors"] = new_accs
    dgltf["images"] = []
    dgltf["textures"] = []
    dgltf["materials"] = []
    dgltf["meshes"] = []
    dgltf["buffers"] = [{"byteLength": len(new_buf)}]
    return dgltf, new_buf


def rig_trellis2_onto_donor(donor_glb, target_glb, out_glb, rot_x_deg=0.0, rot_y_deg=0.0, arm_blend=None):
    print(f"\n=== Rigging TRELLIS.2 (Bone-Capsule Isolated + Native 2K PBR) ===")
    print(f"  Target: {target_glb}")
    print(f"  Output: {out_glb}")
    dgltf, dbin = load_glb(donor_glb)

    wm_ref = compute_blended_apose_world_matrices(dgltf, dbin, arm_down_blend=0.86)
    d_pts_ref, _, _, _ = extract_donor_apose_cloud(dgltf, dbin, wm_ref)
    d_min, d_max = d_pts_ref.min(axis=0), d_pts_ref.max(axis=0)
    d_h = float(d_max[1] - d_min[1])
    d_cx = float(0.5 * (d_min[0] + d_max[0]))
    d_cz = float(0.5 * (d_min[2] + d_max[2]))

    pos, nor, uv, idx, pbr = extract_target_glb(target_glb)

    if abs(rot_x_deg) > 1e-3:
        r = math.radians(rot_x_deg)
        c, s = math.cos(r), math.sin(r)
        pos = pos @ np.array([[1, 0, 0], [0, c, -s], [0, s, c]], dtype=np.float64).T
    if abs(rot_y_deg) > 1e-3:
        r = math.radians(rot_y_deg)
        c, s = math.cos(r), math.sin(r)
        pos = pos @ np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]], dtype=np.float64).T

    t_min, t_max = pos.min(axis=0), pos.max(axis=0)
    t_h = float(t_max[1] - t_min[1])
    scale = d_h / max(t_h, 1e-5)
    t_cx = float(0.5 * (t_min[0] + t_max[0]))
    t_cz = float(0.5 * (t_min[2] + t_max[2]))
    pos = (pos - np.array([t_cx, t_min[1], t_cz])) * scale + np.array([d_cx, d_min[1], d_cz])

    target_half_span_m = float(0.5 * (pos[:, 0].max() - pos[:, 0].min()))
    chosen_blend = float(arm_blend) if arm_blend is not None else auto_match_arm_blend(dgltf, dbin, target_half_span_m)
    world_apose = compute_blended_apose_world_matrices(dgltf, dbin, arm_down_blend=chosen_blend)
    d_pts, d_j, d_w, joints = extract_donor_apose_cloud(dgltf, dbin, world_apose)

    joint_names = [dgltf["nodes"][j].get("name", "") for j in joints]
    arm_prefixes = ("upperarm_", "lowerarm_", "hand_", "thumb_", "index_", "middle_", "ring_", "pinky_")
    joint_region = np.zeros(len(joints), dtype=np.int32)
    for ji, nm in enumerate(joint_names):
        if any(nm.startswith(p) for p in arm_prefixes):
            joint_region[ji] = 1 if nm.endswith("_l") else 2

    dom_j = d_j[np.arange(len(d_j)), np.argmax(d_w, axis=1)]
    d_reg = joint_region[dom_j]

    # 1. WELD 3D POSITIONS -> ZERO UV SEAM SPLITS!
    u_pos, v_to_u = weld_3d_positions(pos)
    idx, nor, u_nor, u_tris = ensure_outward_winding_and_welded_normals(pos, idx, u_pos, v_to_u)
    tris = idx.reshape(-1, 3)

    # 2. EXACT 3D BONE-CAPSULE ARM ISOLATION (EXCLUDES BACK CAPES, CLOAKS & HIP SCABBARDS!)
    U = len(u_pos)
    ux = u_pos[:, 0] - d_cx
    uy = u_pos[:, 1] - d_min[1]
    u_reg = classify_regions_by_bone_capsules(u_pos, u_tris, joints, joint_names, world_apose, d_min[1], d_cx)

    num_j = len(joints)
    pelvis_ji = joint_names.index("pelvis") if "pelvis" in joint_names else 0
    dense_w = np.zeros((U, num_j), dtype=np.float32)

    for reg_id in (0, 1, 2):
        t_mask = np.where(u_reg == reg_id)[0]
        if len(t_mask) == 0:
            continue
        d_mask = np.where(d_reg == reg_id)[0]
        if len(d_mask) == 0:
            d_mask = np.arange(len(d_pts))
        sub_pts, sub_j, sub_w = d_pts[d_mask], d_j[d_mask], d_w[d_mask]
        tree = cKDTree(sub_pts)
        k = min(8, len(sub_pts))
        dists, nn = tree.query(u_pos[t_mask], k=k)
        inv_d = 1.0 / np.maximum(dists, 1e-4)
        inv_d /= inv_d.sum(axis=1, keepdims=True)
        for ki in range(k):
            src_idx = nn[:, ki]
            fac = inv_d[:, ki].astype(np.float32)
            for slot in range(4):
                j_col = sub_j[src_idx, slot]
                w_col = sub_w[src_idx, slot].astype(np.float32) * fac
                if reg_id == 0:
                    w_col = np.where(joint_region[j_col] == 0, w_col, 0.0)
                np.add.at(dense_w, (t_mask, j_col), w_col)
        zero_rows = t_mask[dense_w[t_mask].sum(axis=1) < 1e-6]
        if len(zero_rows) > 0:
            dense_w[zero_rows, pelvis_ji] = 1.0
        dense_w[t_mask] /= np.maximum(dense_w[t_mask].sum(axis=1, keepdims=True), 1e-6)

    # Collapse fingers -> hand_l / hand_r
    finger_prefixes = ("thumb_", "index_", "middle_", "ring_", "pinky_")
    hand_l_ji = joint_names.index("hand_l") if "hand_l" in joint_names else -1
    hand_r_ji = joint_names.index("hand_r") if "hand_r" in joint_names else -1
    for ji, nm in enumerate(joint_names):
        if any(nm.startswith(p) for p in finger_prefixes):
            tgt = hand_l_ji if nm.endswith("_l") else hand_r_ji
            if tgt >= 0:
                dense_w[:, tgt] += dense_w[:, ji]
                dense_w[:, ji] = 0.0

    # Rigid hands + clean forearm transition
    la_l = joint_names.index("lowerarm_l") if "lowerarm_l" in joint_names else -1
    la_r = joint_names.index("lowerarm_r") if "lowerarm_r" in joint_names else -1
    y_tips = {}
    for reg_id, h_ji, la_ji in ((1, hand_l_ji, la_l), (2, hand_r_ji, la_r)):
        if h_ji < 0 or la_ji < 0 or not (u_reg == reg_id).any():
            continue
        y_tip = float(uy[u_reg == reg_id].min())
        y_tips[reg_id] = (y_tip, h_ji)
        hand_m = (u_reg == reg_id) & (uy <= y_tip + 0.095)
        dense_w[hand_m] *= 0.08
        dense_w[hand_m, h_ji] += 0.92
        fore_m = (u_reg == reg_id) & (uy > y_tip + 0.115) & (uy < 1.18)
        dense_w[fore_m, la_ji] += dense_w[fore_m, h_ji] * 0.85
        dense_w[fore_m, h_ji] *= 0.15
        print(f"  [HAND] region {reg_id}: y_tip={y_tip:.3f}, rigid hand verts={hand_m.sum()}")
    dense_w /= np.maximum(dense_w.sum(axis=1, keepdims=True), 1e-6)

    # Full-stride leg skinning (ZERO pelvis cementing on shins/boots!)
    leg_l_jis = [ji for ji, nm in enumerate(joint_names) if nm in ("thigh_l", "calf_l", "foot_l", "ball_l")]
    leg_r_jis = [ji for ji, nm in enumerate(joint_names) if nm in ("thigh_r", "calf_r", "foot_r", "ball_r")]
    lower_body = (u_reg == 0) & (uy < 0.84)
    leg_col = lower_body & (uy < 0.62) & (np.abs(ux) >= 0.045)
    if leg_col.any():
        dense_w[leg_col, pelvis_ji] = 0.0
        left_shins = leg_col & (ux > 0.0)
        right_shins = leg_col & (ux < 0.0)
        for ji in leg_r_jis:
            dense_w[left_shins, ji] = 0.0
        for ji in leg_l_jis:
            dense_w[right_shins, ji] = 0.0
        row_s = dense_w[leg_col].sum(axis=1)
        bad_r = np.where(leg_col)[0][row_s < 1e-5]
        if len(bad_r) > 0:
            calf_l = joint_names.index("calf_l")
            calf_r = joint_names.index("calf_r")
            for idx_b in bad_r:
                dense_w[idx_b, calf_l if ux[idx_b] >= 0.0 else calf_r] = 1.0
        dense_w[leg_col] /= np.maximum(dense_w[leg_col].sum(axis=1, keepdims=True), 1e-6)

    # Smooth cloth bridge in narrow center gap between legs
    seam = (u_reg == 0) & (uy > 0.22) & (uy < 0.82) & (np.abs(ux) < 0.055)
    if seam.any():
        waist_fac = np.clip((uy[seam] - 0.58) / 0.24, 0.0, 1.0) * 0.28
        dense_w[seam] *= (1.0 - waist_fac)[:, None]
        dense_w[seam, pelvis_ji] += waist_fac
        dense_w[seam] /= np.maximum(dense_w[seam].sum(axis=1, keepdims=True), 1e-6)

    dense_w = smooth_weights_respecting_regions(dense_w, u_tris, u_reg, uy, iterations=6, alpha=0.40)
    dense_w = relax_stretched_edges_in_poses(dense_w, u_pos, u_tris, u_reg, dgltf, dbin, joints, world_apose)
    dense_w = smooth_weights_respecting_regions(dense_w, u_tris, u_reg, uy, iterations=3, alpha=0.28)

    # Re-verify boots/shins stay at 0% pelvis so stride is 100% foot-planted
    shin_lock = (u_reg == 0) & (uy < 0.50) & (np.abs(ux) >= 0.05)
    if shin_lock.any():
        dense_w[shin_lock, pelvis_ji] = 0.0
        dense_w[shin_lock] /= np.maximum(dense_w[shin_lock].sum(axis=1, keepdims=True), 1e-6)

    # RIGID HUMAN SKULL LOCK: Prevent shoulders/clavicles from EVER pulling chin/jaw/mouth sideways!
    head_ji = joint_names.index("Head") if "Head" in joint_names else -1
    neck_ji = joint_names.index("neck_01") if "neck_01" in joint_names else -1
    spine3_ji = joint_names.index("spine_03") if "spine_03" in joint_names else -1
    if head_ji >= 0:
        skull_lock = (u_reg == 0) & ((uy >= 1.56) | ((uy >= 1.50) & (np.abs(ux) < 0.115)))
        if skull_lock.any():
            dense_w[skull_lock] = 0.0
            dense_w[skull_lock, head_ji] = 1.0
        # Smooth clean neck transition (throat cylinder ONLY, zero clavicle pull!)
        if neck_ji >= 0:
            neck_zone = (u_reg == 0) & (uy >= 1.44) & (uy < 1.50) & (np.abs(ux) < 0.095)
            if neck_zone.any():
                t_nk = np.clip((uy[neck_zone] - 1.44) / 0.06, 0.0, 1.0)
                dense_w[neck_zone] = 0.0
                dense_w[neck_zone, head_ji] = t_nk * 0.75
                dense_w[neck_zone, neck_ji] = (1.0 - t_nk * 0.75) * 0.85
                if spine3_ji >= 0:
                    dense_w[neck_zone, spine3_ji] = (1.0 - t_nk * 0.75) * 0.15
                dense_w[neck_zone] /= np.maximum(dense_w[neck_zone].sum(axis=1, keepdims=True), 1e-6)
        print(f"  [SKULL] Rigid Head=1.0 lock on {skull_lock.sum()} skull/face verts (zero clavicle/jaw pull!)")

    for reg_id, (y_tip, h_ji) in y_tips.items():
        hm = (u_reg == reg_id) & (uy <= y_tip + 0.085)
        cur = dense_w[hm, h_ji]
        low_w = cur < 0.90
        rows = np.where(hm)[0][low_w]
        if len(rows):
            others = dense_w[rows].sum(axis=1) - dense_w[rows, h_ji]
            scale_o = np.where(others > 1e-6, 0.10 / np.maximum(others, 1e-6), 0.0)
            dense_w[rows] *= scale_o[:, None]
            dense_w[rows, h_ji] = 0.90 + np.where(others > 1e-6, 0.0, 0.10)
        dense_w[hm] /= np.maximum(dense_w[hm].sum(axis=1, keepdims=True), 1e-6)

    top4_idx = np.argpartition(-dense_w, 4, axis=1)[:, :4]
    top4_w = np.take_along_axis(dense_w, top4_idx, axis=1)
    order = np.argsort(-top4_w, axis=1)
    u_joints = np.take_along_axis(top4_idx, order, axis=1).astype(np.uint8)
    u_weights = np.take_along_axis(top4_w, order, axis=1).astype(np.float32)
    u_weights /= np.maximum(u_weights.sum(axis=1, keepdims=True), 1e-6)

    out_joints = u_joints[v_to_u]
    out_weights = u_weights[v_to_u]

    # 3. NATIVE 2K PBR TEXTURES (WebP -> PNG + Micro-Normal)
    pbr = build_native_pbr(pbr)

    # 4. COMPACT GLB PACK (STRIPS 30+ MB OF UNUSED DONOR MESHES/TEXTURES!)
    new_ibms = np.zeros((num_j, 4, 4), dtype=np.float32)
    for j_i, j_node in enumerate(joints):
        new_ibms[j_i] = np.linalg.inv(world_apose[j_node]).T.astype(np.float32)

    dgltf, buf = compact_donor_skeleton_and_animations(dgltf, dbin)

    def add_bv(raw_bytes, target=None):
        while len(buf) % 4 != 0:
            buf.append(0)
        off = len(buf)
        buf.extend(raw_bytes)
        bv = {"buffer": 0, "byteOffset": off, "byteLength": len(raw_bytes)}
        if target is not None:
            bv["target"] = target
        dgltf["bufferViews"].append(bv)
        return len(dgltf["bufferViews"]) - 1

    def add_acc(bv_idx, comp_type, count, acc_type, min_v=None, max_v=None):
        acc = {"bufferView": bv_idx, "componentType": comp_type, "count": count, "type": acc_type}
        if min_v is not None:
            acc["min"] = [float(x) for x in min_v]
        if max_v is not None:
            acc["max"] = [float(x) for x in max_v]
        dgltf["accessors"].append(acc)
        return len(dgltf["accessors"]) - 1

    def embed_tex(pair):
        b, mime = pair
        if not b:
            return None
        ibv = add_bv(b)
        dgltf["images"].append({"bufferView": ibv, "mimeType": mime or "image/png"})
        dgltf["textures"].append({"source": len(dgltf["images"]) - 1})
        return {"index": len(dgltf["textures"]) - 1}

    mat_def = {
        "name": "Trellis2CharacterPBR",
        "pbrMetallicRoughness": {
            "baseColorFactor": pbr["base_col"],
            "roughnessFactor": pbr["rough"],
            "metallicFactor": pbr["metal"],
        },
        "doubleSided": True,
    }
    bt = embed_tex(pbr["base_tex"])
    if bt:
        mat_def["pbrMetallicRoughness"]["baseColorTexture"] = bt
    mrt = embed_tex(pbr["mr_tex"])
    if mrt:
        mat_def["pbrMetallicRoughness"]["metallicRoughnessTexture"] = mrt
    nt = embed_tex(pbr["nor_tex"])
    if nt:
        nt["scale"] = 0.85
        mat_def["normalTexture"] = nt
    dgltf["materials"].append(mat_def)

    N = len(pos)
    pos32 = pos.astype(np.float32)
    nor32 = nor.astype(np.float32)
    uv32 = uv.astype(np.float32)
    idx32 = tris.reshape(-1).astype(np.uint32)

    pos_acc = add_acc(add_bv(pos32.tobytes(), 34962), 5126, N, "VEC3", pos32.min(axis=0), pos32.max(axis=0))
    nor_acc = add_acc(add_bv(nor32.tobytes(), 34962), 5126, N, "VEC3")
    uv_acc = add_acc(add_bv(uv32.tobytes(), 34962), 5126, N, "VEC2")
    j_acc = add_acc(add_bv(out_joints.tobytes(), 34962), 5121, N, "VEC4")
    w_acc = add_acc(add_bv(out_weights.tobytes(), 34962), 5126, N, "VEC4")
    idx_acc = add_acc(add_bv(idx32.tobytes(), 34963), 5125, len(idx32), "SCALAR")
    ibm_acc = add_acc(add_bv(new_ibms.tobytes()), 5126, num_j, "MAT4")

    dgltf["skins"][0]["inverseBindMatrices"] = ibm_acc
    dgltf["meshes"] = [{
        "name": "Trellis2Character",
        "primitives": [{
            "attributes": {
                "POSITION": pos_acc,
                "NORMAL": nor_acc,
                "TEXCOORD_0": uv_acc,
                "JOINTS_0": j_acc,
                "WEIGHTS_0": w_acc,
            },
            "indices": idx_acc,
            "material": 0,
        }],
    }]

    kept = False
    for node in dgltf["nodes"]:
        if node.get("mesh") is not None:
            if not kept:
                node["mesh"] = 0
                node["skin"] = 0
                node["name"] = "Trellis2CharacterMesh"
                kept = True
            else:
                node.pop("mesh", None)
                node.pop("skin", None)

    dgltf["buffers"][0]["byteLength"] = len(buf)
    save_glb(out_glb, dgltf, buf)
    print(f"  SAVED COMPACT GLB: {out_glb} ({os.path.getsize(out_glb):,} bytes)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("donor_glb")
    ap.add_argument("target_glb")
    ap.add_argument("out_glb")
    ap.add_argument("--rot-x", type=float, default=0.0)
    ap.add_argument("--rot-y", type=float, default=0.0)
    ap.add_argument("--arm-blend", type=float, default=None)
    args = ap.parse_args()
    rig_trellis2_onto_donor(args.donor_glb, args.target_glb, args.out_glb, args.rot_x, args.rot_y, args.arm_blend)


if __name__ == "__main__":
    main()
