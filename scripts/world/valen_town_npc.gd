class_name ValenTownNPC
extends Node3D

## Lightweight living village NPC for Valen (Act 0).
## Supports:
## - Custom TRELLIS.2 rigged hero models (Sera, Old Harl) OR varied highland villagers (human_male.glb + dyed tunic/props)
## - Behavior modes: PATROL (walks cobblestone waypoints), CHAT_PAIR, STALL_KEEPER, RAIL_WATCH, SITTING, KNEEL_WORK, CARRIER
## - Optional [E] interaction prompt for story NPCs, shopkeepers, and ambient villager one-liners.

signal interacted(npc: ValenTownNPC)

enum Role { IDLE_WATCH, PATROL, CHAT, STALL_KEEPER, SITTING, KNEEL_WORK, CARRIER, RAIL_WATCH }

const DONOR_RIG_PATH := "res://assets/characters/human_male.glb"

@export var npc_id: StringName = &""
@export var display_name: String = "Villager"
@export var role: Role = Role.IDLE_WATCH
@export var model_scene_path: String = DONOR_RIG_PATH
@export var is_trellis_hero: bool = false
@export var walk_speed: float = 1.32
@export var outfit_tint: Color = Color(0.54, 0.44, 0.32)
@export var accent_tint: Color = Color(0.24, 0.30, 0.42)
@export var model_scale: float = 1.0
@export var interactable: bool = false
@export var interact_prompt_text: String = "[E] Talk"
@export var interact_radius: float = 2.85

var rig: HumanoidRigController = null
var waypoints: Array[Vector3] = []
var _wp_index: int = 0
var _pause_timer: float = 0.0
var _player_near: bool = false
var _prompt_label: Label3D = null
var _talk_timer: float = 0.0
var _override_anim: String = ""
var _home_rot_y: float = 0.0
var _voice_player: AudioStreamPlayer3D = null


func _ready() -> void:
	_home_rot_y = rotation.y
	_build_rig()
	_build_voice_player()
	if interactable:
		_build_interaction_area()
	_apply_role_idle()


func _build_rig() -> void:
	var vis := Node3D.new()
	vis.name = "Visuals"
	vis.set_script(load("res://scripts/combat/humanoid_rig_controller.gd"))
	add_child(vis)
	rig = vis as HumanoidRigController

	var path := model_scene_path
	if not ResourceLoader.exists(path):
		path = DONOR_RIG_PATH
	var ps := load(path) as PackedScene
	if ps != null:
		var inst := ps.instantiate() as Node3D
		inst.name = "RigModel"
		inst.scale = Vector3.ONE * model_scale
		vis.add_child(inst)
		rig.setup_rig()

	if not is_trellis_hero and rig != null:
		if npc_id == &"npc_sera":
			_dress_sera_fallback()
		else:
			_dress_highland_villager()

	# Add subtle grounded prop for carriers or stall-keepers
	if role == Role.CARRIER and rig != null:
		var crate := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.42, 0.30, 0.32)
		crate.mesh = bm
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color(0.38, 0.26, 0.16)
		cmat.roughness = 0.88
		crate.material_override = cmat
		rig.attach_to_bone("spine_02", crate, Vector3(0.0, 0.05, 0.34), Vector3(0.0, 0.0, 0.0))


func _dress_highland_villager() -> void:
	## Gives generic human_male.glb villagers grounded earthy highland linen/leather PBR materials directly
	## on their real sculpted body mesh (ZERO boxy primitive vests on torsos!).
	var tex_nor: Texture2D = load("res://assets/textures/medieval_blocks_05_nor_gl.jpg") as Texture2D if ResourceLoader.exists("res://assets/textures/medieval_blocks_05_nor_gl.jpg") else null
	for mi in rig.mesh_instances:
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var smat := mi.mesh.surface_get_material(s)
			var mname := smat.resource_name.to_lower() if smat else ""
			if "skin" in mname or "face" in mname or "head" in mname or "eye" in mname or "hair" in mname:
				continue
			var dup := StandardMaterial3D.new()
			dup.albedo_color = outfit_tint if s % 2 == 0 else accent_tint
			dup.roughness = 0.88
			dup.metallic = 0.04
			if tex_nor != null:
				dup.normal_enabled = true
				dup.normal_texture = tex_nor
				dup.normal_scale = 0.22
				dup.uv1_scale = Vector3(6.0, 6.0, 6.0)
				dup.uv1_triplanar = true
			mi.set_surface_override_material(s, dup)

	# Subtle sculpted leather belt around waist (no cardboard torso boxes!)
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.22, 0.14, 0.09)
	leather.roughness = 0.72
	var belt := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.19
	cm.bottom_radius = 0.195
	cm.height = 0.075
	cm.radial_segments = 14
	belt.mesh = cm
	belt.scale = Vector3(1.05, 1.0, 0.78)
	belt.material_override = leather
	rig.attach_to_bone("spine_01", belt, Vector3(0.0, 0.04, 0.0))


