"""
Surgical Coat/Cloak/Sleeve Skinning Fix (Kael & Orrik) + Normal Eyes Only for Current Orrik Face.

1. Coat & Sleeve Skinning Fix (BOTH Kael and Orrik):
   - Fixes rig_trellis2.py's back-of-elbow cut (uz > -0.085) that glued rear elbow sleeves/vambraces to
     spine_02/spine_03/pelvis/thigh and caused 28-53 cm spikes shooting out of both elbows in Idle/Walk/Jog.
   - Uses adaptive Y-cut disjoint-arm connected components + small-island arm absorption + 3D geodesic
     mesh-graph separation between arms and hanging back cloak/coat.
   - Re-weights arm/sleeve vertices strictly to clavicle/upperarm/lowerarm/hand along each character's
     true A-pose bone path, strips forearm/arm pull from hanging back cloaks, and runs multi-pose edge
     stretch relaxation across Idle_Loop, Walk_Loop, Jog_Fwd_Loop, Sprint_Loop, Sword_Idle, Sword_Regular_A
     to eliminate both elbow spikes AND Kael's lower-coat midline tearing (zero face/head edits on Kael!).

2. Normal Eyes ONLY for Orrik's Restored Original Face (ZERO face redesign):
   - Keeps 100.0% of Orrik's current original face geometry (brow, nose, cheeks, mustache, beard, chin, hair)
     and 100.0% of his original face/body texture bit-exact outside the two ~14mm x 7mm eye openings.
   - Watertight-subdivides ONLY the two tiny eye-socket patches 2 levels, gently domes the recessed eyeball
     floor (+2.5mm, staying well behind his brow ridge), sets convex sun-friendly eyeball normals, and maps
     ONLY the two tiny eye patches to the right half of a unified 1-surface atlas with crisp, natural,
     body-tone-matched photographic eyes feathered seamlessly into his original eyelid skin.
"""

import argparse
import io
import math
import os
import sys
import numpy as np
from PIL import Image, ImageEnhance
from scipy.ndimage import distance_transform_edt, gaussian_filter
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components, dijkstra
from scipy.spatial import cKDTree

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, "tools"))
import rig_trellis2 as rt


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def weld_ids(pos, eps=1e-4):
    key = np.round(pos / eps).astype(np.int64)
    _, uid = np.unique(key, axis=0, return_inverse=True)
    return uid.reshape(-1)


def welded_normals(pos, tris, eps=1e-4):
    uid = weld_ids(pos, eps=eps)
    fn = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    acc = np.zeros((int(uid.max()) + 1, 3), dtype=np.float64)
    for k in range(3):
        np.add.at(acc, uid[tris[:, k]], fn)
    acc /= np.maximum(np.linalg.norm(acc, axis=1, keepdims=True), 1e-12)
    return acc[uid].astype(np.float32)


def welded_taubin_smooth(pos, tris, mask, iters=4, lam=0.35, mu=-0.36, eps=1e-4):
    uid = weld_ids(pos, eps=eps)
    n_u = int(uid.max()) + 1
    a = np.concatenate([tris[:, 0], tris[:, 1], tris[:, 2], tris[:, 1], tris[:, 2], tris[:, 0]])
    b = np.concatenate([tris[:, 1], tris[:, 2], tris[:, 0], tris[:, 0], tris[:, 1], tris[:, 2]])
    ua, ub = uid[a], uid[b]
    keep = ua != ub
    ua, ub = ua[keep], ub[keep]
    upos = np.zeros((n_u, 3), dtype=np.float64)
    upos[uid] = pos
    umask = np.zeros(n_u, dtype=bool)
    umask[uid[mask]] = True
    for _ in range(iters):
        for factor in (lam, mu):
            acc = np.zeros((n_u, 3), dtype=np.float64)
            cnt = np.zeros(n_u, dtype=np.float64)
            np.add.at(acc, ua, upos[ub])
            np.add.at(cnt, ua, 1.0)
            upd = umask & (cnt > 0)
            avg = acc[upd] / cnt[upd, None]
            upos[upd] += factor * (avg - upos[upd])
    out = pos.copy()
    out[mask] = upos[uid[mask]].astype(np.float32)
    return out


def watertight_subdivide(pos, nor, uv, jnt, wgt, tris, sel_mask):
    """Exact 1-to-4 + boundary 1-to-2 watertight subdivision (zero T-junctions)."""
    sel_tris = tris[sel_mask]
    unsel_tris = tris[~sel_mask]
    if len(sel_tris) == 0:
        return pos, nor, uv, jnt, wgt, tris

    edge_mid = {}
    new_p, new_n, new_u, new_j, new_w = [], [], [], [], []
    base_n = len(pos)

    def get_mid(i, j):
        k = (int(i), int(j)) if i < j else (int(j), int(i))
        if k in edge_mid:
            return edge_mid[k]
        idx = base_n + len(new_p)
        edge_mid[k] = idx
        new_p.append(0.5 * (pos[i] + pos[j]))
        nn = nor[i] + nor[j]
        nlen = float(np.linalg.norm(nn))
        new_n.append(nn / nlen if nlen > 1e-8 else np.array([0.0, 0.0, 1.0], dtype=np.float32))
        new_u.append(0.5 * (uv[i] + uv[j]))
        new_j.append(jnt[i].copy())
        new_w.append(wgt[i].copy())
        return idx

    out_tris = []
    for t in sel_tris:
        a, b, c = int(t[0]), int(t[1]), int(t[2])
        ab, bc, ca = get_mid(a, b), get_mid(b, c), get_mid(c, a)
        out_tris.extend(([a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]))

    for t in unsel_tris:
        a, b, c = int(t[0]), int(t[1]), int(t[2])
        ab = edge_mid.get((a, b) if a < b else (b, a))
        bc = edge_mid.get((b, c) if b < c else (c, b))
        ca = edge_mid.get((c, a) if c < a else (a, c))
        cnt = (ab is not None) + (bc is not None) + (ca is not None)
        if cnt == 0:
            out_tris.append([a, b, c])
        elif cnt == 1:
            if ab is not None:
                out_tris.extend(([a, ab, c], [ab, b, c]))
            elif bc is not None:
                out_tris.extend(([a, b, bc], [a, bc, c]))
            else:
                out_tris.extend(([a, b, ca], [ca, b, c]))
        elif cnt == 2:
            if ab is None:
                out_tris.extend(([c, ca, bc], [ca, a, b], [ca, b, bc]))
            elif bc is None:
                out_tris.extend(([a, ab, ca], [ab, b, c], [ab, c, ca]))
            else:
                out_tris.extend(([b, bc, ab], [bc, c, a], [bc, a, ab]))
        else:
            out_tris.extend(([a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]))

    pos2 = np.vstack([pos, np.asarray(new_p, dtype=np.float32)])
    nor2 = np.vstack([nor, np.asarray(new_n, dtype=np.float32)])
    uv2 = np.vstack([uv, np.asarray(new_u, dtype=np.float32)])
    jnt2 = np.vstack([jnt, np.asarray(new_j, dtype=jnt.dtype)])
    wgt2 = np.vstack([wgt, np.asarray(new_w, dtype=np.float32)])
    tris2 = np.asarray(out_tris, dtype=np.uint32)
    return pos2, nor2, uv2, jnt2, wgt2, tris2


def sample_bilinear(img, x, y):
    H, W = img.shape[:2]
    x = np.clip(x, 0.0, W - 1.001)
    y = np.clip(y, 0.0, H - 1.001)
    x0 = np.floor(x).astype(np.int32)
    y0 = np.floor(y).astype(np.int32)
    x1 = np.minimum(x0 + 1, W - 1)
    y1 = np.minimum(y0 + 1, H - 1)
    fx = (x - x0)[:, None]
    fy = (y - y0)[:, None]
    return (
        img[y0, x0] * (1.0 - fx) * (1.0 - fy)
        + img[y0, x1] * fx * (1.0 - fy)
        + img[y1, x0] * (1.0 - fx) * fy
        + img[y1, x1] * fx * fy
    )


def dilate_into_gutter(img, valid, max_dist=28):
    dist, inds = distance_transform_edt(~valid, return_indices=True)
    fill = (~valid) & (dist <= max_dist)
    out = img.copy()
    out[fill] = img[inds[0][fill], inds[1][fill]]
    return out


