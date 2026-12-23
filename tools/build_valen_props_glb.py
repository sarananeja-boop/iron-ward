"""
High-Craft Multi-Material 2K PBR GLB Asset Suite for Act 0 Valen (7 Hero Assets):
  1. pale_tithe_dreadnought.glb — Colossal Gothic Bone-Cathedral Dreadnought (12_pale_tithe_dreadnought_3q.png)
  2. valen_windmill.glb         — Highland Stone Windmill with separate rotating WindmillRotor node (13_valen_windmill_prop.png)
  3. valen_quarter_house.glb    — Terraced Damascus Sandstone & Plaster Quarter House w/ Awning & Amphorae (14_valen_quarter_house.png)
  4. valen_citadel_backdrop.glb — Multi-Tiered Pale-Limestone Upper-House Citadel w/ Sky-Arches (16_valen_citadel_backdrop.png)
  5. valen_memorial_chime.glb   — Inscribed Fieldstone Stele w/ Verdigris Bronze Chimes & Ribbons (17_valen_memorial_chime.png)
  6. valen_dock_capstan.glb     — Sky-Dock Mooring Bollard, Staved Oak Capstan & Coiled Iron Chains (15_valen_dock_capstan_prop.png)
  7. valen_oil_crate.glb        — Iron-Strapped Lamp-Oil Flask Crate w/ Corked Amber Flasks & Brass Lantern (15_valen_dock_capstan_prop.png)

Uses real CC0 Poly Haven 2K PBR textures (sandstone ashlar, clay plaster, oak planks, clay roof tiles,
forged metal plate, rough woven linen) and clean glTF 2.0 multi-material binary output for Godot 4.7.2.
"""

import io
import json
import math
import os
import struct
import sys
import numpy as np
from PIL import Image

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEX_DIR = os.path.join(REPO, "assets/textures")
VALEN_TEX = os.path.join(TEX_DIR, "valen")
OUT_DIR = os.path.join(REPO, "assets/props/valen")

sys.path.insert(0, os.path.join(REPO, "tools"))
from build_ashen_reed_glb import (
    MeshBuilder,
    load_resized_jpg_bytes,
    make_mr_jpg_bytes,
    make_marrow_crystal_jpg,
    make_leaded_amber_glass_jpg,
)


# ---------------------------------------------------------------------------
# Shared Multi-Node GLB Exporter (supports separate animated sub-nodes like WindmillRotor!)
# ---------------------------------------------------------------------------
def build_shared_textures(add_tex):
    t = {}
    t["ashlar_d"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "large_sandstone_blocks_01_diff.jpg"), 1024))
    t["ashlar_n"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "large_sandstone_blocks_01_nor.jpg"), 1024))
    t["ashlar_mr"] = add_tex(make_mr_jpg_bytes(os.path.join(VALEN_TEX, "large_sandstone_blocks_01_rough.jpg"), 0.0, 1024))

    t["plaster_d"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "clay_plaster_diff.jpg"), 1024))
    t["plaster_n"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "clay_plaster_nor.jpg"), 1024))
    t["plaster_mr"] = add_tex(make_mr_jpg_bytes(os.path.join(VALEN_TEX, "clay_plaster_rough.jpg"), 0.0, 1024))

    t["oak_d"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "oak_wood_planks_diff.jpg"), 1024))
    t["oak_n"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "oak_wood_planks_nor.jpg"), 1024))
    t["oak_mr"] = add_tex(make_mr_jpg_bytes(os.path.join(VALEN_TEX, "oak_wood_planks_rough.jpg"), 0.0, 1024))

    t["roof_d"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "clay_roof_tiles_02_diff.jpg"), 1024))
    t["roof_n"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "clay_roof_tiles_02_nor.jpg"), 1024))

    t["metal_d"] = add_tex(load_resized_jpg_bytes(os.path.join(TEX_DIR, "metal_plate_02_diffuse.jpg"), 1024))
    t["metal_n"] = add_tex(load_resized_jpg_bytes(os.path.join(TEX_DIR, "metal_plate_02_nor_gl.jpg"), 1024))
    t["metal_mr"] = add_tex(make_mr_jpg_bytes(os.path.join(TEX_DIR, "metal_plate_02_rough.jpg"), 0.86, 1024))

    t["linen_d"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "rough_linen_diff.jpg"), 1024))
    t["linen_n"] = add_tex(load_resized_jpg_bytes(os.path.join(VALEN_TEX, "rough_linen_nor.jpg"), 1024))

    t["crystal"] = add_tex(make_marrow_crystal_jpg(512))
    t["amber"] = add_tex(make_leaded_amber_glass_jpg(512))
    return t


