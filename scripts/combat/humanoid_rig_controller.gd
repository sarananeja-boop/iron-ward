class_name HumanoidRigController
extends Node3D

## Manages a Quaternius/Unreal-Godot humanoid rig (human_male.glb or UAL1_Standard.glb).
## Automatically merges UAL2 animations if not already baked in, manages per-bone
## BoneAttachment3D nodes for layered armor/coats/weapons, and drives crossfaded playback.

const UAL2_SCENE_PATH := "res://assets/animations/UAL2_Standard.glb"
const MIXAMO_LIB_PATH := "res://assets/animations/mixamo_ual_library.res"
static var _cached_ual2_lib: AnimationLibrary = null
static var _cached_mixamo_lib: AnimationLibrary = null

@export var model_node_path: NodePath = ^"RigModel"
@export var hand_bone_name: String = "hand_r"

var skeleton: Skeleton3D = null
var anim_player: AnimationPlayer = null
var mesh_instances: Array[MeshInstance3D] = []
var hand_attachment: BoneAttachment3D = null
var _bone_attachments: Dictionary = {}
var _current_anim: String = ""
var _persistent_overlay: Material = null
var _flash_token: int = 0
var _rig_node: Node3D = null
var _rig_base_pos: Vector3 = Vector3.ZERO
var _twitch_tween: Tween = null


func _ready() -> void:
	setup_rig()


func setup_rig() -> void:
	var rig_root: Node = get_node_or_null(model_node_path)
	if rig_root == null:
		rig_root = self
	if rig_root is Node3D:
		_rig_node = rig_root as Node3D
		_rig_base_pos = _rig_node.position

	skeleton = _find_first_of_type(rig_root, "Skeleton3D") as Skeleton3D
	anim_player = _find_first_of_type(rig_root, "AnimationPlayer") as AnimationPlayer
	mesh_instances.clear()
	_collect_meshes(rig_root)

	if anim_player != null:
		_merge_ual2_animations_if_needed()
		_merge_mixamo_animations_if_needed()
		_configure_loop_modes()

	if skeleton != null:
		hand_attachment = get_or_create_bone_attachment(hand_bone_name)


func get_or_create_bone_attachment(bone_name: String) -> BoneAttachment3D:
	if skeleton == null:
		return null
	if _bone_attachments.has(bone_name) and is_instance_valid(_bone_attachments[bone_name]):
		return _bone_attachments[bone_name]
	var node_name := "Attach_" + bone_name
	var existing := skeleton.get_node_or_null(node_name) as BoneAttachment3D
	if existing != null:
		existing.bone_name = bone_name
		_bone_attachments[bone_name] = existing
		return existing
	var ba := BoneAttachment3D.new()
	ba.name = node_name
	ba.bone_name = bone_name
	skeleton.add_child(ba)
	_bone_attachments[bone_name] = ba
	return ba


func attach_to_bone(bone_name: String, node: Node3D, local_pos: Vector3 = Vector3.ZERO, local_rot_deg: Vector3 = Vector3.ZERO) -> void:
	var ba := get_or_create_bone_attachment(bone_name)
	if ba == null:
		return
	if node.get_parent() != ba:
		if node.get_parent() != null:
			node.get_parent().remove_child(node)
		ba.add_child(node)
	node.position = local_pos
	node.rotation_degrees = local_rot_deg


func attach_to_right_hand(node: Node3D, local_pos: Vector3 = Vector3.ZERO, local_rot_deg: Vector3 = Vector3.ZERO) -> void:
	attach_to_bone(hand_bone_name, node, local_pos, local_rot_deg)