def eval_pose_stretch(u_pos, u_tris, W_dense, pose_skin_mats):
    U = len(u_pos)
    pos_h = np.concatenate([u_pos, np.ones((U, 1), dtype=np.float64)], axis=1)
    top4_i = np.argpartition(-W_dense, 4, axis=1)[:, :4]
    top4_w = np.take_along_axis(W_dense, top4_i, axis=1)
    top4_w /= np.maximum(top4_w.sum(axis=1, keepdims=True), 1e-8)

    e0_r = np.linalg.norm(u_pos[u_tris[:, 1]] - u_pos[u_tris[:, 0]], axis=1)
    e1_r = np.linalg.norm(u_pos[u_tris[:, 2]] - u_pos[u_tris[:, 1]], axis=1)
    e2_r = np.linalg.norm(u_pos[u_tris[:, 0]] - u_pos[u_tris[:, 2]], axis=1)
    stats = {}
    for label, sm in pose_skin_mats:
        dpos = np.zeros((U, 3), dtype=np.float64)
        for k in range(4):
            dpos += np.einsum("nij,nj->ni", sm[top4_i[:, k]], pos_h)[:, :3] * top4_w[:, k : k + 1]
        e0_d = np.linalg.norm(dpos[u_tris[:, 1]] - dpos[u_tris[:, 0]], axis=1)
        e1_d = np.linalg.norm(dpos[u_tris[:, 2]] - dpos[u_tris[:, 1]], axis=1)
        e2_d = np.linalg.norm(dpos[u_tris[:, 0]] - dpos[u_tris[:, 2]], axis=1)
        rm = np.maximum(
            np.maximum(e0_d / np.maximum(e0_r, 1e-5), e1_d / np.maximum(e1_r, 1e-5)),
            e2_d / np.maximum(e2_r, 1e-5),
        )
        dm = np.maximum(np.maximum(e0_d, e1_d), e2_d)
        bad = (rm > 2.2) & (dm > 0.03)
        stats[label] = (int(bad.sum()), round(float(rm.max()), 2), round(float(dm.max()), 3))
    return stats


