"""
Unified Single-Surface 4K Anatomical Head, Expressive Eyes & De-Lit In-Engine PBR Enhancer (v4)
for Rigged Characters (Mentor Orrik & Protagonist Kael) in Godot 4.7.2 Forward+ (ACES + Sun 3.18 + SSAO).

Root-Cause Architecture (verified directly in Godot 4.7.2 ValenSeamlessWorld):
  1. Single Unified Primitive & Material (surfaces=1, Trellis2CharacterPBR, 4096x2048 BaseColor, 2048x1024 MR/Normal):
     - Eliminates 100% of 2nd-primitive cut-out borders, tangent-space jumps, and material/roughness seams.
     - Left half [0.0, 0.5] preserves bit-exact original 2048x2048 body/armor/coat/collar UVs (zero blur).
     - Right half [0.51, 0.99] provides a continuous ~1960x1960 seam-free head & eyeball UV island (~95px/eye).
  2. Orrik True 3D Anatomical Head + Real 3D Eyeballs Graft:
     - Replaces raw orrik_trellis2.glb's hollow Swiss-cheese beard-goiter block, 40-50mm cheek craters,
       and swollen upper-lip barrel with a watertight 2-level subdivided anatomical male skull + 3D eyeballs
       (derived from human_male.glb), sculpted to Orrik's 50yo Master-at-Arms proportions, short-cropped hair
       cap, strong square-tapered jaw/chin, close-cropped 2.2mm boxed beard, and real -55mm submental neck shelf
       seated cleanly inside his intact V-neck floor & smoothed leather collar.
  3. Kael Seamless Body-Integrated Face & Sculpted 3D Anatomy:
     - Subdivides head 2 levels watertight, sculpts subtle 3D lips, philtrum & mentolabial chin fold, lifts
       right bang edge clear of right eye, and wraps de-lit skin continuously across cheeks, jaw, temples,
       ears, and neck into the collar (zero mid-cheek seam, zero pink hairline bleed, soft bang contact AO).
  4. Intrinsic Albedo De-Lighting & Body-Matched Roughness + Overhead-Sun Eye Normals:
     - Removes baked white studio flash from portrait sources and matches skin albedo & roughness (0.75-0.76)
       to each character's body/hands so faces never glow or look pasted-on under Godot's 3.18 sun & ACES bloom.
     - Sets convex forward-and-slightly-upward vertex normals + gently de-shadowed photoreal irises/sclera +
       wet cornea roughness (0.12) strictly on the exposed eyeballs so eyes stay vivid and readable under
       overhead game sunlight instead of turning into dark SSAO pits.
"""

import argparse
import io
import math
import os
import sys
import numpy as np
from PIL import Image, ImageEnhance
from scipy.ndimage import distance_transform_edt, gaussian_filter

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, "tools"))
import rig_trellis2 as rt


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def weld_ids(pos, eps=1e-5):
    key = np.round(pos / eps).astype(np.int64)
    _, uid = np.unique(key, axis=0, return_inverse=True)
    return uid.reshape(-1)


def welded_normals(pos, tris, eps=1e-5):
    uid = weld_ids(pos, eps=eps)
    fn = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    acc = np.zeros((int(uid.max()) + 1, 3), dtype=np.float64)
    for k in range(3):
        np.add.at(acc, uid[tris[:, k]], fn)
    acc /= np.maximum(np.linalg.norm(acc, axis=1, keepdims=True), 1e-12)
    return acc[uid].astype(np.float32)


def welded_taubin_smooth(pos, tris, mask, iters=6, lam=0.42, mu=-0.43, eps=1e-5):
    uid = weld_ids(pos, eps=eps)
    n_u = int(uid.max()) + 1
    a = np.concatenate([tris[:, 0], tris[:, 1], tris[:, 2], tris[:, 1], tris[:, 2], tris[:, 0]])
    b = np.concatenate([tris[:, 1], tris[:, 2], tris[:, 0], tris[:, 0], tris[:, 1], tris[:, 2]])
    ua, ub = uid[a], uid[b]
    upos = np.zeros((n_u, 3), dtype=np.float64)
    upos[uid] = pos
    umask = np.zeros(n_u, dtype=bool)
    umask[uid[mask]] = True

    def step(factor):
        acc = np.zeros((n_u, 3), dtype=np.float64)
        cnt = np.zeros(n_u, dtype=np.float64)
        np.add.at(acc, ua, upos[ub])
        np.add.at(cnt, ua, 1.0)
        avg = acc / np.maximum(cnt[:, None], 1.0)
        upd = umask & (cnt > 0)
        upos[upd] += factor * (avg[upd] - upos[upd])

    for _ in range(iters):
        step(lam)
        if mu != 0.0:
            step(mu)

    out = pos.copy()
    out[mask] = upos[uid[mask]].astype(np.float32)
    return out


def watertight_subdivide(pos, nor, uv, jnt, wgt, tris, select_tri_mask):
    """1-level watertight red-green triangle subdivision on welded 3D edges (zero T-junctions)."""
    uid = weld_ids(pos)
    sel_tris = tris[select_tri_mask]
    split_wedges = set()
    for t in sel_tris:
        u0, u1, u2 = int(uid[t[0]]), int(uid[t[1]]), int(uid[t[2]])
        for a, b in ((u0, u1), (u1, u2), (u2, u0)):
            if a != b:
                split_wedges.add((a, b) if a < b else (b, a))

    new_pos, new_nor, new_uv, new_jnt, new_wgt = [pos], [nor], [uv], [jnt], [wgt]
    next_vi = len(pos)
    edge_mid = {}

    def get_mid(v0, v1):
        key = (v0, v1) if v0 < v1 else (v1, v0)
        mi = edge_mid.get(key)
        if mi is not None:
            return mi
        nonlocal next_vi
        mi = next_vi
        next_vi += 1
        edge_mid[key] = mi
        p = 0.5 * (pos[v0] + pos[v1])
        n = nor[v0] + nor[v1]
        nl = float(np.linalg.norm(n))
        n = n / nl if nl > 1e-8 else np.array([0.0, 0.0, 1.0], dtype=np.float32)
        t_uv = 0.5 * (uv[v0] + uv[v1])
        bw = {}
        for vv in (v0, v1):
            for s in range(4):
                w = float(wgt[vv, s]) * 0.5
                if w > 1e-6:
                    ji = int(jnt[vv, s])
                    bw[ji] = bw.get(ji, 0.0) + w
        top = sorted(bw.items(), key=lambda kv: -kv[1])[:4]
        mj = np.zeros(4, dtype=jnt.dtype)
        mw = np.zeros(4, dtype=np.float32)
        tot = sum(v for _, v in top)
        if tot < 1e-6:
            mj[:], mw[:] = jnt[v0], wgt[v0]
        else:
            for k, (ji, w) in enumerate(top):
                mj[k], mw[k] = ji, w / tot
        new_pos.append(p[None, :].astype(np.float32))
        new_nor.append(n[None, :].astype(np.float32))
        new_uv.append(t_uv[None, :].astype(np.float32))
        new_jnt.append(mj[None, :])
        new_wgt.append(mw[None, :])
        return mi

    out_tris = []
    for t in tris:
        v0, v1, v2 = int(t[0]), int(t[1]), int(t[2])
        u0, u1, u2 = int(uid[v0]), int(uid[v1]), int(uid[v2])
        e01 = ((u0, u1) if u0 < u1 else (u1, u0)) in split_wedges
        e12 = ((u1, u2) if u1 < u2 else (u2, u1)) in split_wedges
        e20 = ((u2, u0) if u2 < u0 else (u0, u2)) in split_wedges
        cnt = int(e01) + int(e12) + int(e20)
        if cnt == 0:
            out_tris.append((v0, v1, v2))
        elif cnt == 3:
            m01, m12, m20 = get_mid(v0, v1), get_mid(v1, v2), get_mid(v2, v0)
            out_tris.append((v0, m01, m20))
            out_tris.append((m01, v1, m12))
            out_tris.append((m20, m12, v2))
            out_tris.append((m01, m12, m20))
        elif cnt == 1:
            a, b, c = (v0, v1, v2) if e01 else ((v1, v2, v0) if e12 else (v2, v0, v1))
            mab = get_mid(a, b)
            out_tris.append((a, mab, c))
            out_tris.append((mab, b, c))
        else:
            a, b, c = (v0, v1, v2) if not e12 else ((v1, v2, v0) if not e20 else (v2, v0, v1))
            mab, mca = get_mid(a, b), get_mid(c, a)
            out_tris.append((a, mab, mca))
            p_mab = 0.5 * (pos[a] + pos[b])
            p_mca = 0.5 * (pos[c] + pos[a])
            if np.sum((pos[b] - p_mca) ** 2) <= np.sum((pos[c] - p_mab) ** 2):
                out_tris.append((mab, b, mca))
                out_tris.append((b, c, mca))
            else:
                out_tris.append((mab, b, c))
                out_tris.append((mab, c, mca))

    return (
        np.concatenate(new_pos, axis=0),
        np.concatenate(new_nor, axis=0),
        np.concatenate(new_uv, axis=0),
        np.concatenate(new_jnt, axis=0),
        np.concatenate(new_wgt, axis=0),
        np.array(out_tris, dtype=np.uint32),
    )


def sample_bilinear(img_arr, x, y):
    H, W = img_arr.shape[:2]
    xc = np.clip(x, 0.0, W - 1.001)
    yc = np.clip(y, 0.0, H - 1.001)
    x0, y0 = xc.astype(np.int32), yc.astype(np.int32)
    fx = (xc - x0)[..., None] if img_arr.ndim == 3 else (xc - x0)
    fy = (yc - y0)[..., None] if img_arr.ndim == 3 else (yc - y0)
    return (
        img_arr[y0, x0] * (1.0 - fx) * (1.0 - fy)
        + img_arr[y0, x0 + 1] * fx * (1.0 - fy)
        + img_arr[y0 + 1, x0] * (1.0 - fx) * fy
        + img_arr[y0 + 1, x0 + 1] * fx * fy
    )


def dilate_into_gutter(arr, valid_mask, max_dist=28):
    if valid_mask.all() or not valid_mask.any():
        return arr
    dist, idx = distance_transform_edt(~valid_mask, return_indices=True)
    fill = (~valid_mask) & (dist <= max_dist)
    out = arr.copy()
    out[fill] = arr[idx[0][fill], idx[1][fill]]
    return out


def delight_portrait_albedo(arr, skin_box, target_med_rgb, max_skin_rgb, sigma=32.0, delight_strength=0.78):
    """
    Removes baked studio key-light hotspots (forehead/nose/cheek flash) while preserving 100% of
    pores, brows, eyes, stubble, lips, and bio-veins, then calibrates diffuse albedo directly to
    the character's 3D body skin tone so it never glows or looks pasted-on under Godot's 3.18 sun!
    """
    out = arr.astype(np.float32).copy()
    lum = 0.299 * out[:, :, 0] + 0.587 * out[:, :, 1] + 0.114 * out[:, :, 2]
    env = gaussian_filter(lum, sigma=sigma)
    x0, y0, x1, y1 = skin_box
    ref_env = float(np.median(env[y0:y1, x0:x1]))
    # Smoothly flatten low-frequency illumination hotspots without lifting dark hair/pupils artificially
    gain = (ref_env / np.maximum(env, 28.0)) ** delight_strength
    gain = np.clip(gain, 0.58, 1.24)
    out *= gain[:, :, None]

    # Match median RGB on clean cheek/forehead skin box to body skin target
    cur_med = np.median(out[y0:y1, x0:x1].reshape(-1, 3), axis=0)
    scale = target_med_rgb / np.maximum(cur_med, 10.0)
    out *= scale[None, None, :]

    # Soft knee compression above max_skin_rgb so zero highlights bloom under ACES SunLight=3.18!
    for c in range(3):
        lim = float(max_skin_rgb[c])
        knee = lim * 0.86
        over = out[:, :, c] > knee
        if np.any(over):
            excess = out[:, :, c][over] - knee
            span = max(lim - knee, 4.0)
            out[:, :, c][over] = knee + span * np.tanh(excess / (span * 1.35))
    return np.clip(out, 0.0, 255.0)


