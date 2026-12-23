"""
Projective 2K Full-PBR Texturer + Clean Quadric Decimator + UAL/Mixamo Auto-Rigger for Sera.
Takes the ultra-high-res Hunyuan3D-2 3D sculpt (sera_hy3d2_shape.glb) + crisp 1752x2336 studio A-pose
(sera_clean_v2.png) and produces:
  1. Clean 95K-tri manifold mesh with Front/Back non-overlapping UV atlas
  2. Pixel-locked 2K BaseColor PNG (EDT-dilated foreground -> zero grey studio halos,
     anatomical dark-brown hair on back of head, continuous quilted leather cuirass on back)
  3. Material-classified 2K MetallicRoughness PNG (metallic brushed-iron pauldron & buckles,
     satin oiled leather cuirass/boots, matte plaid highland wool shawl & skin)
  4. Region-aware 2K Tangent-Space Normal PNG (crisp leather/armor relief, soft flattering face)
  5. Full UAL/Mixamo rigged GLB via tools/rig_trellis2.py -> assets/characters/sera_t2_rigged.glb
"""

import io
import json
import os
import subprocess
import sys
import numpy as np
import trimesh
import fast_simplification
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter, label, sobel

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW_SHAPE = os.path.join(REPO, "assets/characters/raw/sera_hy3d2_shape.glb")
PHOTO_PATH = os.environ.get("SERA_PHOTO_PATH", os.path.join(REPO, ".tmp/sera_clean_v2.png"))
TEX_GLB = os.path.join(REPO, "assets/characters/raw/sera_hy3d2_textured.glb")
FINAL_RIGGED = os.path.join(REPO, "assets/characters/sera_t2_rigged.glb")
DONOR_GLB = os.path.join(REPO, "assets/characters/human_male.glb")
RIG_SCRIPT = os.path.join(REPO, "tools/rig_trellis2.py")

sys.path.insert(0, os.path.join(REPO, "tools"))
import rig_trellis2 as rt


def segment_foreground(arr: np.ndarray) -> np.ndarray:
    """Cleanly segment Sera from the vignetted grey studio backdrop (excluding floor shadows)."""
    H, W, _ = arr.shape
    chroma = arr.max(axis=-1) - arr.min(axis=-1)
    edge_l = 0.5 * (arr[:, :24, :].mean(axis=(1, 2)) + arr[:, -24:, :].mean(axis=(1, 2)))
    lum = arr.mean(axis=-1)
    # Studio backdrop + subtle floor shadow are neutral grey (very low chroma)
    bg_cand = (chroma < 12.0) & (np.abs(lum - edge_l[:, None]) < 26.0)
    # Also exclude soft neutral-grey floor shadow in bottom 15% of image
    bottom_zone = np.zeros((H, W), dtype=bool)
    bottom_zone[int(H * 0.86):, :] = True
    bg_cand |= bottom_zone & (chroma < 14.0) & (lum > 72.0) & (lum < 140.0)

    lbl, _ = label(bg_cand)
    border_labels = (
        set(np.unique(lbl[0, :]))
        | set(np.unique(lbl[-1, :]))
        | set(np.unique(lbl[:, 0]))
        | set(np.unique(lbl[:, -1]))
    )
    border_labels.discard(0)
    bg = np.isin(lbl, list(border_labels))
    fg = ~bg
    # Keep only the largest connected foreground component (Sera herself)
    flbl, ncomp = label(fg)
    if ncomp > 1:
        counts = np.bincount(flbl.ravel())
        counts[0] = 0
        fg = flbl == counts.argmax()
    return fg


