extends SceneTree

## Retargets all Mixamo FBX clips in res://assets/animations/mixamo/ onto our exact UAL/TRELLIS.2
## Skeleton3D (Armature/Skeleton3D) via world-space rest-delta quaternion math, and saves a single
## ready-to-use Godot AnimationLibrary at res://assets/animations/mixamo_ual_library.res.
##
## Run headlessly:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tools/retarget_mixamo_to_ual.gd

const TARGET_CHAR_PATH := "res://assets/characters/kael_t2_rigged.glb"
const MIXAMO_DIR := "res://assets/animations/mixamo/"
const OUT_LIB_PATH := "res://assets/animations/mixamo_ual_library.res"

const BONE_MAP := {
	"mixamorig_Hips": "pelvis",
	"mixamorig_Spine": "spine_01",
	"mixamorig_Spine1": "spine_02",
	"mixamorig_Spine2": "spine_03",
	"mixamorig_Neck": "neck_01",
	"mixamorig_Head": "Head",
	"mixamorig_LeftShoulder": "clavicle_l",
	"mixamorig_LeftArm": "upperarm_l",
	"mixamorig_LeftForeArm": "lowerarm_l",
	"mixamorig_LeftHand": "hand_l",
	"mixamorig_RightShoulder": "clavicle_r",
	"mixamorig_RightArm": "upperarm_r",
	"mixamorig_RightForeArm": "lowerarm_r",
	"mixamorig_RightHand": "hand_r",
	"mixamorig_LeftUpLeg": "thigh_l",
	"mixamorig_LeftLeg": "calf_l",
	"mixamorig_LeftFoot": "foot_l",
	"mixamorig_LeftToeBase": "ball_l",
	"mixamorig_RightUpLeg": "thigh_r",
	"mixamorig_RightLeg": "calf_r",
	"mixamorig_RightFoot": "foot_r",
	"mixamorig_RightToeBase": "ball_r",
}

const LOWER_BODY_MIRROR_MAP := {
	"mixamorig_Hips": "pelvis",
	"mixamorig_LeftUpLeg": "thigh_r",
	"mixamorig_LeftLeg": "calf_r",
	"mixamorig_LeftFoot": "foot_r",
	"mixamorig_LeftToeBase": "ball_r",
	"mixamorig_RightUpLeg": "thigh_l",
	"mixamorig_RightLeg": "calf_l",
	"mixamorig_RightFoot": "foot_l",
	"mixamorig_RightToeBase": "ball_l",
}

const CLIPS := [
	# [fbx_filename, clip_name, loop, trim_start, trim_end, mirror_legs]
	# --- 2H Heavy Greatsword / Cleaver Stance ---
	["Great_Sword_Idle.fbx", "Great_Sword_Idle", true, 0.0, -1.0, false],
	["Great_Sword_Walk.fbx", "Great_Sword_Walk", true, 0.0, -1.0, false],
	["Great_Sword_Run.fbx", "Great_Sword_Run", true, 0.0, -1.0, false],
	["Great_Sword_Strafe_Left.fbx", "Great_Sword_Strafe_Left", true, 0.0, -1.0, false],
	["Great_Sword_Strafe_Left.fbx", "Great_Sword_Strafe_Right", true, 0.0, -1.0, true],
	["Great_Sword_Slash.fbx", "Great_Sword_Slash", false, 0.16, 1.48, false],
	["Great_Sword_High_Spin_Attack.fbx", "Great_Sword_High_Spin_Attack", false, 0.28, 1.60, false],
	["Great_Sword_Power_Up.fbx", "Great_Sword_Power_Up", false, 0.15, 2.85, false],
	# --- 1H Agile Longsword Stance (Kael Vanguard) ---
	["Sword_And_Shield_Idle.fbx", "Sword_1H_Idle", true, 0.0, -1.0, false],
	["Sword_And_Shield_Walk.fbx", "Sword_1H_Walk", true, 0.0, -1.0, false],
	["Sword_And_Shield_Run.fbx", "Sword_1H_Run", true, 0.0, -1.0, false],
	["Sword_And_Shield_Strafe.fbx", "Sword_1H_Strafe_Left", true, 0.0, -1.0, false],
	["Sword_And_Shield_Strafe.fbx", "Sword_1H_Strafe_Right", true, 0.0, -1.0, true],
	["Sword_And_Shield_Slash.fbx", "Sword_And_Shield_Slash", false, 0.36, 1.34, false],
	["Sword_And_Shield_Attack.fbx", "Sword_And_Shield_Attack", false, 0.08, 1.12, false],
	["Sword_And_Shield_Block_Idle.fbx", "Sword_And_Shield_Block_Idle", true, 0.0, -1.0, false],
	["Sword_And_Shield_Impact.fbx", "Sword_And_Shield_Impact", false, 0.0, 0.75, false],
	# --- Razor-Clean 1H Master / Light Cuts (Kael Vanguard + Mentor Orrik) ---
	["Stable_Sword_Inward_Slash.fbx", "Master_Slash_Inward", false, 0.62, 1.62, false],
	["Stable_Sword_Outward_Slash.fbx", "Master_Slash_Outward", false, 0.36, 1.32, false],
	# --- Mentor Orrik Calm Veteran Stance ---
	["Unarmed_Idle.fbx", "Orrik_Master_Idle", true, 0.0, -1.0, false],
	# --- Marshal Varn Towering Menacing Warlord Stance & Effortless Sweep ---
	["Orc_Idle.fbx", "Varn_Warlord_Idle", true, 0.0, -1.0, false],
	["Standing_Melee_Attack_Horizontal.fbx", "Warlord_Heavy_Sweep", false, 0.32, 1.56, false],
	# --- Kael Vein-Pike 2H Polearm Stance & Thrust ---
	["2hand_Idle.fbx", "Polearm_2H_Idle", true, 0.0, -1.0, false],
	["Bayonet_Stab.fbx", "Polearm_Thrust", false, 0.08, 1.48, false],
	# --- Shared Combat Roll ---
	["Stand_To_Roll.fbx", "Stand_To_Roll", false, 0.78, 1.98, false],
]