def make_material_library(t):
    return {
        "SandstoneAshlar": {
            "name": "SandstoneAshlar",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.88, 0.80, 0.68, 1.0],
                "baseColorTexture": {"index": t["ashlar_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.90,
                "metallicRoughnessTexture": {"index": t["ashlar_mr"]},
            },
            "normalTexture": {"index": t["ashlar_n"], "scale": 1.45},
        },
        "PaleLimestone": {
            "name": "PaleLimestone",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.94, 0.90, 0.82, 1.0],
                "baseColorTexture": {"index": t["ashlar_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.86,
                "metallicRoughnessTexture": {"index": t["ashlar_mr"]},
            },
            "normalTexture": {"index": t["ashlar_n"], "scale": 1.25},
        },
        "WarmPlaster": {
            "name": "WarmPlaster",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.90, 0.82, 0.70, 1.0],
                "baseColorTexture": {"index": t["plaster_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.92,
                "metallicRoughnessTexture": {"index": t["plaster_mr"]},
            },
            "normalTexture": {"index": t["plaster_n"], "scale": 1.2},
        },
        "CliffRock": {
            "name": "CliffRock",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.64, 0.56, 0.46, 1.0],
                "baseColorTexture": {"index": t["ashlar_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.94,
            },
            "normalTexture": {"index": t["ashlar_n"], "scale": 1.65},
        },
        "DarkBasalt": {
            "name": "DarkBasalt",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.22, 0.22, 0.25, 1.0],
                "baseColorTexture": {"index": t["ashlar_d"]},
                "metallicFactor": 0.14, "roughnessFactor": 0.80,
                "metallicRoughnessTexture": {"index": t["ashlar_mr"]},
            },
            "normalTexture": {"index": t["ashlar_n"], "scale": 1.6},
        },
        "BleachedBone": {
            "name": "BleachedBone",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.80, 0.75, 0.64, 1.0],
                "baseColorTexture": {"index": t["plaster_d"]},
                "metallicFactor": 0.02, "roughnessFactor": 0.74,
                "metallicRoughnessTexture": {"index": t["plaster_mr"]},
            },
            "normalTexture": {"index": t["plaster_n"], "scale": 1.35},
        },
        "WeatheredOak": {
            "name": "WeatheredOak",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.66, 0.54, 0.42, 1.0],
                "baseColorTexture": {"index": t["oak_d"]},
                "metallicFactor": 0.02, "roughnessFactor": 0.88,
                "metallicRoughnessTexture": {"index": t["oak_mr"]},
            },
            "normalTexture": {"index": t["oak_n"], "scale": 1.35},
        },
        "DarkOak": {
            "name": "DarkOak",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.40, 0.30, 0.22, 1.0],
                "baseColorTexture": {"index": t["oak_d"]},
                "metallicFactor": 0.04, "roughnessFactor": 0.86,
                "metallicRoughnessTexture": {"index": t["oak_mr"]},
            },
            "normalTexture": {"index": t["oak_n"], "scale": 1.3},
        },
        "RoofShingle": {
            "name": "RoofShingle",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.58, 0.48, 0.39, 1.0],
                "baseColorTexture": {"index": t["roof_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.86,
            },
            "normalTexture": {"index": t["roof_n"], "scale": 1.45},
        },
        "ForgedIron": {
            "name": "ForgedIron",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.25, 0.26, 0.28, 1.0],
                "baseColorTexture": {"index": t["metal_d"]},
                "metallicFactor": 0.88, "roughnessFactor": 0.46,
                "metallicRoughnessTexture": {"index": t["metal_mr"]},
            },
            "normalTexture": {"index": t["metal_n"], "scale": 1.25},
        },
        "VerdigrisBronze": {
            "name": "VerdigrisBronze",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.42, 0.62, 0.52, 1.0],
                "baseColorTexture": {"index": t["metal_d"]},
                "metallicFactor": 0.72, "roughnessFactor": 0.44,
                "metallicRoughnessTexture": {"index": t["metal_mr"]},
            },
            "normalTexture": {"index": t["metal_n"], "scale": 1.15},
        },
        "AgedBrass": {
            "name": "AgedBrass",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.76, 0.62, 0.34, 1.0],
                "baseColorTexture": {"index": t["metal_d"]},
                "metallicFactor": 0.84, "roughnessFactor": 0.36,
                "metallicRoughnessTexture": {"index": t["metal_mr"]},
            },
            "normalTexture": {"index": t["metal_n"], "scale": 1.05},
        },
        "WarmCanvas": {
            "name": "WarmCanvas",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.90, 0.82, 0.68, 1.0],
                "baseColorTexture": {"index": t["linen_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.94,
            },
            "normalTexture": {"index": t["linen_n"], "scale": 1.0},
            "doubleSided": True,
        },
        "OchreAwning": {
            "name": "OchreAwning",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.84, 0.64, 0.40, 1.0],
                "baseColorTexture": {"index": t["linen_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.94,
            },
            "normalTexture": {"index": t["linen_n"], "scale": 1.05},
            "doubleSided": True,
        },
        "GoldBanner": {
            "name": "GoldBanner",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.88, 0.62, 0.18, 1.0],
                "baseColorTexture": {"index": t["linen_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.86,
            },
            "normalTexture": {"index": t["linen_n"], "scale": 0.9},
            "doubleSided": True,
        },
        "TatteredBlack": {
            "name": "TatteredBlack",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.14, 0.14, 0.16, 1.0],
                "baseColorTexture": {"index": t["linen_d"]},
                "metallicFactor": 0.0, "roughnessFactor": 0.96,
            },
            "normalTexture": {"index": t["linen_n"], "scale": 1.1},
            "doubleSided": True,
        },
        "Terracotta": {
            "name": "Terracotta",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.74, 0.44, 0.30, 1.0],
                "baseColorTexture": {"index": t["plaster_d"]},
                "metallicFactor": 0.04, "roughnessFactor": 0.62,
            },
            "normalTexture": {"index": t["plaster_n"], "scale": 0.7},
        },
        "AmberOilGlass": {
            "name": "AmberOilGlass",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.64, 0.34, 0.10, 1.0],
                "metallicFactor": 0.08, "roughnessFactor": 0.16,
            },
        },
        "CandleWax": {
            "name": "CandleWax",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.95, 0.88, 0.72, 1.0],
                "metallicFactor": 0.0, "roughnessFactor": 0.55,
            },
            "emissiveFactor": [0.45, 0.30, 0.10],
        },
        "WarmLanternGlass": {
            "name": "WarmLanternGlass",
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 0.90, 0.72, 1.0],
                "baseColorTexture": {"index": t["amber"]},
                "metallicFactor": 0.1, "roughnessFactor": 0.18,
            },
            "emissiveTexture": {"index": t["amber"]},
            "emissiveFactor": [1.0, 0.78, 0.48],
        },
        "FirstMarrowCore": {
            "name": "FirstMarrowCore",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.72, 0.94, 1.0, 1.0],
                "baseColorTexture": {"index": t["crystal"]},
                "metallicFactor": 0.18, "roughnessFactor": 0.12,
            },
            "emissiveTexture": {"index": t["crystal"]},
            "emissiveFactor": [0.48, 0.84, 1.0],
        },
    }


