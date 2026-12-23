import bpy
import bmesh
import math
import os
import sys
import traceback
from mathutils import Vector, Euler, Matrix

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BACKUP_DIR = os.path.join(REPO, "assets/characters/raw/backup_before_mpfb")
CHAR_DIR = os.path.join(REPO, "assets/characters")
TOOLS_DIR = os.path.join(REPO, "tools")

from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.locationservice import LocationService

USER_DATA = LocationService.get_user_data()
LOG = []


def log(msg):
    print(msg, flush=True)
    LOG.append(str(msg))


def clear_scene():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for col in (bpy.data.meshes, bpy.data.armatures, bpy.data.materials, bpy.data.images, bpy.data.cameras, bpy.data.lights, bpy.data.actions):
        for item in list(col):
            if item.users == 0:
                col.remove(item)


def get_view3d_override():
    for win in bpy.context.window_manager.windows:
        for area in win.screen.areas:
            if area.type == "VIEW_3D":
                for reg in area.regions:
                    if reg.type == "WINDOW":
                        return bpy.context.temp_override(window=win, area=area, region=reg)
    return None


def asset_path(*parts):
    p = os.path.join(USER_DATA, *parts)
    if not os.path.exists(p):
        raise FileNotFoundError(f"MPFB asset not found: {p}")
    return p


