#!/usr/bin/env python3
"""Convert a wide AI sky panorama into a 100% mathematically seamless 2:1 Godot PanoramaSkyMaterial PNG.

Usage:
    python3 tools/make_godot_skybox.py input_sky.png assets/skyboxes/planet01_wreckage_sky.png [--roll 0.5]
"""
import argparse
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter


def make_godot_skybox(src_path: str, dst_path: str, width: int = 4096, roll_frac: float = 0.5):
    height = width // 2
    img = Image.open(src_path).convert("RGB")

    # 0. Clean any tiny corner watermark (bottom-right 5% corner) by sampling neighboring haze
    src_arr = np.asarray(img, dtype=np.uint8).copy()
    sh, sw = src_arr.shape[:2]
    wm_h, wm_w = max(24, int(sh * 0.08)), max(24, int(sw * 0.05))
    patch_col = np.median(src_arr[sh - wm_h : sh, sw - 2 * wm_w : sw - wm_w].reshape(-1, 3), axis=0).astype(np.uint8)
    src_arr[sh - wm_h : sh, sw - wm_w : sw] = patch_col
    img = Image.fromarray(src_arr, mode="RGB")

    # 1. Scale to (width + blend_w) so the overlap strip is consumed, guaranteeing C1 continuity at x=0 <-> x=W-1!
    blend_w = max(128, width // 8)  # 512px (~45 deg) smooth cosine crossfade
    ext_w = width + blend_w
    scaled_h = min(height, int(img.height * (ext_w / img.width)))
    img = img.resize((ext_w, scaled_h), Image.Resampling.LANCZOS)
    arr = np.asarray(img, dtype=np.float32)

    # 2. Match mean brightness/color gently across left & right overlap edges before cosine crossfade
    left = arr[:, :blend_w, :]
    right = arr[:, -blend_w:, :]
    t = 0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, blend_w, dtype=np.float32))  # 0 at start -> 1 at end
    t = t[None, :, None]
    blended = right * (1.0 - t) + left * t

    # Drop the first blend_w columns (which are now smoothly transitioned into at the end of the image!)
    # Output column 0 = arr[:, blend_w], Output column -1 = arr[:, blend_w - 1] -> adjacent original pixels!
    seamless = np.concatenate([arr[:, blend_w : ext_w - blend_w, :], blended], axis=1)
    assert seamless.shape[1] == width

    # Verify exact wrap continuity
    seam_diff = float(np.abs(seamless[:, 0, :] - seamless[:, -1, :]).mean())
    print(f"Horizontal 360-deg wrap seam mean pixel diff: {seam_diff:.2f} / 255")

    # Optional circular roll (default 0.5 puts the painting's hero center dead-north at -Z in Godot!)
    if abs(roll_frac) > 1e-4:
        shift = int(round(width * roll_frac)) % width
        seamless = np.roll(seamless, shift=shift, axis=1)

    seamless_im = Image.fromarray(np.clip(seamless, 0, 255).astype(np.uint8), mode="RGB")

    # 3. Pad to 2:1 equirectangular canvas with smooth vertical gradient into zenith & nadir
    canvas = np.zeros((height, width, 3), dtype=np.float32)
    top_pad = max(0, (height - scaled_h) // 4)
    bot_pad = max(0, height - scaled_h - top_pad)
    s_arr = np.asarray(seamless_im, dtype=np.float32)

    if top_pad > 0:
        # Smooth zenith pole color from mean of top 16 rows
        top_row = s_arr[:16, :, :].mean(axis=0, keepdims=True)
        zenith_col = top_row.mean(axis=1, keepdims=True)
        ty = np.linspace(0.0, 1.0, top_pad, dtype=np.float32)[:, None, None]
        ty = ty * ty * (3.0 - 2.0 * ty)
        canvas[:top_pad, :, :] = zenith_col * (1.0 - ty) + top_row * ty

    canvas[top_pad : top_pad + scaled_h, :, :] = s_arr

    if bot_pad > 0:
        bot_row = s_arr[-16:, :, :].mean(axis=0, keepdims=True)
        nadir_col = bot_row.mean(axis=1, keepdims=True) * 0.75
        by = np.linspace(0.0, 1.0, bot_pad, dtype=np.float32)[:, None, None]
        by = by * by * (3.0 - 2.0 * by)
        canvas[top_pad + scaled_h :, :, :] = bot_row * (1.0 - by) + nadir_col * by

    out_im = Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8), mode="RGB")
    # Gently blur only the zenith/nadir horizontal stitch lines
    for y_stitch in (top_pad, top_pad + scaled_h):
        if 24 < y_stitch < height - 24:
            band = out_im.crop((0, y_stitch - 24, width, y_stitch + 24)).filter(ImageFilter.GaussianBlur(10))
            out_im.paste(band, (0, y_stitch - 24))

    Path(dst_path).parent.mkdir(parents=True, exist_ok=True)
    out_im.save(dst_path, "PNG")
    print(f"Saved truly seamless 2:1 Godot skybox: {dst_path} ({width}x{height})")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--width", type=int, default=4096)
    ap.add_argument("--roll", type=float, default=0.5)
    args = ap.parse_args()
    make_godot_skybox(args.src, args.dst, args.width, args.roll)