func _dress_sera_fallback() -> void:
	## Distinct Iron Ward warrior outfit matching 09_npc_sera_act0_apose.png until sera_t2_rigged.glb is generated.
	_dress_highland_villager()
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.46, 0.48, 0.50)
	steel.metallic = 0.86
	steel.roughness = 0.36
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.28, 0.17, 0.11)
	leather.roughness = 0.72
	var braid_mat := StandardMaterial3D.new()
	braid_mat.albedo_color = Color(0.11, 0.08, 0.06)
	braid_mat.roughness = 0.82

	# Asymmetrical brushed-iron left shoulder pauldron
	var pauldron := MeshInstance3D.new()
	var psm := SphereMesh.new()
	psm.radius = 0.145
	psm.height = 0.24
	pauldron.mesh = psm
	pauldron.scale = Vector3(1.15, 0.78, 1.05)
	pauldron.material_override = steel
	rig.attach_to_bone("upperarm_l", pauldron, Vector3(0.02, 0.06, 0.0), Vector3(0, 0, -18))

	# Dark braided hair crown + side braid
	var hair := Node3D.new()
	var cap := MeshInstance3D.new()
	var csm := SphereMesh.new()
	csm.radius = 0.125
	csm.height = 0.22
	cap.mesh = csm
	cap.position = Vector3(0.0, 0.11, -0.02)
	cap.material_override = braid_mat
	hair.add_child(cap)
	var braid := MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.032
	bcm.bottom_radius = 0.020
	bcm.height = 0.38
	braid.mesh = bcm
	braid.position = Vector3(-0.08, -0.06, 0.06)
	braid.rotation_degrees = Vector3(12, 0, 14)
	braid.material_override = braid_mat
	hair.add_child(braid)
	rig.attach_to_bone("Head", hair)

	# Empty leather scabbard angled at left hip
	var scabbard := MeshInstance3D.new()
	var sbm := BoxMesh.new()
	sbm.size = Vector3(0.05, 0.72, 0.08)
	scabbard.mesh = sbm
	scabbard.material_override = leather
	rig.attach_to_bone("pelvis", scabbard, Vector3(-0.22, -0.18, -0.05), Vector3(22, 0, -14))


func _build_voice_player() -> void:
	_voice_player = AudioStreamPlayer3D.new()
	_voice_player.name = "VoicePlayer"
	_voice_player.position = Vector3(0.0, 1.55, 0.0)
	_voice_player.max_distance = 22.0
	_voice_player.unit_size = 7.0
	_voice_player.volume_db = 4.0
	add_child(_voice_player)


func _build_interaction_area() -> void:
	_prompt_label = Label3D.new()
	_prompt_label.name = "InteractPrompt"
	_prompt_label.position = Vector3(0.0, 2.28 * model_scale, 0.0)
	_prompt_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt_label.font_size = 24
	_prompt_label.outline_size = 8
	_prompt_label.modulate = Color(0.98, 0.93, 0.80)
	_prompt_label.text = interact_prompt_text
	_prompt_label.visible = false
	add_child(_prompt_label)

	var area := Area3D.new()
	area.name = "InteractArea"
	area.collision_layer = 0
	area.collision_mask = 9
	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = interact_radius
	col.shape = sp
	col.position = Vector3(0.0, 1.0, 0.0)
	area.add_child(col)
	add_child(area)

	area.body_entered.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			_player_near = true
			_update_prompt_visibility()
	)
	area.body_exited.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			_player_near = false
			_update_prompt_visibility()
	)


func set_prompt_text(txt: String) -> void:
	interact_prompt_text = txt
	if _prompt_label != null:
		_prompt_label.text = txt


func set_prompt_enabled(enabled: bool) -> void:
	interactable = enabled
	_update_prompt_visibility()


func _update_prompt_visibility() -> void:
	if _prompt_label != null:
		_prompt_label.visible = interactable and _player_near


func is_player_near() -> bool:
	return _player_near and interactable


func play_pose(anim_name: String, blend: float = 0.16, speed: float = 1.0) -> void:
	_override_anim = anim_name
	if rig != null:
		rig.play_anim(anim_name, blend, speed, true)


func clear_pose_override() -> void:
	_override_anim = ""
	_apply_role_idle()