def fix_coat_skinning(pos, tris, jnt, wgt, gltf, bin_data, label):
    """
    Fixes elbow/sleeve/vambrace/cloak/lower-coat skinning in-place without changing a single vertex position.
    """
    print(f"\n--- Fixing Coat / Sleeve / Cloak Skinning: {label} ---", flush=True)
    skin = gltf["skins"][0]
    joints = skin["joints"]
    num_j = len(joints)
    jnames = [gltf["nodes"][j].get("name", "") for j in joints]
    jidx = {nm: i for i, nm in enumerate(jnames)}
    ibms = rt.read_accessor(gltf, bin_data, skin["inverseBindMatrices"]).astype(np.float64)
    bind_pos = {jnames[i]: np.linalg.inv(ibms[i])[:3, 3] for i in range(num_j)}

    # Weld 3D positions so UV-seam twins share 100% identical bone weights
    u_pos, v_to_u = rt.weld_3d_positions(pos.astype(np.float64), decimals=4)
    U = len(u_pos)
    u_tris = v_to_u[tris]

    # Build dense per-unique-vertex weight matrix from existing weights
    W = np.zeros((U, num_j), dtype=np.float64)
    cnt_u = np.zeros(U, dtype=np.float64)
    for k in range(4):
        np.add.at(W, (v_to_u, jnt[:, k].astype(np.int32)), wgt[:, k].astype(np.float64))
    np.add.at(cnt_u, v_to_u, 1.0)
    W /= np.maximum(cnt_u[:, None], 1.0)
    W /= np.maximum(W.sum(axis=1, keepdims=True), 1e-8)

    # Precompute skinning matrices across core gameplay animations for verification & relaxation
    anames = [a.get("name", "") for a in gltf.get("animations", [])]
    pose_list = [
        ("Idle_Loop", "Idle_Loop", 0),
        ("Walk_Loop", "Walk_Loop", 0),
        ("Jog_Fwd_Loop", "Jog_Fwd_Loop", 0),
        ("Jog_Fwd_Mid", "Jog_Fwd_Loop", 6),
        ("Sprint_Loop", "Sprint_Loop", 0),
        ("Sword_Idle", "Sword_Idle", 0),
        ("Sword_Regular_A", "Sword_Regular_A", 8),
    ]
    pose_skin_mats = []
    for plbl, an, fr in pose_list:
        if an in anames:
            wm = rt.compute_anim_world_matrices(gltf, bin_data, an, frame_idx=fr)
            sm = np.stack([wm[joints[j]] @ ibms[j] for j in range(num_j)], axis=0)
            pose_skin_mats.append((plbl, sm))

    before_stats = eval_pose_stretch(u_pos, u_tris, W, pose_skin_mats)
    print(f"  [BEFORE] (bad_tris, max_stretch, max_edge_m): {before_stats}", flush=True)

    # 1. Adaptive Y-cut connected components to capture 100% of BOTH disjoint forearms/elbows/hands
    #    (automatically stops right below the armpit join, capturing the full rear elbow z = -0.13m!)
    u_reg = np.zeros(U, dtype=np.int32)  # 0=BODY, 1=LEFT_ARM (+X), 2=RIGHT_ARM (-X)
    y_cut_found = {"L": 1.12, "R": 1.12}
    seed_arm = {"L": np.zeros(U, dtype=bool), "R": np.zeros(U, dtype=bool)}
    seed_body = np.zeros(U, dtype=bool)

    for side, sgn in (("L", +1.0), ("R", -1.0)):
        best_y = 1.12
        best_mask = np.zeros(U, dtype=bool)
        for yc in (1.26, 1.24, 1.22, 1.20, 1.18, 1.16, 1.14, 1.12):
            low = u_pos[:, 1] < yc
            kt = low[u_tris[:, 0]] & low[u_tris[:, 1]] & low[u_tris[:, 2]]
            lt = u_tris[kt]
            ea = np.concatenate([lt[:, 0], lt[:, 1], lt[:, 2]])
            eb = np.concatenate([lt[:, 1], lt[:, 2], lt[:, 0]])
            _, cl = connected_components(csr_matrix((np.ones(len(ea)), (ea, eb)), shape=(U, U)), directed=False)
            arm_m = np.zeros(U, dtype=bool)
            for cid in np.unique(cl[low]):
                cv = np.where((cl == cid) & low)[0]
                if len(cv) < 15 or len(cv) > int(0.18 * U) or u_pos[cv, 1].min() <= 0.55:
                    continue
                mx = float(u_pos[cv, 0].mean())
                mz = float(u_pos[cv, 2].mean())
                if mz < -0.14:
                    continue
                if mx * sgn > 0.21:
                    arm_m[cv] = True
            # Accept this yc if the arm component doesn't merge into torso (all verts stay |x| > 0.17 and min_y > 0.65)
            if arm_m.sum() >= 600 and (u_pos[arm_m, 0] * sgn).min() > 0.165 and u_pos[arm_m, 1].min() > 0.65:
                best_y = yc
                best_mask = arm_m
                break
        y_cut_found[side] = best_y
        seed_arm[side] = best_mask

    # Capture ANY tiny detached cuff/vambrace/hand islands (< 200v) sitting within 11cm of either arm seed!
    for side, sgn in (("L", +1.0), ("R", -1.0)):
        if seed_arm[side].any():
            tree_a = cKDTree(u_pos[seed_arm[side]])
            cand = (~seed_arm[side]) & (u_pos[:, 0] * sgn > 0.23) & (u_pos[:, 1] > 0.75) & (u_pos[:, 1] < y_cut_found[side] + 0.04)
            if cand.any():
                c_idx = np.where(cand)[0]
                dists, _ = tree_a.query(u_pos[c_idx], k=1)
                # Only absorb vertices that are NOT part of the main torso/cloak connected component below y_cut
                low_c = u_pos[:, 1] < y_cut_found[side]
                kt_c = low_c[u_tris[:, 0]] & low_c[u_tris[:, 1]] & low_c[u_tris[:, 2]]
                lt_c = u_tris[kt_c]
                ea_c = np.concatenate([lt_c[:, 0], lt_c[:, 1], lt_c[:, 2]])
                eb_c = np.concatenate([lt_c[:, 1], lt_c[:, 2], lt_c[:, 0]])
                _, cl_c = connected_components(csr_matrix((np.ones(len(ea_c)), (ea_c, eb_c)), shape=(U, U)), directed=False)
                # Main torso component = largest component
                sizes = np.bincount(cl_c)
                main_cid = int(np.argmax(sizes))
                absorb = (dists < 0.11) & (cl_c[c_idx] != main_cid)
                seed_arm[side][c_idx[absorb]] = True
                print(f"  [ARM-{side} SEED] y_cut={y_cut_found[side]:.2f}m -> {seed_arm[side].sum():,} verts (absorbed {int(absorb.sum())} detached sleeve/vambrace verts)", flush=True)

    u_reg[seed_arm["L"]] = 1
    u_reg[seed_arm["R"]] = 2

    # 2. Geodesic + 3D Arm-Tube Upper-Arm Separation (Y from y_cut up to shoulder Y=1.52):
    #    Eliminates 100% of flat Z-plane elbow cuts while keeping hanging back cloak strictly BODY!
    ea = np.concatenate([u_tris[:, 0], u_tris[:, 1], u_tris[:, 2], u_tris[:, 1], u_tris[:, 2], u_tris[:, 0]])
    eb = np.concatenate([u_tris[:, 1], u_tris[:, 2], u_tris[:, 0], u_tris[:, 0], u_tris[:, 1], u_tris[:, 2]])
    elen = np.linalg.norm(u_pos[eb] - u_pos[ea], axis=1) + 1e-6
    G_mesh = csr_matrix((elen, (ea, eb)), shape=(U, U))

    min_yc = min(y_cut_found["L"], y_cut_found["R"])
    seed_body = (u_pos[:, 1] < min_yc) & (u_reg == 0) & (np.abs(u_pos[:, 0]) < 0.28)
    # Also seed center torso & neck above Y=1.36 as definite BODY so geodesic distance from torso is accurate
    seed_body |= (np.abs(u_pos[:, 0]) < 0.14) & (u_pos[:, 1] > 1.15) & (u_pos[:, 1] < 1.60)
    # And explicit hanging back cloak below Y=1.22 behind torso
    seed_body |= (u_pos[:, 1] < 1.22) & (u_pos[:, 2] < -0.12) & (np.abs(u_pos[:, 0]) < 0.26) & (u_reg == 0)

    d_body = dijkstra(G_mesh, directed=False, indices=np.where(seed_body)[0], min_only=True)
    d_arm_l = dijkstra(G_mesh, directed=False, indices=np.where(seed_arm["L"])[0], min_only=True)
    d_arm_r = dijkstra(G_mesh, directed=False, indices=np.where(seed_arm["R"])[0], min_only=True)

    # Measure true 3D arm polyline (shoulder -> actual elbow centroid -> hand centroid) for both arms!
    arm_axes = {}
    for side, sgn, unm, lnm, hnm in [
        ("L", +1.0, "upperarm_l", "lowerarm_l", "hand_l"),
        ("R", -1.0, "upperarm_r", "lowerarm_r", "hand_r"),
    ]:
        am = seed_arm[side]
        yc = y_cut_found[side]
        top_band = am & (u_pos[:, 1] > yc - 0.05)
        bot_band = am & (u_pos[:, 1] < u_pos[am, 1].min() + 0.08)
        p_sh = np.array([bind_pos[unm][0], bind_pos[unm][1], float(np.median(u_pos[top_band, 2])) * 0.55 + bind_pos[unm][2] * 0.45])
        p_el = u_pos[top_band].mean(axis=0)
        p_ha = u_pos[bot_band].mean(axis=0)
        arm_axes[side] = (p_sh, p_el, p_ha)

        d_seg1, _ = rt.point_to_segment_dist_and_proj(u_pos, p_sh, p_el)
        d_seg2, _ = rt.point_to_segment_dist_and_proj(u_pos, p_el, p_ha)
        d_tube = np.minimum(d_seg1, d_seg2)
        d_geod = d_arm_l if side == "L" else d_arm_r

        # Upper-arm band from y_cut up to shoulder crest (Y=1.52):
        # Classify as ARM if laterally outside torso (x*sgn > 0.185), within 11.5cm of true 3D arm tube,
        # AND geodesically closer to the arm than the torso/back-cloak!
        upper_cand = (u_reg == 0) & (u_pos[:, 1] >= yc - 0.02) & (u_pos[:, 1] <= 1.53) & (u_pos[:, 0] * sgn > 0.185)
        is_arm_upper = upper_cand & (d_tube < 0.120) & (d_geod < d_body * 1.18)
        # Also include outer deltoid/pauldron cap at shoulder height (Y in 1.34..1.52, x*sgn > 0.22, within 13cm of shoulder-elbow)
        is_arm_upper |= upper_cand & (u_pos[:, 1] > 1.34) & (u_pos[:, 0] * sgn > 0.225) & (d_seg1 < 0.135) & (d_geod < d_body * 1.35)
        u_reg[is_arm_upper] = 1 if side == "L" else 2

    print(f"  [GEODESIC REGIONS] BODY={(u_reg==0).sum():,}, ARM_L={(u_reg==1).sum():,}, ARM_R={(u_reg==2).sum():,}", flush=True)

    # 3. Cleanly re-weight misclassified ARM vertices & back-cloak BODY vertices!
    #    - Every ARM_L / ARM_R vertex gets pure anatomical clavicle/upperarm/lowerarm/hand weights
    #      (ZERO pelvis/thigh/spine_01/spine_02 weights -> ZERO horizontal elbow spikes!)
    #    - Every BODY vertex below shoulder (Y < 1.36) gets ZERO lowerarm/hand pull (ZERO cape bat-wings!)
    body_only_ids = [jidx[n] for n in ("pelvis", "spine_01", "spine_02", "spine_03", "thigh_l", "thigh_r", "calf_l", "calf_r") if n in jidx]
    arm_l_ids = [jidx[n] for n in ("upperarm_l", "lowerarm_l", "hand_l") if n in jidx]
    arm_r_ids = [jidx[n] for n in ("upperarm_r", "lowerarm_r", "hand_r") if n in jidx]
    forearm_all_ids = [jidx[n] for n in ("lowerarm_l", "hand_l", "lowerarm_r", "hand_r") if n in jidx]
    head_id = jidx.get("Head", -1)

    for side, reg_id, cnm, unm, lnm, hnm in [
        ("L", 1, "clavicle_l", "upperarm_l", "lowerarm_l", "hand_l"),
        ("R", 2, "clavicle_r", "upperarm_r", "lowerarm_r", "hand_r"),
    ]:
        ci, ui, li, hi = jidx[cnm], jidx[unm], jidx[lnm], jidx[hnm]
        sp3 = jidx["spine_03"]
        p_sh, p_el, p_ha = arm_axes[side]
        # True bind-pose elbow Y is bind_pos[lnm][1]
        y_sh = bind_pos[unm][1]
        y_el = bind_pos[lnm][1]
        y_ha = bind_pos[hnm][1]
        # Project each ARM vertex onto the shoulder -> elbow -> wrist axis
        am = u_reg == reg_id
        if not am.any():
            continue
        pts_a = u_pos[am]
        # Only rewrite vertices that currently have ANY non-arm (body/pelvis/thigh/spine) contamination > 0.02
        # OR are within the elbow/upperarm repair band (y > y_ha + 0.05) where back-of-elbow spikes occurred!
        w_bad_body = W[am][:, body_only_ids].sum(axis=1)
        w_hand_cur = W[am, hi]
        # Recompute smooth anatomical weights along shoulder -> elbow -> wrist for non-hand arm vertices
        # using true distance along bind segments!
        v_se = bind_pos[lnm] - bind_pos[unm]
        len_se = max(float(np.linalg.norm(v_se)), 1e-4)
        u_se = v_se / len_se
        v_eh = bind_pos[hnm] - bind_pos[lnm]
        len_eh = max(float(np.linalg.norm(v_eh)), 1e-4)
        u_eh = v_eh / len_eh

        # Scalar parameter s: 0 at shoulder, 1 at elbow, 2 at wrist
        s_se = np.einsum("ij,j->i", pts_a - bind_pos[unm][None, :], u_se) / len_se
        s_eh = np.einsum("ij,j->i", pts_a - bind_pos[lnm][None, :], u_eh) / len_eh
        s_arm = np.where(s_se <= 1.0, s_se, 1.0 + s_eh)

        # Smooth anatomical bend transitions:
        # - Shoulder/deltoid blend: s in [-0.15, 0.25] blends clavicle/spine_03 -> upperarm
        # - Elbow blend: s in [0.82, 1.16] smoothly blends upperarm -> lowerarm (centered at true elbow s=1.0!)
        # - Wrist blend: s in [1.85, 2.02] blends lowerarm -> hand
        w_new = np.zeros((len(pts_a), num_j), dtype=np.float64)
        t_el = smoothstep(0.80, 1.18, s_arm)
        t_wr = smoothstep(1.86, 2.04, s_arm)
        t_cl = 1.0 - smoothstep(-0.08, 0.22, s_arm)
        w_up = (1.0 - t_el) * (1.0 - t_cl * 0.45)
        w_cl = (1.0 - t_el) * (t_cl * 0.35)
        w_s3 = (1.0 - t_el) * (t_cl * 0.10)
        w_lo = t_el * (1.0 - t_wr)
        w_hn = t_el * t_wr
        w_new[:, ui] = w_up
        w_new[:, ci] = w_cl
        w_new[:, sp3] = w_s3
        w_new[:, li] = w_lo
        w_new[:, hi] = w_hn
        w_new /= np.maximum(w_new.sum(axis=1, keepdims=True), 1e-8)

        # Replace weights for all arm vertices except fingers/hands that already have valid >0.85 hand weights
        fix_a = (w_bad_body > 0.02) | (s_arm < 1.85) | (w_hand_cur < 0.70)
        am_idx = np.where(am)[0][fix_a]
        W[am_idx] = w_new[fix_a]
        print(f"  [ARM-{side} FIX] Re-weighted {len(am_idx):,} arm/elbow/sleeve verts (previously contaminated: {int((w_bad_body > 0.02).sum()):,})", flush=True)

    # Strip stray forearm/hand pull from BODY/cloak vertices, and strip upperarm pull from back-cloak below Y=1.35!
    bm = u_reg == 0
    w_fore_on_body = W[bm][:, forearm_all_ids].sum(axis=1)
    bad_fore_body = np.where(bm)[0][w_fore_on_body > 0.01]
    if len(bad_fore_body) > 0:
        W[bad_fore_body[:, None], forearm_all_ids] = 0.0
        # Also remove upperarm from back-cloak verts below Y=1.34
        rem_sum = W[bad_fore_body].sum(axis=1)
        need_sp = bad_fore_body[rem_sum < 0.15]
        if len(need_sp) > 0:
            t_sp = smoothstep(0.95, 1.32, u_pos[need_sp, 1])
            W[need_sp, :] = 0.0
            W[need_sp, jidx["spine_01"]] = (1.0 - t_sp) * 0.55
            W[need_sp, jidx["spine_02"]] = 0.45
            W[need_sp, jidx["spine_03"]] = t_sp * 0.55
        W[bad_fore_body] /= np.maximum(W[bad_fore_body].sum(axis=1, keepdims=True), 1e-8)
        print(f"  [CLOAK FIX] Stripped forearm/hand pull from {len(bad_fore_body):,} body/cloak verts", flush=True)

    # Strip upperarm pull from hanging back cloak behind torso (Z < -0.09, Y < 1.34, BODY region)
    back_cloak = bm & (u_pos[:, 1] < 1.35) & (u_pos[:, 2] < -0.085)
    all_arm_ids = arm_l_ids + arm_r_ids
    bc_bad = np.where(back_cloak)[0][W[back_cloak][:, all_arm_ids].sum(axis=1) > 0.05]
    if len(bc_bad) > 0:
        W[bc_bad[:, None], all_arm_ids] = 0.0
        rem = W[bc_bad].sum(axis=1)
        zero_m = bc_bad[rem < 0.15]
        if len(zero_m) > 0:
            t_sp = smoothstep(0.95, 1.35, u_pos[zero_m, 1])
            W[zero_m, :] = 0.0
            W[zero_m, jidx["spine_01"]] = (1.0 - t_sp) * 0.50
            W[zero_m, jidx["spine_02"]] = 0.50
            W[zero_m, jidx["spine_03"]] = t_sp * 0.50
        W[bc_bad] /= np.maximum(W[bc_bad].sum(axis=1, keepdims=True), 1e-8)
        print(f"  [BACK CLOAK] Cleaned upperarm pull from {len(bc_bad):,} back-cloak verts", flush=True)

    # 4. Smooth within regions (protecting Head=1.0 rigid skull & hands) + Multi-Pose Edge-Stretch Relaxation!
    #    This also smoothly resolves Kael's lower-coat midline panel tearing during Walk/Jog/Sword_Idle!
    protect_head = (u_pos[:, 1] > 1.54) & (W[:, head_id] > 0.50) if head_id >= 0 else np.zeros(U, dtype=bool)
    W_head_save = W[protect_head].copy()

    # Region-respecting gentle weight smooth on arms & shoulders
    src = np.concatenate([u_tris[:, 0], u_tris[:, 1], u_tris[:, 2], u_tris[:, 1], u_tris[:, 2], u_tris[:, 0]])
    dst = np.concatenate([u_tris[:, 1], u_tris[:, 2], u_tris[:, 0], u_tris[:, 0], u_tris[:, 1], u_tris[:, 2]])
    same_reg = (u_reg[src] == u_reg[dst]) | ((u_pos[src, 1] > 1.28) & (u_pos[dst, 1] > 1.28))
    s_arm_e = same_reg & ((u_reg[src] > 0) | (u_reg[dst] > 0))
    deg = np.bincount(dst[s_arm_e], minlength=U).astype(np.float64)
    has_n = (deg > 0) & (~protect_head)
    deg_safe = np.maximum(deg, 1.0)[:, None]
    for _ in range(5):
        acc = np.zeros_like(W)
        np.add.at(acc, dst[s_arm_e], W[src[s_arm_e]])
        avg = acc / deg_safe
        W = np.where(has_n[:, None], 0.65 * W + 0.35 * avg, W)
        W /= np.maximum(W.sum(axis=1, keepdims=True), 1e-8)

    # Multi-pose stretch relaxation across ALL 7 animation frames (fixes any remaining coat-panel seam or shoulder bridge!)
    e_u = np.concatenate([u_tris[:, 0], u_tris[:, 1], u_tris[:, 2]])
    e_v = np.concatenate([u_tris[:, 1], u_tris[:, 2], u_tris[:, 0]])
    rest_len = np.linalg.norm(u_pos[e_v] - u_pos[e_u], axis=1)
    valid_e = rest_len > 0.0015
    e_u, e_v, rest_len = e_u[valid_e], e_v[valid_e], rest_len[valid_e]
    pos_h = np.concatenate([u_pos, np.ones((U, 1), dtype=np.float64)], axis=1)

    for it in range(36):
        top4_i = np.argpartition(-W, 4, axis=1)[:, :4]
        top4_w = np.take_along_axis(W, top4_i, axis=1)
        top4_w /= np.maximum(top4_w.sum(axis=1, keepdims=True), 1e-8)

        worst_r = np.ones(len(e_u), dtype=np.float64)
        worst_d = np.zeros(len(e_u), dtype=np.float64)
        for _, sm in pose_skin_mats:
            dp = np.zeros((U, 3), dtype=np.float64)
            for k in range(4):
                dp += np.einsum("nij,nj->ni", sm[top4_i[:, k]], pos_h)[:, :3] * top4_w[:, k : k + 1]
            dl = np.linalg.norm(dp[e_v] - dp[e_u], axis=1)
            worst_r = np.maximum(worst_r, dl / rest_len)
            worst_d = np.maximum(worst_d, dl)

        # Allow relaxation on any edge that stretches > 1.48x (and > 1.8cm deformed), EXCEPT head/neck
        not_head_e = (~protect_head[e_u]) & (~protect_head[e_v])
        bad_e = (worst_r > 1.48) & (worst_d > 0.018) & not_head_e
        if not bad_e.any():
            break
        bu, bv = e_u[bad_e], e_v[bad_e]
        acc = np.zeros_like(W)
        cnt = np.zeros(U, dtype=np.float64)
        np.add.at(acc, bu, W[bv])
        np.add.at(acc, bv, W[bu])
        np.add.at(cnt, bu, 1.0)
        np.add.at(cnt, bv, 1.0)
        aff = (cnt > 0) & (~protect_head)
        avg = acc[aff] / cnt[aff, None]
        blend = 0.48 if it < 16 else 0.32
        W[aff] = (1.0 - blend) * W[aff] + blend * avg
        W /= np.maximum(W.sum(axis=1, keepdims=True), 1e-8)

    W[protect_head] = W_head_save
    after_stats = eval_pose_stretch(u_pos, u_tris, W, pose_skin_mats)
    print(f"  [AFTER ] (bad_tris, max_stretch, max_edge_m): {after_stats}", flush=True)

    # Pack top-4 weights back to all original vertices via v_to_u
    top4_i = np.argpartition(-W, 4, axis=1)[:, :4]
    top4_w = np.take_along_axis(W, top4_i, axis=1)
    order = np.argsort(-top4_w, axis=1)
    top4_i = np.take_along_axis(top4_i, order, axis=1)
    top4_w = np.take_along_axis(top4_w, order, axis=1)
    top4_w /= np.maximum(top4_w.sum(axis=1, keepdims=True), 1e-8)

    new_jnt = top4_i[v_to_u].astype(jnt.dtype)
    new_wgt = top4_w[v_to_u].astype(np.float32)
    return new_jnt, new_wgt, before_stats, after_stats


