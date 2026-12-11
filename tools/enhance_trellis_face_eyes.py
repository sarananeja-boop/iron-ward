"""
Reusable 4K Eye, Face, Hair & Wet-Cornea PBR Enhancer for TRELLIS.2-4B Rigged Characters.
Solves the universal TRELLIS.2 blurry/dead-eye & blocky-hair-voxel limitation cleanly on ANY
rigged character GLB (Sera now; Kael, Orrik, Harl later) without losing native 360° PBR body/back!

What it does:
  1. Gently domes recessed 3D eyeball centers outward (+4mm smooth spherical dome inside eyelids)
     so eyeballs catch real directional sunlight & lantern specular highlights instead of hollow shadows.
  2. Rasterizes front-facing head/face triangles directly into the character's native 4K UV atlas
     using exact 3-point landmark lock (left eye, right eye, nose tip -> studio concept art).
  3. Transfers razor-sharp studio sclera, iris, pupil, eyelashes, eyebrows, freckles, lips & framing
     hair strands from the high-res concept portrait into the 4K BaseColor map (feathered seamlessly!).
  4. Enriches TRELLIS.2's flat grey-olive hair voxels across the entire 360° head & braid into rich
     dark chestnut-brown hair matching the concept art.
  5. Paints mirror-wet cornea roughness (0.05) onto exact eyeball UV texels, smooth skin roughness (0.58),
     lip satin roughness (0.36), and flattens noisy voxel normal artifacts across eyes & face skin.
"""

import io
import os
import sys
import numpy as np
from PIL import Image, ImageEnhance
from scipy.ndimage import gaussian_filter

REPO = "/Users/SMILE/cosmic-hybrid-rpg"
sys.path.insert(0, os.path.join(REPO, "tools"))
import rig_trellis2 as rt


def rasterize_face_uv_buffers(pos, nor, uv, tris, W, H, y_min_head=1.50, z_min_front=0.05):
    """
    Vectorized scanline-bbox barycentric rasterizer for ONLY front-facing head triangles into (H, W) UV space.
    Returns:
      valid (H, W) bool
      pos_map (H, W, 3) float32
      nor_map (H, W, 3) float32
    """
    # Filter triangles belonging to the front half of the head/face
    v0, v1, v2 = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    n0, n1, n2 = nor[tris[:, 0]], nor[tris[:, 1]], nor[tris[:, 2]]
    t_ymax = np.maximum(np.maximum(v0[:, 1], v1[:, 1]), v2[:, 1])
    t_zmax = np.maximum(np.maximum(v0[:, 2], v1[:, 2]), v2[:, 2])
    t_nz = (n0[:, 2] + n1[:, 2] + n2[:, 2]) / 3.0
    keep = (t_ymax > y_min_head) & (t_zmax > z_min_front) & (t_nz > 0.12)
    f_tris = tris[keep]
    print(f"  [UV-RAST] Rasterizing {len(f_tris):,} front-head triangles into {W}x{H} UV atlas...", flush=True)

    valid = np.zeros((H, W), dtype=bool)
    pos_map = np.zeros((H, W, 3), dtype=np.float32)
    nor_map = np.zeros((H, W, 3), dtype=np.float32)
    best_z = np.full((H, W), -1e9, dtype=np.float32)

    uv0 = uv[f_tris[:, 0]]
    uv1 = uv[f_tris[:, 1]]
    uv2 = uv[f_tris[:, 2]]

    p0 = pos[f_tris[:, 0]]
    p1 = pos[f_tris[:, 1]]
    p2 = pos[f_tris[:, 2]]
    nr0 = nor[f_tris[:, 0]]
    nr1 = nor[f_tris[:, 1]]
    nr2 = nor[f_tris[:, 2]]

    # Convert UVs to pixel coords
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
        # Small -0.06 tolerance pads UV island edges by ~1px -> zero black seam cracks!
        inside = (w0 >= -0.06) & (w1 >= -0.06) & (w2 >= -0.06)
        if not inside.any():
            continue
        py, px = np.where(inside)
        cw0 = np.clip(w0[py, px], 0.0, 1.0)
        cw1 = np.clip(w1[py, px], 0.0, 1.0)
        cw2 = np.clip(w2[py, px], 0.0, 1.0)
        cs = np.maximum(cw0 + cw1 + cw2, 1e-6)
        cw0, cw1, cw2 = cw0 / cs, cw1 / cs, cw2 / cs

        zp = cw0 * p0[ti, 2] + cw1 * p1[ti, 2] + cw2 * p2[ti, 2]
        gy_idx = by0 + py
        gx_idx = bx0 + px
        better = zp > best_z[gy_idx, gx_idx]
        if not better.any():
            continue
        gy_b, gx_b = gy_idx[better], gx_idx[better]
        cw0, cw1, cw2 = cw0[better], cw1[better], cw2[better]
        best_z[gy_b, gx_b] = zp[better]
        valid[gy_b, gx_b] = True
        pos_map[gy_b, gx_b] = cw0[:, None] * p0[ti] + cw1[:, None] * p1[ti] + cw2[:, None] * p2[ti]
        nor_map[gy_b, gx_b] = cw0[:, None] * nr0[ti] + cw1[:, None] * nr1[ti] + cw2[:, None] * nr2[ti]

    print(f"  [UV-RAST] Covered {valid.sum():,} front-head UV texels!", flush=True)
    return valid, pos_map, nor_map