def export_multi_node_glb(root_name: str, parts: list, out_path: str):
    """
    parts: list of dicts: {"name": str, "mb": MeshBuilder, "translation": [x,y,z]}
    Packs ONLY the textures & materials actually referenced by parts so every GLB stays super compact!
    """
    bin_chunks, buffer_views, accessors, images, textures = [], [], [], [], []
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

    # Determine which material names are actually used across all parts
    used_mats = []
    for p in parts:
        mb = p["mb"]
        for m in mb.mat_names:
            if mb.pos[m] and m not in used_mats:
                used_mats.append(m)

    # Lazily load only needed texture packs
    tex_lib = build_shared_textures(add_tex)
    mat_lib = make_material_library(tex_lib)
    materials = [mat_lib[m] for m in used_mats]
    mat_idx_map = {m: i for i, m in enumerate(used_mats)}

    nodes = [{"name": root_name, "children": []}]
    meshes = []
    total_verts, total_tris = 0, 0

    for p in parts:
        mb = p["mb"]
        prims = []
        for m_name in mb.mat_names:
            if not mb.pos[m_name]:
                continue
            P = np.vstack(mb.pos[m_name]).astype(np.float32)
            N = np.vstack(mb.nor[m_name]).astype(np.float32)
            N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-8)
            U = np.vstack(mb.uv[m_name]).astype(np.float32)
            I = np.concatenate(mb.idx[m_name]).astype(np.uint32)
            total_verts += len(P)
            total_tris += len(I) // 3
            prims.append({
                "attributes": {
                    "POSITION": add_acc(P, 5126, "VEC3", target=34962, include_minmax=True),
                    "NORMAL": add_acc(N, 5126, "VEC3", target=34962),
                    "TEXCOORD_0": add_acc(U, 5126, "VEC2", target=34962),
                },
                "indices": add_acc(I, 5125, "SCALAR", target=34963),
                "material": mat_idx_map[m_name],
            })
        if not prims:
            continue
        mesh_idx = len(meshes)
        meshes.append({"name": p["name"] + "Mesh", "primitives": prims})
        node = {"name": p["name"], "mesh": mesh_idx}
        if "translation" in p and p["translation"] is not None:
            node["translation"] = [float(x) for x in p["translation"]]
        node_idx = len(nodes)
        nodes.append(node)
        nodes[0]["children"].append(node_idx)

    bin_bytes = b"".join(bin_chunks)
    gltf = {
        "asset": {"version": "2.0", "generator": "CosmicHybridRPG-ValenPropSuite"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": nodes,
        "meshes": meshes,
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
    print(f"  [OK] {os.path.basename(out_path):32s} verts={total_verts:6,d} tris={total_tris:6,d} size={os.path.getsize(out_path)/1e6:.2f} MB")


# ---------------------------------------------------------------------------
# 1. PALE TITHE BONE-CATHEDRAL DREADNOUGHT (48m long, bow -Z, stern +Z)
# ---------------------------------------------------------------------------
def build_dreadnought():
    mats = ["BleachedBone", "DarkBasalt", "ForgedIron", "TatteredBlack", "FirstMarrowCore", "WarmLanternGlass"]
    mb = MeshBuilder(mats)

    # Massive dorsal & ventral skeletal spine columns (Z = -18 .. +22)
    mb.add_tube("BleachedBone", [[0, 4.2, z] for z in np.linspace(-18, 22, 22)],
                [1.3 + 0.5 * math.sin(s * math.pi) for s in np.linspace(0, 1, 22)], segs=10)
    mb.add_tube("BleachedBone", [[0, -6.5, z] for z in np.linspace(-15, 20, 20)],
                [1.1 + 0.4 * math.sin(s * math.pi) for s in np.linspace(0, 1, 20)], segs=10)
    # Jagged dorsal vertebrae spines along upper ridge
    for z in np.linspace(-16, 18, 18):
        mb.add_cylinder("BleachedBone", [0, 4.5, z], [0, 7.2, z + 0.6], 0.55, 0.14, segs=6)
        mb.add_cylinder("BleachedBone", [0, -6.8, z], [0, -8.8, z + 0.4], 0.45, 0.12, segs=6)

    # 11 Colossal Curved Bleached-Bone Ribs forming the open hollow skeletal ribcage!
    for i, z in enumerate(np.linspace(-14.5, 16.5, 11)):
        s = i / 10.0
        env = math.sin(0.15 * math.pi + s * 0.72 * math.pi)
        rx = 7.4 * env + 1.8
        ry_top = 4.4 * env + 0.8
        ry_bot = -6.6 * env - 0.8
        for side in (-1.0, 1.0):
            pts = []
            rads = []
            for k in range(13):
                a = -math.pi * 0.48 + (k / 12.0) * math.pi * 0.96
                x = side * (math.cos(a) * rx)
                y = -1.1 + math.sin(a) * (0.5 * (ry_top - ry_bot))
                z_cur = z + math.cos(a) * 0.95
                pts.append([x, y, z_cur])
                rads.append(0.46 + 0.22 * math.cos(a))
            mb.add_tube("BleachedBone", pts, rads, segs=8)

    # Heavy Riveted Forged-Iron Belt Straps clamping around the skeletal ribcage!
    for y_belt in [-2.6, 0.6]:
        for side in (-1.0, 1.0):
            b_pts = []
            for z in np.linspace(-14.5, 16.5, 16):
                s = (z + 14.5) / 31.0
                env = math.sin(0.15 * math.pi + s * 0.72 * math.pi)
                rx = 7.4 * env + 2.05
                b_pts.append([side * rx * 0.96, y_belt, z])
            mb.add_tube("ForgedIron", b_pts, 0.34, segs=6)

    # Blazing Multifaceted First Marrow Crystal Core suspended inside the hollow ribcage!
    mb.add_crystal_shard("FirstMarrowCore", (0, -1.0, 0.5), (0, 0.05, 1.0), length=15.5, radius=4.2, facets=7, taper_tip=0.35)
    for ang_deg in range(0, 360, 45):
        a = math.radians(ang_deg)
        mb.add_crystal_shard("FirstMarrowCore", (math.cos(a) * 2.2, -1.0 + math.sin(a) * 1.8, (ang_deg % 90 - 45) * 0.08),
                             (math.cos(a) * 0.6, math.sin(a) * 0.5, 0.65), length=8.5, radius=1.8, facets=6, taper_tip=0.42)

    # Sculpted Fanged Giant Bone-Skull Armored Prow (tapered cranium + cheekbones + lower jaw, Z = -17 .. -26)!
    mb.add_tube("BleachedBone", [[0, 1.4, -17.0], [0, 1.6, -20.5], [0, 1.2, -23.6], [0, 0.5, -24.8]], [4.2, 4.0, 3.1, 1.8], segs=10)
    mb.add_tube("BleachedBone", [[0, -3.4, -17.5], [0, -3.6, -21.2], [0, -3.2, -24.4]], [3.2, 2.9, 1.8], segs=10)
    # Dark basalt spiked armored browplate & colossal iron ram horns!
    mb.add_box("DarkBasalt", (0, 4.2, -21.2), (8.2, 1.8, 7.2), rot_deg=(14, 0, 0))
    mb.add_box("DarkBasalt", (0, -4.8, -21.6), (6.8, 1.6, 6.6), rot_deg=(-14, 0, 0))
    for side in (-1.0, 1.0):
        # Deep hollow dark eye sockets + cheekbone ridges + colossal ram horns
        mb.add_cylinder("DarkBasalt", [side * 2.2, 1.8, -23.2], [side * 2.5, 1.8, -24.5], 1.15, 0.95, segs=8)
        mb.add_cylinder("ForgedIron", [side * 3.6, 4.2, -19.8], [side * 5.2, 7.8, -26.8], 0.68, 0.10, segs=6)
        mb.add_cylinder("ForgedIron", [side * 3.4, -4.6, -20.2], [side * 4.8, -6.5, -26.8], 0.62, 0.10, segs=6)
        mb.add_cylinder("ForgedIron", [side * 3.8, -1.0, -20.6], [side * 5.4, -1.5, -25.6], 0.46, 0.08, segs=6)
    # 12 Giant Curved Ivory Fangs lining the gaping prow maw!
    for fx in np.linspace(-2.4, 2.4, 6):
        mb.add_cylinder("BleachedBone", [fx, -0.3, -23.9], [fx * 0.94, -2.3, -24.6], 0.34, 0.05, segs=6)
        mb.add_cylinder("BleachedBone", [fx, -3.5, -23.8], [fx * 0.94, -1.7, -24.4], 0.30, 0.05, segs=6)

    # Towering Dark-Basalt Gothic Cathedral Superstructure crowning the Dreadnought's back!
    mb.add_box("DarkBasalt", (0, 8.2, 6.5), (10.5, 6.8, 22.0))
    mb.add_box("DarkBasalt", (0, 13.5, 8.0), (8.2, 5.2, 16.5))
    # Pointed Gothic Nave Roof & Flying Buttress Arches!
    mb.add_box("DarkBasalt", (0, 17.5, 8.0), (5.2, 3.6, 15.8), rot_deg=(0, 0, 45))
    for bz in np.linspace(-2.5, 16.5, 7):
        for side in (-1.0, 1.0):
            mb.add_cylinder("DarkBasalt", [side * 7.2, 4.0, bz], [side * 4.4, 13.8, bz], 0.55, 0.42, segs=6)
            mb.add_cylinder("DarkBasalt", [side * 7.2, 4.0, bz], [side * 7.2, 11.2, bz], 0.62, 0.48, segs=6)
            mb.add_cylinder("DarkBasalt", [side * 7.2, 11.2, bz], [side * 7.2, 14.4, bz], 0.50, 0.06, segs=4)

    # Grand Central Gothic Cathedral Spire + 4 Flanking Pointed Belfry Steeples!
    spires = [
        (0.0, 14.0, 7.5, 3.8, 12.5, 11.5),
        (-4.6, 11.0, 13.5, 2.4, 9.0, 7.8),
        (4.6, 11.0, 13.5, 2.4, 9.0, 7.8),
        (-4.2, 11.0, -1.5, 2.2, 8.5, 7.2),
        (4.2, 11.0, -1.5, 2.2, 8.5, 7.2),
        (0.0, 10.5, 17.8, 2.8, 8.2, 6.8),
    ]
    for sx, sy, sz, sw, sh, tip_h in spires:
        mb.add_box("DarkBasalt", (sx, sy + sh * 0.5, sz), (sw, sh, sw))
        mb.add_cylinder("DarkBasalt", [sx, sy + sh, sz], [sx, sy + sh + tip_h, sz], sw * 0.65, 0.08, segs=4)
        # Crown pinnacles around spire base
        for px in (-sw * 0.48, sw * 0.48):
            for pz in (-sw * 0.48, sw * 0.48):
                mb.add_cylinder("DarkBasalt", [sx + px, sy + sh, sz + pz], [sx + px, sy + sh + tip_h * 0.36, sz + pz], 0.36, 0.05, segs=4)

    # Glowing Pale-Blue Rose Window on the Gothic Cathedral facade!
    mb.add_cylinder("FirstMarrowCore", [0, 13.8, -0.35], [0, 13.8, -0.15], 2.2, 2.2, segs=12)

    # Dangling Iron Chains, Hanging Gibbet Cages & Tattered Dark War-Banners underneath the ribcage!
    for side in (-1.0, 1.0):
        mb.add_catenary_rope("ForgedIron", [side * 4.5, -5.5, -16.0], [side * 5.8, -6.2, -2.0], sag=4.2, radius=0.16, steps=12)
        mb.add_catenary_rope("ForgedIron", [side * 5.8, -6.2, -2.0], [side * 4.8, -5.5, 14.0], sag=4.5, radius=0.16, steps=12)
        for bz in [-10.0, 0.0, 10.5]:
            # Hanging iron gibbet cage
            mb.add_cylinder("ForgedIron", [side * 5.2, -6.0, bz], [side * 5.2, -11.5, bz], 0.12, 0.12, segs=5)
            mb.add_cylinder("ForgedIron", [side * 5.2, -11.5, bz], [side * 5.2, -14.0, bz], 0.85, 0.78, segs=8)
            # Tapered tattered dark war-banner hanging beneath ribs
            ban = np.zeros((5, 2, 3), dtype=np.float64)
            for bi, s in enumerate(np.linspace(0, 1, 5)):
                hw = 1.2 * (1.0 - 0.65 * s)
                sway = 0.45 * math.sin(s * 3.2)
                by = -6.2 - s * 6.8
                ban[bi, 0] = [side * 6.0 + sway, by, bz + 3.0 - hw]
                ban[bi, 1] = [side * 6.0 + sway, by, bz + 3.0 + hw]
            mb.add_loft("TatteredBlack", ban, u_scale=0.3, v_scale=0.3, smooth=True)

    export_multi_node_glb("PaleTitheDreadnought", [{"name": "DreadnoughtBody", "mb": mb}], os.path.join(OUT_DIR, "pale_tithe_dreadnought.glb"))


# ---------------------------------------------------------------------------
# 2. VALEN HIGHLAND WINDMILL (12.5m tall, WITH SEPARATE ANIMATED WindmillRotor!)
# ---------------------------------------------------------------------------
def build_windmill():
    mats = ["SandstoneAshlar", "WeatheredOak", "DarkOak", "RoofShingle", "ForgedIron", "WarmCanvas"]
    mb_tower = MeshBuilder(mats)

    # Grounded tapered round sandstone ashlar tower (extends -1.2m below Y=0 for cliff lock!)
    mb_tower.add_cylinder("SandstoneAshlar", [0, -1.2, 0], [0, 8.6, 0], 2.95, 2.02, segs=18, uv_scale=0.38)
    # Stone plinth molding ring + carved 3-step entrance stoop
    mb_tower.add_cylinder("SandstoneAshlar", [0, -0.1, 0], [0, 0.45, 0], 3.12, 3.04, segs=18)
    for si in range(3):
        mb_tower.add_box("SandstoneAshlar", (0, 0.12 + si * 0.18, 2.95 + (2 - si) * 0.28), (1.75 + (2 - si) * 0.18, 0.22, 0.55))

    # Recessed arched wooden front door with heavy lintel & forged-iron strap hinges!
    mb_tower.add_box("SandstoneAshlar", (0, 2.48, 2.66), (1.72, 0.28, 0.42))
    mb_tower.add_box("WeatheredOak", (0, 1.38, 2.62), (1.22, 2.15, 0.20))
    for hy in [0.75, 1.95]:
        mb_tower.add_box("ForgedIron", (-0.18, hy, 2.74), (0.88, 0.08, 0.04))

    # Recessed shuttered windows around mid & upper tower
    for wy, ang in [(5.4, 15), (3.8, -55), (5.5, -105)]:
        rad = math.radians(ang)
        r_at_y = 2.95 - (wy / 9.8) * 0.93
        wx, wz = math.sin(rad) * r_at_y, math.cos(rad) * r_at_y
        mb_tower.add_box("DarkOak", (wx, wy, wz), (0.92, 1.05, 0.28), rot_deg=(0, ang, 0))
        mb_tower.add_box("WeatheredOak", (wx + math.cos(rad) * 0.58, wy, wz - math.sin(rad) * 0.58), (0.38, 0.96, 0.10), rot_deg=(0, ang + 20, 0))
        mb_tower.add_box("WeatheredOak", (wx - math.cos(rad) * 0.58, wy, wz + math.sin(rad) * 0.58), (0.38, 0.96, 0.10), rot_deg=(0, ang - 20, 0))

    # Side cantilevered wooden hoist balcony & pulley jib crane (left side -X, matching 13_valen_windmill_prop.png!)
    mb_tower.add_box("WeatheredOak", (-2.65, 3.85, 0.95), (1.35, 0.14, 1.45))
    mb_tower.add_box("DarkOak", (-2.45, 3.45, 0.95), (1.25, 0.14, 0.16), rot_deg=(0, 0, 34))
    for px, pz in [(-3.25, 0.30), (-3.25, 1.60), (-2.15, 0.30), (-2.15, 1.60)]:
        mb_tower.add_cylinder("DarkOak", [px, 3.88, pz], [px, 4.78, pz], 0.055, 0.055, segs=6)
    mb_tower.add_box("DarkOak", (-3.25, 4.78, 0.95), (0.09, 0.09, 1.38))
    mb_tower.add_box("DarkOak", (-2.70, 4.78, 0.30), (1.15, 0.09, 0.09))
    mb_tower.add_box("DarkOak", (-2.70, 4.78, 1.60), (1.15, 0.09, 0.09))
    # Overhead wooden hoist beam + pulley wheel & dangling rope
    mb_tower.add_box("DarkOak", (-2.55, 5.85, 0.95), (1.65, 0.16, 0.16))
    mb_tower.add_cylinder("ForgedIron", [-3.15, 5.55, 0.88], [-3.15, 5.55, 1.02], 0.16, 0.16, segs=10)
    mb_tower.add_cylinder("WarmCanvas", [-3.15, 5.50, 0.95], [-3.15, 2.25, 0.95], 0.028, 0.028, segs=5)

    # Ground-level wooden cellar hatch lean-to on right side (+X)
    mb_tower.add_box("WeatheredOak", (2.35, 0.82, 1.65), (1.45, 1.45, 1.35), rot_deg=(0, -25, 0))
    mb_tower.add_box("DarkOak", (2.38, 1.62, 1.65), (1.58, 0.14, 1.48), rot_deg=(18, -25, 0))

    # Conical Weathered Shingle Roof Cap + Eaves Brackets + Dormer Housing!
    mb_tower.add_cylinder("RoofShingle", [0, 8.45, 0], [0, 12.45, 0], 2.75, 0.14, segs=16, uv_scale=0.5)
    for k in range(12):
        a = k * 2.0 * math.pi / 12.0
        mb_tower.add_cylinder("DarkOak", [math.cos(a) * 1.98, 7.95, math.sin(a) * 1.98],
                              [math.cos(a) * 2.55, 8.48, math.sin(a) * 2.55], 0.08, 0.08, segs=6)
    # Front rotor axle dormer housing & rear roof dormer
    mb_tower.add_box("DarkOak", (0, 8.85, 1.55), (1.45, 1.35, 1.85))
    mb_tower.add_box("RoofShingle", (0, 9.75, 1.55), (1.72, 0.24, 2.15), rot_deg=(0, 0, 0))
    mb_tower.add_box("WeatheredOak", (1.35, 9.65, -0.55), (1.15, 1.05, 1.25))
    mb_tower.add_box("RoofShingle", (1.35, 10.35, -0.55), (1.35, 0.22, 1.45))

    # SEPARATE CHILD NODE: WindmillRotor (spins cleanly around local Z in act0_controller.gd!)
    mb_rotor = MeshBuilder(mats)
    # Heavy oak hub + forged-iron axle bands
    mb_rotor.add_cylinder("DarkOak", [0, 0, -0.45], [0, 0, 0.55], 0.44, 0.36, segs=12)
    mb_rotor.add_cylinder("ForgedIron", [0, 0, 0.20], [0, 0, 0.34], 0.41, 0.41, segs=12)
    mb_rotor.add_cylinder("ForgedIron", [0, 0, -0.25], [0, 0, -0.10], 0.46, 0.46, segs=12)

    # 4 Grand Timber-Lattice Sail Arms with Cross-Bars & Patched Warm Linen Canvas Sails!
    for bi in range(4):
        ang = math.radians(bi * 90.0 + 38.0)
        ca, sa = math.cos(ang), math.sin(ang)
        # Main heavy tapered spar (length 5.65m)
        p0 = [0.0, 0.0, 0.16]
        p1 = [ca * 5.65, sa * 5.65, 0.16]
        mb_rotor.add_cylinder("DarkOak", p0, p1, 0.13, 0.075, segs=8)
        # Perpendicular side rail of lattice frame (offset along tangent)
        tx, ty = -sa, ca
        l0 = [ca * 1.15 + tx * 1.32, sa * 1.15 + ty * 1.32, 0.22]
        l1 = [ca * 5.55 + tx * 1.32, sa * 5.55 + ty * 1.32, 0.22]
        mb_rotor.add_cylinder("WeatheredOak", l0, l1, 0.055, 0.045, segs=6)
        # 10 horizontal wooden lattice rungs!
        for ri in range(10):
            r = 1.15 + (ri / 9.0) * 4.40
            a_pt = [ca * r, sa * r, 0.19]
            b_pt = [ca * r + tx * 1.32, sa * r + ty * 1.32, 0.22]
            mb_rotor.add_cylinder("WeatheredOak", a_pt, b_pt, 0.036, 0.036, segs=5)
        # Draped Warm Canvas Sail Sheet lashed to the lattice!
        n_seg = 10
        sail_rings = np.zeros((n_seg, 4, 3), dtype=np.float64)
        for si in range(n_seg):
            frac = si / (n_seg - 1)
            r = 1.25 + frac * 4.18
            for ci, wf in enumerate([0.06, 0.45, 0.85, 1.24]):
                billow = 0.09 * math.sin(wf / 1.28 * math.pi) * (0.7 + 0.3 * math.sin(frac * math.pi))
                sail_rings[si, ci] = [ca * r + tx * wf, sa * r + ty * wf, 0.26 + billow]
        mb_rotor.add_loft("WarmCanvas", sail_rings, u_scale=0.65, v_scale=0.65, flip=False, smooth=True)

    export_multi_node_glb(
        "ValenWindmill",
        [
            {"name": "WindmillTower", "mb": mb_tower},
            {"name": "WindmillRotor", "mb": mb_rotor, "translation": [0.0, 8.85, 2.38]},
        ],
        os.path.join(OUT_DIR, "valen_windmill.glb"),
    )


# ---------------------------------------------------------------------------
# 3. VALEN TERRACED QUARTER HOUSE (matching 14_valen_quarter_house.png)
# ---------------------------------------------------------------------------
def build_quarter_house():
    mats = ["SandstoneAshlar", "WarmPlaster", "CliffRock", "WeatheredOak", "DarkOak", "ForgedIron", "OchreAwning", "Terracotta"]
    mb = MeshBuilder(mats)

    # Rugged stepped rocky sandstone plinth foundation (extends -0.6m below Y=0 -> ZERO floating!)
    mb.add_box("CliffRock", (0.0, -0.25, 0.15), (6.5, 0.72, 5.8))
    mb.add_box("SandstoneAshlar", (0.0, 0.18, 0.10), (6.1, 0.36, 5.4))

    # Main ground story: warm cracked Damascus lime-plaster + heavy stone corner quoins!
    mb.add_box("WarmPlaster", (0.0, 1.75, -0.10), (5.6, 3.10, 4.7))
    for cx in (-2.78, 2.78):
        for cz in (-2.42, 2.22):
            for qy in np.linspace(0.45, 3.05, 5):
                mb.add_box("SandstoneAshlar", (cx, qy, cz), (0.58, 0.42, 0.56))

    # Protruding round cedar ceiling log rafters (signature AC1 Damascus / Highland roof detail!)
    for rx in np.linspace(-2.5, 2.5, 8):
        mb.add_cylinder("DarkOak", [rx, 3.25, -2.95], [rx, 3.25, 2.75], 0.11, 0.11, segs=7)
    # Stone rooftop cornice & stepped crenelated parapet walls!
    mb.add_box("SandstoneAshlar", (0.0, 3.45, -0.10), (5.95, 0.32, 5.05))
    mb.add_box("SandstoneAshlar", (-2.78, 3.92, -0.10), (0.38, 0.72, 4.95))
    mb.add_box("SandstoneAshlar", (2.78, 3.92, -0.10), (0.38, 0.72, 4.95))
    mb.add_box("SandstoneAshlar", (0.0, 3.92, -2.42), (5.85, 0.72, 0.38))
    mb.add_box("SandstoneAshlar", (-1.55, 3.92, 2.24), (2.45, 0.72, 0.38))
    mb.add_box("SandstoneAshlar", (1.95, 3.92, 2.24), (1.75, 0.72, 0.38))

    # Upper rooftop room turret + protruding cedar rafters + wooden ladder!
    mb.add_box("WarmPlaster", (0.85, 4.82, -0.65), (2.95, 2.45, 2.75))
    for rx in np.linspace(-0.45, 2.15, 5):
        mb.add_cylinder("DarkOak", [rx, 6.02, -2.25], [rx, 6.02, 0.95], 0.085, 0.085, segs=6)
    mb.add_box("SandstoneAshlar", (0.85, 6.18, -0.65), (3.18, 0.24, 2.95))
    # Upper wooden door & shuttered window
    mb.add_box("WeatheredOak", (-0.64, 4.65, -0.55), (0.14, 1.75, 0.92))
    mb.add_box("DarkOak", (0.95, 4.95, 0.74), (0.86, 0.95, 0.14))
    # Wooden ladder leaning up against upper rooftop turret!
    for lx in (-0.98, -0.58):
        mb.add_cylinder("DarkOak", [lx, 3.60, 0.85], [lx, 6.15, 0.22], 0.045, 0.045, segs=6)
    for ri in range(7):
        f = (ri + 0.5) / 7.0
        mb.add_cylinder("WeatheredOak", [-0.98, 3.60 + f * 2.55, 0.85 - f * 0.63],
                        [-0.58, 3.60 + f * 2.55, 0.85 - f * 0.63], 0.032, 0.032, segs=5)

    # Carved front stone stoop stairs + recessed iron-strapped oak plank front door!
    for si in range(3):
        mb.add_box("SandstoneAshlar", (-1.15, 0.18 + si * 0.18, 2.75 + (2 - si) * 0.34), (1.95, 0.22, 0.50))
    mb.add_box("DarkOak", (-1.15, 2.48, 2.28), (1.68, 0.22, 0.32))
    mb.add_box("WeatheredOak", (-1.15, 1.38, 2.26), (1.28, 2.12, 0.16))
    for hy in [0.78, 1.92]:
        mb.add_box("ForgedIron", (-1.32, hy, 2.36), (0.88, 0.07, 0.04))

    # Draped Patched Ochre-Linen Timber Lean-To Awning + Clustered Terracotta Clay Oil Amphorae!
    for px in (0.45, 2.65):
        mb.add_cylinder("DarkOak", [px, 0.15, 4.05], [px, 2.15, 4.05], 0.085, 0.075, segs=7)
        mb.add_cylinder("DarkOak", [px, 2.68, 2.28], [px, 2.10, 4.22], 0.07, 0.065, segs=7)
    mb.add_cylinder("DarkOak", [0.35, 2.12, 4.08], [2.75, 2.12, 4.08], 0.07, 0.07, segs=7)
    # Softly draped cloth canopy over poles!
    aw_rings = np.zeros((7, 7, 3), dtype=np.float64)
    for i, u in enumerate(np.linspace(0.0, 1.0, 7)):
        for j, v in enumerate(np.linspace(0.0, 1.0, 7)):
            ax = 0.40 + u * 2.30
            az = 2.28 + v * 1.90
            sag = -0.14 * math.sin(u * math.pi) * math.sin(v * math.pi)
            ay = 2.72 * (1.0 - v) + 2.15 * v + sag
            aw_rings[i, j] = [ax, ay, az]
    mb.add_loft("OchreAwning", aw_rings, u_scale=0.8, v_scale=0.8, flip=True, smooth=True)

    # Turned Terracotta Clay Oil Amphorae clustered under the awning (lathed vase profiles!)
    def add_amphora(x, y, z, scale=1.0):
        prof = [
            (0.00, 0.00), (0.14, 0.02), (0.24, 0.18), (0.28, 0.42),
            (0.24, 0.62), (0.13, 0.76), (0.12, 0.88), (0.17, 0.94), (0.11, 0.94),
        ]
        segs = 12
        rings = np.zeros((len(prof), segs, 3), dtype=np.float64)
        for i, (r, h) in enumerate(prof):
            for j in range(segs):
                a = j * 2.0 * math.pi / segs
                rings[i, j] = [x + math.cos(a) * r * scale, y + h * scale, z + math.sin(a) * r * scale]
        mb.add_loft("Terracotta", rings, u_scale=1.2, v_scale=1.2, closed_ring=True, flip=False, smooth=True)

    for ax, az, asc in [
        (0.75, 2.85, 0.85), (1.28, 3.25, 1.05), (1.82, 2.90, 0.92),
        (2.28, 3.35, 1.12), (1.58, 3.65, 0.72), (0.95, 3.60, 0.68),
    ]:
        add_amphora(ax, 0.34, az, asc)

    export_multi_node_glb("ValenQuarterHouse", [{"name": "QuarterHouseMesh", "mb": mb}], os.path.join(OUT_DIR, "valen_quarter_house.glb"))


# ---------------------------------------------------------------------------
# 4. UPPER-HOUSE PALE-LIMESTONE CITADEL BACKDROP (85m wide, matching 16_valen_citadel_backdrop.png)
# ---------------------------------------------------------------------------
def build_citadel():
    mats = ["PaleLimestone", "CliffRock", "RoofShingle", "GoldBanner", "WarmLanternGlass"]
    mb = MeshBuilder(mats)

    # Massive craggy sandstone mountain plateau base
    mb.add_box("CliffRock", (0, -2.0, 0), (84.0, 26.0, 52.0))
    mb.add_box("CliffRock", (4.0, 12.0, -4.0), (54.0, 16.0, 34.0))
    mb.add_box("CliffRock", (-22.0, 6.0, 10.0), (26.0, 14.0, 22.0))
    mb.add_box("CliffRock", (28.0, 5.0, 12.0), (24.0, 14.0, 22.0))

    # Helper: fortified limestone square tower with crenellations & golden Upper-House banners!
    def add_keep_tower(x, y_base, z, w, h, d, banner=False, roof_pyramid=False):
        mb.add_box("PaleLimestone", (x, y_base + h * 0.5, z), (w, h, d))
        # Molded battlement cornice collar
        mb.add_box("PaleLimestone", (x, y_base + h + 0.6, z), (w + 1.2, 1.2, d + 1.2))
        # Crenellated merlons around top rim
        for mx in np.linspace(-w * 0.45, w * 0.45, 4):
            mb.add_box("PaleLimestone", (x + mx, y_base + h + 1.8, z + d * 0.52), (w * 0.18, 1.4, 0.7))
            mb.add_box("PaleLimestone", (x + mx, y_base + h + 1.8, z - d * 0.52), (w * 0.18, 1.4, 0.7))
        if roof_pyramid:
            mb.add_cylinder("RoofShingle", [x, y_base + h + 1.2, z], [x, y_base + h + 6.5, z], w * 0.65, 0.25, segs=4)
        if banner:
            mb.add_box("GoldBanner", (x, y_base + h * 0.65, z + d * 0.54), (2.2, min(11.0, h * 0.48), 0.25))

    # Tier 1: Outer Fortified Curtain Walls, Gatehouse & Corner Bastions
    mb.add_box("PaleLimestone", (0, 14.0, 18.5), (72.0, 11.0, 3.6))
    add_keep_tower(-24.0, 9.0, 19.0, 10.5, 16.0, 9.5, banner=True)  # West gatehouse bastion
    add_keep_tower(24.0, 9.0, 19.0, 10.5, 17.5, 9.5, banner=True)   # East bastion
    add_keep_tower(-36.0, 8.0, 12.0, 8.0, 18.0, 8.0, roof_pyramid=True)
    add_keep_tower(36.0, 8.0, 10.0, 8.5, 19.0, 8.5, banner=True)

    # Tier 2: Mid-Plateau Palace Halls, Colonnaded Galleries & Double-Tiered Sky-Viaduct Arches!
    add_keep_tower(-14.0, 16.0, 2.0, 13.0, 26.0, 12.0, banner=True)
    add_keep_tower(28.0, 16.0, -4.0, 9.5, 32.0, 9.5, roof_pyramid=True)
    # Dramatic double-tier stone bridge arches spanning between West Keep and Grand Citadel!
    for ay in (24.0, 34.5):
        mb.add_box("PaleLimestone", (-2.0, ay, 0.0), (16.5, 2.6, 4.2))
        mb.add_box("PaleLimestone", (-2.0, ay - 6.0, 0.0), (3.4, 11.5, 4.6))
    mb.add_box("PaleLimestone", (19.0, 33.0, -4.0), (14.5, 2.4, 3.8))

    # Tier 3: Towering Grand Central Square Keep + Corner Turrets crowning the Citadel!
    add_keep_tower(8.5, 19.0, -6.0, 19.0, 38.0, 16.5, banner=True)
    add_keep_tower(1.5, 42.0, -10.5, 7.5, 24.0, 7.5)               # High bell watchtower turret
    add_keep_tower(17.5, 26.0, -2.0, 7.2, 22.0, 7.2, banner=True)  # Flanking East keep turret
    add_keep_tower(-26.0, 14.0, -4.0, 7.8, 22.0, 7.8, roof_pyramid=True)
    # Warm sunlit palace halls & slate gables
    mb.add_box("PaleLimestone", (-22.0, 21.0, 6.0), (12.0, 10.0, 9.0))
    mb.add_box("RoofShingle", (-22.0, 27.5, 6.0), (12.5, 3.5, 9.5))

    export_multi_node_glb("ValenUpperCitadel", [{"name": "CitadelMesh", "mb": mb}], os.path.join(OUT_DIR, "valen_citadel_backdrop.glb"))


# ---------------------------------------------------------------------------
# 5. QUARTER MEMORIAL CHIME SHRINE (3.4m tall, matching 17_valen_memorial_chime.png)
# ---------------------------------------------------------------------------
def build_memorial_chime():
    mats = ["CliffRock", "SandstoneAshlar", "ForgedIron", "VerdigrisBronze", "GoldBanner", "CandleWax"]
    mb = MeshBuilder(mats)

    # Layered natural fieldstone cairn mound (3 stacked irregular rings of weathered boulders)
    rng = np.random.default_rng(42)
    for layer, (y, rad, cnt, bsz) in enumerate([(0.20, 0.92, 10, 0.44), (0.50, 0.68, 8, 0.36), (0.76, 0.44, 6, 0.28)]):
        for k in range(cnt):
            a = k * 2.0 * math.pi / cnt + layer * 0.38 + float(rng.uniform(-0.14, 0.14))
            r = rad * float(rng.uniform(0.86, 1.08))
            mb.add_box("CliffRock", (math.cos(a) * r, y, math.sin(a) * r),
                       (bsz * float(rng.uniform(0.9, 1.35)), bsz * 0.62, bsz * float(rng.uniform(0.85, 1.25))),
                       rot_deg=(float(rng.uniform(-6, 6)), math.degrees(a), float(rng.uniform(-6, 6))))

    # Tall rough-hewn sandstone monolith stele (Y = 0.2 .. 3.40m)
    mb.add_cylinder("SandstoneAshlar", [0, 0.2, 0], [0, 3.35, 0], 0.46, 0.34, segs=7, uv_scale=0.6)
    # Recessed candle niches & glowing votive tallow candles on front (+Z) face!
    for cy, cx_off in [(1.28, 0.14), (1.76, -0.04)]:
        mb.add_box("CliffRock", (cx_off, cy, 0.36), (0.28, 0.34, 0.14))
        mb.add_cylinder("CandleWax", [cx_off - 0.04, cy - 0.14, 0.40], [cx_off - 0.04, cy + 0.04, 0.40], 0.032, 0.028, segs=7)
        mb.add_cylinder("CandleWax", [cx_off + 0.05, cy - 0.14, 0.41], [cx_off + 0.05, cy - 0.01, 0.41], 0.026, 0.024, segs=7)

    # Heavy Riveted Forged-Iron Collar & Horizontal Crossbar + Curved Scroll Brackets!
    mb.add_box("ForgedIron", (0, 2.72, 0), (0.86, 0.22, 0.78))
    mb.add_box("ForgedIron", (0, 2.25, 0), (0.82, 0.16, 0.74))
    mb.add_box("ForgedIron", (0, 2.74, 0), (2.56, 0.16, 0.16))
    for side in (-1.0, 1.0):
        # Curved iron knee bracket supporting the crossbar
        br = [[side * 0.38, 2.24, 0.0], [side * 0.62, 2.48, 0.0], [side * 0.92, 2.68, 0.0]]
        mb.add_tube("ForgedIron", br, 0.042, segs=6)

    # 4 Clusters of Verdigris Patinated-Bronze Wind Chimes + Fluttering Golden Prayer Ribbons!
    for cx, tube_len in [(-1.08, 0.82), (-0.64, 0.68), (0.64, 0.68), (1.08, 0.82)]:
        # Iron ring & suspension chain + bronze disc cap
        mb.add_cylinder("ForgedIron", [cx, 2.74, 0], [cx, 2.38, 0], 0.022, 0.022, segs=6)
        mb.add_cylinder("VerdigrisBronze", [cx, 2.34, 0], [cx, 2.39, 0], 0.16, 0.16, segs=12)
        # 5 Verdigris bronze chime tubes hanging in a neat ring!
        for k in range(5):
            a = k * 2.0 * math.pi / 5.0
            tl = tube_len * (0.84 + 0.16 * ((k % 3) / 2.0))
            tx, tz = cx + math.cos(a) * 0.11, math.sin(a) * 0.11
            mb.add_cylinder("VerdigrisBronze", [tx, 2.34, tz], [tx, 2.34 - tl, tz], 0.024, 0.024, segs=8)
        # Fluttering golden prayer ribbon tied beside the chimes!
        rx = cx * 0.82
        rib_pts = np.zeros((7, 2, 3), dtype=np.float64)
        for i, s in enumerate(np.linspace(0, 1, 7)):
            ry = 2.68 - s * 1.15
            sway_x = math.copysign(0.18 * s + 0.08 * math.sin(s * 4.5), cx)
            sway_z = 0.08 + 0.06 * math.cos(s * 5.0)
            rib_pts[i, 0] = [rx + sway_x - 0.05, ry, sway_z]
            rib_pts[i, 1] = [rx + sway_x + 0.05, ry, sway_z]
        mb.add_loft("GoldBanner", rib_pts, u_scale=1.0, v_scale=1.0, smooth=True)

    export_multi_node_glb("ValenMemorialChime", [{"name": "MemorialChimeMesh", "mb": mb}], os.path.join(OUT_DIR, "valen_memorial_chime.glb"))


# ---------------------------------------------------------------------------
# 6. SKY-DOCK MOORING CAPSTAN & BOLLARD (1.35m tall, left half of 15_valen_dock_capstan_prop.png)
# ---------------------------------------------------------------------------
def build_dock_capstan():
    mats = ["WeatheredOak", "DarkOak", "ForgedIron"]
    mb = MeshBuilder(mats)

    # Heavy bolted weathered-oak base timber platform
    for bz in (-0.30, 0.0, 0.30):
        mb.add_box("WeatheredOak", (0.0, 0.08, bz), (1.85, 0.16, 0.28))

    # Left: Cast-iron mooring bollard with heavy bolted baseplate & twin cross-horns!
    mb.add_box("ForgedIron", (-0.50, 0.21, 0.0), (0.64, 0.10, 0.56))
    mb.add_cylinder("ForgedIron", [-0.50, 0.24, 0.0], [-0.50, 0.92, 0.0], 0.22, 0.24, segs=14)
    mb.add_cylinder("ForgedIron", [-0.50, 0.90, 0.0], [-0.50, 0.98, 0.0], 0.28, 0.25, segs=14)
    mb.add_cylinder("ForgedIron", [-0.88, 0.72, 0.0], [-0.12, 0.72, 0.0], 0.085, 0.085, segs=10)

    # Right: Staved-oak rotating capstan drum with iron bands & 4 removable wooden turn-bars!
    mb.add_cylinder("WeatheredOak", [0.42, 0.16, 0.0], [0.42, 1.02, 0.0], 0.34, 0.25, segs=14)
    mb.add_cylinder("DarkOak", [0.42, 1.02, 0.0], [0.42, 1.28, 0.0], 0.32, 0.34, segs=14)
    mb.add_cylinder("ForgedIron", [0.42, 0.94, 0.0], [0.42, 1.05, 0.0], 0.29, 0.29, segs=14)
    mb.add_cylinder("ForgedIron", [0.42, 1.12, 0.0], [0.42, 1.22, 0.0], 0.35, 0.35, segs=14)
    mb.add_cylinder("ForgedIron", [0.42, 1.28, 0.0], [0.42, 1.35, 0.0], 0.12, 0.10, segs=10)
    for k in range(4):
        a = k * math.pi * 0.5 + 0.35
        mb.add_cylinder("WeatheredOak", [0.42, 1.16, 0.0], [0.42 + math.cos(a) * 0.74, 1.16, math.sin(a) * 0.74], 0.055, 0.042, segs=8)

    # Heavy Coiled Forged-Iron Anchor Chain wrapped around the capstan & bollard!
    for wrap in range(4):
        pts = []
        r = 0.38 + wrap * 0.03
        y = 0.24 + wrap * 0.10
        for j in range(19):
            a = j * 2.0 * math.pi / 18.0
            pts.append([0.42 + math.cos(a) * r, y + 0.02 * math.sin(a * 3.0), math.sin(a) * r])
        mb.add_tube("ForgedIron", pts, 0.045, segs=6)
    mb.add_catenary_rope("ForgedIron", [-0.50, 0.34, 0.24], [0.42, 0.30, 0.42], sag=0.12, radius=0.044)

    export_multi_node_glb("ValenDockCapstan", [{"name": "DockCapstanMesh", "mb": mb}], os.path.join(OUT_DIR, "valen_dock_capstan.glb"))


# ---------------------------------------------------------------------------
# 7. LAMP-OIL FLASK CRATE & BRASS LANTERN (0.75m tall, right half of 15_valen_dock_capstan_prop.png)
# ---------------------------------------------------------------------------
def build_oil_crate():
    mats = ["WeatheredOak", "DarkOak", "ForgedIron", "AmberOilGlass", "WarmCanvas", "AgedBrass", "WarmLanternGlass"]
    mb = MeshBuilder(mats)

    # Slatted iron-cornered oak transport crate (centered slightly left so brass lantern sits beside it!)
    cx = -0.18
    mb.add_box("DarkOak", (cx, 0.04, 0.0), (0.82, 0.06, 0.56))
    for px in (cx - 0.38, cx + 0.38):
        for pz in (-0.25, 0.25):
            mb.add_box("DarkOak", (px, 0.26, pz), (0.07, 0.46, 0.07))
            mb.add_box("ForgedIron", (px, 0.44, pz), (0.09, 0.08, 0.09))
            mb.add_box("ForgedIron", (px, 0.08, pz), (0.09, 0.08, 0.09))
    for sy in (0.12, 0.26, 0.40):
        mb.add_box("WeatheredOak", (cx, sy, 0.26), (0.82, 0.10, 0.04))
        mb.add_box("WeatheredOak", (cx, sy, -0.26), (0.82, 0.10, 0.04))
        mb.add_box("WeatheredOak", (cx - 0.40, sy, 0.0), (0.04, 0.10, 0.54))
        mb.add_box("WeatheredOak", (cx + 0.40, sy, 0.0), (0.04, 0.10, 0.54))
    # Hemp rope side carry handles
    mb.add_catenary_rope("WarmCanvas", [cx - 0.43, 0.36, -0.10], [cx - 0.43, 0.36, 0.10], sag=0.10, radius=0.020)

    # 3 Large Corked Amber-Glass Lamp-Oil Flasks nested inside the crate!
    for fx, fz in [(cx - 0.20, -0.05), (cx + 0.02, 0.06), (cx + 0.22, -0.06)]:
        mb.add_cylinder("AmberOilGlass", [fx, 0.07, fz], [fx, 0.46, fz], 0.11, 0.105, segs=12)
        mb.add_cylinder("AmberOilGlass", [fx, 0.46, fz], [fx, 0.54, fz], 0.105, 0.045, segs=12)
        mb.add_cylinder("AmberOilGlass", [fx, 0.54, fz], [fx, 0.64, fz], 0.045, 0.048, segs=10)
        mb.add_cylinder("WeatheredOak", [fx, 0.63, fz], [fx, 0.71, fz], 0.044, 0.050, segs=10)  # Cork stopper
        mb.add_cylinder("WarmCanvas", [fx, 0.56, fz], [fx, 0.60, fz], 0.052, 0.052, segs=10)    # Twine neck wrap

    # Detailed Brass Shipwright Oil Lantern standing right beside the crate (+X)!
    lx, lz = 0.46, 0.04
    mb.add_cylinder("AgedBrass", [lx, 0.0, lz], [lx, 0.14, lz], 0.15, 0.14, segs=14)
    mb.add_cylinder("WarmLanternGlass", [lx, 0.14, lz], [lx, 0.42, lz], 0.125, 0.125, segs=12)
    mb.add_cylinder("AgedBrass", [lx, 0.42, lz], [lx, 0.54, lz], 0.15, 0.08, segs=14)
    mb.add_cylinder("AgedBrass", [lx, 0.54, lz], [lx, 0.62, lz], 0.085, 0.05, segs=12)
    for k in range(4):
        a = k * math.pi * 0.5 + 0.4
        mb.add_cylinder("AgedBrass", [lx + math.cos(a) * 0.145, 0.13, lz + math.sin(a) * 0.145],
                        [lx + math.cos(a) * 0.145, 0.43, lz + math.sin(a) * 0.145], 0.012, 0.012, segs=5)
    # Curved brass carry handle bail
    bail = [[lx + math.cos(a) * 0.11, 0.58 + math.sin(a) * 0.14, lz] for a in np.linspace(0, math.pi, 11)]
    mb.add_tube("AgedBrass", bail, 0.012, segs=5)

    export_multi_node_glb("ValenOilCrate", [{"name": "OilCrateMesh", "mb": mb}], os.path.join(OUT_DIR, "valen_oil_crate.glb"))


def main():
    print("=== Building All 7 Remaining Valen 3D Hero Models (2K PBR GLBs) ===", flush=True)
    build_dreadnought()
    build_windmill()
    build_quarter_house()
    build_citadel()
    build_memorial_chime()
    build_dock_capstan()
    build_oil_crate()
    print("=== ALL 7 VALEN 3D MODELS COMPLETE ===", flush=True)


if __name__ == "__main__":
    main()