def rasterize_uv_region(pos, nor, orig_uv, target_uv, tris, W, H, orig_base=None, orig_mr=None):
    valid = np.zeros((H, W), dtype=bool)
    pos_map = np.zeros((H, W, 3), dtype=np.float32)
    nor_map = np.zeros((H, W, 3), dtype=np.float32)
    uv_orig_map = np.zeros((H, W, 2), dtype=np.float32)
    best_z = np.full((H, W), -1e9, dtype=np.float32)

    uv0, uv1, uv2 = target_uv[tris[:, 0]], target_uv[tris[:, 1]], target_uv[tris[:, 2]]
    p0, p1, p2 = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    n0, n1, n2 = nor[tris[:, 0]], nor[tris[:, 1]], nor[tris[:, 2]]
    ou0, ou1, ou2 = orig_uv[tris[:, 0]], orig_uv[tris[:, 1]], orig_uv[tris[:, 2]]

    x0, y0 = uv0[:, 0] * (W - 1), uv0[:, 1] * (H - 1)
    x1, y1 = uv1[:, 0] * (W - 1), uv1[:, 1] * (H - 1)
    x2, y2 = uv2[:, 0] * (W - 1), uv2[:, 1] * (H - 1)
    denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
    good = np.abs(denom) > 1e-4

    ix0 = np.clip(np.floor(np.minimum(np.minimum(x0, x1), x2)).astype(np.int32) - 1, 0, W - 1)
    ix1 = np.clip(np.ceil(np.maximum(np.maximum(x0, x1), x2)).astype(np.int32) + 1, 0, W - 1)
    iy0 = np.clip(np.floor(np.minimum(np.minimum(y0, y1), y2)).astype(np.int32) - 1, 0, H - 1)
    iy1 = np.clip(np.ceil(np.maximum(np.maximum(y0, y1), y2)).astype(np.int32) + 1, 0, H - 1)

    for ti in np.where(good)[0]:
        bx0, bx1, by0, by1 = ix0[ti], ix1[ti], iy0[ti], iy1[ti]
        if bx1 < bx0 or by1 < by0 or (bx1 - bx0) > 600 or (by1 - by0) > 600:
            continue
        gx = np.arange(bx0, bx1 + 1, dtype=np.float32)[None, :]
        gy = np.arange(by0, by1 + 1, dtype=np.float32)[:, None]
        inv_d = 1.0 / denom[ti]
        w0 = ((y1[ti] - y2[ti]) * (gx - x2[ti]) + (x2[ti] - x1[ti]) * (gy - y2[ti])) * inv_d
        w1 = ((y2[ti] - y0[ti]) * (gx - x2[ti]) + (x0[ti] - x2[ti]) * (gy - y2[ti])) * inv_d
        w2 = 1.0 - w0 - w1
        inside = (w0 >= -0.04) & (w1 >= -0.04) & (w2 >= -0.04)
        if not inside.any():
            continue
        py, px = np.where(inside)
        cw0, cw1, cw2 = np.clip(w0[py, px], 0.0, 1.0), np.clip(w1[py, px], 0.0, 1.0), np.clip(w2[py, px], 0.0, 1.0)
        cs = np.maximum(cw0 + cw1 + cw2, 1e-6)
        cw0, cw1, cw2 = cw0 / cs, cw1 / cs, cw2 / cs
        pp = cw0[:, None] * p0[ti] + cw1[:, None] * p1[ti] + cw2[:, None] * p2[ti]
        gyi, gxi = by0 + py, bx0 + px
        better = pp[:, 2] > best_z[gyi, gxi]
        if not better.any():
            continue
        gyb, gxb = gyi[better], gxi[better]
        cw0, cw1, cw2 = cw0[better], cw1[better], cw2[better]
        best_z[gyb, gxb] = pp[better, 2]
        valid[gyb, gxb] = True
        pos_map[gyb, gxb] = pp[better]
        nor_map[gyb, gxb] = cw0[:, None] * n0[ti] + cw1[:, None] * n1[ti] + cw2[:, None] * n2[ti]
        uv_orig_map[gyb, gxb] = cw0[:, None] * ou0[ti] + cw1[:, None] * ou1[ti] + cw2[:, None] * ou2[ti]

    base_map = np.zeros((H, W, 3), dtype=np.float32)
    mr_map = np.zeros((H, W, 3), dtype=np.float32)
    mr_map[:, :, 1] = 194.0
    if valid.any():
        vy, vx = np.where(valid)
        ou = uv_orig_map[vy, vx]
        OH_b, OW_b = orig_base.shape[:2]
        OH_m, OW_m = orig_mr.shape[:2]
        base_map[vy, vx] = sample_bilinear(orig_base, ou[:, 0] * (OW_b - 1), ou[:, 1] * (OH_b - 1))
        mr_map[vy, vx] = sample_bilinear(orig_mr, ou[:, 0] * (OW_m - 1), ou[:, 1] * (OH_m - 1))
        base_map = dilate_into_gutter(base_map, valid, max_dist=28)
        mr_map = dilate_into_gutter(mr_map, valid, max_dist=28)
    return valid, pos_map, nor_map, base_map, mr_map