func compute_right_palm_local_pos(fallback: Vector3 = Vector3(-0.12, 0.14, 0.24)) -> Vector3:
	## Returns the sculpted mesh's actual right-palm centre in hand-bone-local space.
	## Godot skins a vertex as bone_global_pose * bind_pose * p_rest, and a BoneAttachment3D sits at
	## bone_global_pose, so bind_pose * palm_rest is the palm's exact attachment-local position in
	## every animation frame (independent of the donor skeleton's joint origin).
	if skeleton == null:
		return fallback
	var hand_bone_idx := skeleton.find_bone(hand_bone_name)
	if hand_bone_idx < 0:
		return fallback
	for mi in mesh_instances:
		if mi.mesh == null or mi.skin == null:
			continue
		var skin := mi.skin
		var hand_bind_idx := -1
		for bi in range(skin.get_bind_count()):
			if skin.get_bind_bone(bi) == hand_bone_idx or String(skin.get_bind_name(bi)) == hand_bone_name:
				hand_bind_idx = bi
				break
		if hand_bind_idx < 0:
			continue
		var bind_xform: Transform3D = skin.get_bind_pose(hand_bind_idx)
		var pos_sum := Vector3.ZERO
		var total_w := 0.0
		for s in range(mi.mesh.get_surface_count()):
			var arrays := mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			if typeof(arrays[Mesh.ARRAY_BONES]) != TYPE_PACKED_INT32_ARRAY or typeof(arrays[Mesh.ARRAY_WEIGHTS]) != TYPE_PACKED_FLOAT32_ARRAY:
				continue
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var stride := floori(float(bones.size()) / float(maxi(verts.size(), 1)))
			if stride <= 0:
				continue
			for v in range(verts.size()):
				var w := 0.0
				for k in range(stride):
					if bones[v * stride + k] == hand_bind_idx:
						w += weights[v * stride + k]
				if w >= 0.5:
					pos_sum += verts[v] * (w * w)
					total_w += w * w
		if total_w > 0.001:
			var palm_rest := pos_sum / total_w
			palm_rest.x *= 0.94  # nudge ~2 cm inward, into the closed palm cavity
			return bind_xform * palm_rest
	push_warning("HumanoidRigController: could not locate '%s' skin weights; using fallback palm offset." % hand_bone_name)
	return fallback


func attach_weapon_to_right_palm(node: Node3D, local_rot_deg: Vector3 = Vector3(90.0, 0.0, 0.0), grip_tweak: Vector3 = Vector3.ZERO) -> void:
	var palm_pos := compute_right_palm_local_pos() + grip_tweak
	attach_to_bone(hand_bone_name, node, palm_pos, local_rot_deg)


func _merge_ual2_animations_if_needed() -> void:
	if anim_player == null:
		return
	# human_male.glb already has all 86 UAL1+UAL2 animations baked into its default library
	if anim_player.has_animation("Sword_Regular_A") or anim_player.has_animation_library("ual2"):
		return
	if _cached_ual2_lib == null and ResourceLoader.exists(UAL2_SCENE_PATH):
		var packed := load(UAL2_SCENE_PATH) as PackedScene
		if packed != null:
			var inst := packed.instantiate()
			var src_ap := _find_first_of_type(inst, "AnimationPlayer") as AnimationPlayer
			if src_ap != null and src_ap.has_animation_library(""):
				_cached_ual2_lib = src_ap.get_animation_library("").duplicate(true)
			inst.free()
	if _cached_ual2_lib != null:
		anim_player.add_animation_library("ual2", _cached_ual2_lib.duplicate(true))


func _merge_mixamo_animations_if_needed() -> void:
	if anim_player == null or anim_player.has_animation_library("mixamo"):
		return
	if _cached_mixamo_lib == null and ResourceLoader.exists(MIXAMO_LIB_PATH):
		var loaded := load(MIXAMO_LIB_PATH) as AnimationLibrary
		if loaded != null:
			_cached_mixamo_lib = loaded.duplicate(true)
	if _cached_mixamo_lib != null:
		anim_player.add_animation_library("mixamo", _cached_mixamo_lib.duplicate(true))


func _configure_loop_modes() -> void:
	var loop_names := [
		"Sword_Idle",
		"Idle",
		"Idle_Loop",
		"Jog_Fwd",
		"Jog_Fwd_Loop",
		"Walk",
		"Walk_Loop",
		"Walk_Formal",
		"Sprint",
		"Sprint_Loop",
		"Crouch_Fwd",
		"Crouch_Fwd_Loop",
		"Jump",
		"Jump_Loop",
		"Sword_Block",
		"Idle_Shield_Break",
		"ual2/Sword_Block",
		"ual2/Idle_Shield_Break",
		"mixamo/Great_Sword_Idle",
		"mixamo/Great_Sword_Walk",
		"mixamo/Great_Sword_Run",
		"mixamo/Great_Sword_Strafe_Left",
		"mixamo/Great_Sword_Strafe_Right",
		"mixamo/Sword_1H_Idle",
		"mixamo/Sword_1H_Walk",
		"mixamo/Sword_1H_Run",
		"mixamo/Sword_1H_Strafe_Left",
		"mixamo/Sword_1H_Strafe_Right",
		"mixamo/Orrik_Master_Idle",
		"mixamo/Varn_Warlord_Idle",
		"mixamo/Polearm_2H_Idle",
		"mixamo/Sword_And_Shield_Block_Idle",
	]
	for anim_name: String in loop_names:
		if anim_player.has_animation(anim_name):
			var anim := anim_player.get_animation(anim_name)
			if anim != null:
				anim.loop_mode = Animation.LOOP_LINEAR


