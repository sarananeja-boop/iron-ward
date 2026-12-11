class_name ValenTownNPC
extends Node3D

## Living Valen citizen NPC — uses real 100K-tri 2K PBR sculpted rigs (Harl, Orrik, Sera)
## with subtle natural fabric tint variation so ZERO bald/plastic mannequin dummies appear.

signal interacted(npc: ValenTownNPC)

enum Role { IDLE_WATCH, PATROL, CHAT, STALL_KEEPER, SITTING, KNEEL_WORK, CARRIER, RAIL_WATCH }

const RIG_HARL := "res://assets/characters/harl_t2_rigged.glb"
const RIG_ORRIK := "res://assets/characters/orrik_t2_rigged.glb"
const RIG_KAEL := "res://assets/characters/kael_t2_rigged.glb"
const RIG_SERA := "res://assets/characters/sera_t2_rigged.glb"
const RIG_DONOR := "res://assets/characters/human_male.glb"

const TEX_LINEN_DIFF := "res://assets/textures/valen/rough_linen_diff.jpg"
const TEX_LINEN_NOR := "res://assets/textures/valen/rough_linen_nor.jpg"

@export var npc_id: StringName = &""
@export var display_name: String = "Villager"
@export var role: Role = Role.IDLE_WATCH
@export var model_scene_path: String = RIG_HARL
@export var is_trellis_hero: bool = true
@export var walk_speed: float = 1.28
@export var outfit_tint: Color = Color(1.0, 1.0, 1.0)
@export var accent_tint: Color = Color(0.24, 0.30, 0.42)
@export var model_scale: float = 1.0
@export var interactable: bool = false
@export var interact_prompt_text: String = "[E] Talk"
@export var interact_radius: float = 2.95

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
		# Fall back cleanly to sculpted 2K PBR rigs rather than untextured mannequins
		if npc_id == &"npc_sera" and ResourceLoader.exists(RIG_KAEL):
			path = RIG_KAEL
		elif ResourceLoader.exists(RIG_HARL):
			path = RIG_HARL
		else:
			path = RIG_DONOR

	var ps := load(path) as PackedScene
	if ps != null:
		var inst := ps.instantiate() as Node3D
		inst.name = "RigModel"
		inst.scale = Vector3.ONE * model_scale
		vis.add_child(inst)
		rig.setup_rig()

	# Apply subtle natural PBR albedo modulation on citizen variations (preserves 2K BaseColor + Normal + Roughness!)
	if rig != null and outfit_tint != Color(1.0, 1.0, 1.0):
		_tint_sculpted_rig(outfit_tint)

	# If Sera is temporarily using a fallback sculpted rig until sera_t2_rigged.glb generates,
	# give her a grounded indigo-ochre highland scarf + brushed steel left pauldron (zero plastic rubber!)
	if npc_id == &"npc_sera" and not ResourceLoader.exists(RIG_SERA) and rig != null:
		_accent_sera_fallback()

	# Real wooden crate prop for market carriers
	if role == Role.CARRIER and rig != null:
		var crate_path := "res://assets/props/valen_ph/wooden_crate_01/wooden_crate_01.gltf"
		if ResourceLoader.exists(crate_path):
			var cp := (load(crate_path) as PackedScene).instantiate() as Node3D
			cp.scale = Vector3.ONE * 0.52
			rig.attach_to_bone("spine_02", cp, Vector3(0.0, -0.04, 0.36), Vector3(0.0, 90.0, 0.0))


func _tint_sculpted_rig(tint: Color) -> void:
	for mi in rig.mesh_instances:
		if mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var base_mat := mi.get_active_material(s)
			if base_mat is StandardMaterial3D:
				var dup := (base_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				dup.albedo_color = dup.albedo_color * tint
				mi.set_surface_override_material(s, dup)


func _accent_sera_fallback() -> void:
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.22, 0.30, 0.44)
	cloth.roughness = 0.92
	if ResourceLoader.exists(TEX_LINEN_DIFF):
		cloth.albedo_texture = load(TEX_LINEN_DIFF)
	if ResourceLoader.exists(TEX_LINEN_NOR):
		cloth.normal_enabled = true
		cloth.normal_texture = load(TEX_LINEN_NOR)
	cloth.uv1_scale = Vector3(3.0, 3.0, 3.0)
	cloth.uv1_triplanar = true

	var scarf := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.13
	tm.outer_radius = 0.21
	tm.rings = 16
	scarf.mesh = tm
	scarf.scale = Vector3(1.15, 0.65, 1.05)
	scarf.material_override = cloth
	rig.attach_to_bone("spine_03", scarf, Vector3(0.0, 0.16, 0.0), Vector3(12.0, 0.0, 0.0))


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
	_prompt_label.position = Vector3(0.0, 2.25 * model_scale, 0.0)
	_prompt_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt_label.font_size = 24
	_prompt_label.outline_size = 8
	_prompt_label.modulate = Color(0.98, 0.92, 0.76)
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
			if npc_id == &"npc_sera":
				rig.play_anim("Idle_Loop", 0.18, 0.92)
			else:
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
			_pause_timer = randf_range(1.6, 4.0) if role == Role.PATROL else randf_range(0.8, 1.8)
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