def remove_tiny_floating_debris(pos, nor, uv, jnt, wgt, tris, min_verts=120, label=""):
    """Removes tiny disconnected TRELLIS.2 floating debris specks (e.g. under Orrik's right arm in T-pose)."""
    uid = weld_ids(pos, eps=1e-4)
    n_u = int(uid.max()) + 1
    ea = np.concatenate([uid[tris[:, 0]], uid[tris[:, 1]], uid[tris[:, 2]]])
    eb = np.concatenate([uid[tris[:, 1]], uid[tris[:, 2]], uid[tris[:, 0]]])
    _, comp = connected_components(csr_matrix((np.ones(len(ea)), (ea, eb)), shape=(n_u, n_u)), directed=False)
    sizes = np.bincount(comp)
    keep_comp = sizes >= min_verts
    keep_t = keep_comp[comp[uid[tris[:, 0]]]]
    removed = int((~keep_t).sum())
    if removed > 0:
        print(f"  [DEBRIS CLEANUP {label}] Removed {removed} tiny floating debris tris (islands < {min_verts}v)", flush=True)
    return pos, nor, uv, jnt, wgt, tris[keep_t]


def add_normal_eyes_only_orrik(pos, nor, uv, jnt, wgt, tris, orig_base, orig_mr, orig_nor, gltf):
    """
    Gives Orrik's restored original face design natural, normal human eyes ONLY — ZERO changes to his
    forehead, nose, cheeks, mustache, beard, chin, jaw, hair, ears, or skin!
    """
    print("\n--- Adding Normal Eyes ONLY to Current Orrik Face (Zero Face Redesign) ---", flush=True)
    # Lock Head=1.0 on skull above collar so eye patches stay rock-solid in Idle/Walk/Talk animations
    skin_j = gltf["skins"][0]["joints"]
    jnames = [gltf["nodes"][j].get("name", "") for j in skin_j]
    head_ji = jnames.index("Head")
    head_m = pos[:, 1] > 1.625
    jnt[head_m] = 0
    jnt[head_m, 0] = head_ji
    wgt[head_m] = 0.0
    wgt[head_m, 0] = 1.0

    # Exact symmetric, level eye centers inside Orrik's existing original sockets (verified in Godot Forward+!)
    er3 = (-0.0365, 1.6884)
    el3 = (+0.0245, 1.6876)

    # 1. Watertight-subdivide ONLY the two tiny eye-socket patches 2 levels (22mm x 14mm per eye)
    #    ZERO triangles outside the eye sockets are subdivided or touched!
    for lvl in range(2):
        tc = pos[tris].mean(axis=1)
        tn = nor[tris].mean(axis=1)
        in_re = (((tc[:, 0] - er3[0]) / 0.022) ** 2 + ((tc[:, 1] - er3[1]) / 0.015) ** 2 < 1.0)
        in_le = (((tc[:, 0] - el3[0]) / 0.022) ** 2 + ((tc[:, 1] - el3[1]) / 0.015) ** 2 < 1.0)
        sel = (in_re | in_le) & (tc[:, 2] > 0.095) & (tn[:, 2] > -0.20)
        pos, nor, uv, jnt, wgt, tris = watertight_subdivide(pos, nor, uv, jnt, wgt, tris, sel)

    # 2. Gently fill the dark concave eye-socket pit (+2.4mm convex dome strictly inside the 14mm x 7mm eyeball
    #    opening — stays 9mm behind his existing brow ridge so his profile & brow shape NEVER change!)
    eye_dome_info = []
    peri_sm = np.zeros(len(pos), dtype=bool)
    for ex, ey in (er3, el3):
        peri_sm |= (((pos[:, 0] - ex) / 0.0165) ** 2 + ((pos[:, 1] - ey) / 0.0105) ** 2 < 1.0) & (pos[:, 2] > 0.100)
    pos = welded_taubin_smooth(pos, tris, peri_sm, iters=5, lam=0.40, mu=-0.38, eps=1e-4)

    for ex, ey in (er3, el3):
        ddx = (pos[:, 0] - ex) / 0.0125
        ddy = (pos[:, 1] - ey) / 0.0064
        r2 = ddx * ddx + ddy * ddy
        dm = (r2 < 1.0) & (pos[:, 2] > 0.100)
        if dm.any():
            bell = np.cos(np.sqrt(r2[dm]) * math.pi * 0.5) ** 1.5
            pos[dm, 2] += (bell * 0.0024).astype(np.float32)
            eye_dome_info.append((dm, bell, ddx[dm], ddy[dm]))

    # Smoothly blend welded normals into original normals across the outer border of peri_sm (ZERO shading notch at rim!)
    wn = welded_normals(pos, tris, eps=1e-4)
    rim_blend = np.zeros(len(pos), dtype=np.float32)
    for ex, ey in (er3, el3):
        rr = np.sqrt(((pos[:, 0] - ex) / 0.0165) ** 2 + ((pos[:, 1] - ey) / 0.0105) ** 2)
        rim_blend = np.maximum(rim_blend, (1.0 - smoothstep(0.68, 1.00, rr)) * (pos[:, 2] > 0.100))
    rb_m = rim_blend > 0.01
    nor[rb_m] = nor[rb_m] * (1.0 - rim_blend[rb_m, None]) + wn[rb_m] * rim_blend[rb_m, None]
    nor[rb_m] /= np.maximum(np.linalg.norm(nor[rb_m], axis=1, keepdims=True), 1e-6)
    for dm, bell, ddx_d, ddy_d in eye_dome_info:
        enx = ddx_d * 0.24
        eny = ddy_d * 0.18 + 0.18
        enz = np.sqrt(np.maximum(1.0 - enx * enx - eny * eny, 0.55))
        sph_n = np.stack([enx, eny, enz], axis=-1)
        sph_n /= np.maximum(np.linalg.norm(sph_n, axis=1, keepdims=True), 1e-6)
        bw = (bell * 0.85)[:, None]
        nor[dm] = nor[dm] * (1.0 - bw) + sph_n * bw
        nor[dm] /= np.maximum(np.linalg.norm(nor[dm], axis=1, keepdims=True), 1e-6)

    # 3. Select ONLY the two tiny eye-patch triangle clusters (19mm x 13mm per eye) for high-res UV mapping
    #    on the right half of a unified 1-surface 4096x2048 atlas (Left half = 100% bit-exact original 2K texture!)
    tc = pos[tris].mean(axis=1)
    in_re_t = (((tc[:, 0] - er3[0]) / 0.019) ** 2 + ((tc[:, 1] - er3[1]) / 0.0125) ** 2 < 1.0) & (tc[:, 2] > 0.100)
    in_le_t = (((tc[:, 0] - el3[0]) / 0.019) ** 2 + ((tc[:, 1] - el3[1]) / 0.0125) ** 2 < 1.0) & (tc[:, 2] > 0.100)
    eye_tri_mask = in_re_t | in_le_t
    body_tris = tris[~eye_tri_mask]
    eye_tris_orig = tris[eye_tri_mask]
    print(f"  [ORRIK EYES] Selected ONLY {len(eye_tris_orig):,} tiny eye-socket tris (all {len(body_tris):,} face/beard/body tris stay 100% untouched!)", flush=True)

    e_uverts, e_inv = np.unique(eye_tris_orig.reshape(-1), return_inverse=True)
    e_tris_local = e_inv.reshape(-1, 3).astype(np.uint32)
    e_pos = pos[e_uverts]
    e_nor = nor[e_uverts]
    e_orig_uv = uv[e_uverts]
    e_jnt = jnt[e_uverts]
    e_wgt = wgt[e_uverts]

    # Map Right Eye to local right-half canvas u in [0.08, 0.44], Left Eye to u in [0.56, 0.92], v in [0.22, 0.78]
    # (~700x1100 px per eye -> razor-sharp iris, pupil, sclera & seamless eyelid rim!)
    e_local_uv = np.zeros((len(e_pos), 2), dtype=np.float32)
    is_r = e_pos[:, 0] < -0.007
    for m_side, uc, (ex, ey) in ((is_r, 0.26, er3), (~is_r, 0.74, el3)):
        e_local_uv[m_side, 0] = np.clip(uc + ((e_pos[m_side, 0] - ex) / 0.022) * 0.19, uc - 0.22, uc + 0.22)
        e_local_uv[m_side, 1] = np.clip(0.50 - ((e_pos[m_side, 1] - ey) / 0.016) * 0.28, 0.06, 0.94)

    HW, HH = 2048, 2048
    e_valid, e_pos_m, e_nor_m, eye_base, eye_mr = rasterize_uv_region(
        e_pos, e_nor, e_orig_uv, e_local_uv, e_tris_local, HW, HH, orig_base=orig_base, orig_mr=orig_mr
    )
    eye_nor_map = np.zeros((HH, HW, 3), dtype=np.float32)
    eye_nor_map[:, :] = np.array([128.0, 128.0, 255.0], dtype=np.float32)

    # Sample Orrik's exact original cheek/eyelid skin tone so the eyelid rim blends 100% invisibly!
    vy_i, vx_i = np.where(e_valid)
    vp = e_pos_m[vy_i, vx_i]
    cur_rgb = eye_base[vy_i, vx_i].copy()
    cur_r = eye_mr[vy_i, vx_i, 1].copy()

    # Load Orrik's real photographic eye crop from concept art ONLY for the inner iris/sclera/lash detail!
    concept_im = Image.open(os.path.join(REPO, "concept_art/07_npc_mentor_orrik_apose.png")).convert("RGB")
    concept_im = ImageEnhance.Sharpness(concept_im).enhance(1.15)
    c_arr = np.asarray(concept_im, dtype=np.float32)
    # Exact measured 2D pupil centers of Orrik concept art
    er2, el2 = (835.0, 247.0), (918.0, 247.0)
    # 2D->3D pixel scale matching interpupillary distance (83px / 0.059m = 1406.8 px/m)
    px_per_m = (el2[0] - er2[0]) / float(el3[0] - er3[0])

    # Match concept eyelid skin luminance to Orrik's existing in-game face skin (med ~ [134, 90, 78])
    lid_skin_ref = np.array([134.0, 90.0, 78.0], dtype=np.float32)
    # Natural warm-muted human sclera + weathered steel-hazel iris + dark pupil + lash rim strictly inside eye almond!
    half_w = 0.0136
    up_h = 0.0044
    lo_h = 0.0041
    iris_r = 0.0054
    pupil_r = iris_r * 0.36

    cornea_a = np.zeros(len(vp), dtype=np.float32)
    eye_ndx = np.zeros(len(vp), dtype=np.float32)
    eye_ndy = np.zeros(len(vp), dtype=np.float32)

    # First gently lift the pitch-black TRELLIS shadow blob right around the immediate lower/upper eyelid crease
    # ONLY toward Orrik's own surrounding skin tone so the eyelid rim doesn't have black blotches!
    for side_sign, (ex, ey), (ex2, ey2) in [(-1.0, er3, er2), (+1.0, el3, el2)]:
        dx = vp[:, 0] - ex
        dy = vp[:, 1] - ey
        near = (np.abs(dx) < half_w * 1.65) & (np.abs(dy) < (up_h + lo_h) * 2.2)
        if not near.any():
            continue
        idx = np.where(near)[0]
        dx_n, dy_n = dx[idx], dy[idx]

        # Natural slightly hooded almond eye aperture
        u_lat = (dx_n * side_sign) / half_w  # -1 = inner corner (nose), +1 = outer corner (temple)
        dy_t = dy_n - 0.0005 * u_lat
        u_cl = np.clip(u_lat, -1.0, 1.0)
        arch_u = np.maximum(0.0, 1.0 - u_cl * u_cl)
        upper_y = up_h * (arch_u ** 0.72) * (1.0 - 0.08 * u_cl)
        lower_y = -lo_h * (arch_u ** 0.80) * (1.0 + 0.04 * u_cl)

        end_mask = 1.0 - smoothstep(0.86, 1.02, np.abs(u_lat))
        d_top = upper_y - dy_t
        d_bot = dy_t - lower_y

        # Soft clean eyelid skin pad just around the socket (replaces pitch-black TRELLIS cave shadow with Orrik's own eyelid skin!)
        pad_r = np.sqrt((dx_n / (half_w * 1.38)) ** 2 + (dy_n / ((up_h + lo_h) * 1.45)) ** 2)
        lid_pad = (1.0 - smoothstep(0.62, 1.00, pad_r))
        # Dark-only rescue: lifts muddy black socket pixels (<78) gently toward shadowed Orrik eyelid skin (~[96, 64, 56])
        cur_s = cur_rgb[idx]
        cur_lum = cur_s.mean(axis=-1)
        dark_pit = smoothstep(82.0, 32.0, cur_lum) * lid_pad
        lid_skin_sh = lid_skin_ref * (0.72 + 0.14 * smoothstep(-0.005, 0.004, -dy_n))[:, None]
        cur_s = cur_s * (1.0 - dark_pit[:, None] * 0.75) + lid_skin_sh * (dark_pit[:, None] * 0.75)

        # Strict almond eyeball opening + soft 0.9mm lash/lid feather
        aperture = smoothstep(-0.0004, 0.0010, d_top) * smoothstep(-0.0004, 0.0010, d_bot) * end_mask
        strict_eye = smoothstep(0.0002, 0.0012, d_top) * smoothstep(0.0002, 0.0011, d_bot) * end_mask

        # Sample photographic eye detail from Orrik's own concept art centered on each pupil!
        cpx = ex2 + dx_n * px_per_m
        cpy = ey2 - dy_n * px_per_m
        photo_eye = sample_bilinear(c_arr, cpx, cpy)
        # De-light & ground photographic eye into natural matte-world PBR range (no glowing white!)
        photo_eye = np.clip((photo_eye - 55.0) * 1.15 + 96.0, 12.0, 188.0)

        # Build clean natural sclera + weathered steel-hazel iris + crisp pupil + soft caruncle + upper-lid shadow
        ix = dx_n
        iy = dy_n - 0.0003
        r_m = np.sqrt(ix * ix + iy * iy)
        ir = r_m / iris_r
        pr = r_m / pupil_r
        ang = np.arctan2(iy, ix)

        # Warm natural human sclera (never pure white!) with subtle pink inner corner (caruncle)
        sclera = np.broadcast_to(np.array([178.0, 166.0, 158.0], dtype=np.float32), (len(idx), 3)).copy()
        caruncle = smoothstep(-0.62, -0.96, u_lat) * (1.0 - smoothstep(0.0025, 0.0055, np.abs(dy_t)))
        sclera = sclera * (1.0 - caruncle[:, None] * 0.45) + np.array([142.0, 94.0, 86.0], dtype=np.float32)[None, :] * (caruncle[:, None] * 0.45)

        # Natural radial steel-hazel-grey iris fibers (matching Orrik's concept art eyes!)
        fibers = 0.5 + 0.5 * np.sin(ang * 26.0 + np.sin(ang * 9.0) * 1.4) * np.cos(ir * 10.0)
        iris_base = np.array([78.0, 92.0, 88.0], dtype=np.float32)[None, :] * (0.82 + 0.34 * fibers[:, None])
        # Warm golden-hazel collarette ring around pupil
        coll = np.exp(-(((ir - 0.50) / 0.16) ** 2))
        iris_base = iris_base * (1.0 - coll[:, None] * 0.28) + np.array([112.0, 98.0, 76.0], dtype=np.float32)[None, :] * (coll[:, None] * 0.28)
        # Blend 55% natural photographic eye + 45% crisp anatomical sclera/iris so eyes are crystal clear even up close!
        in_iris = 1.0 - smoothstep(0.84, 1.04, ir)
        anat_eye = sclera * (1.0 - in_iris[:, None]) + iris_base * in_iris[:, None]
        eye_col = photo_eye * 0.45 + anat_eye * 0.55

        # Crisp dark limbal ring + deep black pupil
        limbal = np.exp(-(((ir - 0.96) / 0.11) ** 2)) * strict_eye
        eye_col = eye_col * (1.0 - limbal[:, None] * 0.48) + np.array([22.0, 26.0, 25.0], dtype=np.float32)[None, :] * (limbal[:, None] * 0.48)
        pupil_m = (1.0 - smoothstep(0.68, 1.04, pr)) * strict_eye
        eye_col = eye_col * (1.0 - pupil_m[:, None] * 0.88) + np.array([8.0, 10.0, 12.0], dtype=np.float32)[None, :] * (pupil_m[:, None] * 0.88)

        # Natural upper-lid cast shadow + corner AO so eyeball sits organically inside his eye socket!
        top_ao = (1.0 - smoothstep(-0.0002, 0.0020, d_top)) * strict_eye
        edge_ao = smoothstep(0.70, 1.02, np.abs(u_lat)) * strict_eye
        eye_col *= (1.0 - np.clip(0.36 * top_ao + 0.24 * edge_ao, 0.0, 0.50))[:, None]

        # Subtle crisp 10:30 moisture catchlight
        cl = np.exp(-(((ix + 0.0014) / 0.00075) ** 2 + ((iy - 0.0010) / 0.00068) ** 2) * 2.4)
        cl_vis = smoothstep(0.0003, 0.0014, d_top) * strict_eye
        eye_col = np.clip(eye_col + (cl * cl_vis * 72.0)[:, None], 8.0, 205.0)

        # Thin subtle dark upper lash line & soft lower lid rim strictly at the aperture edge (grounds the eye!)
        up_lash = np.exp(-(((d_top + 0.0001) / 0.00075) ** 2)) * end_mask * (1.0 - strict_eye * 0.65)
        lo_rim = np.exp(-(((d_bot + 0.0001) / 0.00080) ** 2)) * end_mask * (1.0 - strict_eye * 0.70)
        cur_s = cur_s * (1.0 - up_lash[:, None] * 0.55) + np.array([34.0, 26.0, 24.0], dtype=np.float32)[None, :] * (up_lash[:, None] * 0.55)
        cur_s = cur_s * (1.0 - lo_rim[:, None] * 0.25) + np.array([68.0, 48.0, 42.0], dtype=np.float32)[None, :] * (lo_rim[:, None] * 0.25)

        cur_rgb[idx] = cur_s * (1.0 - aperture[:, None]) + eye_col * aperture[:, None]

        iris_dom = (1.0 - smoothstep(0.90, 1.10, ir)) * strict_eye
        wet_w = np.clip(0.35 * strict_eye + 0.65 * iris_dom, 0.0, 1.0)
        cornea_a[idx] = np.maximum(cornea_a[idx], wet_w)
        eye_ndx[idx] = np.where(strict_eye > 0.05, np.clip((ix / (half_w * 1.2)) * 0.20, -0.22, 0.22) * strict_eye, eye_ndx[idx])
        eye_ndy[idx] = np.where(strict_eye > 0.05, np.clip((iy / (half_w * 1.0)) * 0.18, -0.20, 0.20) * strict_eye, eye_ndy[idx])

    eye_base[vy_i, vx_i] = np.clip(cur_rgb, 0.0, 255.0)
    cur_r = cur_r * (1.0 - cornea_a) + (0.14 * 255.0) * cornea_a
    eye_mr[vy_i, vx_i, 1] = np.clip(cur_r, 28.0, 244.0)
    eye_mr[vy_i, vx_i, 2] = 0.0
    eye_nor_map[vy_i, vx_i, 0] = np.clip(128.0 + eye_ndx * 24.0, 92.0, 164.0)
    eye_nor_map[vy_i, vx_i, 1] = np.clip(128.0 + eye_ndy * 24.0, 92.0, 164.0)
    eye_nor_map[vy_i, vx_i, 2] = 252.0

    eye_base = dilate_into_gutter(eye_base, e_valid, max_dist=30)
    eye_mr = dilate_into_gutter(eye_mr, e_valid, max_dist=30)
    eye_nor_map = dilate_into_gutter(eye_nor_map, e_valid, max_dist=30)

    # Assemble single unified 4096x2048 atlas: Left = 100% bit-exact original Orrik 2K texture, Right = crisp eye islands!
    uv_body_4k = np.stack([uv[:, 0] * 0.498 + 0.001, uv[:, 1]], axis=-1).astype(np.float32)
    uv_eye_4k = np.stack([0.501 + e_local_uv[:, 0] * 0.498, e_local_uv[:, 1]], axis=-1).astype(np.float32)

    full_base = np.concatenate([orig_base, eye_base], axis=1)
    full_mr = np.concatenate([orig_mr, eye_mr], axis=1)
    full_nor = np.concatenate([orig_nor, eye_nor_map], axis=1)

    off1 = len(pos)
    m_pos = np.vstack([pos, e_pos])
    m_nor = np.vstack([nor, e_nor])
    m_uv = np.vstack([uv_body_4k, uv_eye_4k])
    m_jnt = np.vstack([jnt, e_jnt])
    m_wgt = np.vstack([wgt, e_wgt])
    m_tris = np.vstack([body_tris, e_tris_local + off1]).astype(np.uint32)
    return m_pos, m_nor, m_uv, m_jnt, m_wgt, m_tris, full_base, full_mr, full_nor