def optimize_projection(pos: np.ndarray, fg: np.ndarray):
    """Exact anatomical landmark lock: forehead/eye symmetry center -> 3D nose tip, crown -> boot soles!"""
    H, W = fg.shape
    ys, xs = np.where(fg)
    iy0, iy1 = int(ys.min()), int(ys.max())
    mn, mx = pos.min(axis=0), pos.max(axis=0)
    mh = float(mx[1] - mn[1])

    # Use ONLY forehead-to-eye band (top 2.5%..7.5% of FG, ABOVE the asymmetric braid!) for exact nose X symmetry!
    forehead_fg = fg[iy0 + int(0.025 * (iy1 - iy0)) : iy0 + int(0.075 * (iy1 - iy0)), :]
    _, hxs = np.where(forehead_fg)
    photo_head_cx = 0.5 * (float(np.percentile(hxs, 4)) + float(np.percentile(hxs, 96)))

    # 3D mesh nose tip (max Z vertex in face band, top 4.5%..9.5% from crown)
    face_v = pos[(pos[:, 1] > mx[1] - 0.095 * mh) & (pos[:, 1] < mx[1] - 0.045 * mh) & (pos[:, 2] > 0.05)]
    nose_pt = face_v[np.argmax(face_v[:, 2])]

    # Exact uniform orthographic height scale + dead-center nose X + +10px onto exact nose tip
    sy = float(iy1 - iy0) / mh
    sx = sy
    ox = photo_head_cx - float(nose_pt[0]) * sx
    oy = float(iy1) + float(mn[1]) * sy + 10.0

    px = np.clip((pos[:, 0] * sx + ox).astype(np.int32), 0, W - 1)
    py = np.clip((oy - pos[:, 1] * sy).astype(np.int32), 0, H - 1)
    in_rate = fg[py, px].mean()
    print(f"  [ALIGN] Exact Landmark Lock: head_cx={photo_head_cx:.1f}, nose={nose_pt.round(4)}, sx={sx:.2f}, sy={sy:.2f}, ox={ox:.1f}, oy={oy:.1f}, in_fg={in_rate*100:.2f}%")
    return sx, sy, ox, oy


def build_front_and_back_images(arr: np.ndarray, fg: np.ndarray):
    """
    Build two studio-grade RGB images (H, W, 3) with zero background bleed:
      - front_img: EDT-dilated crisp front studio portrait
      - back_img: anatomically accurate back view (rich gathered dark hair on back of head,
                  continuous quilted brown lamellar cuirass on back, tartan shawl, steel pauldron)
    """
    H, W, _ = arr.shape
    # EDT nearest-foreground dilation -> eliminates 100% of grey backdrop halo at silhouette edges!
    _, nearest_idx = distance_transform_edt(~fg, return_indices=True)
    front = arr[nearest_idx[0], nearest_idx[1]].copy()

    # Start back view from front (sleeves, boots, trousers, shawl, pauldron, scabbard wrap identically!)
    back = front.copy()

    ys, xs = np.where(fg)
    y0, y1 = int(ys.min()), int(ys.max())
    x0, x1 = int(xs.min()), int(xs.max())
    h_fg = float(y1 - y0)
    cx = int(0.5 * (x0 + x1))

    # 1. HEAD BACK (replace face on back of head with Sera's real rich dark-brown gathered hair!)
    # Sample Sera's authentic hair colors from crown of head (top 3.5% of figure)
    crown_y0, crown_y1 = y0 + int(0.005 * h_fg), y0 + int(0.045 * h_fg)
    crown_patch = arr[crown_y0:crown_y1, cx - 120:cx + 120]
    crown_mask = fg[crown_y0:crown_y1, cx - 120:cx + 120]
    hair_samples = crown_patch[crown_mask]
    hair_mean = np.median(hair_samples, axis=0) if len(hair_samples) > 50 else np.array([56.0, 40.0, 32.0])
    print(f"  [HAIR] Sampled Sera real dark hair RGB: {hair_mean.round(1)}")

    # Build rich directional gathered-hair strand texture covering head & nape (y_norm 0.00 .. 0.165 from top)
    head_y_end = y0 + int(0.168 * h_fg)
    head_x0, head_x1 = max(0, cx - int(0.14 * h_fg)), min(W, cx + int(0.14 * h_fg))
    hh = head_y_end - y0
    hw = head_x1 - head_x0
    yy, xx = np.mgrid[0:hh, 0:hw].astype(np.float32)
    nx = (xx / max(hw - 1, 1)) * 2.0 - 1.0  # -1..+1 across head width
    ny = yy / max(hh - 1, 1)                # 0 (crown) .. 1 (nape)
    # Realistic hair strand shading: subtle horizontal wrap waves + crown sheen + darker nape AO
    strands = (
        0.5 * np.sin(xx * 0.42 + np.sin(yy * 0.04) * 3.2)
        + 0.3 * np.sin(xx * 0.95 - yy * 0.03)
        + 0.2 * np.cos(xx * 1.85 + yy * 0.06)
    )
    # Subtle soft sheen band across upper back of head + darker shadow toward neck & sides
    crown_sheen = np.exp(-((ny - 0.30) ** 2) / 0.05) * 0.24 * (1.0 - 0.5 * nx ** 2)
    side_shade = 0.72 + 0.28 * np.clip(1.0 - (nx ** 2) * 0.65, 0.0, 1.0)
    nape_shade = 1.0 - 0.30 * np.clip((ny - 0.68) / 0.32, 0.0, 1.0)
    hair_rgb = np.zeros((hh, hw, 3), dtype=np.float32)
    for c in range(3):
        base_c = hair_mean[c] * (0.92 + 0.16 * strands) * side_shade * nape_shade
        hair_rgb[..., c] = np.clip(base_c + crown_sheen * (hair_mean[c] + 35.0), 12.0, 235.0)

    # Blend hair cleanly over face/head region on the BACK view (leaving shawl/shoulders intact below!)
    # Smooth feathered transition at bottom of head (nape -> shawl collar)
    blend = np.ones((hh, hw), dtype=np.float32)
    # Feather out at bottom 18% of head box (neck/collar join)
    fade_bot = np.clip((0.96 - ny) / 0.16, 0.0, 1.0)
    # Keep ears/outer sides slightly blended, full 100% over face center
    fade_x = np.clip((1.0 - np.abs(nx)) / 0.22, 0.0, 1.0)
    # Also only replace skin/face pixels + hair pixels inside head region (don't overwrite tartan shawl at bottom corners!)
    sub_back = back[y0:head_y_end, head_x0:head_x1]
    is_skin_or_face = (ny < 0.82) | ((sub_back[..., 0] > sub_back[..., 2] + 15.0) & (sub_back[..., 0] > 95.0))
    alpha = gaussian_filter((blend * fade_bot * fade_x * is_skin_or_face).astype(np.float32), sigma=3.5)
    back[y0:head_y_end, head_x0:head_x1] = (
        sub_back * (1.0 - alpha[..., None]) + hair_rgb * alpha[..., None]
    )

    # 2. UPPER TORSO BACK: Blend out the hanging front braid on her right chest (viewer's left)
    #    on the BACK view by mirroring the clean tartan shawl & leather smoothly across the upper chest!
    #    And blend out the front center vertical buckle placket on the back cuirass!
    c_y0, c_y1 = y0 + int(0.24 * h_fg), y0 + int(0.47 * h_fg)
    placket_hw = int(0.032 * h_fg)
    # Replace center strip (cx - placket_hw .. cx + placket_hw) with clean quilted leather right beside it
    src_left = back[c_y0:c_y1, cx - 2 * placket_hw:cx - placket_hw].copy()
    src_right = back[c_y0:c_y1, cx + placket_hw:cx + 2 * placket_hw].copy()
    patch = np.concatenate([src_left[:, ::-1], src_right[:, ::-1]], axis=1)
    # Feathered horizontal blend
    px_w = patch.shape[1]
    mask_x = np.sin(np.linspace(0, np.pi, px_w))[None, :, None].astype(np.float32) ** 0.5
    back[c_y0:c_y1, cx - placket_hw:cx - placket_hw + px_w] = (
        back[c_y0:c_y1, cx - placket_hw:cx - placket_hw + px_w] * (1.0 - mask_x) + patch * mask_x
    )

    # Subtle ambient depth on back so lighting reads naturally 3D
    back = np.clip(back * 0.94, 0.0, 255.0)

    return front, back