func _init() -> void:
	print("=== Retargeting 13 Mixamo FBX clips -> UAL Skeleton3D ===")
	var tgt_ps := load(TARGET_CHAR_PATH) as PackedScene
	if tgt_ps == null:
		push_error("Failed to load target skeleton: " + TARGET_CHAR_PATH)
		quit(1)
		return
	var tgt_inst: Node = tgt_ps.instantiate()
	var tgt_skel := tgt_inst.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var tgt_skel_path: String = String(tgt_inst.get_path_to(tgt_skel))
	var tgt_hips_idx := tgt_skel.find_bone("pelvis")
	var tgt_hips_y: float = tgt_skel.get_bone_global_rest(tgt_hips_idx).origin.y
	print("Target Skeleton: ", tgt_skel_path, " | pelvis_y=", snappedf(tgt_hips_y, 0.001))

	var lib := AnimationLibrary.new()

	for spec: Array in CLIPS:
		var fbx_path: String = MIXAMO_DIR + String(spec[0])
		var clip_name: String = String(spec[1])
		var should_loop: bool = bool(spec[2])
		var trim_start: float = float(spec[3])
		var trim_end: float = float(spec[4])
		var mirror_legs: bool = bool(spec[5])

		if not ResourceLoader.exists(fbx_path):
			push_warning("Missing FBX: " + fbx_path)
			continue

		var src_ps := load(fbx_path) as PackedScene
		var src_inst: Node = src_ps.instantiate()
		var src_skel := src_inst.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var src_ap := src_inst.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var src_anims := src_ap.get_animation_list()
		if src_anims.is_empty():
			push_warning("No animation inside: " + fbx_path)
			src_inst.free()
			continue

		# Prefer "mixamo_com" if present
		var pick_name: String = src_anims[0]
		for an: String in src_anims:
			if an.to_lower().contains("mixamo"):
				pick_name = an
				break
		var src_anim := src_ap.get_animation(pick_name)
		var out_anim := _retarget_animation(src_anim, src_skel, tgt_skel, tgt_skel_path, tgt_hips_y, should_loop, trim_start, trim_end, mirror_legs)
		out_anim.resource_name = clip_name
		lib.add_animation(StringName(clip_name), out_anim)
		print("  Retargeted: %-30s | len=%5.2fs | tracks=%2d | loop=%s | mirror_legs=%s" % [clip_name, out_anim.length, out_anim.get_track_count(), str(should_loop), str(mirror_legs)])
		src_inst.free()

	var err := ResourceSaver.save(lib, OUT_LIB_PATH)
	tgt_inst.free()
	if err != OK:
		push_error("Failed to save AnimationLibrary: error " + str(err))
		quit(1)
		return
	print("SAVED MIXAMO ANIMATION LIBRARY: ", OUT_LIB_PATH, " (", lib.get_animation_list().size(), " clips)")
	quit(0)


func _parent_global_rest_quat(skel: Skeleton3D, bone_idx: int) -> Quaternion:
	var p := skel.get_bone_parent(bone_idx)
	if p < 0:
		return Quaternion.IDENTITY
	return skel.get_bone_global_rest(p).basis.get_rotation_quaternion().normalized()


func _mirror_x_quat(q: Quaternion) -> Quaternion:
	# Reflection across YZ plane (M = diag(-1, 1, 1)): flips yaw (Y) & roll (Z), keeps pitch (X)
	return Quaternion(q.x, -q.y, -q.z, q.w).normalized()