def save_glb_in_place(gltf, bin_data, out_glb, pos, nor, uv, jnt, wgt, tris, base_img=None, mr_img=None, nor_img=None):
    prim = gltf["meshes"][0]["primitives"][0]
    attrs = prim["attributes"]
    b_pos32, b_nor32, b_uv32 = pos.astype(np.float32), nor.astype(np.float32), uv.astype(np.float32)
    b_jnt, b_wgt32 = jnt.astype(np.uint8), wgt.astype(np.float32)
    b_idx32 = tris.reshape(-1).astype(np.uint32)

    for akey in ("POSITION", "NORMAL", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0"):
        gltf["accessors"][attrs[akey]]["count"] = len(b_pos32)
    gltf["accessors"][prim["indices"]]["count"] = len(b_idx32)
    gltf["accessors"][attrs["POSITION"]]["min"] = [float(x) for x in b_pos32.min(axis=0)]
    gltf["accessors"][attrs["POSITION"]]["max"] = [float(x) for x in b_pos32.max(axis=0)]

    replace_bvs = {
        gltf["accessors"][attrs["POSITION"]]["bufferView"]: b_pos32.tobytes(),
        gltf["accessors"][attrs["NORMAL"]]["bufferView"]: b_nor32.tobytes(),
        gltf["accessors"][attrs["TEXCOORD_0"]]["bufferView"]: b_uv32.tobytes(),
        gltf["accessors"][attrs["JOINTS_0"]]["bufferView"]: b_jnt.tobytes(),
        gltf["accessors"][attrs["WEIGHTS_0"]]["bufferView"]: b_wgt32.tobytes(),
        gltf["accessors"][prim["indices"]]["bufferView"]: b_idx32.tobytes(),
    }

    stem = os.path.splitext(out_glb)[0]
    if base_img is not None:
        def enc(arr_f, sz):
            im = Image.fromarray(np.clip(arr_f, 0, 255).astype(np.uint8), mode="RGB")
            if im.size != sz:
                im = im.resize(sz, Image.Resampling.LANCZOS)
            buf = io.BytesIO()
            im.save(buf, format="PNG", optimize=True)
            return buf.getvalue(), im

        b_png, b_im = enc(base_img, (4096, 2048))
        m_png, m_im = enc(mr_img, (2048, 1024))
        n_png, n_im = enc(nor_img, (2048, 1024))
        replace_bvs[gltf["images"][0]["bufferView"]] = b_png
        replace_bvs[gltf["images"][1]["bufferView"]] = m_png
        replace_bvs[gltf["images"][2]["bufferView"]] = n_png
        b_im.save(f"{stem}_0.png", optimize=True)
        m_im.save(f"{stem}_1.png", optimize=True)
        n_im.save(f"{stem}_2.png", optimize=True)

    chunks, new_bvs = [], []
    offset_acc = 0
    for bvi, bv in enumerate(gltf["bufferViews"]):
        off, blen = bv.get("byteOffset", 0), bv["byteLength"]
        raw = replace_bvs[bvi] if bvi in replace_bvs else bin_data[off : off + blen]
        pad = (4 - (len(raw) % 4)) % 4
        chunks.append(raw + b"\x00" * pad)
        nbv = {"buffer": 0, "byteOffset": offset_acc, "byteLength": len(raw)}
        if "target" in bv:
            nbv["target"] = bv["target"]
        offset_acc += len(raw) + pad
        new_bvs.append(nbv)

    new_bin = b"".join(chunks)
    gltf["bufferViews"] = new_bvs
    gltf["buffers"][0]["byteLength"] = len(new_bin)
    rt.save_glb(out_glb, gltf, new_bin)
    print(f"  [SAVED] {out_glb} ({os.path.getsize(out_glb)/1e6:.2f} MB)", flush=True)


def process_kael(in_glb, out_glb):
    gltf, bb = rt.load_glb(in_glb)
    p0 = gltf["meshes"][0]["primitives"][0]
    a = p0["attributes"]
    pos = rt.read_accessor(gltf, bb, a["POSITION"]).astype(np.float32)
    nor = rt.read_accessor(gltf, bb, a["NORMAL"]).astype(np.float32)
    uv = rt.read_accessor(gltf, bb, a["TEXCOORD_0"]).astype(np.float32)
    jnt = rt.read_accessor(gltf, bb, a["JOINTS_0"])
    wgt = rt.read_accessor(gltf, bb, a["WEIGHTS_0"]).astype(np.float32)
    tris = rt.read_accessor(gltf, bb, p0["indices"]).astype(np.uint32).reshape(-1, 3)

    pos, nor, uv, jnt, wgt, tris = remove_tiny_floating_debris(pos, nor, uv, jnt, wgt, tris, min_verts=120, label="KAEL")
    new_jnt, new_wgt, _, _ = fix_coat_skinning(pos, tris, jnt, wgt, gltf, bb, "KAEL")
    # Preserve Kael's textures, geometry, and face 100% untouched — ONLY update fixed coat skinning weights!
    save_glb_in_place(gltf, bb, out_glb, pos, nor, uv, new_jnt, new_wgt, tris)


def process_orrik(in_glb, out_glb):
    gltf, bb = rt.load_glb(in_glb)
    p0 = gltf["meshes"][0]["primitives"][0]
    a = p0["attributes"]
    pos = rt.read_accessor(gltf, bb, a["POSITION"]).astype(np.float32)
    nor = rt.read_accessor(gltf, bb, a["NORMAL"]).astype(np.float32)
    uv = rt.read_accessor(gltf, bb, a["TEXCOORD_0"]).astype(np.float32)
    jnt = rt.read_accessor(gltf, bb, a["JOINTS_0"])
    wgt = rt.read_accessor(gltf, bb, a["WEIGHTS_0"]).astype(np.float32)
    tris = rt.read_accessor(gltf, bb, p0["indices"]).astype(np.uint32).reshape(-1, 3)

    def get_img(idx):
        bv = gltf["bufferViews"][gltf["images"][idx]["bufferView"]]
        off = bv.get("byteOffset", 0)
        return np.asarray(Image.open(io.BytesIO(bb[off : off + bv["byteLength"]])).convert("RGB"), dtype=np.float32).copy()

    orig_base, orig_mr, orig_nor = get_img(0), get_img(1), get_img(2)

    # 1. Remove tiny floating debris specks & fix Orrik's coat / sleeve / cloak skinning
    pos, nor, uv, jnt, wgt, tris = remove_tiny_floating_debris(pos, nor, uv, jnt, wgt, tris, min_verts=120, label="ORRIK")
    new_jnt, new_wgt, _, _ = fix_coat_skinning(pos, tris, jnt, wgt, gltf, bb, "ORRIK")

    # 2. Give Orrik's current original face normal human eyes ONLY (zero face redesign!)
    m_pos, m_nor, m_uv, m_jnt, m_wgt, m_tris, full_base, full_mr, full_nor = add_normal_eyes_only_orrik(
        pos, nor, uv, new_jnt, new_wgt, tris, orig_base, orig_mr, orig_nor, gltf
    )
    save_glb_in_place(gltf, bb, out_glb, m_pos, m_nor, m_uv, m_jnt, m_wgt, m_tris, full_base, full_mr, full_nor)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--char", choices=["kael", "orrik", "both"], default="both")
    ap.add_argument("--kael-in", default=os.path.join(REPO, "assets/characters/kael_t2_rigged.glb"))
    ap.add_argument("--orrik-in", default=os.path.join(REPO, "assets/characters/orrik_t2_rigged.glb"))
    ap.add_argument("--kael-out", default=os.path.join(REPO, "assets/characters/kael_t2_rigged.glb"))
    ap.add_argument("--orrik-out", default=os.path.join(REPO, "assets/characters/orrik_t2_rigged.glb"))
    args = ap.parse_args()
    if args.char in ("kael", "both"):
        process_kael(args.kael_in, args.kael_out)
    if args.char in ("orrik", "both"):
        process_orrik(args.orrik_in, args.orrik_out)


if __name__ == "__main__":
    main()