def apply_mhmat_diffuse(obj, mhmat_path):
    if not obj or obj.type != "MESH" or not os.path.exists(mhmat_path):
        log(f"apply_mhmat_diffuse skipped: missing {mhmat_path}")
        return
    tex_rel = None
    with open(mhmat_path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            s = line.strip()
            if s.lower().startswith("diffusetexture "):
                tex_rel = s.split(None, 1)[1].strip()
                break
    if not tex_rel:
        log(f"No diffuseTexture found in {mhmat_path}")
        return
    tex_path = os.path.join(os.path.dirname(mhmat_path), tex_rel)
    if not os.path.exists(tex_path):
        log(f"diffuseTexture file not found: {tex_path}")
        return
    img = bpy.data.images.load(tex_path, check_existing=True)
    replaced = 0
    for mat in obj.data.materials:
        if not mat or not mat.use_nodes:
            continue
        for n in mat.node_tree.nodes:
            if n.type == "TEX_IMAGE":
                n.image = img
                replaced += 1
    log(f"Applied eye texture {os.path.basename(tex_path)} to {replaced} TEX_IMAGE node(s)")


def tint_material(obj, tint_rgb, roughness_val=None, factor=0.80, force_opaque=False, blend_type="MULTIPLY"):
    if not obj or obj.type != "MESH":
        return
    for mat in obj.data.materials:
        if not mat or not mat.use_nodes:
            continue
        nt = mat.node_tree
        bsdf = None
        for n in nt.nodes:
            if n.type == "BSDF_PRINCIPLED":
                bsdf = n
                break
        if not bsdf:
            continue

        if roughness_val is not None:
            for lk in list(bsdf.inputs["Roughness"].links):
                nt.links.remove(lk)
            bsdf.inputs["Roughness"].default_value = roughness_val

        if "Metallic" in bsdf.inputs:
            for lk in list(bsdf.inputs["Metallic"].links):
                nt.links.remove(lk)
            bsdf.inputs["Metallic"].default_value = 0.0

        if force_opaque and "Alpha" in bsdf.inputs:
            for lk in list(bsdf.inputs["Alpha"].links):
                nt.links.remove(lk)
            bsdf.inputs["Alpha"].default_value = 1.0

        if tint_rgb is not None:
            bc_in = bsdf.inputs["Base Color"]
            if bc_in.is_linked:
                src_sock = bc_in.links[0].from_socket
                nt.links.remove(bc_in.links[0])
                mix = nt.nodes.new("ShaderNodeMix")
                mix.data_type = "RGBA"
                mix.blend_type = blend_type
                mix.inputs["Factor"].default_value = factor
                mix.inputs[7].default_value = (tint_rgb[0], tint_rgb[1], tint_rgb[2], 1.0)
                nt.links.new(src_sock, mix.inputs[6])
                nt.links.new(mix.outputs[2], bc_in)
            else:
                bc_in.default_value = (tint_rgb[0], tint_rgb[1], tint_rgb[2], 1.0)


def bake_and_unparent(obj):
    mw = obj.matrix_world.copy()
    obj.parent = None
    obj.matrix_world = mw

    for m in list(obj.modifiers):
        if m.type == "ARMATURE":
            obj.modifiers.remove(m)

    depsgraph = bpy.context.evaluated_depsgraph_get()
    eval_obj = obj.evaluated_get(depsgraph)
    new_mesh = bpy.data.meshes.new_from_object(eval_obj, preserve_all_data_layers=True, depsgraph=depsgraph)
    old_mesh = obj.data
    obj.modifiers.clear()
    if obj.data.shape_keys:
        obj.shape_key_clear()
    obj.data = new_mesh
    if old_mesh.users == 0:
        bpy.data.meshes.remove(old_mesh)
    return obj


def crop_mpfb_body_to_head_and_neck(head_obj, cut_z_world):
    mat_w = head_obj.matrix_world
    bm = bmesh.new()
    bm.from_mesh(head_obj.data)
    bm.verts.ensure_lookup_table()
    to_del = []
    for v in bm.verts:
        wp = mat_w @ v.co
        if wp.z < cut_z_world:
            to_del.append(v)
        elif wp.z < cut_z_world + 0.085 and abs(wp.x) > 0.066:
            to_del.append(v)
    if to_del:
        bmesh.ops.delete(bm, geom=to_del, context="VERTS")
    bm.to_mesh(head_obj.data)
    bm.free()
    head_obj.data.update()


def amputate_old_head(body_obj, cx_world, cy_neck_world, is_orrik=True):
    mat_w = body_obj.matrix_world
    bm = bmesh.new()
    bm.from_mesh(body_obj.data)
    bm.verts.ensure_lookup_table()
    bm.faces.ensure_lookup_table()
    uv_layer = bm.loops.layers.uv.active

    if is_orrik and uv_layer is not None:
        del_faces = []
        for f in bm.faces:
            avg_u = sum(l[uv_layer].uv.x for l in f.loops) / len(f.loops)
            if avg_u > 0.50:
                del_faces.append(f)
        if del_faces:
            bmesh.ops.delete(bm, geom=del_faces, context="FACES")
    else:
        del_faces = []
        for f in bm.faces:
            fc = mat_w @ f.calc_center_median()
            avg_u = sum(l[uv_layer].uv.x for l in f.loops) / len(f.loops) if uv_layer else 0.0
            dx = fc.x - cx_world
            dy_front = fc.y - (-0.015)
            r_front = math.hypot(dx, dy_front)
            if (
                avg_u > 0.50
                or fc.z > 1.605
                or (fc.z > 1.505 and fc.y < -0.020 and abs(dx) < 0.082)
                or (fc.z > 1.515 and r_front < 0.072)
            ):
                del_faces.append(f)
        if del_faces:
            bmesh.ops.delete(bm, geom=del_faces, context="FACES")

    loose = [v for v in bm.verts if not v.link_faces]
    if loose:
        bmesh.ops.delete(bm, geom=loose, context="VERTS")
    bm.to_mesh(body_obj.data)
    bm.free()
    body_obj.data.update()


def bind_to_armature(obj, armature_obj, neck_blend_z_bot, neck_blend_z_top):
    obj.parent = armature_obj
    obj.matrix_parent_inverse = armature_obj.matrix_world.inverted()

    obj.vertex_groups.clear()
    vg_head = obj.vertex_groups.new(name="Head")
    vg_neck = obj.vertex_groups.new(name="neck_01")
    vg_spine = obj.vertex_groups.new(name="spine_03")

    mat_w = obj.matrix_world
    span = max(neck_blend_z_top - neck_blend_z_bot, 0.01)
    for v in obj.data.vertices:
        wz = (mat_w @ v.co).z
        t = max(0.0, min(1.0, (wz - neck_blend_z_bot) / span))
        t = t * t * (3.0 - 2.0 * t)
        if t > 0.001:
            vg_head.add([v.index], t, "REPLACE")
        rem = 1.0 - t
        if rem > 0.001:
            vg_neck.add([v.index], rem * 0.80, "REPLACE")
            vg_spine.add([v.index], rem * 0.20, "REPLACE")

    mod = obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = armature_obj
    mod.use_vertex_groups = True


def render_closeup_preview(target_z, facing_sign_y, out_png):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 1024
    scene.render.resolution_y = 1024
    scene.render.film_transparent = False
    scene.render.filepath = out_png

    world = bpy.data.worlds.new("PreviewWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.12, 0.13, 0.15, 1.0)
        bg.inputs[1].default_value = 0.55

    sun_data = bpy.data.lights.new("KeySun", type="SUN")
    sun_data.energy = 2.2
    sun_obj = bpy.data.objects.new("KeySun", sun_data)
    scene.collection.objects.link(sun_obj)
    sun_obj.rotation_euler = Euler((math.radians(48), math.radians(12), math.radians(32 if facing_sign_y < 0 else -148)), "XYZ")

    fill_data = bpy.data.lights.new("FillArea", type="AREA")
    fill_data.energy = 20.0
    fill_data.size = 1.2
    fill_obj = bpy.data.objects.new("FillArea", fill_data)
    scene.collection.objects.link(fill_obj)
    fill_obj.location = (-0.65, facing_sign_y * 0.85, target_z + 0.10)
    fill_dir = Vector((0.0, 0.0, target_z)) - fill_obj.location
    fill_obj.rotation_euler = fill_dir.to_track_quat("-Z", "Y").to_euler()

    cam_data = bpy.data.cameras.new("PreviewCam")
    cam_data.lens = 85.0
    cam_obj = bpy.data.objects.new("PreviewCam", cam_data)
    scene.collection.objects.link(cam_obj)
    cam_obj.location = (0.20, facing_sign_y * 0.65, target_z + 0.01)
    look_dir = Vector((0.0, 0.0, target_z - 0.02)) - cam_obj.location
    cam_obj.rotation_euler = look_dir.to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam_obj

    bpy.ops.render.render(write_still=True)

    for o in (cam_obj, sun_obj, fill_obj):
        bpy.data.objects.remove(o, do_unlink=True)


def build_character(name, in_glb, out_glb, preview_png, cfg):
    log(f"\n=== BUILDING {name.upper()} ===")
    clear_scene()

    ov = get_view3d_override()
    if ov:
        with ov:
            bpy.ops.import_scene.gltf(filepath=in_glb)
    else:
        bpy.ops.import_scene.gltf(filepath=in_glb)

    armature = None
    body_meshes = []
    for o in bpy.context.scene.objects:
        if o.type == "ARMATURE":
            armature = o
        elif o.type == "MESH":
            body_meshes.append(o)

    if not armature or not body_meshes:
        raise RuntimeError(f"Could not find armature/body in {in_glb}")

    body_obj = max(body_meshes, key=lambda o: len(o.data.vertices))
    arm_mat = armature.matrix_world
    head_bone = armature.data.bones.get("Head")
    neck_bone = armature.data.bones.get("neck_01")
    head_pos = arm_mat @ head_bone.head_local if head_bone else Vector((0.0, 0.0, 1.60))
    neck_pos = arm_mat @ neck_bone.head_local if neck_bone else Vector((0.0, 0.0, 1.52))
    facing_sign_y = -1.0

    amputate_old_head(body_obj, head_pos.x, neck_pos.y, is_orrik=(name == "orrik"))
    log(f"Cleaned old {name} head -> remaining body verts={len(body_obj.data.vertices)}")

    macro = {
        "gender": 1.0,
        "age": 0.5,
        "muscle": 0.5,
        "weight": 0.5,
        "proportions": 0.5,
        "height": 0.5,
        "cupsize": 0.5,
        "firmness": 0.5,
        "race": {"african": 0.0, "asian": 0.0, "caucasian": 1.0},
    }
    macro.update(cfg["macro"])
    ov = get_view3d_override()
    if ov:
        with ov:
            basemesh = HumanService.create_human(
                mask_helpers=True,
                detailed_helpers=True,
                extra_vertex_groups=True,
                feet_on_ground=True,
                scale=0.1,
                macro_detail_dict=macro,
            )
    else:
        basemesh = HumanService.create_human(
            mask_helpers=True,
            detailed_helpers=True,
            extra_vertex_groups=True,
            feet_on_ground=True,
            scale=0.1,
            macro_detail_dict=macro,
        )
    basemesh.name = f"{name}_MPFB_Head"

    skin_file = asset_path(*cfg["skin"])
    HumanService.set_character_skin(skin_file, basemesh, skin_type="MAKESKIN", material_instances=True)

    mpfb_parts = [basemesh]

    eyes_obj = HumanService.add_mhclo_asset(
        asset_path("eyes", "low-poly", "low-poly.mhclo"),
        basemesh,
        asset_type="Eyes",
        subdiv_levels=1,
        material_type="MAKESKIN",
        set_up_rigging=False,
    )
    eyes_obj.name = f"{name}_MPFB_Eyes"
    mpfb_parts.append(eyes_obj)

    brows_obj = HumanService.add_mhclo_asset(
        asset_path(*cfg["eyebrows"]),
        basemesh,
        asset_type="Eyebrows",
        subdiv_levels=0,
        material_type="MAKESKIN",
        set_up_rigging=False,
    )
    brows_obj.name = f"{name}_MPFB_Eyebrows"
    mpfb_parts.append(brows_obj)

    lashes_obj = HumanService.add_mhclo_asset(
        asset_path("eyelashes", "eyelashes01", "eyelashes01.mhclo"),
        basemesh,
        asset_type="Eyelashes",
        subdiv_levels=0,
        material_type="MAKESKIN",
        set_up_rigging=False,
    )
    lashes_obj.name = f"{name}_MPFB_Eyelashes"
    mpfb_parts.append(lashes_obj)

    hair_obj = HumanService.add_mhclo_asset(
        asset_path(*cfg["hair"]),
        basemesh,
        asset_type="Hair",
        subdiv_levels=0,
        material_type="MAKESKIN",
        set_up_rigging=False,
    )
    hair_obj.name = f"{name}_MPFB_Hair"
    mpfb_parts.append(hair_obj)

    beard_objs = []
    for bi, b_asset in enumerate(cfg.get("beards", [])):
        bo = HumanService.add_mhclo_asset(
            asset_path(*b_asset),
            basemesh,
            asset_type="Clothes",
            subdiv_levels=0,
            material_type="MAKESKIN",
            set_up_rigging=False,
        )
        bo.name = f"{name}_MPFB_Beard_{bi}"
        beard_objs.append(bo)
        mpfb_parts.append(bo)

    for p in mpfb_parts:
        bake_and_unparent(p)

    eye_pts = [eyes_obj.matrix_world @ v.co for v in eyes_obj.data.vertices]
    mpfb_eye_ctr = sum(eye_pts, Vector((0, 0, 0))) / len(eye_pts)

    mpfb_neck_cut_z = mpfb_eye_ctr.z - 0.220
    crop_mpfb_body_to_head_and_neck(basemesh, mpfb_neck_cut_z)

    scale_f = cfg["head_scale"]
    target_eye_pos = Vector((
        head_pos.x + cfg.get("offset_x", 0.0),
        neck_pos.y + facing_sign_y * cfg.get("eye_forward_from_neck", 0.080),
        cfg["target_eye_z"],
    ))

    T_to_orig = Matrix.Translation(-mpfb_eye_ctr)
    S_mat = Matrix.Scale(scale_f, 4)
    T_to_dest = Matrix.Translation(target_eye_pos)
    xform = T_to_dest @ S_mat @ T_to_orig

    ov = get_view3d_override()
    for p in mpfb_parts:
        p.matrix_world = xform @ p.matrix_world
        if ov:
            with ov:
                bpy.context.view_layer.objects.active = p
                bpy.ops.object.select_all(action="DESELECT")
                p.select_set(True)
                bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    # Apply exact eye color PNG from mhmat and tune PBR materials for Godot 4.7
    apply_mhmat_diffuse(eyes_obj, asset_path("eyes", "materials", cfg["eye_mat"]))
    tint_material(basemesh, cfg.get("skin_tint"), roughness_val=0.74, factor=0.75, force_opaque=True)
    tint_material(eyes_obj, None, roughness_val=0.12, force_opaque=True)
    tint_material(brows_obj, cfg["brow_tint"], roughness_val=0.82, factor=1.0, blend_type="MULTIPLY")
    tint_material(lashes_obj, (0.04, 0.035, 0.03), roughness_val=0.80, factor=0.90)
    tint_material(
        hair_obj,
        cfg["hair_tint"],
        roughness_val=0.80,
        factor=cfg.get("hair_factor", 0.85),
        blend_type=cfg.get("hair_blend", "MULTIPLY"),
    )
    for bo in beard_objs:
        tint_material(
            bo,
            cfg["beard_tint"],
            roughness_val=0.86,
            factor=cfg.get("beard_factor", 0.45),
            blend_type=cfg.get("beard_blend", "MIX"),
        )

    for p in mpfb_parts:
        bind_to_armature(p, armature, neck_blend_z_bot=1.525, neck_blend_z_top=1.595)

    render_closeup_preview(target_eye_pos.z - 0.02, facing_sign_y, preview_png)
    log(f"Rendered preview: {preview_png}")

    bpy.ops.file.pack_all()
    if ov:
        with ov:
            bpy.ops.object.select_all(action="SELECT")
            bpy.ops.export_scene.gltf(
                filepath=out_glb,
                export_format="GLB",
                use_selection=False,
                export_apply=False,
                export_texcoords=True,
                export_normals=True,
                export_materials="EXPORT",
                export_skins=True,
                export_animations=True,
            )
    log(f"Exported rigged GLB: {out_glb} ({os.path.getsize(out_glb)/1e6:.2f} MB)")


try:
    ORRIK_CFG = {
        "macro": {"gender": 1.0, "age": 0.78, "muscle": 0.74, "weight": 0.56, "proportions": 0.62},
        "skin": ("skins", "old_caucasian_male", "old_caucasian_male.mhmat"),
        "skin_tint": (0.82, 0.70, 0.62),  # warm weathered 50yo frontier skin
        "eye_mat": "grey.mhmat",
        "eyebrows": ("eyebrows", "mindfront_eyebrows_05", "mindfront_eyebrows_05.mhclo"),
        "brow_tint": (0.09, 0.085, 0.08),  # linear RGB -> natural salt-and-pepper brows
        "hair": ("hair", "short01", "short01.mhclo"),  # short cropped Master-at-Arms hair
        "hair_tint": (0.11, 0.105, 0.10),  # linear RGB -> salt-and-pepper charcoal-grey
        "hair_blend": "MIX",
        "hair_factor": 0.45,
        "beards": [("clothes", "grinsegold_beard_sigmund_wip", "grinsegold_beard_sigmund_wip.mhclo")],
        "beard_tint": (0.12, 0.115, 0.11),  # linear RGB -> salt-and-pepper charcoal-grey
        "beard_blend": "MIX",
        "beard_factor": 0.48,
        "target_eye_z": 1.688,
        "eye_forward_from_neck": 0.082,
        "head_scale": 0.96,
    }

    KAEL_CFG = {
        "macro": {"gender": 1.0, "age": 0.36, "muscle": 0.76, "weight": 0.48, "proportions": 0.66},
        "skin": ("skins", "young_caucasian_male", "young_caucasian_male.mhmat"),
        "skin_tint": (0.82, 0.72, 0.65),  # clean young warrior skin
        "eye_mat": "bluegreen.mhmat",
        "eyebrows": ("eyebrows", "mindfront_eyebrows_05", "mindfront_eyebrows_05.mhclo"),
        "brow_tint": (0.025, 0.018, 0.014),  # linear RGB -> strong dark espresso brows
        "hair": ("hair", "short02", "short02.mhclo"),
        "hair_tint": (0.14, 0.09, 0.06),  # dark espresso-brown matching concept
        "hair_blend": "MULTIPLY",
        "hair_factor": 0.78,
        "beards": [],
        "target_eye_z": 1.688,
        "eye_forward_from_neck": 0.080,
        "head_scale": 0.94,
    }

    build_character(
        "orrik",
        os.path.join(BACKUP_DIR, "orrik_t2_rigged.glb"),
        os.path.join(CHAR_DIR, "orrik_t2_rigged.glb"),
        os.path.join(TOOLS_DIR, "preview_orrik_mpfb.png"),
        ORRIK_CFG,
    )
    build_character(
        "kael",
        os.path.join(BACKUP_DIR, "kael_t2_rigged.glb"),
        os.path.join(CHAR_DIR, "kael_t2_rigged.glb"),
        os.path.join(TOOLS_DIR, "preview_kael_mpfb.png"),
        KAEL_CFG,
    )
    log("\nALL DONE SUCCESSFULLY!")
except Exception as e:
    log(f"\nFATAL ERROR: {e}\n{traceback.format_exc()}")

with open(os.path.join(TOOLS_DIR, "mpfb_build_log.txt"), "w") as f:
    f.write("\n".join(LOG))