func set_body_material(mat: Material) -> void:
	for mi in mesh_instances:
		mi.material_override = mat


func set_persistent_overlay(mat: Material) -> void:
	_persistent_overlay = mat
	for mi in mesh_instances:
		if is_instance_valid(mi):
			mi.material_overlay = mat


func flash_overlay(color: Color, duration: float = 0.08, energy: float = 0.85) -> void:
	if mesh_instances.is_empty() or not is_inside_tree():
		return
	_flash_token += 1
	var token := _flash_token
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = false
	mat.albedo_color = Color(
		clampf(color.r * energy, 0.0, 1.2),
		clampf(color.g * energy, 0.0, 1.2),
		clampf(color.b * energy, 0.0, 1.2),
		clampf(color.a, 0.0, 0.20)
	)
	for mi in mesh_instances:
		if is_instance_valid(mi):
			mi.material_overlay = mat
	var tw := create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.0, maxf(0.04, duration)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.finished.connect(func() -> void:
		if token == _flash_token:
			for mi in mesh_instances:
				if is_instance_valid(mi):
					mi.material_overlay = _persistent_overlay
	)


func trigger_hit_twitch(world_impact_dir: Vector3, intensity: float = 0.08) -> void:
	if _rig_node == null or not is_instance_valid(_rig_node) or not is_inside_tree():
		return
	var flat := Vector3(world_impact_dir.x, 0.0, world_impact_dir.z)
	if flat.length_squared() < 0.0001:
		flat = Vector3.BACK
	else:
		flat = flat.normalized()
	var local_dir := (global_transform.basis.inverse() * flat).normalized()
	var jolt := local_dir * clampf(intensity, 0.03, 0.16)
	if _twitch_tween != null and _twitch_tween.is_valid():
		_twitch_tween.kill()
	_rig_node.position = _rig_base_pos + jolt
	_twitch_tween = create_tween()
	_twitch_tween.tween_property(_rig_node, "position", _rig_base_pos, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_skin_body_tunic_tint(tint: Color) -> void:
	# Keeps real face/hair/eyes intact while tinting the torso/body mesh material subtly if needed
	for mi in mesh_instances:
		if mi.mesh == null:
			continue
		for s in range(mi.get_surface_override_material_count()):
			var m := mi.get_active_material(s)
			if m is StandardMaterial3D and m.resource_name == "MI_Hair_1":
				var dark_hair := m.duplicate() as StandardMaterial3D
				dark_hair.albedo_color = Color(0.12, 0.10, 0.09)
				dark_hair.roughness = 0.78
				mi.set_surface_override_material(s, dark_hair)
			elif m is StandardMaterial3D and m.resource_name == "MI_Superhero_Male":
				var skin_mat := m.duplicate() as StandardMaterial3D
				skin_mat.albedo_color = tint
				skin_mat.roughness = 0.68
				mi.set_surface_override_material(s, skin_mat)


func play_anim(anim_name: String, blend: float = 0.12, speed: float = 1.0, force_restart: bool = false) -> void:
	if anim_player == null:
		return
	var resolved := _resolve_anim_name(anim_name)
	if resolved.is_empty():
		return
	if not force_restart and _current_anim == resolved and anim_player.is_playing():
		anim_player.speed_scale = speed
		return
	_current_anim = resolved
	anim_player.speed_scale = speed
	anim_player.play(resolved, blend)


func _resolve_anim_name(anim_name: String) -> String:
	var bare := anim_name.replace("ual2/", "").replace("mixamo/", "")
	var stripped := bare.trim_suffix("_Loop")
	for candidate: String in [anim_name, "mixamo/" + bare, bare, stripped, "ual2/" + bare, "ual2/" + stripped]:
		if anim_player.has_animation(candidate):
			return candidate
	push_warning("HumanoidRigController: animation '%s' not found on %s" % [anim_name, get_parent().name])
	return ""


func _find_first_of_type(node: Node, type_name: String) -> Node:
	if node.is_class(type_name):
		return node
	for child in node.get_children():
		var found := _find_first_of_type(child, type_name)
		if found != null:
			return found
	return null


func _collect_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		mesh_instances.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child)