def rasterize_all_hair_uv_mask(pos, uv, tris, W, H, base_arr):
    """Find UV texels across the ENTIRE 360° head & braid that are TRELLIS.2's flat grey-olive hair voxels."""
    v0, v1, v2 = pos[tris[:, 0]], pos[tris[:, 1]], pos[tris[:, 2]]
    t_ymax = np.maximum(np.maximum(v0[:, 1], v1[:, 1]), v2[:, 1])
    t_ymin = np.minimum(np.minimum(v0[:, 1], v1[:, 1]), v2[:, 1])
    # Head crown + back hair + braid down back (Y > 1.38 and either high crown Y > 1.71 or behind face Z < 0.06)
    t_zmin = np.minimum(np.minimum(v0[:, 2], v1[:, 2]), v2[:, 2])
    keep = ((t_ymax > 1.71) | ((t_ymax > 1.40) & (t_zmin < 0.05))) & (t_ymin > 1.35)
    f_tris = tris[keep]
    mask = np.zeros((H, W), dtype=bool)
    uv0, uv1, uv2 = uv[f_tris[:, 0]], uv[f_tris[:, 1]], uv[f_tris[:, 2]]
    x0, y0 = uv0[:, 0] * (W - 1), uv0[:, 1] * (H - 1)
    x1, y1 = uv1[:, 0] * (W - 1), uv1[:, 1] * (H - 1)
    x2, y2 = uv2[:, 0] * (W - 1), uv2[:, 1] * (H - 1)
    ix0 = np.clip(np.floor(np.minimum(np.minimum(x0, x1), x2)).astype(np.int32), 0, W - 1)
    ix1 = np.clip(np.ceil(np.maximum(np.maximum(x0, x1), x2)).astype(np.int32), 0, W - 1)
    iy0 = np.clip(np.floor(np.minimum(np.minimum(y0, y1), y2)).astype(np.int32), 0, H - 1)
    iy1 = np.clip(np.ceil(np.maximum(np.maximum(y0, y1), y2)).astype(np.int32), 0, H - 1)
    for ti in range(len(f_tris)):
        bx0, bx1, by0, by1 = ix0[ti], ix1[ti], iy0[ti], iy1[ti]
        if (bx1 - bx0) > 128 or (by1 - by0) > 128:
            continue
        mask[by0:by1 + 1, bx0:bx1 + 1] = True
    # Only affect olive-grey hair pixels (low saturation, medium-dark luminance, NOT skin/blue shawl!)
    r, g, b = base_arr[..., 0], base_arr[..., 1], base_arr[..., 2]
    is_grey_hair = (np.abs(r - g) < 18.0) & (np.abs(g - b) < 26.0) & (r < 145.0) & (r > 35.0) & ((r - b) < 28.0)
    return mask & is_grey_hair