func speak_vo(wav_path: String, fallback_dur: float = 4.2, use_2d: bool = false) -> float:
	var dur := fallback_dur
	if wav_path != "" and ResourceLoader.exists(wav_path):
		var stream := load(wav_path) as AudioStream
		if stream != null:
			dur = maxf(2.2, stream.get_length() + 0.35)
			if use_2d:
				CombatVFX.play_sfx_2d(self, wav_path, 4.5, 1.0, 1.0)
			elif _voice_player != null:
				_voice_player.stream = stream
				_voice_player.play()
	_talk_timer = dur
	if _override_anim == "" and rig != null and role != Role.SITTING:
		rig.play_anim("Idle_Talking_Loop", 0.14, 0.95, true)
	elif role == Role.SITTING and rig != null:
		rig.play_anim("Sitting_Talking_Loop", 0.16, 0.92, true)
	return dur


func face_point(world_pt: Vector3, instant: bool = false) -> void:
	var d := world_pt - global_position
	d.y = 0.0
	if d.length() < 0.05:
		return
	var target_yaw := atan2(d.x, d.z)
	if instant:
		rotation.y = target_yaw
	else:
		rotation.y = lerp_angle(rotation.y, target_yaw, 0.18)


func _apply_role_idle() -> void:
	if rig == null:
		return
	if _override_anim != "":
		rig.play_anim(_override_anim, 0.16, 1.0, true)
		return
	match role:
		Role.PATROL:
			rig.play_anim("Idle_Loop", 0.18, 0.95)
		Role.CHAT:
			rig.play_anim("Idle_Talking_Loop", 0.18, 0.90)
		Role.STALL_KEEPER:
			rig.play_anim("Idle_Loop", 0.18, 0.92)
		Role.SITTING:
			rig.play_anim("Sitting_Idle_Loop", 0.18, 0.90)
		Role.KNEEL_WORK:
			rig.play_anim("Fixing_Kneeling", 0.18, 0.85)
		Role.CARRIER:
			rig.play_anim("ual2/Walk_Carry_Loop", 0.18, 0.95)
		Role.RAIL_WATCH:
			rig.play_anim("ual2/Idle_Rail_Loop", 0.18, 0.90)
		_:
			rig.play_anim("ual2/Idle_FoldArms_Loop", 0.18, 0.92)


func _physics_process(delta: float) -> void:
	if _talk_timer > 0.0:
		_talk_timer -= delta
		if _talk_timer <= 0.0 and _override_anim == "":
			_apply_role_idle()

	if _override_anim != "":
		return

	if (role == Role.PATROL or role == Role.CARRIER) and waypoints.size() >= 2:
		if _pause_timer > 0.0:
			_pause_timer -= delta
			if _pause_timer <= 0.0 and rig != null:
				var walk_anim := "ual2/Walk_Carry_Loop" if role == Role.CARRIER else "Walk_Loop"
				rig.play_anim(walk_anim, 0.18, 0.96)
			return

		# Pause politely if the player is right in front of the villager
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0 and players[0] is Node3D:
			var p3 := (players[0] as Node3D).global_position
			if p3.distance_to(global_position) < 1.35:
				face_point(p3)
				if rig != null:
					rig.play_anim("Idle_Loop", 0.16, 0.95)
				return

		var target := waypoints[_wp_index]
		var to_wp := target - global_position
		var flat := Vector3(to_wp.x, 0.0, to_wp.z)
		var dist := flat.length()
		if dist < 0.35:
			_wp_index = (_wp_index + 1) % waypoints.size()
			_pause_timer = randf_range(1.6, 4.2) if role == Role.PATROL else randf_range(0.8, 2.0)
			if rig != null:
				rig.play_anim("Idle_Loop", 0.18, 0.95)
		else:
			var dir := flat / dist
			var target_yaw := atan2(dir.x, dir.z)
			rotation.y = lerp_angle(rotation.y, target_yaw, clampf(6.5 * delta, 0.0, 1.0))
			var step_dist := minf(dist, walk_speed * delta)
			global_position.x += dir.x * step_dist
			global_position.z += dir.z * step_dist
			global_position.y = lerpf(global_position.y, target.y, clampf(8.0 * delta, 0.0, 1.0))
			if rig != null:
				var walk_anim := "ual2/Walk_Carry_Loop" if role == Role.CARRIER else "Walk_Loop"
				rig.play_anim(walk_anim, 0.16, walk_speed / 1.45)
	elif _player_near and interactable and role != Role.SITTING:
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0 and players[0] is Node3D:
			face_point((players[0] as Node3D).global_position)
	elif role != Role.PATROL and role != Role.CARRIER and role != Role.SITTING:
		rotation.y = lerp_angle(rotation.y, _home_rot_y, clampf(2.5 * delta, 0.0, 1.0))