def build_pbr_maps(atlas_rgb: np.ndarray, y_norm_grid: np.ndarray, x_half_grid: np.ndarray):
    """
    Build 2K MetallicRoughness (G=Roughness, B=Metallic) and region-aware Tangent-Space Normal PNGs!
    """
    arr = atlas_rgb.astype(np.float32) / 255.0
    r, g, b = arr[..., 0], arr[..., 1], arr[..., 2]
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    chroma = arr.max(axis=-1) - arr.min(axis=-1)

    # Default cloth/wool roughness
    rough = np.full(lum.shape, 0.86, dtype=np.float32)
    metal = np.zeros(lum.shape, dtype=np.float32)

    # 1. Brushed steel asymmetrical left shoulder pauldron ONLY (tight box so forearms/bracers stay matte leather/skin!)
    pauldron_zone = (x_half_grid > 0.56) & (x_half_grid < 0.78) & (y_norm_grid > 0.16) & (y_norm_grid < 0.30)
    steel_px = pauldron_zone & (chroma < 0.09) & (lum > 0.18)
    steel_px = gaussian_filter(steel_px.astype(np.float32), sigma=1.8)
    metal = np.maximum(metal, steel_px * 0.85)
    rough = rough * (1.0 - steel_px) + (0.36 + 0.10 * (1.0 - lum)) * steel_px

    # 2. Warm oiled leather (cuirass, bracers, belt, scabbard, boots: natural satin leather, low metallic!)
    leather_px = (y_norm_grid > 0.22) & ((r - b) > 0.07) & (r > g) & (lum < 0.46) & (steel_px < 0.3)
    leather_px = gaussian_filter(leather_px.astype(np.float32), sigma=1.5)
    rough = rough * (1.0 - leather_px) + (0.58 + 0.14 * (1.0 - lum)) * leather_px
    metal = np.maximum(metal, leather_px * 0.03)

    # 3. Brass/iron rivets & buckles ONLY on torso cuirass/belt (never on arms/hands!)
    glint_px = (x_half_grid > 0.34) & (x_half_grid < 0.66) & (y_norm_grid > 0.24) & (y_norm_grid < 0.54) & (lum > 0.55) & (chroma < 0.20) & (steel_px < 0.3)
    metal = np.maximum(metal, glint_px.astype(np.float32) * 0.68)
    rough = np.where(glint_px, 0.38, rough)

    # 4. Skin / face / hands: smooth natural non-metallic human skin (roughness 0.64)
    face_zone = (y_norm_grid < 0.19) & (x_half_grid > 0.32) & (x_half_grid < 0.68)
    skin_px = face_zone & ((r - b) > 0.06) & (lum > 0.28)
    skin_px = gaussian_filter(skin_px.astype(np.float32), sigma=2.5)
    rough = rough * (1.0 - skin_px) + 0.64 * skin_px
    metal = metal * (1.0 - skin_px)

    # Pack glTF 2.0 MetallicRoughness RGB (R=0, G=Roughness, B=Metallic)
    mr_rgb = np.zeros((*lum.shape, 3), dtype=np.uint8)
    mr_rgb[..., 1] = np.clip(rough * 255.0, 35, 248).astype(np.uint8)
    mr_rgb[..., 2] = np.clip(metal * 255.0, 0, 235).astype(np.uint8)
    buf_mr = io.BytesIO()
    Image.fromarray(mr_rgb, mode="RGB").save(buf_mr, format="PNG", optimize=True)

    # Synthesize region-aware Tangent-Space Normal map (crisp armor/leather relief, silky smooth face!)
    smooth_l = gaussian_filter(lum, sigma=0.75)
    strength_map = np.full(lum.shape, 0.95, dtype=np.float32) * (1.0 - 0.92 * skin_px)
    dx = sobel(smooth_l, axis=1) * strength_map
    dy = sobel(smooth_l, axis=0) * strength_map
    nz = np.ones_like(dx)
    inv_l = 1.0 / np.sqrt(dx * dx + dy * dy + nz * nz + 1e-8)
    nor_rgb = np.stack([(-dx * inv_l) * 0.5 + 0.5, (-dy * inv_l) * 0.5 + 0.5, (nz * inv_l) * 0.5 + 0.5], axis=-1)
    nor_u8 = np.clip(nor_rgb * 255.0, 0, 255).astype(np.uint8)
    buf_nor = io.BytesIO()
    Image.fromarray(nor_u8, mode="RGB").save(buf_nor, format="PNG", optimize=True)

    return buf_mr.getvalue(), buf_nor.getvalue()


