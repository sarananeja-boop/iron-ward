#!/usr/bin/env python3
"""Convert a 21:9 or 16:9 AI sky panorama into a seamless 2:1 Godot PanoramaSkyMaterial PNG.

Usage:
    python3 tools/make_godot_skybox.py input_sky.png assets/skyboxes/act0_homeworld_sky.png
"""
import sys
from pathlib import Path
from PIL import Image, ImageFilter

def make_godot_skybox(src_path: str, dst_path: str, width: int = 4096):
    height = width // 2
    img = Image.open(src_path).convert("RGB")

    # 1. Resize source to target width while preserving aspect ratio
    scaled_h = int(img.height * (width / img.width))
    img = img.resize((width, scaled_h), Image.Resampling.LANCZOS)

    # 2. Blend horizontal wrap seam (12% feather on right->left edge)
    blend_w = max(64, width // 10)
    left_strip = img.crop((0, 0, blend_w, scaled_h))
    right_strip = img.crop((width - blend_w, 0, width, scaled_h))
    mask = Image.new("L", (blend_w, scaled_h))
    for x in range(blend_w):
        val = int(255 * (x / (blend_w - 1)))
        for y in range(scaled_h):
            mask.putpixel((x, y), val)
    blended = Image.composite(left_strip, right_strip, mask)
    img.paste(blended, (width - blend_w, 0))

    # 3. Pad to 2:1 equirectangular canvas (sky sits in upper/horizon band)
    canvas = Image.new("RGB", (width, height))
    top_color = img.crop((0, 0, width, 8)).resize((1, 1)).getpixel((0, 0))
    bot_color = img.crop((0, scaled_h - 8, width, scaled_h)).resize((1, 1)).getpixel((0, 0))

    top_pad = max(0, (height - scaled_h) // 3)
    bot_pad = max(0, height - scaled_h - top_pad)

    if top_pad > 0:
        zenith = Image.new("RGB", (width, top_pad), top_color)
        canvas.paste(zenith, (0, 0))
    canvas.paste(img, (0, top_pad))
    if bot_pad > 0:
        nadir = Image.new("RGB", (width, bot_pad), bot_color)
        canvas.paste(nadir, (0, top_pad + scaled_h))

    # Soften zenith/nadir transitions
    if top_pad > 16:
        band = canvas.crop((0, max(0, top_pad - 32), width, min(height, top_pad + 32))).filter(ImageFilter.GaussianBlur(14))
        canvas.paste(band, (0, max(0, top_pad - 32)))
    if bot_pad > 16:
        y0 = top_pad + scaled_h
        band = canvas.crop((0, max(0, y0 - 32), width, min(height, y0 + 32))).filter(ImageFilter.GaussianBlur(14))
        canvas.paste(band, (0, max(0, y0 - 32)))

    Path(dst_path).parent.mkdir(parents=True, exist_ok=True)
    canvas.save(dst_path, "PNG")
    print(f"Saved seamless 2:1 Godot skybox: {dst_path} ({width}x{height})")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 tools/make_godot_skybox.py <input.png> <output.png>")
        sys.exit(1)
    make_godot_skybox(sys.argv[1], sys.argv[2])