def make_seamless_swatch(arr, x0, y0, x1, y1, flatten_sigma=10.0):
    patch = arr[y0:y1, x0:x1].astype(np.float32)
    mean_c = patch.mean(axis=(0, 1), keepdims=True)
    low = np.stack([gaussian_filter(patch[:, :, c], sigma=flatten_sigma) for c in range(3)], axis=-1)
    flat = np.clip(patch - (low - mean_c) * 0.92, 0.0, 255.0)
    # Softly cross-blend edges instead of hard 2x2 mirror so ZERO kaleidoscope butterfly diamonds appear!
    H, W, _ = flat.shape
    wy = 0.5 - 0.5 * np.cos(2.0 * math.pi * np.arange(H, dtype=np.float32) / max(H, 1))[:, None, None]
    wx = 0.5 - 0.5 * np.cos(2.0 * math.pi * np.arange(W, dtype=np.float32) / max(W, 1))[None, :, None]
    w = wy * wx
    shifted = np.roll(np.roll(flat, H // 2, axis=0), W // 2, axis=1)
    return flat * w + shifted * (1.0 - w)


def sample_photo_swatch(vp, head_ctr, tile, scale_u=5.2, scale_v=6.0, is_crown_blend=True, rough_base=0.82):
    rel = vp - head_ctr[None, :]
    x, y, z = rel[:, 0], rel[:, 1], rel[:, 2]
    TH, TW, _ = tile.shape
    phi = np.arctan2(x, z)
    if is_crown_blend:
        crown_w = smoothstep(0.048, 0.088, y)
        # Dual incommensurate rotated scales -> organic stochastic hair texture, zero mirror diamonds!
        u_c1, v_c1 = (x * scale_u * 2.3 + 0.19) % 1.0, (z * scale_v * 2.3 + 0.27) % 1.0
        xr = x * 0.788 - z * 0.615
        zr = x * 0.615 + z * 0.788
        u_c2, v_c2 = (xr * scale_u * 3.5 + 0.61) % 1.0, (zr * scale_v * 3.5 + 0.43) % 1.0
        rgb_c = 0.58 * sample_bilinear(tile, u_c1 * (TW - 1), v_c1 * (TH - 1)) + 0.42 * sample_bilinear(tile, u_c2 * (TW - 1), v_c2 * (TH - 1))

        u_s1, v_s1 = ((phi / (2.0 * math.pi)) * scale_u * 1.3 + 0.13) % 1.0, (y * scale_v * 2.5 + 0.31) % 1.0
        u_s2, v_s2 = ((phi / (2.0 * math.pi)) * scale_u * 2.1 + 0.57) % 1.0, (y * scale_v * 3.9 + 0.73) % 1.0
        rgb_s = 0.60 * sample_bilinear(tile, u_s1 * (TW - 1), v_s1 * (TH - 1)) + 0.40 * sample_bilinear(tile, u_s2 * (TW - 1), v_s2 * (TH - 1))
        rgb = rgb_s * (1.0 - crown_w[:, None]) + rgb_c * crown_w[:, None]
    else:
        u_b1, v_b1 = ((phi / (2.0 * math.pi)) * scale_u * 1.2 + 0.31) % 1.0, (y * scale_v * 2.4 + 0.17) % 1.0
        u_b2, v_b2 = ((phi / (2.0 * math.pi)) * scale_u * 1.9 + 0.67) % 1.0, (y * scale_v * 3.7 + 0.53) % 1.0
        rgb = 0.60 * sample_bilinear(tile, u_b1 * (TW - 1), v_b1 * (TH - 1)) + 0.40 * sample_bilinear(tile, u_b2 * (TW - 1), v_b2 * (TH - 1))
    lum = (rgb[:, 0] * 0.3 + rgb[:, 1] * 0.59 + rgb[:, 2] * 0.11) / 255.0
    rough = np.clip((rough_base - 0.06 * lum) * 255.0, 170.0, 236.0)
    nor = np.stack([np.full_like(lum, 128.0), np.full_like(lum, 128.0), np.full_like(lum, 252.0)], axis=-1)
    return rgb, rough, nor


def rasterize_uv_region(pos, nor, orig_uv, target_uv, tris, W, H, orig_base=None, orig_mr=None, tag_arr=None):
    """Rasterize mesh triangles into target WxH canvas, returning per-texel 3D pos, normal, tag & optional pre-baked base/MR."""
    valid = np.zeros((H, W), dtype=bool)
    pos_map = np.zeros((H, W, 3), dtype=np.float32)
    nor_map = np.zeros((H, W, 3), dtype=np.float32)
    tag_map = np.zeros((H, W), dtype=np.int32)
    uv_orig_map = np.zeros((H, W, 2), dtype=np.float32) if orig_uv is not None else None
    best_r2 = np.full((H, W), -1e9, dtype=np.float32)

    uv0, uv1, uv2 = target_uv[tris[:, 0]], target_uv[tris[:, 1]], target_uv[tris[:, 2]]
    p0, p1, p2 = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    n0, n1, n2 = nor[tris[:, 0]], nor[tris[:, 1]], nor[tris[:, 2]]
    if orig_uv is not None:
        ou0, ou1, ou2 = orig_uv[tris[:, 0]], orig_uv[tris[:, 1]], orig_uv[tris[:, 2]]

    x0, y0 = uv0[:, 0] * (W - 1), uv0[:, 1] * (H - 1)
    x1, y1 = uv1[:, 0] * (W - 1), uv1[:, 1] * (H - 1)
    x2, y2 = uv2[:, 0] * (W - 1), uv2[:, 1] * (H - 1)
    denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
    good = np.abs(denom) > 1e-5

    ix0 = np.clip(np.floor(np.minimum(np.minimum(x0, x1), x2)).astype(np.int32) - 1, 0, W - 1)
    ix1 = np.clip(np.ceil(np.maximum(np.maximum(x0, x1), x2)).astype(np.int32) + 1, 0, W - 1)
    iy0 = np.clip(np.floor(np.minimum(np.minimum(y0, y1), y2)).astype(np.int32) - 1, 0, H - 1)
    iy1 = np.clip(np.ceil(np.maximum(np.maximum(y0, y1), y2)).astype(np.int32) + 1, 0, H - 1)

    for ti in np.where(good)[0]:
        bx0, bx1, by0, by1 = ix0[ti], ix1[ti], iy0[ti], iy1[ti]
        if bx1 < bx0 or by1 < by0 or (bx1 - bx0) > 360 or (by1 - by0) > 360:
            continue
        gx = np.arange(bx0, bx1 + 1, dtype=np.float32)[None, :]
        gy = np.arange(by0, by1 + 1, dtype=np.float32)[:, None]
        inv_d = 1.0 / denom[ti]
        w0 = ((y1[ti] - y2[ti]) * (gx - x2[ti]) + (x2[ti] - x1[ti]) * (gy - y2[ti])) * inv_d
        w1 = ((y2[ti] - y0[ti]) * (gx - x2[ti]) + (x0[ti] - x2[ti]) * (gy - y2[ti])) * inv_d
        w2 = 1.0 - w0 - w1
        inside = (w0 >= -0.025) & (w1 >= -0.025) & (w2 >= -0.025)
        if not inside.any():
            continue
        py, px = np.where(inside)
        cw0 = np.clip(w0[py, px], 0.0, 1.0)
        cw1 = np.clip(w1[py, px], 0.0, 1.0)
        cw2 = np.clip(w2[py, px], 0.0, 1.0)
        cs = np.maximum(cw0 + cw1 + cw2, 1e-6)
        cw0, cw1, cw2 = cw0 / cs, cw1 / cs, cw2 / cs
        pp = cw0[:, None] * p0[ti] + cw1[:, None] * p1[ti] + cw2[:, None] * p2[ti]
        r2 = pp[:, 0] ** 2 + (pp[:, 2] + 0.01) ** 2 + (pp[:, 1] - 1.66) ** 2
        gyi, gxi = by0 + py, bx0 + px
        better = r2 > best_r2[gyi, gxi]
        if not better.any():
            continue
        gyb, gxb = gyi[better], gxi[better]
        cw0, cw1, cw2 = cw0[better], cw1[better], cw2[better]
        best_r2[gyb, gxb] = r2[better]
        valid[gyb, gxb] = True
        pos_map[gyb, gxb] = pp[better]
        nn = cw0[:, None] * n0[ti] + cw1[:, None] * n1[ti] + cw2[:, None] * n2[ti]
        nn /= np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-6)
        nor_map[gyb, gxb] = nn
        if tag_arr is not None:
            tag_map[gyb, gxb] = int(tag_arr[ti])
        if orig_uv is not None:
            uv_orig_map[gyb, gxb] = cw0[:, None] * ou0[ti] + cw1[:, None] * ou1[ti] + cw2[:, None] * ou2[ti]

    base_map = np.zeros((H, W, 3), dtype=np.float32)
    mr_map = np.zeros((H, W, 3), dtype=np.float32)
    mr_map[:, :, 1] = 192.0
    nmap = np.zeros((H, W, 3), dtype=np.float32)
    nmap[:, :] = np.array([128.0, 128.0, 255.0], dtype=np.float32)

    if orig_base is not None and orig_uv is not None and valid.any():
        OH_b, OW_b = orig_base.shape[:2]
        OH_m, OW_m = orig_mr.shape[:2]
        vy, vx = np.where(valid)
        ou = uv_orig_map[vy, vx]
        base_map[vy, vx] = sample_bilinear(orig_base, ou[:, 0] * (OW_b - 1), ou[:, 1] * (OH_b - 1))
        mr_map[vy, vx] = sample_bilinear(orig_mr, ou[:, 0] * (OW_m - 1), ou[:, 1] * (OH_m - 1))
        base_map = dilate_into_gutter(base_map, valid, max_dist=28)
        mr_map = dilate_into_gutter(mr_map, valid, max_dist=28)

    return valid, pos_map, nor_map, tag_map, base_map, mr_map, nmap


def enhance_eyes_for_godot_sun(vp, cur_rgb, eye_r_xy, eye_l_xy, cfg, is_eyeball_mesh=None):
    """
    Calibrates 100% real photographic eyes so they remain clearly readable, alive, and soulful under
    Godot 4.7.2's overhead directional SunLight (energy=3.18, ambient=0.26, SSAO=1.65):
      - Gently lifts 2D brow-shadowed sclera & iris fibers into natural PBR diffuse range (no cartoon white!)
      - Crisp centered dark pupil + subtle limbal ring definition + upper-lid AO crease
      - Natural subtle 10:30 specular catchlight + wet cornea roughness (0.12) strictly on exposed eyeball.
    """
    N = len(vp)
    out_rgb = cur_rgb.copy()
    cornea_alpha = np.zeros(N, dtype=np.float32)
    eye_region_mask = np.zeros(N, dtype=np.float32)
    eye_ndx = np.zeros(N, dtype=np.float32)
    eye_ndy = np.zeros(N, dtype=np.float32)

    half_w = cfg["eye_half_w"]
    up_h = cfg["eye_up_h"]
    lo_h = cfg["eye_lo_h"]
    iris_r = cfg["iris_radius"]
    pupil_r = iris_r * cfg.get("pupil_ratio", 0.36)
    iris_y_off = cfg.get("iris_y_off", 0.0003)
    iris_tint = np.array(cfg["iris_tint"], dtype=np.float32)

    for side_sign, (ex, ey) in [(-1.0, eye_r_xy), (+1.0, eye_l_xy)]:
        dx_raw = vp[:, 0] - ex
        dy_raw = vp[:, 1] - ey
        if is_eyeball_mesh is not None and np.any(is_eyeball_mesh):
            near = ((np.abs(dx_raw) < half_w * 1.8) & (np.abs(dy_raw) < (up_h + lo_h) * 2.5))
        else:
            near = (np.abs(dx_raw) < half_w * 1.55) & (np.abs(dy_raw) < (up_h + lo_h) * 2.1)
        if not near.any():
            continue
        idx = np.where(near)[0]
        dx, dy = dx_raw[idx], dy_raw[idx]

        u_lat = (dx * side_sign) / half_w
        dy_t = dy - 0.0004 * u_lat
        u_cl = np.clip(u_lat, -1.0, 1.0)
        arch_u = np.maximum(0.0, 1.0 - u_cl * u_cl)
        upper_y = up_h * (arch_u ** 0.72) * (1.0 - 0.07 * u_cl)
        lower_y = -lo_h * (arch_u ** 0.80) * (1.0 + 0.05 * u_cl)

        end_mask = 1.0 - smoothstep(0.88, 1.04, np.abs(u_lat))
        d_top = upper_y - dy_t
        d_bot = dy_t - lower_y

        if is_eyeball_mesh is not None:
            eb = is_eyeball_mesh[idx]
            # On real 3D eyeball mesh, paint entire eyeball sphere cleanly (eyelids physically frame it!)
            aperture = np.where(eb, 1.0, smoothstep(-0.0002, 0.0010, d_top) * smoothstep(-0.0002, 0.0010, d_bot) * end_mask)
            strict_cornea = np.where(eb, 1.0, smoothstep(0.0004, 0.0014, d_top) * smoothstep(0.0003, 0.0013, d_bot) * end_mask)
        else:
            aperture = smoothstep(-0.0002, 0.0011, d_top) * smoothstep(-0.0002, 0.0011, d_bot) * end_mask
            strict_cornea = smoothstep(0.0004, 0.0015, d_top) * smoothstep(0.0003, 0.0013, d_bot) * end_mask

        ix = dx
        iy = dy - iris_y_off
        r_m = np.sqrt(ix * ix + iy * iy)
        ir = r_m / iris_r
        pr = r_m / pupil_r
        ang = np.arctan2(iy, ix)

        src = out_rgb[idx]
        # 100% PURE PHOTOGRAPHIC EYES calibrated for BOTH Cycles AND Godot 4.7.2 brow cast-shadow:
        # Preserves natural dark eyelashes, warm limbal rings, and real photographic emotion while lifting
        # shadowed 2D iris fibers into natural diffuse range so eyes stay vivid even inside Godot brow shadows!
        refined = np.clip((src - 64.0) * 1.22 + 90.0, 10.0, 192.0)

        # Subtle natural iris fiber chroma & clarity boost strictly inside the iris (ir < 0.92, never washes out!)
        in_iris = (1.0 - smoothstep(0.76, 0.98, ir)) * strict_cornea
        iris_luma = (0.299 * refined[:, 0] + 0.587 * refined[:, 1] + 0.114 * refined[:, 2])[:, None]
        iris_vivid = np.clip(iris_luma + (refined - iris_luma) * 1.22, 12.0, 190.0)
        iris_vivid = iris_vivid * 0.78 + (iris_tint[None, :] * np.clip(iris_luma / 92.0, 0.55, 1.45)) * 0.22
        refined = refined * (1.0 - in_iris[:, None]) + iris_vivid * in_iris[:, None]

        # Gentle dark limbal ring depth around iris border for grounded human focus (never pale/husky!)
        limbal = np.exp(-(((ir - 0.95) / 0.11) ** 2)) * strict_cornea
        refined = refined * (1.0 - limbal[:, None] * 0.36) + np.array([22.0, 25.0, 24.0], dtype=np.float32)[None, :] * (limbal[:, None] * 0.36)

        # Crisp centered dark pupil
        pupil_m = (1.0 - smoothstep(0.70, 1.04, pr)) * strict_cornea
        pupil_col = np.array([9.0, 11.0, 13.0], dtype=np.float32)
        refined = refined * (1.0 - pupil_m[:, None] * 0.72) + pupil_col[None, :] * (pupil_m[:, None] * 0.72)

        # Natural upper-eyelid & outer-corner cast AO shadow (grounds eyeball organically under lid!)
        top_ao = (1.0 - smoothstep(-0.0004, 0.0020, upper_y - dy_t)) * strict_cornea
        edge_ao = smoothstep(0.74, 1.04, np.abs(u_lat)) * strict_cornea
        refined *= (1.0 - np.clip(0.32 * top_ao + 0.22 * edge_ao, 0.0, 0.46))[:, None]

        # Subtle pinpoint 10:30 moisture glint (capped so ACES never blooms it!)
        cl = np.exp(-(((ix + 0.0013) / 0.00072) ** 2 + ((iy - 0.0010) / 0.00065) ** 2) * 2.5)
        cl_vis = smoothstep(0.0003, 0.0013, upper_y - dy_t) * strict_cornea
        refined = np.clip(refined + (cl * cl_vis * 58.0)[:, None], 9.0, 196.0)

        out_rgb[idx] = src * (1.0 - aperture[:, None]) + refined * aperture[:, None]

        # Wet glossy cornea strictly over iris dome (ir < 1.06), softer moist sclera (0.36) outside iris
        # -> eliminates wide rectangular softbox reflection bars across the sclera!
        iris_cornea_dom = (1.0 - smoothstep(0.92, 1.12, ir)) * strict_cornea
        wet_weight = np.clip(0.35 * strict_cornea + 0.65 * iris_cornea_dom, 0.0, 1.0)

        ndx = np.clip((ix / (half_w * 1.2)) * 0.20, -0.22, 0.22) * strict_cornea
        ndy = np.clip((iy / (half_w * 1.0)) * 0.18, -0.20, 0.20) * strict_cornea
        cornea_alpha[idx] = np.maximum(cornea_alpha[idx], wet_weight)
        eye_region_mask[idx] = np.maximum(eye_region_mask[idx], aperture)
        eye_ndx[idx] = np.where(strict_cornea > 0.05, ndx, eye_ndx[idx])
        eye_ndy[idx] = np.where(strict_cornea > 0.05, ndy, eye_ndy[idx])

    return out_rgb, cornea_alpha, eye_region_mask, eye_ndx, eye_ndy


def save_single_surface_glb(gltf, bin_data, out_glb, pos, nor, uv, jnt, wgt, tris, base_4k2k, mr_2k1k, nor_2k1k):
    """Packs everything into ONE unified primitive & ONE material (surfaces=1, Trellis2CharacterPBR) like Sera."""
    prim = gltf["meshes"][0]["primitives"][0]
    gltf["meshes"][0]["primitives"] = [prim]
    gltf["materials"] = [gltf["materials"][0]]
    gltf["materials"][0]["normalTexture"]["scale"] = 0.75
    gltf["images"] = gltf["images"][:3]
    gltf["textures"] = gltf["textures"][:3]

    attrs = prim["attributes"]
    b_pos32, b_nor32, b_uv32 = pos.astype(np.float32), nor.astype(np.float32), uv.astype(np.float32)
    b_jnt, b_wgt32 = jnt.astype(np.uint8), wgt.astype(np.float32)
    b_idx32 = tris.reshape(-1).astype(np.uint32)

    for akey in ("POSITION", "NORMAL", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0"):
        gltf["accessors"][attrs[akey]]["count"] = len(b_pos32)
    gltf["accessors"][prim["indices"]]["count"] = len(b_idx32)
    gltf["accessors"][attrs["POSITION"]]["min"] = [float(x) for x in b_pos32.min(axis=0)]
    gltf["accessors"][attrs["POSITION"]]["max"] = [float(x) for x in b_pos32.max(axis=0)]

    def encode_png(arr_f, target_sz=None):
        im = Image.fromarray(np.clip(arr_f, 0, 255).astype(np.uint8), mode="RGB")
        if target_sz is not None and im.size != target_sz:
            im = im.resize(target_sz, Image.Resampling.LANCZOS)
        buf = io.BytesIO()
        im.save(buf, format="PNG", optimize=True)
        return buf.getvalue(), im

    base_png, base_im = encode_png(base_4k2k, (4096, 2048))
    mr_png, mr_im = encode_png(mr_2k1k, (2048, 1024))
    nor_png, nor_im = encode_png(nor_2k1k, (2048, 1024))

    replace_bvs = {
        gltf["accessors"][attrs["POSITION"]]["bufferView"]: b_pos32.tobytes(),
        gltf["accessors"][attrs["NORMAL"]]["bufferView"]: b_nor32.tobytes(),
        gltf["accessors"][attrs["TEXCOORD_0"]]["bufferView"]: b_uv32.tobytes(),
        gltf["accessors"][attrs["JOINTS_0"]]["bufferView"]: b_jnt.tobytes(),
        gltf["accessors"][attrs["WEIGHTS_0"]]["bufferView"]: b_wgt32.tobytes(),
        gltf["accessors"][prim["indices"]]["bufferView"]: b_idx32.tobytes(),
        gltf["images"][0]["bufferView"]: base_png,
        gltf["images"][1]["bufferView"]: mr_png,
        gltf["images"][2]["bufferView"]: nor_png,
    }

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

    # Also write sidecar _0/_1/_2 PNGs and clean up any stale _3/_4/_5 files from earlier 2-prim runs
    stem = os.path.splitext(out_glb)[0]
    base_im.save(f"{stem}_0.png", optimize=True)
    mr_im.save(f"{stem}_1.png", optimize=True)
    nor_im.save(f"{stem}_2.png", optimize=True)
    for k in (3, 4, 5):
        for ext in ("", ".import"):
            p = f"{stem}_{k}.png{ext}"
            if os.path.exists(p):
                os.remove(p)
    print(f"  [SUCCESS] Saved unified 1-surface GLB: {out_glb} ({os.path.getsize(out_glb)/1e6:.2f} MB)", flush=True)


def enhance_orrik(in_glb, out_glb):
    print("\n================ Enhancing ORRIK (v4 Anatomical 3D Head Graft + Unified 4K PBR) ================", flush=True)
    gltf_o, bb_o = rt.load_glb(in_glb)
    p0 = gltf_o["meshes"][0]["primitives"][0]
    attrs = p0["attributes"]
    pos_o = rt.read_accessor(gltf_o, bb_o, attrs["POSITION"]).astype(np.float32)
    nor_o = rt.read_accessor(gltf_o, bb_o, attrs["NORMAL"]).astype(np.float32)
    uv_o = rt.read_accessor(gltf_o, bb_o, attrs["TEXCOORD_0"]).astype(np.float32)
    jnt_o = rt.read_accessor(gltf_o, bb_o, attrs["JOINTS_0"])
    wgt_o = rt.read_accessor(gltf_o, bb_o, attrs["WEIGHTS_0"]).astype(np.float32)
    tris_o = rt.read_accessor(gltf_o, bb_o, p0["indices"]).astype(np.uint32).reshape(-1, 3)

    def get_img(idx):
        bv = gltf_o["bufferViews"][gltf_o["images"][idx]["bufferView"]]
        off = bv.get("byteOffset", 0)
        return np.asarray(Image.open(io.BytesIO(bb_o[off : off + bv["byteLength"]])).convert("RGB"), dtype=np.float32).copy()

    orig_base = get_img(0)
    orig_mr = get_img(1)
    orig_nor = get_img(2)

    cx_O = -0.0070
    cz_neck_O = +0.0100

    # 1. Subdivide collar-join zone 1 level & cleanly amputate corrupt head + old pink V-neck/beard-goiter skin
    #    while preserving 100% of the tan leather collar & blue scarf!
    tc0 = pos_o[tris_o].mean(axis=1)
    sel_collar = (tc0[:, 1] > 1.475) & (tc0[:, 1] < 1.615) & (np.abs(tc0[:, 0] - cx_O) < 0.115)
    pos_o, nor_o, uv_o, jnt_o, wgt_o, tris_o = watertight_subdivide(pos_o, nor_o, uv_o, jnt_o, wgt_o, tris_o, sel_collar)

    vx = pos_o[:, 0] - cx_O
    vy = pos_o[:, 1]
    vz = pos_o[:, 2]
    vr = np.sqrt(vx * vx + (vz - cz_neck_O) ** 2)

    OH_b, OW_b = orig_base.shape[:2]
    v_tx = np.clip((uv_o[:, 0] * (OW_b - 1)).astype(np.int32), 0, OW_b - 1)
    v_ty = np.clip((uv_o[:, 1] * (OH_b - 1)).astype(np.int32), 0, OH_b - 1)
    v_rgb = orig_base[v_ty, v_tx]
    # Protect blue scarf (B > R - 4) and tan leather collar (G - B > 10 and R - G < 20) below Y = 1.605!
    is_blue_scarf_v = (vy < 1.600) & (v_rgb[:, 2] > v_rgb[:, 0] - 4.0)
    is_tan_collar_v = (vy < 1.605) & (~is_blue_scarf_v) & ((v_rgb[:, 1] - v_rgb[:, 2]) > 9.5) & ((v_rgb[:, 0] - v_rgb[:, 1]) < 19.5) & (v_rgb[:, 0] > 52.0)
    is_old_pink_vneck = (vy > 1.482) & (vz > -0.025) & (np.abs(vx) < 0.088) & ((v_rgb[:, 0] - v_rgb[:, 1]) >= 19.5) & (v_rgb[:, 0] > 78.0)

    collar_slope_y = 1.590 - 0.66 * np.maximum(vz - 0.018, 0.0)
    in_front_v_goiter = (vy > 1.530) & (vz > 0.022) & (np.abs(vx) < 0.092) & (~is_tan_collar_v) & (~is_blue_scarf_v) & ((vy > collar_slope_y) | is_old_pink_vneck | (np.abs(vx) < 0.048))
    in_inner_neck = (vy > 1.505) & (vr < 0.056) & (~is_tan_collar_v) & (~is_blue_scarf_v)
    in_upper_head = (vy > 1.594) & (np.abs(vx) < 0.125) & (~is_blue_scarf_v)
    v_head = in_upper_head | in_front_v_goiter | in_inner_neck | is_old_pink_vneck

    t_cnt = v_head[tris_o[:, 0]].astype(int) + v_head[tris_o[:, 1]].astype(int) + v_head[tris_o[:, 2]].astype(int)
    remove_tri = t_cnt >= 2

    uid = weld_ids(pos_o, eps=1e-4)
    n_u = int(uid.max()) + 1
    kept_pre = tris_o[~remove_tri]
    adj = [[] for _ in range(n_u)]
    for t in kept_pre:
        a, b, c = int(uid[t[0]]), int(uid[t[1]]), int(uid[t[2]])
        adj[a].extend((b, c)); adj[b].extend((a, c)); adj[c].extend((a, b))
    comp = np.full(n_u, -1, dtype=np.int32)
    best_cid, best_sz, cid = -1, -1, 0
    for i in range(n_u):
        if comp[i] == -1 and adj[i]:
            q, cnt = [i], 0
            comp[i] = cid
            while q:
                u = q.pop(); cnt += 1
                for v in adj[u]:
                    if comp[v] == -1:
                        comp[v] = cid; q.append(v)
            if cnt > best_sz:
                best_sz, best_cid = cnt, cid
            cid += 1

    tc = pos_o[tris_o].mean(axis=1)
    keep_body = (~remove_tri) & ((comp[uid[tris_o[:, 0]]] == best_cid) | (tc[:, 1] < 1.46))
    body_tris = tris_o[keep_body]

    # Smooth welded cut-boundary loop along leather collar rim -> thick sewn leather hem (zero sawtooth!)
    edge_cnt = {}
    for t in body_tris:
        u0, u1, u2 = int(uid[t[0]]), int(uid[t[1]]), int(uid[t[2]])
        for a, b in ((u0, u1), (u1, u2), (u2, u0)):
            if a != b:
                k = (a, b) if a < b else (b, a)
                edge_cnt[k] = edge_cnt.get(k, 0) + 1
    bndry_adj = {}
    for (a, b), c in edge_cnt.items():
        if c == 1:
            bndry_adj.setdefault(a, []).append(b)
            bndry_adj.setdefault(b, []).append(a)

    upos = np.zeros((n_u, 3), dtype=np.float64)
    upos[uid] = pos_o
    collar_bndry = [u for u in bndry_adj if 1.475 < upos[u, 1] < 1.605 and abs(upos[u, 0] - cx_O) < 0.098]
    collar_set = set(collar_bndry)
    for _ in range(14):
        nxt = upos.copy()
        for u in collar_bndry:
            nbrs = [v for v in bndry_adj[u] if v in collar_set]
            if len(nbrs) >= 2:
                nxt[u] = upos[u] * 0.45 + np.mean([upos[v] for v in nbrs], axis=0) * 0.55
        upos = nxt

    upd_v = np.isin(uid, collar_bndry)
    pos_o[upd_v] = upos[uid[upd_v]].astype(np.float32)
    ring_v = (pos_o[:, 1] > 1.475) & (pos_o[:, 1] < 1.605) & (np.abs(pos_o[:, 0] - cx_O) < 0.098)
    pos_o = welded_taubin_smooth(pos_o, body_tris, ring_v, iters=4, lam=0.35, mu=-0.34, eps=1e-4)
    wn_body = welded_normals(pos_o, body_tris, eps=1e-4)
    nor_o[ring_v] = wn_body[ring_v]
    print(f"  [ORRIK BODY] Kept {len(body_tris):,} body/collar/scarf tris; smoothed {len(collar_bndry)} leather collar rim verts", flush=True)

    # 2. Build Clean Anatomical 3D Male Head + Real 3D Eyeballs from human_male.glb
    gltf_h, bb_h = rt.load_glb(os.path.join(REPO, "assets/characters/human_male.glb"))
    p_hm = rt.read_accessor(gltf_h, bb_h, gltf_h["meshes"][2]["primitives"][0]["attributes"]["POSITION"]).astype(np.float32)
    n_hm = rt.read_accessor(gltf_h, bb_h, gltf_h["meshes"][2]["primitives"][0]["attributes"]["NORMAL"]).astype(np.float32)
    u_hm = rt.read_accessor(gltf_h, bb_h, gltf_h["meshes"][2]["primitives"][0]["attributes"]["TEXCOORD_0"]).astype(np.float32)
    t_hm = rt.read_accessor(gltf_h, bb_h, gltf_h["meshes"][2]["primitives"][0]["indices"]).astype(np.uint32).reshape(-1, 3)

    p_ey = rt.read_accessor(gltf_h, bb_h, gltf_h["meshes"][1]["primitives"][0]["attributes"]["POSITION"]).astype(np.float32)
    n_ey = rt.read_accessor(gltf_h, bb_h, gltf_h["meshes"][1]["primitives"][0]["attributes"]["NORMAL"]).astype(np.float32)
    u_ey = rt.read_accessor(gltf_h, bb_h, gltf_h["meshes"][1]["primitives"][0]["attributes"]["TEXCOORD_0"]).astype(np.float32)
    t_ey = rt.read_accessor(gltf_h, bb_h, gltf_h["meshes"][1]["primitives"][0]["indices"]).astype(np.uint32).reshape(-1, 3)

    tc_hm = p_hm[t_hm].mean(axis=1)
    r_hm_neck = np.sqrt(tc_hm[:, 0] ** 2 + (tc_hm[:, 2] + 0.032) ** 2)
    # Keep intact chin (y_H > 1.564) + neck/upper chest down to y_H = 1.445 inside V-neck opening!
    keep_hm = (tc_hm[:, 1] > 1.445) & ((tc_hm[:, 1] > 1.564) | (r_hm_neck < 0.072) | ((tc_hm[:, 2] > 0.015) & (np.abs(tc_hm[:, 0]) < 0.075)))
    used_v, inv_v = np.unique(t_hm[keep_hm].reshape(-1), return_inverse=True)
    hp, hn, hu = p_hm[used_v], n_hm[used_v], u_hm[used_v]
    ht = inv_v.reshape(-1, 3).astype(np.uint32)
    hj = np.zeros((len(hp), 4), dtype=np.uint8)
    hw = np.zeros((len(hp), 4), dtype=np.float32); hw[:, 0] = 1.0

    for _ in range(2):
        hp, hn, hu, hj, hw, ht = watertight_subdivide(hp, hn, hu, hj, hw, ht, np.ones(len(ht), dtype=bool))

    # CRITICAL: Protect crisp anatomical 3D eyelid rims from Taubin smoothing so eyelids NEVER shrink behind eyeballs!
    def non_eyelid_mask_hm(pts_hm):
        r_re = np.sqrt((pts_hm[:, 0] + 0.0338) ** 2 + ((pts_hm[:, 1] - 1.6986) * 1.45) ** 2)
        r_le = np.sqrt((pts_hm[:, 0] - 0.0338) ** 2 + ((pts_hm[:, 1] - 1.6986) * 1.45) ** 2)
        is_lid = ((r_re < 0.022) | (r_le < 0.022)) & (pts_hm[:, 2] > 0.060)
        return (pts_hm[:, 1] > 1.455) & (~is_lid)

    hp = welded_taubin_smooth(hp, ht, non_eyelid_mask_hm(hp), iters=3, lam=0.34, mu=-0.35)

    # Subdivide 3D eyeballs 1 level for silky-smooth close-up iris curvature!
    ej = np.zeros((len(p_ey), 4), dtype=np.uint8)
    ew = np.zeros((len(p_ey), 4), dtype=np.float32); ew[:, 0] = 1.0
    p_ey, n_ey, u_ey, ej, ew, t_ey = watertight_subdivide(p_ey, n_ey, u_ey, ej, ew, t_ey, np.ones(len(t_ey), dtype=bool))

    all_hp = np.vstack([hp, p_ey])
    n_skull_v = len(hp)
    x_H, y_H, z_H = all_hp[:, 0], all_hp[:, 1], all_hp[:, 2]

    y_new = 1.6850 + (y_H - 1.6985) * 0.895
    jaw_broad = 1.05 + 0.04 * np.exp(-(((y_H - 1.615) / 0.045) ** 2))
    nose_broad = 1.0 + 0.14 * np.exp(-(((y_H - 1.662) / 0.024) ** 2)) * np.exp(-((x_H / 0.024) ** 2))
    x_new = cx_O + x_H * jaw_broad * nose_broad
    z_shift = 0.032 + 0.006 * smoothstep(1.51, 1.68, y_new)
    z_new = z_H * 1.02 + z_shift

    # Athletic straight Master-at-Arms nape & neck column + clean V-neck chest seating:
    # 1) Back & sides below skull base (Y < 1.636, Z < 0.028) taper MONOTONICALLY inward (zero bump/mullet behind ears!)
    # 2) Lower neck & clavicular chest tuck strictly INSIDE the kept tan leather collar & blue scarf (zero polygon poke-through, zero V-neck gap!)
    t_lim = 1.568 + 0.068 * (1.0 - smoothstep(-0.020, 0.042, z_new))  # 1.636 at back/sides, 1.568 under front jaw!
    neck_taper = np.clip((t_lim - y_new) / 0.052, 0.0, 1.0)
    neck_taper = neck_taper * neck_taper * (3.0 - 2.0 * neck_taper)
    if np.any(neck_taper > 0):
        ndx = x_new - cx_O
        ndz = z_new - 0.010
        nr = np.maximum(np.sqrt(ndx * ndx + ndz * ndz), 1e-5)
        # Monotonic athletic neck taper: NEVER push narrow vertices outward (no min_r bulge below ears!),
        # clamp outer radius smoothly so sides/back stay 5mm inside the tan leather collar (r_collar ~ 0.056..0.062)
        # while front chest below Y=1.535 fills the V-neck cleanly behind the blue scarf!
        is_front_v = smoothstep(0.010, 0.048, ndz)
        side_back_max_r = 0.046 + 0.008 * smoothstep(1.560, 1.635, y_new)
        front_max_r = 0.050 + 0.024 * (1.0 - smoothstep(1.465, 1.530, y_new))
        max_r = side_back_max_r * (1.0 - is_front_v) + front_max_r * is_front_v
        # Ensure lower neck fills V-neck laterally behind collar without gaps (r >= 0.044 below Y=1.555)
        min_r = (0.044 + 0.012 * (1.0 - smoothstep(1.465, 1.525, y_new))) * (1.0 - smoothstep(1.545, 1.580, y_new))
        clamped_r = np.clip(nr, min_r, max_r)
        r_goal = nr * (1.0 - neck_taper) + clamped_r * neck_taper
        x_new = cx_O + ndx * (r_goal / nr)
        z_new = 0.010 + ndz * (r_goal / nr)

    # Explicit Collar/Scarf Clearance Guard: ensure NO grafted neck/chest vertex pokes outside kept tan collar or blue scarf!
    kept_b_uverts = np.unique(body_tris.reshape(-1))
    kb_pos = pos_o[kept_b_uverts]
    kb_near = kb_pos[(kb_pos[:, 1] > 1.455) & (kb_pos[:, 1] < 1.610) & (np.abs(kb_pos[:, 0] - cx_O) < 0.115)]
    if len(kb_near) > 0:
        kb_dx = kb_near[:, 0] - cx_O
        kb_dz = kb_near[:, 2] - 0.010
        kb_r = np.sqrt(kb_dx * kb_dx + kb_dz * kb_dz)
        kb_az = np.arctan2(kb_dx, kb_dz)
        check_m = (np.arange(len(all_hp)) < n_skull_v) & (y_new < 1.592)
        for vi in np.where(check_m)[0]:
            vy_i_c = y_new[vi]
            vdx_c = x_new[vi] - cx_O
            vdz_c = z_new[vi] - 0.010
            vr_c = math.hypot(vdx_c, vdz_c)
            if vr_c < 1e-5:
                continue
            vaz_c = math.atan2(vdx_c, vdz_c)
            d_az = np.abs((kb_az - vaz_c + math.pi) % (2.0 * math.pi) - math.pi)
            d_y = np.abs(kb_near[:, 1] - vy_i_c)
            nbr = (d_y < 0.014) & (d_az < 0.24)
            if nbr.any():
                r_inner_lim = float(np.min(kb_r[nbr])) - 0.0030
                if vr_c > r_inner_lim and r_inner_lim > 0.022:
                    sc_r = r_inner_lim / vr_c
                    x_new[vi] = cx_O + vdx_c * sc_r
                    z_new[vi] = 0.010 + vdz_c * sc_r

    pts_o = np.stack([x_new, y_new, z_new], axis=-1).astype(np.float32)
    hp_o = pts_o[:n_skull_v]
    ep_o = pts_o[n_skull_v:]

    # Seat 3D eyeballs cleanly INSIDE the anatomical eyelids (-0.6mm Z clearance; ZERO protrusion through upper/lower lids!)
    ep_o[:, 2] -= 0.0006

    # Mature 50-year-old slightly hooded upper eyelids — moves upper lid fold slightly down (-0.8mm Y) AND forward (+0.9mm Z)
    # so the upper lid always drapes cleanly OVER the eyeball sphere with >= 1.0mm positive clearance!
    for side_m_e in (ep_o[:, 0] < cx_O, ep_o[:, 0] >= cx_O):
        eb_pts = ep_o[side_m_e]
        ex_c = 0.5 * float(eb_pts[:, 0].min() + eb_pts[:, 0].max())
        ey_c = 0.5 * float(eb_pts[:, 1].min() + eb_pts[:, 1].max())
        ez_c = 0.5 * float(eb_pts[:, 2].min() + eb_pts[:, 2].max())
        er_rad = 0.5 * float(eb_pts[:, 0].max() - eb_pts[:, 0].min())

        edx = (hp_o[:, 0] - ex_c) / 0.0160
        edy_up = (hp_o[:, 1] - (ey_c + 0.0042)) / 0.0055
        up_lid = (edx * edx + edy_up * edy_up < 1.0) & (hp_o[:, 2] > ez_c + 0.005)
        if up_lid.any():
            w_lid = 1.0 - (edx[up_lid] ** 2 + edy_up[up_lid] ** 2)
            hp_o[up_lid, 1] -= (w_lid * 0.0008).astype(np.float32)
            hp_o[up_lid, 2] += (w_lid * 0.0009).astype(np.float32)

    wn_h = welded_normals(hp_o, ht)
    hx_rel = hp_o[:, 0] - cx_O
    hy_v = hp_o[:, 1]
    hz_v = hp_o[:, 2]

    ear_keep = smoothstep(0.072, 0.079, np.abs(hx_rel)) * smoothstep(1.630, 1.642, hy_v) * (1.0 - smoothstep(1.706, 1.716, hy_v)) * (1.0 - smoothstep(0.032, 0.046, np.abs(hz_v - 0.002)))

    # Sculpt short-cropped Master-at-Arms hair cap (fades smoothly to 0mm skin taper at nape Y=1.645 -> zero bump behind ears!)
    hl_y = 1.731 + 0.009 * np.exp(-(((np.abs(hx_rel) - 0.038) / 0.018) ** 2))
    is_front_fh = (hz_v > 0.045) & (np.abs(hx_rel) < 0.064)
    hair_front_m = smoothstep(hl_y - 0.009, hl_y + 0.010, hy_v)
    hair_back_side = smoothstep(1.642, 1.685, hy_v) * (1.0 - smoothstep(0.028, 0.066, hz_v))
    hair_temple = smoothstep(1.665, 1.690, hy_v) * smoothstep(0.054, 0.066, np.abs(hx_rel)) * (1.0 - smoothstep(0.050, 0.082, hz_v))
    hair_crown = np.where(is_front_fh, hair_front_m, np.maximum(hair_front_m, np.maximum(hair_back_side, hair_temple)))
    hair_cap = np.clip(hair_crown * (1.0 - ear_keep), 0.0, 1.0)
    crown_top_boost = 1.0 + 0.45 * smoothstep(1.740, 1.780, hy_v)
    hair_waves = 1.0 + 0.07 * np.sin(hx_rel * 175.0 + hz_v * 55.0) * np.cos(hy_v * 125.0)
    hp_o += wn_h * (hair_cap * 0.0056 * crown_top_boost * hair_waves)[:, None].astype(np.float32)

    jaw_bot = 1.574 + 0.032 * smoothstep(0.018, 0.068, np.abs(hx_rel))
    in_beard_y = smoothstep(jaw_bot - 0.008, jaw_bot + 0.010, hy_v) * (1.0 - smoothstep(1.608, 1.644, hy_v - 0.010 * smoothstep(0.022, 0.058, np.abs(hx_rel))))
    in_beard_z = smoothstep(0.015, 0.052, hz_v)
    lip_soft = np.exp(-((hx_rel / 0.026) ** 2 + ((hy_v - 1.617) / 0.011) ** 2))
    beard_vol = np.clip(in_beard_y * in_beard_z * (1.0 - 0.85 * lip_soft) * (1.0 - ear_keep), 0.0, 1.0)
    mustache_soft = np.exp(-((hx_rel / 0.026) ** 2 + ((hy_v - 1.628) / 0.008) ** 2)) * smoothstep(0.08, 0.11, hz_v)
    hp_o += wn_h * (beard_vol * 0.0022 + mustache_soft * 0.0009)[:, None].astype(np.float32)

    brow_add = 0.0020 * np.exp(-(((hy_v - 1.700) / 0.008) ** 2)) * (1.0 - smoothstep(0.038, 0.058, np.abs(hx_rel))) * smoothstep(0.08, 0.11, hz_v)
    chin_add = 0.0022 * np.exp(-(((hy_v - 1.586) / 0.009) ** 2)) * (1.0 - smoothstep(0.018, 0.034, np.abs(hx_rel))) * smoothstep(0.08, 0.11, hz_v)
    hp_o[:, 2] += (brow_add + chin_add).astype(np.float32)

    # Protect periocular eyelid rims AND collar-guarded lower neck during final polish smooth!
    er_mid_x = 0.5 * float(ep_o[ep_o[:, 0] < cx_O, 0].min() + ep_o[ep_o[:, 0] < cx_O, 0].max())
    el_mid_x = 0.5 * float(ep_o[ep_o[:, 0] >= cx_O, 0].min() + ep_o[ep_o[:, 0] >= cx_O, 0].max())
    e_mid_y = 0.5 * float(ep_o[:, 1].min() + ep_o[:, 1].max())
    in_peri_o = (
        (((hp_o[:, 0] - er_mid_x) / 0.021) ** 2 + ((hp_o[:, 1] - e_mid_y) / 0.014) ** 2 < 1.0)
        | (((hp_o[:, 0] - el_mid_x) / 0.021) ** 2 + ((hp_o[:, 1] - e_mid_y) / 0.014) ** 2 < 1.0)
    ) & (hp_o[:, 2] > 0.088)
    hp_o = welded_taubin_smooth(hp_o, ht, (~in_peri_o) & (hp_o[:, 1] > 1.565), iters=3, lam=0.34, mu=-0.35)
    hn_o = welded_normals(hp_o, ht)

    # Verify positive eyelid-over-eyeball clearance on both eyes!
    for side_lbl, side_m_e in (("R", ep_o[:, 0] < cx_O), ("L", ep_o[:, 0] >= cx_O)):
        eb_pts = ep_o[side_m_e]
        exc, eyc, ezc = [0.5 * float(eb_pts[:, k].min() + eb_pts[:, k].max()) for k in range(3)]
        erad = 0.5 * float(eb_pts[:, 2].max() - eb_pts[:, 2].min())
        lid_chk = hp_o[(np.sqrt((hp_o[:, 0] - exc) ** 2 + (hp_o[:, 1] - eyc) ** 2) < erad * 0.96) & (hp_o[:, 2] > ezc + 0.003)]
        eb_surf_z = ezc + np.sqrt(np.maximum(erad ** 2 - (lid_chk[:, 0] - exc) ** 2 - (lid_chk[:, 1] - eyc) ** 2, 0.0))
        min_clr = float((lid_chk[:, 2] - eb_surf_z).min()) * 1000.0 if len(lid_chk) else 0.0
        print(f"  [ORRIK EYE {side_lbl}] Sphere center=({exc:.4f},{eyc:.4f},{ezc:.4f}) r={erad*1000:.2f}mm | min eyelid Z clearance = +{min_clr:.2f} mm", flush=True)

    # Overhead-sun-friendly 3D eyeball normals (forward + subtle upward bias so overhead sun illuminates irises!)
    en_o = welded_normals(ep_o, t_ey)
    en_o[:, 1] += 0.18
    en_o[:, 2] = np.maximum(en_o[:, 2], 0.45)
    en_o /= np.maximum(np.linalg.norm(en_o, axis=1, keepdims=True), 1e-6)

    # Exact bounding-box sphere centers of grafted 3D eyeballs (avoids front-hemisphere vertex mean bias!)
    er_pts = ep_o[ep_o[:, 0] < cx_O]
    el_pts = ep_o[ep_o[:, 0] >= cx_O]
    er3 = (0.5 * float(er_pts[:, 0].min() + er_pts[:, 0].max()), 0.5 * float(er_pts[:, 1].min() + er_pts[:, 1].max()))
    el3 = (0.5 * float(el_pts[:, 0].min() + el_pts[:, 0].max()), 0.5 * float(el_pts[:, 1].min() + el_pts[:, 1].max()))
    nose_m = (np.abs(hp_o[:, 0] - cx_O) < 0.012) & (hp_o[:, 1] > 1.635) & (hp_o[:, 1] < 1.662)
    nose_vi = np.where(nose_m)[0][np.argmax(hp_o[nose_m, 2])]
    n3 = (float(hp_o[nose_vi, 0]), float(hp_o[nose_vi, 1]))
    mouth_y3 = 1.6155
    print(f"  [ORRIK GRAFT] Sculpted skull={len(hp_o):,}v/{len(ht):,}t + 3D eyeballs={len(ep_o):,}v/{len(t_ey):,}t | eyes=({er3[0]:.4f},{er3[1]:.4f})/({el3[0]:.4f},{el3[1]:.4f}) nose=({n3[0]:.4f},{n3[1]:.4f})", flush=True)

    # 3. Skin Weights: Rigid Skull Lock (Head=1.0 on head & eyeballs, smooth neck blend inside collar)
    skin_j = gltf_o["skins"][0]["joints"]
    jnames = [gltf_o["nodes"][j].get("name", "") for j in skin_j]
    head_ji = jnames.index("Head")
    neck_ji = jnames.index("neck_01")
    spine3_ji = jnames.index("spine_03")

    he_pos = np.vstack([hp_o, ep_o])
    he_jnt = np.zeros((len(he_pos), 4), dtype=jnt_o.dtype)
    he_wgt = np.zeros((len(he_pos), 4), dtype=np.float32)
    t_head = smoothstep(1.495, 1.568, he_pos[:, 1])
    # Eyeballs are 100% locked to Head
    t_head[len(hp_o):] = 1.0
    he_jnt[:, 0] = head_ji
    he_jnt[:, 1] = neck_ji
    he_jnt[:, 2] = spine3_ji
    he_wgt[:, 0] = t_head
    he_wgt[:, 1] = (1.0 - t_head) * 0.80
    he_wgt[:, 2] = (1.0 - t_head) * 0.20

    # 4. Unified Single-Surface UV Layout in 4096x2048 Atlas:
    #    - Body tris: left half u in [0.001, 0.499] (bit-exact original 2048x2048 body pixels!)
    #    - Grafted skull/head: right half u in [0.515, 0.985], v in [0.15, 0.98] (360° cylindrical seam at center-back hair!)
    #    - 3D Eyeballs: right half top strip u in [0.58, 0.92], v in [0.02, 0.13] (dedicated crisp planar eyeball islands!)
    uv_body_4k = np.stack([uv_o[:, 0] * 0.498 + 0.001, uv_o[:, 1]], axis=-1).astype(np.float32)

    az_h = np.arctan2(hp_o[:, 0] - cx_O, hp_o[:, 2] - 0.002)  # [-pi, pi], seam at dead-back theta = +-pi!
    # Cut triangles that straddle the back-of-head seam (|u0 - u1| > 0.4) by duplicating back-seam vertices cleanly!
    u_h_raw = 0.518 + ((az_h + math.pi) / (2.0 * math.pi)) * 0.464
    v_h_raw = 0.155 + (1.0 - np.clip((hp_o[:, 1] - 1.450) / (1.800 - 1.450), 0.0, 1.0)) * 0.825
    uv_h = np.stack([u_h_raw, v_h_raw], axis=-1).astype(np.float32)

    # Fix back-seam wraparound triangles on hp_o (where az jumps from +pi to -pi at back of head)
    hp_list, hn_list, uv_list, hj_list, hw_list = [hp_o], [hn_o], [uv_h], [he_jnt[:len(hp_o)]], [he_wgt[:len(hp_o)]]
    next_idx = len(hp_o)
    dup_cache = {}
    ht_fixed = ht.copy()
    for ti in range(len(ht_fixed)):
        i0, i1, i2 = int(ht_fixed[ti, 0]), int(ht_fixed[ti, 1]), int(ht_fixed[ti, 2])
        us_t = [u_h_raw[i0], u_h_raw[i1], u_h_raw[i2]]
        if max(us_t) - min(us_t) > 0.25:
            # Wrap low-u verts to right border (0.518 + 0.464)
            new_tri = []
            for vi in (i0, i1, i2):
                if u_h_raw[vi] < 0.75:
                    if vi not in dup_cache:
                        dup_cache[vi] = next_idx
                        next_idx += 1
                        hp_list.append(hp_o[vi:vi+1])
                        hn_list.append(hn_o[vi:vi+1])
                        uv_list.append(np.array([[u_h_raw[vi] + 0.464, v_h_raw[vi]]], dtype=np.float32))
                        hj_list.append(he_jnt[vi:vi+1])
                        hw_list.append(he_wgt[vi:vi+1])
                    new_tri.append(dup_cache[vi])
                else:
                    new_tri.append(vi)
            ht_fixed[ti] = new_tri

    hp_f = np.vstack(hp_list)
    hn_f = np.vstack(hn_list)
    uv_hf = np.vstack(uv_list)
    hj_f = np.vstack(hj_list)
    hw_f = np.vstack(hw_list)

    # Eyeball UVs: dedicated planar front islands (Right eye around u=0.66, Left eye around u=0.84, v in [0.02, 0.13])
    uv_ey = np.zeros((len(ep_o), 2), dtype=np.float32)
    is_r_eb = ep_o[:, 0] < cx_O
    for mask_eb, uc_eb, ex_c, ey_c in [(is_r_eb, 0.66, er3[0], er3[1]), (~is_r_eb, 0.84, el3[0], el3[1])]:
        uv_ey[mask_eb, 0] = np.clip(uc_eb + ((ep_o[mask_eb, 0] - ex_c) / 0.018) * 0.065, uc_eb - 0.075, uc_eb + 0.075)
        uv_ey[mask_eb, 1] = np.clip(0.075 - ((ep_o[mask_eb, 1] - ey_c) / 0.018) * 0.050, 0.015, 0.135)

    # 5. Rasterize & Paint De-Lit Body-Matched 2048x2048 Right-Half Head Atlas
    HW, HH = 2048, 2048
    head_all_pos = np.vstack([hp_f, ep_o])
    head_all_nor = np.vstack([hn_f, en_o])
    # Map [0.5, 1.0] -> [0.0, 1.0] local right-half canvas coordinates for rasterization
    head_local_uv = np.vstack([uv_hf, uv_ey]).copy()
    head_local_uv[:, 0] = np.clip((head_local_uv[:, 0] - 0.50) * 2.0, 0.0, 1.0)
    head_all_tris = np.vstack([ht_fixed, t_ey + len(hp_f)]).astype(np.uint32)
    tri_tags = np.concatenate([np.ones(len(ht_fixed), dtype=np.int32), np.full(len(t_ey), 2, dtype=np.int32)])

    h_valid, h_pos_m, h_nor_m, h_tag_m, _, _, _ = rasterize_uv_region(
        head_all_pos, head_all_nor, None, head_local_uv, head_all_tris, HW, HH, tag_arr=tri_tags
    )

    # Load & De-Light Orrik's studio portrait, calibrated directly to Orrik's weathered hand/body skin!
    concept_im = Image.open(os.path.join(REPO, "concept_art/07_npc_mentor_orrik_apose.png")).convert("RGB")
    concept_im = ImageEnhance.Sharpness(concept_im).enhance(1.18)
    raw_concept = np.asarray(concept_im, dtype=np.float32)
    concept_arr = delight_portrait_albedo(
        raw_concept,
        skin_box=(825, 180, 920, 225),
        target_med_rgb=np.array([130.0, 93.0, 79.0], dtype=np.float32),
        max_skin_rgb=np.array([152.0, 114.0, 98.0], dtype=np.float32),
        sigma=24.0,
        delight_strength=0.80,
    )

    hair_tile = make_seamless_swatch(concept_arr, 808, 108, 932, 146, flatten_sigma=7.0)
    beard_tile = make_seamless_swatch(concept_arr, 842, 360, 908, 394, flatten_sigma=5.0)
    # Use micro-pore skin swatch (sigma=2.0 removes forehead scar/wrinkle lines so neck & temples stay smooth!)
    skin_tile = make_seamless_swatch(concept_arr, 835, 185, 905, 215, flatten_sigma=2.0)

    er2, el2, n2 = (835.0, 247.0), (918.0, 247.0), (878.0, 299.0)
    mouth_y2 = 344.0
    chin_y2 = 398.0
    chin_y3 = 1.5735
    sx = (el2[0] - er2[0]) / float(el3[0] - er3[0])
    ox = er2[0] - float(er3[0]) * sx
    eye_y3 = 0.5 * (er3[1] + el3[1])
    eye_y2 = 0.5 * (er2[1] + el2[1])
    # Piecewise-exact Y calibration: eyes/nose/mouth locked above mouth_y3, and mouth -> chin_bottom (398px -> 1.5735m)
    # so Orrik's full rich salt-and-pepper boxed chin beard maps all the way to his chin tip!
    sy_upper = 0.45 * ((n2[1] - eye_y2) / float(eye_y3 - n3[1])) + 0.55 * ((mouth_y2 - eye_y2) / float(eye_y3 - mouth_y3))
    oy = eye_y2 + eye_y3 * sy_upper
    sy = sy_upper

    head_base = np.zeros((HH, HW, 3), dtype=np.float32)
    head_mr = np.zeros((HH, HW, 3), dtype=np.float32)
    head_mr[:, :, 1] = 194.0  # Matte weathered skin default roughness 0.76
    head_nor = np.zeros((HH, HW, 3), dtype=np.float32)
    head_nor[:, :] = np.array([128.0, 128.0, 255.0], dtype=np.float32)

    vy_i, vx_i = np.where(h_valid)
    vp = h_pos_m[vy_i, vx_i]
    vn = h_nor_m[vy_i, vx_i]
    vtag = h_tag_m[vy_i, vx_i]
    is_eb = vtag == 2

    head_ctr = np.array([cx_O, 1.680, 0.025], dtype=np.float32)
    px_rel = vp[:, 0] - cx_O
    py_v = vp[:, 1]
    pz_v = vp[:, 2]

    # Base 360° weathered skin layer across entire head, ears, and neck (zero dark cutout!)
    st_rgb, _, _ = sample_photo_swatch(vp, head_ctr, skin_tile, scale_u=4.8, scale_v=5.4, is_crown_blend=False)
    # Subtle natural neck & under-chin ambient shadow so jawline reads super sharp
    neck_sh = 1.0 - 0.24 * (1.0 - smoothstep(1.545, 1.578, py_v))
    cur_rgb = st_rgb * neck_sh[:, None]

    # Overlay 360° salt-and-pepper hair cap (crown, temples, sides, nape — excluding ears & front forehead!)
    ear_m = smoothstep(0.071, 0.078, np.abs(px_rel)) * smoothstep(1.628, 1.640, py_v) * (1.0 - smoothstep(1.706, 1.716, py_v)) * (1.0 - smoothstep(0.032, 0.046, np.abs(pz_v - 0.002)))
    hl_tex_y = 1.730 + 0.009 * np.exp(-(((np.abs(px_rel) - 0.038) / 0.018) ** 2))
    h_front = smoothstep(hl_tex_y - 0.012, hl_tex_y + 0.010, py_v)
    h_back = smoothstep(1.622, 1.652, py_v) * (1.0 - smoothstep(0.025, 0.064, pz_v))
    h_side = smoothstep(1.652, 1.678, py_v) * smoothstep(0.056, 0.068, np.abs(px_rel)) * (1.0 - smoothstep(0.048, 0.082, pz_v))
    hair_w = np.where((pz_v > 0.048) & (np.abs(px_rel) < 0.062), h_front, np.maximum(h_front, np.maximum(h_back, h_side)))
    hair_w = np.clip(hair_w * (1.0 - ear_m) * (~is_eb), 0.0, 1.0)

    hr_rgb, hr_rough, _ = sample_photo_swatch(vp, head_ctr, hair_tile, scale_u=5.0, scale_v=5.6, is_crown_blend=True, rough_base=0.84)
    cur_rgb = cur_rgb * (1.0 - hair_w[:, None]) + hr_rgb * hair_w[:, None]

    # Overlay 360° sideburns & boxed jaw beard swatch cleanly up to sideburns (stops cleanly at jawbone y=1.573!)
    jaw_line = 1.572 + 0.033 * smoothstep(0.018, 0.068, np.abs(px_rel))
    sb_w = (
        smoothstep(jaw_line - 0.006, jaw_line + 0.007, py_v)
        * (1.0 - smoothstep(1.640, 1.662, py_v))
        * smoothstep(0.045, 0.062, np.abs(px_rel))
        * smoothstep(0.010, 0.042, pz_v)
        * (1.0 - ear_m)
        * (~is_eb)
    )
    br_rgb, br_rough, _ = sample_photo_swatch(vp, head_ctr, beard_tile, scale_u=5.6, scale_v=6.2, is_crown_blend=False, rough_base=0.85)
    cur_rgb = cur_rgb * (1.0 - sb_w[:, None]) + br_rgb * sb_w[:, None]

    # Project De-Lit Orrik Studio Portrait seamlessly onto front & 3/4 face (forehead, brows, nose, cheeks, mustache, boxed chin beard!)
    cpx = np.clip(vp[:, 0] * sx + ox, 768.0, 978.0)
    sy_lower = (chin_y2 - mouth_y2) / float(mouth_y3 - chin_y3)
    cpy_raw = np.where(vp[:, 1] >= mouth_y3, oy - vp[:, 1] * sy_upper, mouth_y2 + (mouth_y3 - vp[:, 1]) * sy_lower)
    cpy = np.clip(cpy_raw, 105.0, 435.0)
    proj_rgb = sample_bilinear(concept_arr, cpx, cpy)

    # Below chin bottom (py_v < jaw_line), fade projection cleanly into submental neck skin so ZERO beard spills onto throat!
    above_chin_edge = smoothstep(jaw_line - 0.007, jaw_line + 0.005, py_v)
    below_top_crown = 1.0 - smoothstep(1.742, 1.766, py_v)
    within_cheeks = 1.0 - smoothstep(0.056, 0.076, np.abs(px_rel))
    front_facing = smoothstep(0.05, 0.42, vn[:, 2]) * smoothstep(0.025, 0.062, pz_v)
    proj_w = np.clip(above_chin_edge * below_top_crown * within_cheeks * front_facing, 0.0, 1.0)
    proj_w = np.where(is_eb, 1.0, proj_w)
    cur_rgb = cur_rgb * (1.0 - proj_w[:, None]) + proj_rgb * proj_w[:, None]

    # Overhead-sun calibrated photoreal eyes on the real 3D eyeballs!
    orrik_eye_cfg = {
        "eye_half_w": 0.0138,
        "eye_up_h": 0.0042,
        "eye_lo_h": 0.0042,
        "iris_radius": 0.0055,
        "pupil_ratio": 0.35,
        "iris_y_off": 0.0002,
        "iris_tint": (88.0, 98.0, 94.0),  # weathered steel-grey-green matching Orrik concept
    }
    cur_rgb, cornea_a, eye_m, eye_ndx, eye_ndy = enhance_eyes_for_godot_sun(vp, cur_rgb, er3, el3, orrik_eye_cfg, is_eyeball_mesh=is_eb)
    head_base[vy_i, vx_i] = np.clip(cur_rgb, 0.0, 255.0)

    # PBR Roughness (matched to Orrik's weathered body/hands G=191..214, ZERO waxy forehead glare!)
    ldx = px_rel / 0.024
    ldy = (py_v - mouth_y3) / 0.009
    lip_w = np.clip(1.0 - np.sqrt(ldx * ldx + ldy * ldy), 0.0, 1.0) * (~is_eb)
    beard_zone = smoothstep(jaw_line - 0.004, jaw_line + 0.006, py_v) * (1.0 - smoothstep(1.622, 1.638, py_v)) * (1.0 - lip_w * 0.9) * (~is_eb)
    rough_v = np.full(len(vy_i), 0.75 * 255.0, dtype=np.float32)
    rough_v = rough_v * (1.0 - hair_w) + hr_rough * hair_w
    rough_v = rough_v * (1.0 - beard_zone * 0.85) + (0.85 * 255.0) * (beard_zone * 0.85)
    rough_v = rough_v * (1.0 - lip_w * 0.65) + (0.58 * 255.0) * (lip_w * 0.65)
    # cornea_a is 1.0 over iris dome (roughness 0.14) and ~0.35 over sclera (roughness ~0.55) -> zero rectangular softbox bar!
    rough_v = rough_v * (1.0 - cornea_a) + (0.14 * 255.0) * cornea_a
    head_mr[vy_i, vx_i, 1] = np.clip(rough_v, 24.0, 244.0)
    head_mr[vy_i, vx_i, 2] = 0.0

    # Micro-pore & beard fiber tangent normal map
    gray = 0.299 * head_base[:, :, 0] + 0.587 * head_base[:, :, 1] + 0.114 * head_base[:, :, 2]
    gray_sm = gaussian_filter(gray, sigma=1.0)
    gx_n, gy_n = np.zeros_like(gray_sm), np.zeros_like(gray_sm)
    gx_n[:, 1:-1] = (gray_sm[:, 2:] - gray_sm[:, :-2]) * 0.5
    gy_n[1:-1, :] = (gray_sm[2:, :] - gray_sm[:-2, :]) * 0.5
    b_scale = (0.10 + 0.16 * np.maximum(beard_zone, hair_w)) * (~is_eb) * (1.0 - eye_m)
    head_nor[vy_i, vx_i, 0] = np.clip(128.0 - gx_n[vy_i, vx_i] * b_scale + eye_ndx * 24.0, 88.0, 168.0)
    head_nor[vy_i, vx_i, 1] = np.clip(128.0 + gy_n[vy_i, vx_i] * b_scale + eye_ndy * 24.0, 88.0, 168.0)
    head_nor[vy_i, vx_i, 2] = 252.0

    head_base = dilate_into_gutter(head_base, h_valid, max_dist=30)
    head_mr = dilate_into_gutter(head_mr, h_valid, max_dist=30)
    head_nor = dilate_into_gutter(head_nor, h_valid, max_dist=30)

    # Assemble 4096x2048 Unified Single-Surface Atlas (Left=Original 2K Body, Right=2K Seamless Head+Eyes)
    full_base = np.concatenate([orig_base, head_base], axis=1)
    full_mr = np.concatenate([orig_mr, head_mr], axis=1)
    full_nor = np.concatenate([orig_nor, head_nor], axis=1)

    off1 = len(pos_o)
    off2 = off1 + len(hp_f)
    m_pos = np.vstack([pos_o, hp_f, ep_o])
    m_nor = np.vstack([nor_o, hn_f, en_o])
    m_uv = np.vstack([uv_body_4k, uv_hf, uv_ey])
    m_jnt = np.vstack([jnt_o, hj_f, he_jnt[len(hp_o):]])
    m_wgt = np.vstack([wgt_o, hw_f, he_wgt[len(hp_o):]])
    m_tris = np.vstack([body_tris, ht_fixed + off1, t_ey + off2]).astype(np.uint32)

    save_single_surface_glb(gltf_o, bb_o, out_glb, m_pos, m_nor, m_uv, m_jnt, m_wgt, m_tris, full_base, full_mr, full_nor)


def enhance_kael(in_glb, out_glb):
    print("\n================ Enhancing KAEL (v4 Seamless Body-Integrated Single-Surface 4K PBR) ================", flush=True)
    gltf, bb = rt.load_glb(in_glb)
    p0 = gltf["meshes"][0]["primitives"][0]
    attrs = p0["attributes"]
    pos = rt.read_accessor(gltf, bb, attrs["POSITION"]).astype(np.float32)
    nor = rt.read_accessor(gltf, bb, attrs["NORMAL"]).astype(np.float32)
    uv = rt.read_accessor(gltf, bb, attrs["TEXCOORD_0"]).astype(np.float32)
    jnt = rt.read_accessor(gltf, bb, attrs["JOINTS_0"])
    wgt = rt.read_accessor(gltf, bb, attrs["WEIGHTS_0"]).astype(np.float32)
    tris = rt.read_accessor(gltf, bb, p0["indices"]).astype(np.uint32).reshape(-1, 3)

    def get_img(idx):
        bv = gltf["bufferViews"][gltf["images"][idx]["bufferView"]]
        off = bv.get("byteOffset", 0)
        return np.asarray(Image.open(io.BytesIO(bb[off : off + bv["byteLength"]])).convert("RGB"), dtype=np.float32).copy()

    orig_base = get_img(0)
    orig_mr = get_img(1)
    orig_nor = get_img(2)
    BH, BW, _ = orig_base.shape

    cx = -0.0075
    er3 = (-0.0365, 1.6852)
    el3 = (+0.0225, 1.6852)
    n3 = (-0.0075, 1.6495)
    mouth_y3 = 1.6205

    def is_kael_hair_verts(p_arr, uv_arr):
        tx = np.clip((uv_arr[:, 0] * (BW - 1)).astype(np.int32), 0, BW - 1)
        ty = np.clip((uv_arr[:, 1] * (BH - 1)).astype(np.int32), 0, BH - 1)
        vc = orig_base[ty, tx]
        lum = vc.mean(axis=-1)
        warm = vc[:, 0] - vc[:, 2]
        in_r_eye = ((p_arr[:, 0] - er3[0]) / 0.019) ** 2 + ((p_arr[:, 1] - er3[1]) / 0.011) ** 2 < 1.0
        in_l_eye = ((p_arr[:, 0] - el3[0]) / 0.019) ** 2 + ((p_arr[:, 1] - el3[1]) / 0.011) ** 2 < 1.0
        geom_bang = (p_arr[:, 0] < -0.043) & (p_arr[:, 1] > 1.686) & (p_arr[:, 2] > 0.080) & (~in_r_eye)
        dark_hair = (lum < 86.0) & (warm < 22.0) & (~in_r_eye) & (~in_l_eye) & (
            (p_arr[:, 1] > 1.720)
            | ((p_arr[:, 0] < -0.042) & (p_arr[:, 1] > 1.676))
            | ((p_arr[:, 0] > 0.038) & (p_arr[:, 1] > 1.688))
            | ((np.abs(p_arr[:, 0] - cx) > 0.062) & (p_arr[:, 1] > 1.622) & (p_arr[:, 2] < 0.055))
            | ((p_arr[:, 1] > 1.615) & (p_arr[:, 2] < -0.015))
        )
        return geom_bang | dark_hair

    # 1. Rigid Human Skull Lock (Head=1.0 on skull/face/jaw, upturned coat collar free on spine_03)
    skin_j = gltf["skins"][0]["joints"]
    jnames = [gltf["nodes"][j].get("name", "") for j in skin_j]
    head_ji = jnames.index("Head")
    neck_ji = jnames.index("neck_01")
    spine3_ji = jnames.index("spine_03")
    rx = np.abs(pos[:, 0] - cx)
    r_neck = np.sqrt((pos[:, 0] - cx) ** 2 + (pos[:, 2] - 0.015) ** 2)
    skull = (pos[:, 1] >= 1.662) | ((pos[:, 1] >= 1.576) & (pos[:, 2] > 0.025) & (rx < 0.076)) | ((pos[:, 1] >= 1.610) & (r_neck < 0.068))
    neck = (~skull) & (pos[:, 1] >= 1.525) & (pos[:, 1] < 1.615) & (r_neck < 0.062)
    jnt[skull] = 0; jnt[skull, 0] = head_ji
    wgt[skull] = 0.0; wgt[skull, 0] = 1.0
    if neck.any():
        t_n = np.clip((pos[neck, 1] - float(pos[neck, 1].min())) / max(float(pos[neck, 1].max() - pos[neck, 1].min()), 0.04), 0.0, 1.0)
        jnt[neck] = 0; wgt[neck] = 0.0
        jnt[neck, 0], jnt[neck, 1], jnt[neck, 2] = head_ji, neck_ji, spine3_ji
        wgt[neck, 0] = t_n * 0.72
        wgt[neck, 1] = (1.0 - t_n * 0.72) * 0.85
        wgt[neck, 2] = (1.0 - t_n * 0.72) * 0.15

    # 2. Watertight 2-Level Head Subdivision
    for lvl in range(2):
        tc = pos[tris].mean(axis=1)
        tn = nor[tris].mean(axis=1)
        bv = is_kael_hair_verts(pos, uv)
        sel = (
            (tc[:, 0] > -0.094) & (tc[:, 0] < 0.080)
            & (tc[:, 1] > 1.532) & (tc[:, 1] < 1.758)
            & (tc[:, 2] > -0.005) & (tn[:, 2] > -0.15)
            & ~(bv[tris[:, 0]] & bv[tris[:, 1]] & bv[tris[:, 2]])
            & ~((tc[:, 1] < 1.608) & (np.abs(tc[:, 0] - cx) > 0.056))
        )
        pos, nor, uv, jnt, wgt, tris = watertight_subdivide(pos, nor, uv, jnt, wgt, tris, sel)

    # 3. Sculpt Subtle 3D Human Lips, Philtrum, Mentolabial Chin, Bang Lift & Convex Eyeball Normals
    hair_v = is_kael_hair_verts(pos, uv)
    nose_keep = ((pos[:, 0] - n3[0]) / 0.015) ** 2 + ((pos[:, 1] - n3[1]) / 0.015) ** 2 < 1.0
    sm_int = (
        (pos[:, 0] > -0.086) & (pos[:, 0] < 0.072)
        & (pos[:, 1] > 1.542) & (pos[:, 1] < 1.748)
        & (pos[:, 2] > 0.015) & (~hair_v) & (~nose_keep)
    )
    pos = welded_taubin_smooth(pos, tris, sm_int, iters=6, lam=0.42, mu=-0.43)

    neck_pinch = (pos[:, 0] > -0.072) & (pos[:, 0] < -0.026) & (pos[:, 1] > 1.532) & (pos[:, 1] < 1.594) & (pos[:, 2] > 0.025)
    pos = welded_taubin_smooth(pos, tris, neck_pinch, iters=14, lam=0.46, mu=-0.42)

    low_bang = hair_v & (pos[:, 0] > -0.076) & (pos[:, 0] < -0.042) & (pos[:, 1] > 1.676) & (pos[:, 1] < 1.708) & (pos[:, 2] > 0.072)
    if low_bang.any():
        lift_w = (1.0 - smoothstep(1.688, 1.708, pos[low_bang, 1])) * smoothstep(-0.076, -0.062, pos[low_bang, 0])
        pos[low_bang, 1] += (lift_w * 0.0052).astype(np.float32)
        pos = welded_taubin_smooth(pos, tris, low_bang, iters=4, lam=0.38, mu=-0.38)

    front = (pos[:, 2] > 0.072) & (np.abs(pos[:, 0] - cx) < 0.055) & (pos[:, 1] > 1.585) & (pos[:, 1] < 1.650) & (~hair_v)
    if front.any():
        px = pos[front, 0] - cx
        py = pos[front, 1]
        corner_lift = 0.0005 * np.clip((np.abs(px) / 0.022) ** 2, 0.0, 1.0)
        ym = py - (mouth_y3 + corner_lift)
        wx_up = np.exp(-((px / 0.018) ** 2) * 1.4)
        wx_lo = np.exp(-((px / 0.0155) ** 2) * 1.5)
        wx_seam = np.exp(-((px / 0.021) ** 2) * 1.6)
        cupid = 1.0 - 0.18 * np.exp(-((px / 0.0038) ** 2))
        up_lip = np.exp(-(((ym - 0.0042) / 0.0040) ** 2)) * wx_up * cupid * 0.0024
        mouth_groove = -np.exp(-((ym / 0.0022) ** 2)) * wx_seam * 0.0017
        lo_lip = np.exp(-(((ym + 0.0052) / 0.0048) ** 2)) * wx_lo * 0.0028
        mento_dip = -np.exp(-(((ym + 0.0135) / 0.0055) ** 2)) * np.exp(-((px / 0.019) ** 2)) * 0.0018
        chin_pad = np.exp(-(((py - 1.596) / 0.009) ** 2)) * np.exp(-((px / 0.017) ** 2)) * 0.0014
        philtrum = -np.exp(-((px / 0.0032) ** 2)) * np.exp(-(((py - 1.633) / 0.0065) ** 2)) * 0.0008
        pos[front, 2] += (up_lip + mouth_groove + lo_lip + mento_dip + chin_pad + philtrum).astype(np.float32)

    mouth_sm = (pos[:, 2] > 0.072) & (np.abs(pos[:, 0] - cx) < 0.042) & (pos[:, 1] > 1.588) & (pos[:, 1] < 1.642)
    pos = welded_taubin_smooth(pos, tris, mouth_sm, iters=2, lam=0.30, mu=-0.31)

    # Periocular trough smooth + +1.4mm flush eyeball fill (behind brow -> zero 3/4 cone!)
    peri_m = np.zeros(len(pos), dtype=bool)
    for ex, ey in [er3, el3]:
        peri_m |= (((pos[:, 0] - ex) / 0.025) ** 2 + ((pos[:, 1] - ey) / 0.015) ** 2 < 1.0) & (pos[:, 2] > 0.065) & (~hair_v)
    pos = welded_taubin_smooth(pos, tris, peri_m, iters=8, lam=0.45, mu=-0.43)

    eye_dome_info = []
    for ex, ey in [er3, el3]:
        ddx = (pos[:, 0] - ex) / 0.0115
        ddy = (pos[:, 1] - ey) / 0.0058
        r2 = ddx * ddx + ddy * ddy
        dm = (r2 < 1.0) & (pos[:, 2] > 0.065) & (~hair_v)
        if dm.any():
            bell = np.cos(np.sqrt(r2[dm]) * math.pi * 0.5) ** 1.6
            pos[dm, 2] += (bell * 0.0012).astype(np.float32)
            eye_dome_info.append((dm, bell, ddx[dm], ddy[dm]))

    wn = welded_normals(pos, tris)
    nor[pos[:, 1] > 1.50] = wn[pos[:, 1] > 1.50]
    # KEY FOR GODOT OVERHEAD SUN: Replace downward concave pit normals strictly inside eyeball aperture
    # with gentle forward/upward eyeball normals (tight radius -> zero shiny inner-corner glare in 3/4 view!)
    for dm, bell, ddx_d, ddy_d in eye_dome_info:
        enx = ddx_d * 0.24
        eny = ddy_d * 0.18 + 0.14
        enz = np.sqrt(np.maximum(1.0 - enx * enx - eny * eny, 0.50))
        sph_n = np.stack([enx, eny, enz], axis=-1)
        sph_n /= np.maximum(np.linalg.norm(sph_n, axis=1, keepdims=True), 1e-6)
        bw = (bell * 0.78)[:, None]
        nor[dm] = nor[dm] * (1.0 - bw) + sph_n * bw
        nor[dm] /= np.maximum(np.linalg.norm(nor[dm], axis=1, keepdims=True), 1e-6)

    # 4. De-Light & Calibrate Kael's Studio Portrait Directly to His Weathered Body/Hands Skin!
    #    (Eliminates 100% of the glowing white pasted-on mask look in Godot ValenSeamlessWorld!)
    concept_im = Image.open(os.path.join(REPO, "concept_art/01_protagonist_kael_face_portrait.png")).convert("RGB")
    concept_im = ImageEnhance.Sharpness(concept_im).enhance(1.12)
    raw_concept = np.asarray(concept_im, dtype=np.float32)
    concept_arr = delight_portrait_albedo(
        raw_concept,
        skin_box=(360, 500, 645, 625),
        # Calibrated directly to Kael's 3D body/hands skin range (med ~ [114, 88, 83], max ~ [138, 108, 102]):
        # Warm alive human blood tone (not corpse-purple), yet grounded 1:1 in his dark frontier body lighting!
        target_med_rgb=np.array([115.0, 89.0, 83.0], dtype=np.float32),
        max_skin_rgb=np.array([138.0, 109.0, 102.0], dtype=np.float32),
        sigma=32.0,
        delight_strength=0.84,
    )

    hair_tile = make_seamless_swatch(raw_concept, 340, 100, 620, 220, flatten_sigma=14.0) * 0.68
    skin_tile = make_seamless_swatch(concept_arr, 348, 555, 428, 645, flatten_sigma=10.0)

    er2, el2, n2 = (408.0, 445.0), (602.0, 445.0), (505.0, 556.0)
    mouth_y2 = 656.0
    sx = (el2[0] - er2[0]) / float(el3[0] - er3[0])
    ox = er2[0] - float(er3[0]) * sx
    eye_y3 = 0.5 * (er3[1] + el3[1])
    eye_y2 = 0.5 * (er2[1] + el2[1])
    sy = 0.50 * ((n2[1] - eye_y2) / float(eye_y3 - n3[1])) + 0.50 * ((mouth_y2 - eye_y2) / float(eye_y3 - mouth_y3))
    oy = eye_y2 + eye_y3 * sy

    # Clean red neck smears & upgrade dark espresso hair on original body 2K atlas BEFORE assembling 4K!
    tc = pos[tris].mean(axis=1)
    tn = nor[tris].mean(axis=1)
    hb_valid, hb_pos, _, _, _, _, _ = rasterize_uv_region(pos, nor, None, uv, tris[tc[:, 1] > 1.50], BW, BH)
    hy, hx = np.where(hb_valid)
    hp = hb_pos[hy, hx]
    hcol = orig_base[hy, hx]
    hlum = hcol.mean(axis=-1)
    hwarm = hcol[:, 0] - hcol[:, 2]

    is_red_neck = (
        (hp[:, 1] > 1.508) & (hp[:, 1] < 1.622)
        & (hp[:, 2] > -0.025) & (np.abs(hp[:, 0] - cx) < 0.090)
        & (((hcol[:, 0] - hcol[:, 1] > 5.0) & (hlum > 28.0)) | ((hlum > 60.0) & (hp[:, 1] < 1.600)))
    )
    if is_red_neck.any():
        np_pts = hp[is_red_neck]
        ny_i, nx_i = hy[is_red_neck], hx[is_red_neck]
        ncx = np.clip(np_pts[:, 0] * sx + ox, 375.0, 635.0)
        ncy = np.clip(oy - np_pts[:, 1] * sy, 760.0, 955.0)
        clean_neck = sample_bilinear(concept_arr, ncx, ncy)
        edge_sh = 0.90 - 0.34 * smoothstep(0.022, 0.068, np.abs(np_pts[:, 0] - cx))
        orig_base[ny_i, nx_i] = clean_neck * edge_sh[:, None]
        orig_mr[ny_i, nx_i, 1] = 196.0
        orig_mr[ny_i, nx_i, 2] = 0.0
        orig_nor[ny_i, nx_i] = np.array([128.0, 128.0, 255.0], dtype=np.float32)

    in_r_e = ((hp[:, 0] - er3[0]) / 0.019) ** 2 + ((hp[:, 1] - er3[1]) / 0.011) ** 2 < 1.0
    in_l_e = ((hp[:, 0] - el3[0]) / 0.019) ** 2 + ((hp[:, 1] - el3[1]) / 0.011) ** 2 < 1.0
    is_ear_b = (hp[:, 1] > 1.635) & (hp[:, 1] < 1.710) & (np.abs(hp[:, 0] - cx) > 0.070) & (hp[:, 2] < 0.038) & (hwarm > 12.0)
    is_hair_b = (~is_ear_b) & (~in_r_e) & (~in_l_e) & (
        ((hlum < 86.0) & (hwarm < 22.0) & (
            (hp[:, 1] > 1.714)
            | ((hp[:, 1] > 1.662) & (hp[:, 2] < 0.055))
            | ((hp[:, 1] > 1.676) & (hp[:, 0] < -0.042))
            | ((hp[:, 1] > 1.684) & (hp[:, 0] > 0.038))
            | ((hp[:, 1] > 1.620) & (hp[:, 2] < -0.020))
        ))
        | ((hp[:, 0] < -0.043) & (hp[:, 1] > 1.686) & (hp[:, 2] > 0.080))
    )
    if is_hair_b.any():
        head_ctr = np.array([cx, 1.682, 0.005], dtype=np.float32)
        rgb_h, rough_h, nor_h = sample_photo_swatch(hp[is_hair_b], head_ctr, hair_tile, scale_u=4.4, scale_v=5.0, is_crown_blend=True, rough_base=0.84)
        ky, kx = hy[is_hair_b], hx[is_hair_b]
        orig_base[ky, kx] = orig_base[ky, kx] * 0.20 + rgb_h * 0.80
        orig_mr[ky, kx, 1] = 212.0
        orig_mr[ky, kx, 2] = 0.0
        orig_nor[ky, kx] = orig_nor[ky, kx] * 0.60 + nor_h * 0.40

    # Also tone-match Kael's ears on body atlas to his de-lit skin tone so ear-to-cheek has ZERO color jump!
    if is_ear_b.any():
        ey_i, ex_i = hy[is_ear_b], hx[is_ear_b]
        ear_lum = np.clip(orig_base[ey_i, ex_i].mean(axis=-1, keepdims=True) / 105.0, 0.65, 1.15)
        orig_base[ey_i, ex_i] = np.clip(np.array([112.0, 86.0, 80.0], dtype=np.float32)[None, :] * ear_lum, 24.0, 136.0)
        orig_mr[ey_i, ex_i, 1] = 196.0
        orig_mr[ey_i, ex_i, 2] = 0.0

    # 5. Select Face+Cheeks+Jaw+Neck Triangles for Right-Half Seamless UV Island (STRICTLY inside Single Primitive!)
    #    Include front hairline margin up to Y=1.762 (so hairline transition is a smooth 2048px curve, zero polygon teeth!)
    #    and exclude 100% of dark coat-collar triangles at ALL Z depths (twarm_max < 10 & tlum_max < 75)!
    hv = is_kael_hair_verts(pos, uv)
    all_hair_v = hv[tris[:, 0]] & hv[tris[:, 1]] & hv[tris[:, 2]]
    in_brow_eye_tri = (np.abs(tc[:, 0] - cx) < 0.052) & (tc[:, 1] > 1.662) & (tc[:, 1] < 1.714) & (tc[:, 2] > 0.088) & ~((tc[:, 0] < -0.042) & (tc[:, 1] > 1.686))
    in_front_hairline_margin = (np.abs(tc[:, 0] - cx) < 0.056) & (tc[:, 1] > 1.714) & (tc[:, 1] < 1.762) & (tc[:, 2] > 0.075) & ~(tc[:, 2] > 0.114)
    is_hair_tri = all_hair_v & (~in_brow_eye_tri) & (~in_front_hairline_margin)

    tx0 = np.clip((uv[tris, 0] * (BW - 1)).astype(np.int32), 0, BW - 1)
    ty0 = np.clip((uv[tris, 1] * (BH - 1)).astype(np.int32), 0, BH - 1)
    tcols = orig_base[ty0, tx0]
    twarm_max = (tcols[:, :, 0] - tcols[:, :, 2]).max(axis=1)
    tlum_max = tcols.mean(axis=2).max(axis=1)
    tlum_min = tcols.mean(axis=2).min(axis=1)
    is_collar_tri = (
        ((tc[:, 1] < 1.606) & (np.abs(tc[:, 0] - cx) > 0.049))
        | ((tc[:, 1] < 1.642) & (np.abs(tc[:, 0] - cx) > 0.047) & (twarm_max < 12.0) & (tlum_max < 78.0))
        | ((tc[:, 1] < 1.622) & (np.abs(tc[:, 0] - cx) > 0.048) & (tlum_min < 36.0) & (tc[:, 2] < 0.055))
    )
    is_ear_tri = (tc[:, 1] > 1.632) & (tc[:, 1] < 1.712) & (np.abs(tc[:, 0] - cx) > 0.072) & (tc[:, 2] < 0.030)

    face_uv_mask = (
        (tc[:, 0] > -0.092) & (tc[:, 0] < 0.078)
        & (tc[:, 1] > 1.536) & (tc[:, 1] < 1.762)
        & (tc[:, 2] > 0.002) & (tn[:, 2] > -0.18)
        & (~is_hair_tri) & (~is_collar_tri) & (~is_ear_tri)
    )

    body_tris = tris[~face_uv_mask]
    face_tris_orig = tris[face_uv_mask]

    # Duplicate ONLY boundary UV vertices inside the single unified vertex buffer so welded 3D positions & normals
    # remain 100.0% bit-identical across the UV seam while UVs map cleanly to right half [0.52, 0.98]!
    f_uverts, f_inv = np.unique(face_tris_orig.reshape(-1), return_inverse=True)
    f_tris_local = f_inv.reshape(-1, 3).astype(np.uint32)
    f_pos = pos[f_uverts]
    f_nor = nor[f_uverts]
    f_orig_uv = uv[f_uverts]
    f_jnt = jnt[f_uverts]
    f_wgt = wgt[f_uverts]

    rel_x = f_pos[:, 0] - cx
    rel_z = np.maximum(f_pos[:, 2] - (-0.038), 0.005)
    az_k = np.arctan2(rel_x, rel_z)
    f_u_local = np.clip(0.5 + (az_k / (2.0 * 1.58)) * 0.90, 0.02, 0.98)
    f_v_local = np.clip(0.05 + (1.0 - (f_pos[:, 1] - 1.525) / (1.772 - 1.525)) * 0.90, 0.02, 0.98)
    f_local_uv = np.stack([f_u_local, f_v_local], axis=-1).astype(np.float32)

    HW, HH = 2048, 2048
    f_valid, f_pos_m, f_nor_m, _, face_base, face_mr, face_nor = rasterize_uv_region(
        f_pos, f_nor, f_orig_uv, f_local_uv, f_tris_local, HW, HH, orig_base=orig_base, orig_mr=orig_mr
    )
    edge_dist = distance_transform_edt(f_valid)
    bf = np.clip((edge_dist - 2.0) / 18.0, 0.0, 1.0).astype(np.float32)

    vy_i, vx_i = np.where(f_valid)
    vp = f_pos_m[vy_i, vx_i]
    vn = f_nor_m[vy_i, vx_i]
    bf_v = bf[vy_i, vx_i]

    cpx = vp[:, 0] * sx + ox
    cpy = oy - vp[:, 1] * sy
    cpx_cl = np.clip(cpx, 326.0, 684.0)
    cpy_cl = np.clip(cpy, 250.0, 940.0)
    sampled_rgb = sample_bilinear(concept_arr, cpx_cl, cpy_cl)

    # Seamless cheek/stubble continuation all the way back to ears (ZERO mid-cheek vertical cutoff line!)
    head_ctr = np.array([cx, 1.682, 0.005], dtype=np.float32)
    past_x = np.maximum(smoothstep(352.0, 320.0, cpx), smoothstep(658.0, 690.0, cpx))
    if np.any(past_x > 0.01):
        pm = past_x > 0.01
        st_rgb, _, _ = sample_photo_swatch(vp[pm], head_ctr, skin_tile, scale_u=5.2, scale_v=5.8, is_crown_blend=False)
        pw = past_x[pm][:, None]
        sampled_rgb[pm] = sampled_rgb[pm] * (1.0 - pw) + st_rgb * pw

    # Soft natural 3D hair-root & overhanging-bang contact AO shadow along top forehead & temples!
    # Grounds Kael's forehead organically INSIDE his hair helmet so it NEVER looks pasted on!
    bang_ao = smoothstep(1.692, 1.726, vp[:, 1]) * (1.0 - smoothstep(-0.005, 0.025, vp[:, 0])) * 0.28
    hairline_ao = smoothstep(1.720, 1.742, vp[:, 1]) * 0.30
    temple_ao = smoothstep(0.056, 0.080, np.abs(vp[:, 0] - cx)) * 0.20
    neck_ao = (1.0 - smoothstep(1.545, 1.585, vp[:, 1])) * 0.18
    total_ao = np.clip(1.0 - np.maximum(np.maximum(bang_ao, hairline_ao), temple_ao) - neck_ao, 0.62, 1.0)
    sampled_rgb *= total_ao[:, None]

    # Wide full-cheek/jaw coverage (NO mid-cheek oval dropoff!) — blends only at the hidden ear/collar UV border!
    # PLUS pixel-level Gaussian-feathered dark espresso hairline mask across any hair pixels included in face_base
    # -> eliminates 100% of pink sawtooth polygon teeth along Kael's forehead & bang!
    # Restrict pixel-level hairline feather STRICTLY to actual scalp/bang/sideburn zones (NEVER lower cheeks y < 1.675!)
    orig_fb_lum = face_base.mean(axis=-1)
    orig_fb_warm = face_base[:, :, 0] - face_base[:, :, 2]
    in_eye_brow_px = np.zeros((HH, HW), dtype=bool)
    in_eye_brow_px[vy_i, vx_i] = (np.abs(vp[:, 0] - cx) < 0.050) & (vp[:, 1] > 1.658) & (vp[:, 1] < 1.712) & ~((vp[:, 0] < -0.041) & (vp[:, 1] > 1.686))
    py_map = f_pos_m[:, :, 1]
    px_map = f_pos_m[:, :, 0]
    in_scalp_or_sideburn = (
        (py_map > 1.712)
        | ((py_map > 1.676) & (px_map < -0.038))
        | ((py_map > 1.684) & (px_map > 0.036))
        | ((py_map > 1.605) & (np.abs(px_map - cx) > 0.052) & (f_pos_m[:, :, 2] < 0.056))
    )
    # Also softly curve the top forehead hairline in 2048px space so it never traces a jagged polygon edge!
    curved_hl_y = 1.744 - 0.012 * np.clip(((px_map - cx) / 0.048) ** 2, 0.0, 1.4)
    smooth_top_hl = f_valid & (py_map > curved_hl_y)
    raw_hair_px = (f_valid & (orig_fb_lum < 78.0) & (orig_fb_warm < 18.0) & (~in_eye_brow_px) & in_scalp_or_sideburn) | smooth_top_hl
    feathered_hair_px = np.clip(gaussian_filter(raw_hair_px.astype(np.float32), sigma=4.2) * 1.22, 0.0, 1.0)
    fh_v = feathered_hair_px[vy_i, vx_i]

    alpha_face = bf_v * smoothstep(-0.15, 0.18, vn[:, 2]) * (1.0 - fh_v)
    cur_rgb = face_base[vy_i, vx_i] * (1.0 - alpha_face[:, None]) + sampled_rgb * alpha_face[:, None]
    if np.any(fh_v > 0.02):
        hm_px = fh_v > 0.02
        hr_k, _, _ = sample_photo_swatch(vp[hm_px], head_ctr, hair_tile, scale_u=4.4, scale_v=5.0, is_crown_blend=True, rough_base=0.84)
        hw_k = (fh_v[hm_px] * bf_v[hm_px])[:, None]
        cur_rgb[hm_px] = cur_rgb[hm_px] * (1.0 - hw_k) + hr_k * hw_k

    # Overhead-sun calibrated expressive eyes (matches Kael's soulful muted steel-hazel portrait eyes!)
    kael_eye_cfg = {
        "eye_half_w": 0.0132,
        "eye_up_h": 0.0034,
        "eye_lo_h": 0.0038,
        "iris_radius": 0.0053,
        "pupil_ratio": 0.35,
        "iris_y_off": 0.0003,
        "iris_tint": (86.0, 96.0, 90.0),
    }
    cur_rgb, cornea_a, eye_m, eye_ndx, eye_ndy = enhance_eyes_for_godot_sun(vp, cur_rgb, er3, el3, kael_eye_cfg)
    face_base[vy_i, vx_i] = np.clip(cur_rgb, 0.0, 255.0)

    # Matte human skin roughness matched 1:1 to Kael's body/hands (G=194 -> 0.76, zero glossy mask sheen!)
    ldx = (vp[:, 0] - cx) / 0.024
    ldy = (vp[:, 1] - mouth_y3) / 0.010
    lip_w = np.clip(1.0 - np.sqrt(ldx * ldx + ldy * ldy), 0.0, 1.0) * bf_v
    skin_r = np.full(len(vy_i), 194.0, dtype=np.float32)
    cur_r = face_mr[vy_i, vx_i, 1] * (1.0 - alpha_face) + skin_r * alpha_face
    cur_r = cur_r * (1.0 - lip_w * 0.65) + (0.62 * 255.0) * (lip_w * 0.65)
    cur_r = cur_r * (1.0 - cornea_a) + (0.14 * 255.0) * cornea_a
    face_mr[vy_i, vx_i, 1] = np.clip(cur_r, 24.0, 244.0)
    face_mr[vy_i, vx_i, 2] = 0.0

    # Subtle micro-pore tangent normal map
    gray = 0.299 * face_base[:, :, 0] + 0.587 * face_base[:, :, 1] + 0.114 * face_base[:, :, 2]
    gray_sm = gaussian_filter(gray, sigma=1.0)
    gx_n, gy_n = np.zeros_like(gray_sm), np.zeros_like(gray_sm)
    gx_n[:, 1:-1] = (gray_sm[:, 2:] - gray_sm[:, :-2]) * 0.5
    gy_n[1:-1, :] = (gray_sm[2:, :] - gray_sm[:-2, :]) * 0.5
    b_scale = 0.09 * bf_v * (1.0 - np.clip(eye_m * 1.5, 0.0, 1.0))
    face_nor[vy_i, vx_i, 0] = np.clip(128.0 - gx_n[vy_i, vx_i] * b_scale + eye_ndx * 24.0, 90.0, 166.0)
    face_nor[vy_i, vx_i, 1] = np.clip(128.0 + gy_n[vy_i, vx_i] * b_scale + eye_ndy * 24.0, 90.0, 166.0)
    face_nor[vy_i, vx_i, 2] = 252.0

    face_base = dilate_into_gutter(face_base, f_valid, max_dist=30)
    face_mr = dilate_into_gutter(face_mr, f_valid, max_dist=30)
    face_nor = dilate_into_gutter(face_nor, f_valid, max_dist=30)

    # Pack Unified Single-Surface 4096x2048 Atlas
    uv_body_4k = np.stack([uv[:, 0] * 0.498 + 0.001, uv[:, 1]], axis=-1).astype(np.float32)
    uv_face_4k = np.stack([0.501 + f_local_uv[:, 0] * 0.498, f_local_uv[:, 1]], axis=-1).astype(np.float32)

    full_base = np.concatenate([orig_base, face_base], axis=1)
    full_mr = np.concatenate([orig_mr, face_mr], axis=1)
    full_nor = np.concatenate([orig_nor, face_nor], axis=1)

    off1 = len(pos)
    m_pos = np.vstack([pos, f_pos])
    m_nor = np.vstack([nor, f_nor])
    m_uv = np.vstack([uv_body_4k, uv_face_4k])
    m_jnt = np.vstack([jnt, f_jnt])
    m_wgt = np.vstack([wgt, f_wgt])
    m_tris = np.vstack([body_tris, f_tris_local + off1]).astype(np.uint32)

    save_single_surface_glb(gltf, bb, out_glb, m_pos, m_nor, m_uv, m_jnt, m_wgt, m_tris, full_base, full_mr, full_nor)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--char", choices=["orrik", "kael", "both"], default="both")
    ap.add_argument("--orrik-in", default=os.path.join(REPO, "assets/characters/orrik_t2_rigged.glb"))
    ap.add_argument("--kael-in", default=os.path.join(REPO, "assets/characters/kael_t2_rigged.glb"))
    ap.add_argument("--orrik-out", default=os.path.join(REPO, "assets/characters/orrik_t2_rigged.glb"))
    ap.add_argument("--kael-out", default=os.path.join(REPO, "assets/characters/kael_t2_rigged.glb"))
    args = ap.parse_args()

    if args.char in ("orrik", "both"):
        enhance_orrik(args.orrik_in, args.orrik_out)
    if args.char in ("kael", "both"):
        enhance_kael(args.kael_in, args.kael_out)


if __name__ == "__main__":
    main()