def main():
    print("1. Loading & cleaning Sera Hunyuan3D-2 high-res sculpt...", flush=True)
    m = trimesh.load(RAW_SHAPE, force="mesh")
    good = m.area_faces > 1e-12
    v_clean = np.asarray(m.vertices, dtype=np.float32)
    f_clean = np.asarray(m.faces[good], dtype=np.int32)
    v_dec, f_dec = fast_simplification.simplify(v_clean, f_clean, target_count=160000)
    mesh = trimesh.Trimesh(vertices=v_dec, faces=f_dec, process=True)
    pos = np.asarray(mesh.vertices, dtype=np.float64)
    faces = np.asarray(mesh.faces, dtype=np.int32)

    # Gentle volume-preserving Taubin smoothing on head/face ONLY (removes marching-cubes ripples cleanly!)
    y_min_s, y_max_s = pos[:, 1].min(), pos[:, 1].max()
    head_v_mask = pos[:, 1] > (y_min_s + 0.81 * (y_max_s - y_min_s))
    e0 = np.concatenate([faces[:, 0], faces[:, 1], faces[:, 2]])
    e1 = np.concatenate([faces[:, 1], faces[:, 2], faces[:, 0]])
    for lam in (0.32, -0.33, 0.28, -0.29):
        acc = np.zeros_like(pos)
        cnt = np.zeros(len(pos), dtype=np.float64)
        np.add.at(acc, e0, pos[e1])
        np.add.at(cnt, e0, 1.0)
        avg = acc / np.maximum(cnt[:, None], 1.0)
        upd = head_v_mask & (cnt > 0)
        pos[upd] = pos[upd] + lam * (avg[upd] - pos[upd])

    print(f"   Clean high-res manifold Sera: {len(pos):,} verts, {len(faces):,} tris", flush=True)

    print("2. Segmenting studio portrait & locking orthographic silhouette...", flush=True)
    im = Image.open(PHOTO_PATH).convert("RGB")
    arr = np.asarray(im, dtype=np.float32)
    H, W, _ = arr.shape
    fg = segment_foreground(arr)
    sx, sy, ox, oy = optimize_projection(pos, fg)

    print("3. Synthesizing 2K Front+Back PBR Atlas (BaseColor, MetallicRoughness, Normal)...", flush=True)
    front_img, back_img = build_front_and_back_images(arr, fg)

    # Crop tight bounding box around Sera + 24px margin for maximum texel density in 2048x2048 atlas!
    ys, xs = np.where(fg)
    pad = 28
    cx0 = max(0, int(xs.min()) - pad)
    cx1 = min(W, int(xs.max()) + pad)
    cy0 = max(0, int(ys.min()) - pad)
    cy1 = min(H, int(ys.max()) + pad)

    front_crop = Image.fromarray(front_img[cy0:cy1, cx0:cx1].astype(np.uint8)).resize((1024, 2048), Image.Resampling.LANCZOS)
    back_crop = Image.fromarray(back_img[cy0:cy1, cx0:cx1].astype(np.uint8)).resize((1024, 2048), Image.Resampling.LANCZOS)

    atlas = Image.new("RGB", (2048, 2048))
    atlas.paste(front_crop, (0, 0))
    atlas.paste(back_crop, (1024, 0))
    atlas_arr = np.asarray(atlas)

    # Save debug preview of Sera's 2K texture atlas so we can visually inspect it!
    preview_dir = os.path.join(REPO, ".tmp")
    os.makedirs(preview_dir, exist_ok=True)
    atlas.save(os.path.join(preview_dir, "sera_atlas_preview.jpg"), quality=90)

    # Build coordinate grids for PBR material classification
    yy_g, xx_g = np.mgrid[0:2048, 0:2048].astype(np.float32)
    y_norm_g = yy_g / 2047.0
    x_half_g = (xx_g % 1024.0) / 1023.0
    mr_png, nor_png = build_pbr_maps(atlas_arr, y_norm_g, x_half_g)

    buf_base = io.BytesIO()
    atlas.save(buf_base, format="PNG", optimize=True)
    base_png = buf_base.getvalue()

    print("4. Splitting Front/Back UV seam & exporting Sera 2K PBR GLB...", flush=True)
    # Compute smooth vertex normals
    fn = np.cross(pos[faces[:, 1]] - pos[faces[:, 0]], pos[faces[:, 2]] - pos[faces[:, 0]])
    vn = np.zeros_like(pos)
    for k in range(3):
        np.add.at(vn, faces[:, k], fn)
    vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-8)

    # Classify each face as Front vs Back using normalized unit face normals:
    # Wrap ENTIRE face, cheeks, jaw, temples & ears seamlessly onto Front (nz >= -0.38 on head)!
    fn_len = np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-8)
    fn_unit = fn / fn_len
    fc_y = (pos[faces[:, 0], 1] + pos[faces[:, 1], 1] + pos[faces[:, 2], 1]) / 3.0
    y_min_m, y_max_m = pos[:, 1].min(), pos[:, 1].max()
    is_head_face = fc_y > (y_min_m + 0.80 * (y_max_m - y_min_m))
    is_front = np.where(is_head_face, fn_unit[:, 2] >= -0.38, fn_unit[:, 2] >= -0.05)
    # Compute normalized crop-space (u_crop, v_crop) in [0.005, 0.995] for every vertex
    px_f = pos[:, 0] * sx + ox
    py_f = oy - pos[:, 1] * sy
    u_crop = np.clip((px_f - cx0) / max(cx1 - cx0, 1), 0.005, 0.995)
    v_crop = np.clip((py_f - cy0) / max(cy1 - cy0, 1), 0.005, 0.995)

    # Duplicate vertices only for front vs back halves (fast vectorized remap)
    f_faces = faces[is_front]
    b_faces = faces[~is_front]

    f_verts_orig, f_inv = np.unique(f_faces.ravel(), return_inverse=True)
    b_verts_orig, b_inv = np.unique(b_faces.ravel(), return_inverse=True)

    f_pos = pos[f_verts_orig]
    f_nor = vn[f_verts_orig]
    f_uv = np.stack([u_crop[f_verts_orig] * 0.496 + 0.002, v_crop[f_verts_orig]], axis=-1)

    b_pos = pos[b_verts_orig]
    b_nor = vn[b_verts_orig]
    b_uv = np.stack([0.502 + u_crop[b_verts_orig] * 0.496, v_crop[b_verts_orig]], axis=-1)

    all_pos = np.vstack([f_pos, b_pos]).astype(np.float32)
    all_nor = np.vstack([f_nor, b_nor]).astype(np.float32)
    all_uv = np.vstack([f_uv, b_uv]).astype(np.float32)
    all_idx = np.concatenate([
        f_inv.astype(np.uint32),
        (b_inv + len(f_pos)).astype(np.uint32),
    ])

    # Pack clean glTF 2.0 binary
    bin_chunks, buffer_views, accessors, images, textures = [], [], [], [], []
    samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]

    def add_bv(raw_bytes, target=None):
        offset = sum(len(c) for c in bin_chunks)
        pad_b = (4 - (len(raw_bytes) % 4)) % 4
        bin_chunks.append(raw_bytes + b"\x00" * pad_b)
        bv = {"buffer": 0, "byteOffset": offset, "byteLength": len(raw_bytes)}
        if target is not None:
            bv["target"] = target
        buffer_views.append(bv)
        return len(buffer_views) - 1

    def add_acc(a, comp_type, acc_type, target=None, include_minmax=False):
        bv_idx = add_bv(a.tobytes(), target=target)
        acc = {"bufferView": bv_idx, "componentType": comp_type, "count": int(len(a)), "type": acc_type}
        if include_minmax:
            acc["min"] = [float(x) for x in a.min(axis=0)]
            acc["max"] = [float(x) for x in a.max(axis=0)]
        accessors.append(acc)
        return len(accessors) - 1

    def add_img_tex(png_bytes):
        bv_idx = add_bv(png_bytes)
        img_idx = len(images)
        images.append({"bufferView": bv_idx, "mimeType": "image/png"})
        tex_idx = len(textures)
        textures.append({"sampler": 0, "source": img_idx})
        return tex_idx

    p_acc = add_acc(all_pos, 5126, "VEC3", target=34962, include_minmax=True)
    n_acc = add_acc(all_nor, 5126, "VEC3", target=34962)
    u_acc = add_acc(all_uv, 5126, "VEC2", target=34962)
    i_acc = add_acc(all_idx, 5125, "SCALAR", target=34963)

    base_t = add_img_tex(base_png)
    mr_t = add_img_tex(mr_png)
    nor_t = add_img_tex(nor_png)

    mat = {
        "name": "SeraPBR",
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": base_t},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": mr_t},
        },
        "normalTexture": {"index": nor_t, "scale": 0.90},
    }

    bin_bytes = b"".join(bin_chunks)
    gltf = {
        "asset": {"version": "2.0", "generator": "CosmicHybridRPG-Hunyuan3D2-ProjectivePBR"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": "SeraMesh", "mesh": 0}],
        "meshes": [{"name": "SeraMesh", "primitives": [{
            "attributes": {"POSITION": p_acc, "NORMAL": n_acc, "TEXCOORD_0": u_acc},
            "indices": i_acc,
            "material": 0,
        }]}],
        "materials": [mat],
        "textures": textures,
        "images": images,
        "samplers": samplers,
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": len(bin_bytes)}],
    }
    rt.save_glb(TEX_GLB, gltf, bin_bytes)
    print(f"   Saved 2K PBR textured Sera: {TEX_GLB} ({os.path.getsize(TEX_GLB)/1e6:.2f} MB)", flush=True)

    print("5. Auto-rigging Sera onto UAL/Mixamo skeleton via tools/rig_trellis2.py...", flush=True)
    subprocess.run([sys.executable, RIG_SCRIPT, DONOR_GLB, TEX_GLB, FINAL_RIGGED], check=True)
    print(f"[DONE] Rigged Sera saved to {FINAL_RIGGED} ({os.path.getsize(FINAL_RIGGED)/1e6:.2f} MB)", flush=True)


if __name__ == "__main__":
    main()