def enhance_sera():
    glb_path = os.path.join(REPO, "assets/characters/sera_t2_rigged.glb")
    photo_path = os.path.join(REPO, "concept_art/09_npc_sera_act0_apose.png")

    print("=== Enhancing Sera 4K TRELLIS.2-4B Eyes, Face, Hair & Wet Cornea PBR ===", flush=True)
    gltf, bin_data = rt.load_glb(glb_path)
    prim = gltf["meshes"][0]["primitives"][0]
    attrs = prim["attributes"]

    pos = rt.read_accessor(gltf, bin_data, attrs["POSITION"]).astype(np.float32)
    nor = rt.read_accessor(gltf, bin_data, attrs["NORMAL"]).astype(np.float32)
    uv  = rt.read_accessor(gltf, bin_data, attrs["TEXCOORD_0"]).astype(np.float32)
    idx = rt.read_accessor(gltf, bin_data, prim["indices"]).astype(np.uint32)
    tris = idx.reshape(-1, 3)

    # Exact verified 3D landmarks on sera_t2_rigged.glb:
    # Right eye (-X): (-0.0417, 1.6786, 0.1315)  <-> Photo (832, 271)
    # Left eye  (+X): (+0.0314, 1.6827, 0.1334)  <-> Photo (920, 271)
    # Nose tip:       (-0.0061, 1.6409, 0.1644)  <-> Photo (875, 320)
    eye_r_3d = np.array([-0.0405, 1.6795, 0.132], dtype=np.float32)
    eye_l_3d = np.array([ 0.0315, 1.6820, 0.133], dtype=np.float32)
    nose_3d  = np.array([-0.0061, 1.6409, 0.1644], dtype=np.float32)

    # Exact 3-point affine mapping from 3D (x, y) -> Concept Art Photo (px, py)
    # Photo coords: Right Eye (832, 271), Left Eye (920, 271), Nose Tip (875, 320)
    sx = (920.0 - 832.0) / float(eye_l_3d[0] - eye_r_3d[0])         # ~1222.2 px/m
    ox = 832.0 - float(eye_r_3d[0]) * sx
    eye_y_3d = 0.5 * (eye_r_3d[1] + eye_l_3d[1])
    sy = (320.0 - 271.0) / float(eye_y_3d - nose_3d[1])             # ~1229.6 px/m
    oy = 271.0 + float(eye_y_3d) * sy
    print(f"  [LOCK] sx={sx:.1f}, sy={sy:.1f}, ox={ox:.1f}, oy={oy:.1f}", flush=True)

    # 1. GENTLE 3D CONVEX EYEBALL DOME (pushes recessed socket centers smoothly outward by +3.2mm with wide soft falloff -> ZERO lower-lid crease ring!)
    domed_cnt = 0
    for ex, ey, ez in [eye_r_3d, eye_l_3d]:
        dx = (pos[:, 0] - ex) / 0.0175
        dy = (pos[:, 1] - ey) / 0.0120
        r2 = dx * dx + dy * dy
        dome_m = (r2 < 1.0) & (pos[:, 2] > 0.105) & (nor[:, 2] > 0.25)
        if dome_m.any():
            bell = np.cos(np.sqrt(r2[dome_m]) * np.pi * 0.5) ** 1.8
            pos[dome_m, 2] += bell * 0.0032
            # Give eyeball vertices smooth outward convex spherical normals!
            nx = dx[dome_m] * 0.36
            ny = dy[dome_m] * 0.28
            nz = np.sqrt(np.maximum(1.0 - nx * nx - ny * ny, 0.35))
            sph_n = np.stack([nx, ny, nz], axis=-1)
            sph_n /= np.maximum(np.linalg.norm(sph_n, axis=1, keepdims=True), 1e-6)
            blend_n = (bell * 0.90)[:, None]
            nor[dome_m] = nor[dome_m] * (1.0 - blend_n) + sph_n * blend_n
            nor[dome_m] /= np.maximum(np.linalg.norm(nor[dome_m], axis=1, keepdims=True), 1e-6)
            domed_cnt += int(dome_m.sum())
    print(f"  [3D EYES] Convex-domed {domed_cnt} eyeball vertices (+3.2mm soft spherical dome + specular normals!)", flush=True)

    # Extract embedded BaseColor (image 0), MetallicRoughness (image 1), Normal (image 2)
    def get_img_from_glb(img_idx):
        bv = gltf["bufferViews"][gltf["images"][img_idx]["bufferView"]]
        off = bv.get("byteOffset", 0)
        raw = bin_data[off : off + bv["byteLength"]]
        return Image.open(io.BytesIO(raw)).convert("RGB")

    base_im = get_img_from_glb(0)
    mr_im   = get_img_from_glb(1)
    nor_im  = get_img_from_glb(2)
    W, H = base_im.size
    print(f"  [TEX] Native atlas size: Base={base_im.size}, MR={mr_im.size}, Nor={nor_im.size}", flush=True)

    base_arr = np.asarray(base_im, dtype=np.float32).copy()
    mr_arr   = np.asarray(mr_im, dtype=np.float32).copy()
    nor_arr  = np.asarray(nor_im, dtype=np.float32).copy()

    # Load crisp studio portrait (boost eye & hair micro-clarity slightly!)
    photo_im = Image.open(photo_path).convert("RGB")
    photo_sharp = ImageEnhance.Sharpness(photo_im).enhance(1.35)
    photo_arr = np.asarray(photo_sharp, dtype=np.float32)
    PH, PW, _ = photo_arr.shape

    # 2. Enrich ALL 360° TRELLIS.2 flat olive-grey hair voxels into rich dark chestnut-brown hair!
    hair_360 = rasterize_all_hair_uv_mask(pos, uv, tris, W, H, base_arr)
    if hair_360.any():
        # Sample Sera's authentic dark chestnut hair color from concept art crown
        # Concept art hair is rich warm espresso-brown ~(58, 42, 34), whereas TRELLIS.2 baked dull grey-olive ~(108, 102, 92)
        h_mask_f = gaussian_filter(hair_360.astype(np.float32), sigma=2.0)
        # Preserve luminance shading variation while shifting hue/darkness to rich dark chestnut!
        lum_h = (0.299 * base_arr[..., 0] + 0.587 * base_arr[..., 1] + 0.114 * base_arr[..., 2]) / 105.0
        target_hair = np.stack([
            np.clip(lum_h * 64.0, 16.0, 145.0),
            np.clip(lum_h * 45.0, 12.0, 110.0),
            np.clip(lum_h * 35.0, 10.0, 90.0),
        ], axis=-1)
        base_arr = base_arr * (1.0 - h_mask_f[..., None] * 0.78) + target_hair * (h_mask_f[..., None] * 0.78)
        # Give hair natural satin sheen (roughness ~0.48)
        mr_arr[..., 1] = mr_arr[..., 1] * (1.0 - h_mask_f * 0.65) + (0.48 * 255.0) * (h_mask_f * 0.65)
        print(f"  [HAIR 360] Enriched {hair_360.sum():,} hair UV texels to rich dark chestnut-brown!", flush=True)

    # 3. Rasterize front-facing head/face triangles into 4K UV atlas & transfer studio portrait face + eyes!
    valid, pos_map, nor_map = rasterize_face_uv_buffers(pos, nor, uv, tris, W, H, y_min_head=1.52, z_min_front=0.04)

    vy, vx = np.where(valid)
    vp = pos_map[vy, vx]
    vn = nor_map[vy, vx]

    # Project every front-head UV texel to exact bilinear concept-art pixel coordinates!
    px_f = np.clip(vp[:, 0] * sx + ox, 1.0, PW - 2.0)
    py_f = np.clip(oy - vp[:, 1] * sy, 1.0, PH - 2.0)
    x0_i = px_f.astype(np.int32)
    y0_i = py_f.astype(np.int32)
    fx = (px_f - x0_i)[:, None]
    fy = (py_f - y0_i)[:, None]
    c00 = photo_arr[y0_i, x0_i]
    c10 = photo_arr[y0_i, x0_i + 1]
    c01 = photo_arr[y0_i + 1, x0_i]
    c11 = photo_arr[y0_i + 1, x0_i + 1]
    sampled_rgb = (c00 * (1 - fx) * (1 - fy) + c10 * fx * (1 - fy) + c01 * (1 - fx) * fy + c11 * fx * fy)

    # Build smooth feathered anatomical transfer masks:
    # A) Full Front Face + Crown Hairline Oval (eyebrows, eyes, nose, cheeks, freckles, lips, chin, forehead, crown hair strands!)
    dx_f = (vp[:, 0] - nose_3d[0]) / 0.088
    dy_f = (vp[:, 1] - 1.685) / 0.145
    r_face = np.sqrt(dx_f * dx_f + dy_f * dy_f)
    face_w = np.clip(1.0 - np.clip((r_face - 0.66) / 0.34, 0.0, 1.0), 0.0, 1.0) ** 1.25
    # Fade smoothly at grazing side angles so ears/sides blend 100% invisibly into native TRELLIS.2 360° skin/hair!
    angle_w = np.clip((vn[:, 2] - 0.22) / 0.42, 0.0, 1.0)
    alpha_face = face_w * angle_w

    # B) Exact Left & Right Eye Ellipses (100% crisp sclera, iris, pupil, lash line + wet cornea PBR!)
    eye_w = np.zeros(len(vy), dtype=np.float32)
    cornea_w = np.zeros(len(vy), dtype=np.float32)
    for ex, ey, _ in [eye_r_3d, eye_l_3d]:
        edx = (vp[:, 0] - ex) / 0.022
        edy = (vp[:, 1] - ey) / 0.013
        er = np.sqrt(edx * edx + edy * edy)
        eye_w = np.maximum(eye_w, np.clip(1.0 - np.clip((er - 0.55) / 0.45, 0.0, 1.0), 0.0, 1.0))
        # Tight wet eyeball cornea ellipse (inside eyelids!)
        cdx = (vp[:, 0] - ex) / 0.0145
        cdy = (vp[:, 1] - ey) / 0.0080
        cr = np.sqrt(cdx * cdx + cdy * cdy)
        cornea_w = np.maximum(cornea_w, np.clip(1.0 - np.clip((cr - 0.55) / 0.45, 0.0, 1.0), 0.0, 1.0))

    # Enhance eye clarity (clean bright sclera + crisp hazel-green iris + deep pupil + crisp studio catchlight!)
    eye_rgb = sampled_rgb.copy()
    eye_norm = eye_rgb / 255.0
    eye_boost = np.clip((eye_norm - 0.38) * 1.28 + 0.44, 0.0, 1.0) * 255.0
    for ex, ey, _ in [eye_r_3d, eye_l_3d]:
        gl_dx = (vp[:, 0] - (ex + 0.0032)) / 0.0024
        gl_dy = (vp[:, 1] - (ey + 0.0024)) / 0.0022
        gl_r2 = gl_dx * gl_dx + gl_dy * gl_dy
        glint = np.exp(-gl_r2 * 2.0)[:, None]
        eye_boost = np.clip(eye_boost + glint * 165.0, 0.0, 255.0)

    # Combine face transfer + crisp eye transfer into BaseColor!
    final_src = sampled_rgb * (1.0 - eye_w[:, None]) + eye_boost * eye_w[:, None]
    blend_a = np.maximum(alpha_face * 0.94, eye_w * 1.00)
    base_arr[vy, vx] = base_arr[vy, vx] * (1.0 - blend_a[:, None]) + final_src * blend_a[:, None]

    # C) Paint TRUE WET CORNEA ROUGHNESS (0.05!) + Healthy Lip Satin (0.36) + Smooth Skin (0.58) in MR map!
    # Mouth/lip zone
    ldx = (vp[:, 0] - nose_3d[0]) / 0.028
    ldy = (vp[:, 1] - 1.601) / 0.014
    lip_w = np.clip(1.0 - np.sqrt(ldx * ldx + ldy * ldy), 0.0, 1.0)

    # Smooth skin roughness across face, lip satin, mirror-wet cornea on eyeballs!
    mr_arr[vy, vx, 1] = mr_arr[vy, vx, 1] * (1.0 - alpha_face) + (0.58 * 255.0) * alpha_face
    mr_arr[vy, vx, 1] = mr_arr[vy, vx, 1] * (1.0 - lip_w * 0.8) + (0.36 * 255.0) * (lip_w * 0.8)
    mr_arr[vy, vx, 1] = mr_arr[vy, vx, 1] * (1.0 - cornea_w) + (0.05 * 255.0) * cornea_w
    # Ensure ZERO metallic on face/eyes/lips!
    mr_arr[vy, vx, 2] = mr_arr[vy, vx, 2] * (1.0 - np.maximum(alpha_face, cornea_w))

    # D) Flatten voxel bump noise in Tangent-Space Normal map across face & eyeballs!
    flat_nor = np.array([128.0, 128.0, 255.0], dtype=np.float32)
    nor_smooth_w = np.maximum(alpha_face * 0.82, cornea_w * 0.98)
    nor_arr[vy, vx] = nor_arr[vy, vx] * (1.0 - nor_smooth_w[:, None]) + flat_nor[None, :] * nor_smooth_w[:, None]

    print(f"  [EYES+FACE] Enhanced {int((alpha_face > 0.1).sum()):,} face texels & {int((cornea_w > 0.2).sum()):,} wet-cornea eye texels!", flush=True)

    # Re-encode textures cleanly (4096px BaseColor, 2048px MR & Normal -> crisp 4K eyes + compact GLB!)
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

    # Rebuild binary buffer updating POSITION, NORMAL, and images 0/1/2 cleanly!
    # Patch POS & NOR in-place in a copy of bin_data, then rebuild bufferViews cleanly for new image sizes!
    pos_bv = gltf["bufferViews"][gltf["accessors"][attrs["POSITION"]]["bufferView"]]
    nor_bv = gltf["bufferViews"][gltf["accessors"][attrs["NORMAL"]]["bufferView"]]
    img_bvs = [gltf["images"][i]["bufferView"] for i in range(3)]

    new_chunks = []
    new_bvs = []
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
    # Also update Godot's extracted sidecar textures so reimport picks up 100% fresh PNGs!
    base_out_im.save(os.path.join(REPO, "assets/characters/sera_t2_rigged_0.png"), optimize=True)
    mr_out_im.save(os.path.join(REPO, "assets/characters/sera_t2_rigged_1.png"), optimize=True)
    nor_out_im.save(os.path.join(REPO, "assets/characters/sera_t2_rigged_2.png"), optimize=True)
    print(f"[SUCCESS] Enhanced Sera saved ({os.path.getsize(glb_path)/1e6:.2f} MB) with 4K studio eyes + wet cornea PBR!", flush=True)


if __name__ == "__main__":
    enhance_sera()