func _retarget_animation(
	src_anim: Animation,
	src_skel: Skeleton3D,
	tgt_skel: Skeleton3D,
	tgt_skel_path: String,
	tgt_hips_y: float,
	should_loop: bool,
	trim_start: float,
	trim_end: float,
	mirror_legs: bool
) -> Animation:
	var t0: float = maxf(0.0, trim_start)
	var t1: float = src_anim.length if trim_end < 0.0 else minf(src_anim.length, trim_end)
	var out := Animation.new()
	out.length = maxf(0.05, t1 - t0)
	out.step = src_anim.step
	out.loop_mode = Animation.LOOP_LINEAR if should_loop else Animation.LOOP_NONE

	var src_hips_idx := src_skel.find_bone("mixamorig_Hips")
	var src_hips_y: float = maxf(src_skel.get_bone_global_rest(src_hips_idx).origin.y, 0.1)
	var hip_scale: float = tgt_hips_y / src_hips_y

	for ti in range(src_anim.get_track_count()):
		var ttype := src_anim.track_get_type(ti)
		if ttype != Animation.TYPE_ROTATION_3D and ttype != Animation.TYPE_POSITION_3D:
			continue

		var np: NodePath = src_anim.track_get_path(ti)
		if np.get_subname_count() == 0:
			continue
		var src_bone_name: String = String(np.get_subname(0))
		if not BONE_MAP.has(src_bone_name):
			continue
		var is_mirrored_bone: bool = mirror_legs and LOWER_BODY_MIRROR_MAP.has(src_bone_name)
		var tgt_bone_name: String = LOWER_BODY_MIRROR_MAP[src_bone_name] if is_mirrored_bone else BONE_MAP[src_bone_name]
		var src_bi := src_skel.find_bone(src_bone_name)
		var tgt_bi := tgt_skel.find_bone(tgt_bone_name)
		if src_bi < 0 or tgt_bi < 0:
			continue

		# Only retarget position track on Hips -> pelvis (other bones are pure rotation)
		if ttype == Animation.TYPE_POSITION_3D and tgt_bone_name != "pelvis":
			continue

		var out_path := NodePath(tgt_skel_path + ":" + tgt_bone_name)
		var new_ti := out.add_track(ttype)
		out.track_set_path(new_ti, out_path)
		out.track_set_interpolation_type(new_ti, src_anim.track_get_interpolation_type(ti))
		out.track_set_interpolation_loop_wrap(new_ti, should_loop)

		var ps_q := _parent_global_rest_quat(src_skel, src_bi)
		var ls_q := src_skel.get_bone_rest(src_bi).basis.get_rotation_quaternion().normalized()
		var pt_q := _parent_global_rest_quat(tgt_skel, tgt_bi)
		var lt_q := tgt_skel.get_bone_rest(tgt_bi).basis.get_rotation_quaternion().normalized()

		# Collect trimmed sample times (exact keyframes in [t0, t1], plus boundary samples if trimmed)
		var sample_times: Array[float] = []
		if t0 > 0.001:
			sample_times.append(t0)
		for ki in range(src_anim.track_get_key_count(ti)):
			var kt: float = src_anim.track_get_key_time(ti, ki)
			if kt >= t0 - 0.0005 and kt <= t1 + 0.0005:
				if sample_times.is_empty() or absf(kt - sample_times[sample_times.size() - 1]) > 0.0005:
					sample_times.append(clampf(kt, t0, t1))
		if sample_times.is_empty() or absf(t1 - sample_times[sample_times.size() - 1]) > 0.001:
			sample_times.append(t1)

		if ttype == Animation.TYPE_ROTATION_3D:
			var prev_q := Quaternion.IDENTITY
			var has_prev := false
			for st: float in sample_times:
				var qs: Quaternion = src_anim.rotation_track_interpolate(ti, st).normalized()
				# World-space rotation delta of this bone relative to its rest pose
				var delta_world := (ps_q * qs * ls_q.inverse() * ps_q.inverse()).normalized()
				if is_mirrored_bone:
					delta_world = _mirror_x_quat(delta_world)
				var qt: Quaternion = (pt_q.inverse() * delta_world * pt_q * lt_q).normalized()
				if has_prev and prev_q.dot(qt) < 0.0:
					qt = -qt
				prev_q = qt
				has_prev = true
				out.rotation_track_insert_key(new_ti, st - t0, qt)
		else:
			var src_rest_pos: Vector3 = src_skel.get_bone_rest(src_bi).origin
			var tgt_rest_pos: Vector3 = tgt_skel.get_bone_rest(tgt_bi).origin
			var first_pos: Vector3 = src_anim.position_track_interpolate(ti, t0)
			var ref_world: Vector3 = (ps_q * (first_pos - src_rest_pos)) * hip_scale
			for st: float in sample_times:
				var ps_val: Vector3 = src_anim.position_track_interpolate(ti, st)
				var delta_local: Vector3 = ps_val - src_rest_pos
				var delta_world: Vector3 = (ps_q * delta_local) * hip_scale
				# Strip drifting root translation while allowing subtle natural hip sway (+/- 10cm)
				var rel_x: float = clampf(delta_world.x - ref_world.x, -0.10, 0.10)
				var rel_z: float = clampf(delta_world.z - ref_world.z, -0.10, 0.10)
				if is_mirrored_bone:
					rel_x = -rel_x
				delta_world.x = rel_x
				delta_world.z = rel_z
				var pt_val: Vector3 = tgt_rest_pos + (pt_q.inverse() * delta_world)
				out.position_track_insert_key(new_ti, st - t0, pt_val)

	return out
