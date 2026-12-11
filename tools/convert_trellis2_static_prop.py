"""
Converts a raw TRELLIS.2-4B GLB (which may embed EXT_texture_webp textures) into a clean,
Godot 4.7.2-native static PBR GLB with:
  - Decoded PNG BaseColor & MetallicRoughness maps (100% WebP-free)
  - Synthesized subtle tangent-space Normal map from BaseColor surface relief
  - Clean bottom-center pivot (y_min = 0.0, x/z centered) scaled to a target height or span in meters
  - Properly oriented outward normals (recomputes smooth normals if needed)
"""

import argparse
import io
import os
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, sobel

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig_trellis2 as rt


def _to_png_bytes(raw_bytes, force_rgb=False):
    im = Image.open(io.BytesIO(raw_bytes))
    if force_rgb:
        im = im.convert("RGB")
    elif im.mode not in ("RGB", "RGBA"):
        im = im.convert("RGBA")
    buf = io.BytesIO()
    im.save(buf, format="PNG", optimize=True)
    return buf.getvalue(), im


def _synthesize_normal_png(base_im, strength=1.15):
    gray = np.asarray(base_im.convert("L"), dtype=np.float32) / 255.0
    smooth = gaussian_filter(gray, sigma=0.7)
    dx = sobel(smooth, axis=1) * strength
    dy = sobel(smooth, axis=0) * strength
    nz = np.ones_like(dx)
    inv_len = 1.0 / np.sqrt(dx * dx + dy * dy + nz * nz + 1e-8)
    nx = (-dx * inv_len) * 0.5 + 0.5
    ny = (-dy * inv_len) * 0.5 + 0.5
    nz_n = (nz * inv_len) * 0.5 + 0.5
    rgb = np.stack([nx, ny, nz_n], axis=-1)
    rgb_u8 = np.clip(rgb * 255.0, 0, 255).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(rgb_u8, mode="RGB").save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def _synthesize_emissive_png(base_im, mode="none"):
    """Synthesize a clean emissive PNG texture for First Marrow crystals and warm cabin lanterns."""
    if mode == "none":
        return None
    arr = np.asarray(base_im.convert("RGB"), dtype=np.float32) / 255.0
    r, g, b = arr[..., 0], arr[..., 1], arr[..., 2]
    em = np.zeros_like(arr)

    if mode in ("galleon", "dreadnought"):
        # Pale-blue / cyan First Marrow crystal core glow (strong blue/cyan over red, bright)
        cyan_dom = np.clip((b - r) * 1.4 + (g - r) * 0.65, 0.0, 1.0)
        bright_core = np.clip((np.maximum(b, g) - 0.50) * 2.5, 0.0, 1.0)
        # Also catch very bright icy-white core center surrounded by blue
        ice_center = np.clip((b - 0.72) * 3.5, 0.0, 1.0) * np.clip((b - r + 0.06) * 6.0, 0.0, 1.0)
        blue_mask = np.clip(cyan_dom * bright_core * 1.8 + ice_center * 1.3, 0.0, 1.0)
        blue_mask = gaussian_filter(blue_mask, sigma=1.2)
        em[..., 0] += blue_mask * 0.45
        em[..., 1] += blue_mask * 0.85
        em[..., 2] += blue_mask * 1.00

    if mode in ("galleon", "warm_windows"):
        # Warm glowing amber cabin windows & brass lanterns (high R, warm G, low B, saturated)
        warm_dom = np.clip((r - b - 0.24) * 3.0, 0.0, 1.0) * np.clip((g - b - 0.08) * 3.0, 0.0, 1.0)
        warm_bright = np.clip((r - 0.68) * 3.5, 0.0, 1.0) * np.clip((g - 0.45) * 3.0, 0.0, 1.0)
        warm_mask = np.clip(warm_dom * warm_bright * 2.2, 0.0, 1.0)
        warm_mask = gaussian_filter(warm_mask, sigma=1.0)
        em[..., 0] += warm_mask * 1.00
        em[..., 1] += warm_mask * 0.64
        em[..., 2] += warm_mask * 0.22

    em = np.clip(em, 0.0, 1.0)
    if float(em.max()) < 0.05:
        return None
    rgb_u8 = (em * 255.0).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(rgb_u8, mode="RGB").save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def convert_static_prop(in_glb, out_glb, target_height=0.0, target_max_dim=0.0, rotate_y_deg=0.0, center_y=False, emissive_mode="none", normal_strength=1.15):
    pos, nor, uv, idx, pbr_maps = rt.extract_target_glb(in_glb)

    # Optional Y rotation
    if abs(rotate_y_deg) > 1e-3:
        rad = np.deg2rad(rotate_y_deg)
        c, s = np.cos(rad), np.sin(rad)
        R = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]], dtype=np.float64)
        pos = pos @ R.T
        nor = nor @ R.T

    # Check winding vs normals; flip triangles if inverted
    tris = idx.reshape(-1, 3)
    fn = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    fn_len = np.linalg.norm(fn, axis=1, keepdims=True)
    fn_n = fn / np.maximum(fn_len, 1e-8)
    vn_avg = (nor[tris[:, 0]] + nor[tris[:, 1]] + nor[tris[:, 2]]) / 3.0
    inv_ratio = float(np.mean((fn_n * vn_avg).sum(axis=1) < 0))
    if inv_ratio > 0.6:
        tris = tris[:, [0, 2, 1]]
        idx = tris.reshape(-1)
        print(f"  [WINDING] Fixed inverted winding ({inv_ratio*100:.1f}% inverted)")

    # Center XZ and ground Y (or center Y for floating ships)
    mins = pos.min(axis=0)
    maxs = pos.max(axis=0)
    dims = maxs - mins
    cx = 0.5 * (mins[0] + maxs[0])
    cz = 0.5 * (mins[2] + maxs[2])
    cy = 0.5 * (mins[1] + maxs[1]) if center_y else mins[1]
    pos = pos - np.array([cx, cy, cz], dtype=np.float64)

    scale = 1.0
    if target_height > 0.0 and dims[1] > 1e-4:
        scale = target_height / dims[1]
    elif target_max_dim > 0.0 and float(np.max(dims)) > 1e-4:
        scale = target_max_dim / float(np.max(dims))
    pos = pos * scale

    pos32 = pos.astype(np.float32)
    nor32 = (nor / np.maximum(np.linalg.norm(nor, axis=1, keepdims=True), 1e-8)).astype(np.float32)
    uv32 = uv.astype(np.float32)
    idx32 = idx.astype(np.uint32)

    bin_chunks = []
    buffer_views = []
    accessors = []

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
        acc = {
            "bufferView": bv_idx,
            "componentType": comp_type,
            "count": int(len(arr)),
            "type": acc_type,
        }
        if include_minmax:
            acc["min"] = [float(x) for x in arr.min(axis=0)]
            acc["max"] = [float(x) for x in arr.max(axis=0)]
        accessors.append(acc)
        return len(accessors) - 1

    pos_acc = add_acc(pos32, 5126, "VEC3", target=34962, include_minmax=True)
    nor_acc = add_acc(nor32, 5126, "VEC3", target=34962)
    uv_acc = add_acc(uv32, 5126, "VEC2", target=34962)
    idx_acc = add_acc(idx32, 5125, "SCALAR", target=34963)

    images = []
    textures = []
    samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]

    def add_image_tex(png_bytes):
        bv_idx = add_bv(png_bytes)
        img_idx = len(images)
        images.append({"bufferView": bv_idx, "mimeType": "image/png"})
        tex_idx = len(textures)
        textures.append({"sampler": 0, "source": img_idx})
        return tex_idx

    mat = {
        "name": "PropPBR",
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": pbr_maps["base_col"],
            "metallicFactor": pbr_maps["metal"],
            "roughnessFactor": pbr_maps["rough"],
        },
    }

    base_im = None
    if pbr_maps["base_tex"][0] is not None:
        png_bytes, base_im = _to_png_bytes(pbr_maps["base_tex"][0], force_rgb=True)
        mat["pbrMetallicRoughness"]["baseColorTexture"] = {"index": add_image_tex(png_bytes)}

    if pbr_maps["mr_tex"][0] is not None:
        mr_png, _ = _to_png_bytes(pbr_maps["mr_tex"][0], force_rgb=True)
        mat["pbrMetallicRoughness"]["metallicRoughnessTexture"] = {"index": add_image_tex(mr_png)}
    else:
        mat["pbrMetallicRoughness"]["metallicFactor"] = 0.1
        mat["pbrMetallicRoughness"]["roughnessFactor"] = 0.78

    if pbr_maps["nor_tex"][0] is not None:
        nor_png, _ = _to_png_bytes(pbr_maps["nor_tex"][0], force_rgb=True)
        mat["normalTexture"] = {"index": add_image_tex(nor_png), "scale": 1.0}
    elif base_im is not None:
        nor_png = _synthesize_normal_png(base_im, strength=normal_strength)
        mat["normalTexture"] = {"index": add_image_tex(nor_png), "scale": 0.90}

    if base_im is not None and emissive_mode != "none":
        em_png = _synthesize_emissive_png(base_im, mode=emissive_mode)
        if em_png is not None:
            mat["emissiveTexture"] = {"index": add_image_tex(em_png)}
            mat["emissiveFactor"] = [1.0, 1.0, 1.0]
            print(f"  [EMISSIVE] Synthesized emissive map (mode={emissive_mode})")

    bin_bytes = b"".join(bin_chunks)
    gltf = {
        "asset": {"version": "2.0", "generator": "CosmicHybridRPG-TRELLIS2-StaticProp"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": os.path.splitext(os.path.basename(out_glb))[0], "mesh": 0}],
        "meshes": [
            {
                "name": "PropMesh",
                "primitives": [
                    {
                        "attributes": {
                            "POSITION": pos_acc,
                            "NORMAL": nor_acc,
                            "TEXCOORD_0": uv_acc,
                        },
                        "indices": idx_acc,
                        "material": 0,
                    }
                ],
            }
        ],
        "materials": [mat],
        "textures": textures,
        "images": images,
        "samplers": samplers,
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": len(bin_bytes)}],
    }

    rt.save_glb(out_glb, gltf, bin_bytes)
    new_dims = pos32.max(axis=0) - pos32.min(axis=0)
    print(f"  [OK] {os.path.basename(out_glb)}: {len(pos32)} verts, {len(idx32)//3} tris, size=({new_dims[0]:.2f} x {new_dims[1]:.2f} x {new_dims[2]:.2f}m)")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("in_glb")
    ap.add_argument("out_glb")
    ap.add_argument("--height", type=float, default=0.0)
    ap.add_argument("--max-dim", type=float, default=0.0)
    ap.add_argument("--rotate-y", type=float, default=0.0)
    ap.add_argument("--center-y", action="store_true")
    ap.add_argument("--emissive-mode", type=str, default="none", choices=["none", "galleon", "dreadnought", "warm_windows"])
    ap.add_argument("--normal-strength", type=float, default=1.15)
    args = ap.parse_args()
    convert_static_prop(
        args.in_glb,
        args.out_glb,
        args.height,
        args.max_dim,
        args.rotate_y,
        args.center_y,
        emissive_mode=args.emissive_mode,
        normal_strength=args.normal_strength,
    )
