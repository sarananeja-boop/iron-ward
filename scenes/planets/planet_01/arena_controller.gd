extends Node3D

## Planet 1 — Sable (The War's Wreckage):
## Bloodborne Cleric-Beast Great Viaduct & Wreckage Bridge amphitheater:
## - Custom Shattered Orbital Ring & Dead Dreadnoughts skybox + SSAO + SSIL + AgX grading
## - Gothic weathered stone causeway parapets, spiked iron bridge railings & hanging amber lanterns
## - Monumental 14m Broken War-Gate Archway framing Marshal Varn against the shattered orbital sky
## - Tactical weathered clan monoliths & sword-grave markers for sightline cover
## - 2 live voiced story Beacons (Bram's Black-Box Shard & Pale Tithe Drop-Spike) wired to NarrativeManager
## - Low drifting graveyard ground mist + wind-blown ash + Phase II Blood Oath atmosphere escalation

const TEX_COBBLE_DIFF := "res://assets/textures/cobblestone_02_diffuse.jpg"
const TEX_COBBLE_NOR := "res://assets/textures/cobblestone_02_nor_gl.jpg"
const TEX_COBBLE_ROUGH := "res://assets/textures/cobblestone_02_rough.jpg"

const TEX_STONE_DIFF := "res://assets/textures/medieval_blocks_05_diffuse.jpg"
const TEX_STONE_NOR := "res://assets/textures/medieval_blocks_05_nor_gl.jpg"
const TEX_STONE_ROUGH := "res://assets/textures/medieval_blocks_05_rough.jpg"

const TEX_METAL_DIFF := "res://assets/textures/metal_plate_02_diffuse.jpg"
const TEX_METAL_NOR := "res://assets/textures/metal_plate_02_nor_gl.jpg"
const TEX_METAL_ROUGH := "res://assets/textures/metal_plate_02_rough.jpg"

const PROP_CLIFF_A := "res://assets/props/coast_rocks_01/coast_rocks_01.gltf"
const PROP_CLIFF_B := "res://assets/props/coast_rocks_02/coast_rocks_02.gltf"
const PROP_ROCK_C := "res://assets/props/coast_land_rocks_02/coast_land_rocks_02.gltf"
const PROP_ROCK_D := "res://assets/props/coast_land_rocks_04/coast_land_rocks_04.gltf"
const PROP_BOULDER := "res://assets/props/boulder_01/boulder_01.gltf"
const PROP_FIREPIT := "res://assets/props/stone_fire_pit/stone_fire_pit.gltf"

const BEACON_SCENE := "res://systems/narrative/world/beacon_log_node.tscn"
const BEACON_FATHER_01 := "res://data/beacons/beacon_father_01.tres"
const BEACON_RIVAL_01 := "res://data/beacons/beacon_rival_01.tres"
const QUEST_P1 := "res://data/quests/mq_01_fathers_truth.tres"

const AUDIO_DREAD := "res://assets/audio/music/planet01_sable_ambient.wav"
const BRAZIER_SCRIPT := "res://scripts/combat/brazier_flicker.gd"
const GROUND_MIST_SHADER := "res://scenes/planets/planet_01/ground_mist_fog.gdshader"

@onready var player: Node = $Player
@onready var boss: Node = $VanguardDuelist
@onready var hud: Node = $CombatHUD
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var moon_light: DirectionalLight3D = $MoonLight

var _fire_lights: Array[OmniLight3D] = []
var _ash_particles: GPUParticles3D = null
var _ground_fog_mat: ShaderMaterial = null
var _cine_token: int = 0
var _cine_playing: bool = false


func _ready() -> void:
	_register_planet_quest()
	_style_ground_cobblestone()
	_build_bloodborne_great_bridge()
	_build_photogrammetry_cliff_amphitheater()
	_build_tactical_graveyard_monoliths()
	_build_arena_boundary_collider()
	_build_sculpted_fire_pits()
	_build_story_beacons()
	_build_ground_mist_and_ash()
	_start_dread_ambient()

	hud.bind_player(player)
	hud.bind_boss(boss)

	if boss.has_signal("phase_two_entered"):
		boss.phase_two_entered.connect(_on_boss_phase_two)
	if boss.has_signal("boss_defeated"):
		boss.boss_defeated.connect(_on_boss_defeated)
	if boss.has_signal("boss_intro_triggered"):
		boss.boss_intro_triggered.connect(_play_boss_intro_scene)
	if boss.has_signal("phase_two_cinematic_triggered"):
		boss.phase_two_cinematic_triggered.connect(_play_phase_two_scene)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _register_planet_quest() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm and ResourceLoader.exists(QUEST_P1):
		var q := load(QUEST_P1) as QuestData
		if q:
			nm.register_quest(q)
			nm.start_quest(q.quest_id)
			nm.tracked_quest_id = q.quest_id
			nm.tracked_quest_changed.emit(q.quest_id)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if _cine_playing and event.keycode == KEY_SPACE:
			_abort_cinematic()
			return
		if event.keycode == KEY_ENTER and player.is_dead:
			_abort_cinematic()
			Engine.time_scale = 1.0
			get_tree().reload_current_scene()
		elif event.keycode == KEY_G:
			_abort_cinematic()
			Engine.time_scale = 1.0
			boss.respawn()
			_reset_arena_atmosphere()
			hud.show_banner("MARSHAL VARN RESPAWNED", Color(0.9, 0.85, 0.75))
		elif event.keycode == KEY_M:
			_abort_cinematic()
			Engine.time_scale = 1.0
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			get_tree().change_scene_to_file("res://scenes/hub/star_map_menu.tscn")


func _abort_cinematic() -> void:
	_cine_token += 1
	_cine_playing = false
	if player and player.has_method("release_cinematic_camera"):
		player.release_cinematic_camera()
	if player and player.has_method("set_input_locked"):
		player.set_input_locked(false)
	if boss and boss.has_method("set_cinematic_pause"):
		boss.set_cinematic_pause(false)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(false)


func _play_boss_intro_scene() -> void:
	## Special Scene 1: 2.8s seamless in-engine Boss Duel Cold-Open Standoff (skippable with [Space])
	if player == null or boss == null:
		return
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	if player.has_method("set_input_locked"):
		player.set_input_locked(true)
	if boss.has_method("set_cinematic_pause"):
		boss.set_cinematic_pause(true)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)
	if hud and hud.has_method("show_subtitle"):
		hud.show_subtitle(
			"MARSHAL VARN",
			"So, Bram Vane's boy brings straight iron to the salt. Step onto the bridge, small man. Let us see if your posture holds.",
			7.2
		)

	# Shot 1 (1.35s): Clean-cut grounded medium-wide framing 10-ft Marshal Varn & the stone viaduct (ZERO sky pan!)
	var bpos: Vector3 = boss.global_position
	var ppos: Vector3 = player.global_position
	var b_to_p := (ppos - bpos)
	b_to_p.y = 0.0
	var axis := b_to_p.normalized() if b_to_p.length() > 0.1 else Vector3.BACK
	var side := axis.cross(Vector3.UP).normalized()
	var cam1_start := bpos + axis * 6.5 + side * 1.6 + Vector3(0.0, 2.25, 0.0)
	var cam1_end := bpos + axis * 5.8 + side * 1.35 + Vector3(0.0, 2.15, 0.0)
	var look1 := bpos + Vector3(0.0, 1.68, 0.0)
	if player.has_method("start_cinematic_shot"):
		player.start_cinematic_shot(cam1_start, cam1_end, look1, 46.0, 1.4, true)

	await get_tree().create_timer(1.35, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 2 (1.25s): Grounded over-the-shoulder duel standoff behind Kael facing Marshal Varn
	var cam2_start := ppos + axis * 2.8 - side * 1.15 + Vector3(0.0, 1.85, 0.0)
	var cam2_end := ppos + axis * 2.45 - side * 1.05 + Vector3(0.0, 1.82, 0.0)
	var look2 := bpos + Vector3(0.0, 1.55, 0.0)
	if player.has_method("start_cinematic_shot"):
		player.start_cinematic_shot(cam2_start, cam2_end, look2, 52.0, 1.2, true)

	await get_tree().create_timer(1.25, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return
	_abort_cinematic()


func _play_phase_two_scene() -> void:
	## Special Scene 2: 1.9s grounded lateral dolly framing Varn's Phase II escalation
	if player == null or boss == null:
		return
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	if player.has_method("set_input_locked"):
		player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)
	if hud and hud.has_method("show_subtitle"):
		hud.show_subtitle(
			"MARSHAL VARN",
			"By marrow and calcified bone—feel the weight of House Kald!",
			8.0
		)

	var bpos: Vector3 = boss.global_position
	var away: Vector3 = player.global_position - bpos
	away.y = 0.0
	var dir := away.normalized() if away.length() > 0.1 else Vector3.BACK
	if away.length() < 6.0:
		var safe_pos := bpos + dir * 6.4
		player.global_position = Vector3(clampf(safe_pos.x, -12.0, 12.0), player.global_position.y, clampf(safe_pos.z, -13.5, 13.5))

	var side := dir.cross(Vector3.UP).normalized()
	var cam_start := bpos + dir * 5.8 + side * 2.1 + Vector3(0.0, 2.15, 0.0)
	var cam_end := bpos + dir * 5.4 + side * 0.4 + Vector3(0.0, 2.05, 0.0)
	var look_b := bpos + Vector3(0.0, 1.62, 0.0)
	if player.has_method("start_cinematic_shot"):
		player.start_cinematic_shot(cam_start, cam_end, look_b, 48.0, 1.1, true)

	await get_tree().create_timer(1.85, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	_abort_cinematic()
	if boss and boss.has_method("trigger_meteor_dive_now"):
		boss.trigger_meteor_dive_now()


func _on_boss_phase_two() -> void:
	var tw := create_tween()
	tw.set_parallel(true)
	if moon_light:
		tw.tween_property(moon_light, "light_color", Color(0.62, 0.68, 0.88), 1.6)
		tw.tween_property(moon_light, "light_energy", 0.80, 1.6)
	if world_env and world_env.environment:
		tw.tween_property(world_env.environment, "volumetric_fog_density", 0.017, 1.6)
		tw.tween_property(world_env.environment, "fog_light_color", Color(0.14, 0.14, 0.17), 1.6)
	if _ground_fog_mat:
		_ground_fog_mat.set_shader_parameter("base_density", 0.34)
		_ground_fog_mat.set_shader_parameter("fog_albedo", Color(0.42, 0.43, 0.48))
		_ground_fog_mat.set_shader_parameter("fog_emission", Color(0.018, 0.018, 0.022))
	for fl in _fire_lights:
		if is_instance_valid(fl):
			tw.tween_property(fl, "light_color", Color(1.0, 0.44, 0.14), 1.4)
			tw.tween_property(fl, "light_energy", 6.4, 1.4)
	if _ash_particles and _ash_particles.process_material is ParticleProcessMaterial:
		var pm := _ash_particles.process_material as ParticleProcessMaterial
		pm.initial_velocity_min = 3.4
		pm.initial_velocity_max = 6.2


func _reset_arena_atmosphere() -> void:
	if moon_light:
		moon_light.light_color = Color(0.76, 0.83, 0.96)
		moon_light.light_energy = 1.15
	if world_env and world_env.environment:
		world_env.environment.volumetric_fog_density = 0.013
		world_env.environment.fog_light_color = Color(0.15, 0.18, 0.24)
	if _ground_fog_mat:
		_ground_fog_mat.set_shader_parameter("base_density", 0.28)
		_ground_fog_mat.set_shader_parameter("fog_albedo", Color(0.50, 0.56, 0.64))
		_ground_fog_mat.set_shader_parameter("fog_emission", Color(0.020, 0.024, 0.032))
	for fl in _fire_lights:
		if is_instance_valid(fl):
			fl.light_color = Color(1.0, 0.50, 0.16)
			fl.light_energy = 5.4


func _on_boss_defeated() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.set_flag(&"boss_vanguard_defeated", true)
		nm.report_event(QuestObjectiveData.ObjectiveType.DEFEAT_BOSS, &"boss_vanguard_defeated")
	# Special Scene 3: Dramatic slow-motion Warlord Execution Climax!
	Engine.time_scale = 0.24
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)
	if hud and hud.has_method("show_subtitle"):
		hud.show_subtitle(
			"MARSHAL VARN",
			"Bram's stance... still breaks the marrow... even in the salt...",
			8.0
		)
	await get_tree().create_timer(0.65, true, false, true).timeout
	Engine.time_scale = 1.0
	await get_tree().create_timer(1.6, true, false, true).timeout
	if is_inside_tree() and hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(false)


func _make_weathered_stone_mat(tint: Color = Color(0.38, 0.37, 0.38)) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.88
	if ResourceLoader.exists(TEX_STONE_DIFF):
		mat.albedo_texture = load(TEX_STONE_DIFF)
	if ResourceLoader.exists(TEX_STONE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_STONE_NOR)
		mat.normal_scale = 1.9
	if ResourceLoader.exists(TEX_STONE_ROUGH):
		mat.roughness_texture = load(TEX_STONE_ROUGH)
	mat.uv1_scale = Vector3(0.42, 0.42, 0.42)
	mat.uv1_triplanar = true
	return mat


func _make_rusted_iron_mat() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.20, 0.20, 0.22)
	mat.metallic = 0.86
	mat.roughness = 0.46
	if ResourceLoader.exists(TEX_METAL_DIFF):
		mat.albedo_texture = load(TEX_METAL_DIFF)
	if ResourceLoader.exists(TEX_METAL_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_METAL_NOR)
		mat.normal_scale = 1.35
	if ResourceLoader.exists(TEX_METAL_ROUGH):
		mat.roughness_texture = load(TEX_METAL_ROUGH)
	mat.uv1_triplanar = true
	return mat


func _box_mesh(size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	return mi


func _style_ground_cobblestone() -> void:
	var floor_mesh := get_node_or_null("Floor/MeshInstance3D") as MeshInstance3D
	if floor_mesh == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.23, 0.24, 0.27)
	mat.roughness = 0.78
	if ResourceLoader.exists(TEX_COBBLE_DIFF):
		mat.albedo_texture = load(TEX_COBBLE_DIFF)
	if ResourceLoader.exists(TEX_COBBLE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_COBBLE_NOR)
		mat.normal_scale = 2.3
	if ResourceLoader.exists(TEX_COBBLE_ROUGH):
		mat.roughness_texture = load(TEX_COBBLE_ROUGH)
	mat.uv1_scale = Vector3(0.16, 0.16, 0.16)
	mat.uv1_triplanar = true

	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.022
	var detail_tex := NoiseTexture2D.new()
	detail_tex.width = 512
	detail_tex.height = 512
	detail_tex.seamless = true
	detail_tex.noise = noise
	mat.detail_enabled = true
	mat.detail_albedo = detail_tex
	mat.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	mat.detail_uv_layer = BaseMaterial3D.DETAIL_UV_1

	floor_mesh.material_override = mat


func _build_bloodborne_great_bridge() -> void:
	## Bloodborne Cleric-Beast Great Bridge architecture:
	## Flanks the causeway with gothic stone parapets, spiked iron railings, hanging amber lanterns,
	## and a monumental 14-meter broken War-Gate Archway behind Marshal Varn!
	var bridge := Node3D.new()
	bridge.name = "GreatWreckageViaduct"
	add_child(bridge)

	var stone := _make_weathered_stone_mat(Color(0.32, 0.32, 0.35))
	var dark_stone := _make_weathered_stone_mat(Color(0.21, 0.21, 0.24))
	var iron := _make_rusted_iron_mat()

	var lantern_glow := StandardMaterial3D.new()
	lantern_glow.albedo_color = Color(1.0, 0.72, 0.32)
	lantern_glow.emission_enabled = true
	lantern_glow.emission = Color(1.0, 0.56, 0.18)
	lantern_glow.emission_energy_multiplier = 4.2

	# 1. Monumental Broken Gothic/War-Bridge Archway framing the North horizon behind Marshal Varn (z = -16.8)
	var gate := Node3D.new()
	gate.position = Vector3(0.0, 0.0, -16.8)
	bridge.add_child(gate)
	for side: float in [-1.0, 1.0]:
		var gx := side * 6.4
		# Stepped buttress tower
		gate.add_child(_box_mesh(Vector3(3.4, 1.4, 3.4), Vector3(gx, 0.7, 0.0), dark_stone))
		gate.add_child(_box_mesh(Vector3(2.6, 12.6, 2.6), Vector3(gx, 6.8, 0.0), stone))
		# Outer cathedral buttress fin
		gate.add_child(_box_mesh(Vector3(1.1, 9.0, 3.8), Vector3(gx + side * 1.4, 4.5, 0.0), dark_stone))
		# Jagged broken spire crown
		var spire := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(2.4, 4.2, 2.4)
		spire.mesh = pm
		spire.position = Vector3(gx, 14.8, 0.0)
		spire.rotation_degrees = Vector3(0.0, 0.0, -side * 8.0)
		spire.material_override = stone
		gate.add_child(spire)
	# Fractured overhead lintel beam & gothic iron arch ribs
	gate.add_child(_box_mesh(Vector3(11.4, 1.6, 2.2), Vector3(0.0, 11.4, 0.0), dark_stone, Vector3(0, 0, -2.5)))
	gate.add_child(_box_mesh(Vector3(4.5, 1.2, 2.0), Vector3(-3.8, 12.6, 0.0), stone, Vector3(0, 0, 14.0)))
	gate.add_child(_box_mesh(Vector3(3.6, 1.1, 2.0), Vector3(4.0, 12.4, 0.0), stone, Vector3(0, 0, -18.0)))
	# Rusted iron portcullis spikes hanging from broken lintel
	for si in range(-4, 5):
		gate.add_child(_box_mesh(Vector3(0.14, 2.8 if (si % 2 == 0) else 1.8, 0.14), Vector3(float(si) * 1.05, 9.6, 0.0), iron))

	# 2. East & West Great-Bridge Parapet Walls + Spiked Iron Railings + Tall Gothic Lamp Posts
	for side: float in [-1.0, 1.0]:
		var wall_x := side * 14.8
		# Low continuous stone curb/parapet wall
		bridge.add_child(_box_mesh(Vector3(1.3, 1.55, 29.0), Vector3(wall_x, 0.775, 0.0), dark_stone))
		# Horizontal iron railing bars
		bridge.add_child(_box_mesh(Vector3(0.12, 0.12, 28.5), Vector3(wall_x, 2.25, 0.0), iron))
		bridge.add_child(_box_mesh(Vector3(0.12, 0.12, 28.5), Vector3(wall_x, 3.05, 0.0), iron))
		# Vertical spiked iron fence spears every 1.4m (signature Yharnam silhouette!)
		for zi in range(-10, 11):
			var pz := float(zi) * 1.38
			bridge.add_child(_box_mesh(Vector3(0.09, 2.15, 0.09), Vector3(wall_x, 2.55, pz), iron))
		# Heavy stone parapet piers + tall wrought-iron Bloodborne streetlamps
		for pier_z: float in [-12.0, -4.0, 4.0, 12.0]:
			bridge.add_child(_box_mesh(Vector3(2.0, 3.4, 2.0), Vector3(wall_x, 1.7, pier_z), stone))
			bridge.add_child(_box_mesh(Vector3(2.2, 0.35, 2.2), Vector3(wall_x, 3.55, pier_z), dark_stone))
			# Tall iron lamp post rising from alternating piers
			if absf(pier_z) > 6.0:
				var post_x := wall_x - side * 0.45
				bridge.add_child(_box_mesh(Vector3(0.16, 4.8, 0.16), Vector3(post_x, 5.4, pier_z), iron))
				bridge.add_child(_box_mesh(Vector3(1.15, 0.14, 0.14), Vector3(post_x - side * 0.52, 7.6, pier_z), iron))
				# Hanging iron lantern cage + glowing amber core
				var lx := post_x - side * 1.0
				bridge.add_child(_box_mesh(Vector3(0.36, 0.56, 0.36), Vector3(lx, 7.05, pier_z), iron))
				bridge.add_child(_box_mesh(Vector3(0.24, 0.36, 0.24), Vector3(lx, 7.05, pier_z), lantern_glow))
				var lamp := OmniLight3D.new()
				lamp.position = Vector3(lx, 6.8, pier_z)
				lamp.light_color = Color(1.0, 0.62, 0.26)
				lamp.light_energy = 3.2
				lamp.omni_range = 15.0
				lamp.shadow_enabled = false
				bridge.add_child(lamp)
				_fire_lights.append(lamp)

	# 3. Distant colossal shattered hull-ribs / gothic wreck towers rising from the chasm outside the bridge
	var far_spires := [
		[Vector3(-28.0, 2.0, -34.0), Vector3(4.5, 28.0, 4.5), Vector3(8, 18, -14)],
		[Vector3(30.0, 4.0, -38.0), Vector3(5.2, 34.0, 5.2), Vector3(-6, -24, 11)],
		[Vector3(-34.0, -2.0, -8.0), Vector3(3.8, 22.0, 3.8), Vector3(4, 35, -9)],
		[Vector3(35.0, -1.0, -4.0), Vector3(4.0, 25.0, 4.0), Vector3(-5, -15, 16)],
	]
	for sp in far_spires:
		bridge.add_child(_box_mesh(sp[1], sp[0], dark_stone, sp[2]))


func _build_tactical_graveyard_monoliths() -> void:
	## Weathered clan monoliths & sword-grave cairns along the causeway flanks (clean center duel corridor!)
	var cover_root := Node3D.new()
	cover_root.name = "GraveyardMonoliths"
	add_child(cover_root)

	var stone_mat := _make_weathered_stone_mat(Color(0.34, 0.34, 0.37))
	var dark_stone_mat := _make_weathered_stone_mat(Color(0.23, 0.23, 0.26))
	var iron_mat := _make_rusted_iron_mat()
	var boulder_scene: PackedScene = load(PROP_BOULDER) as PackedScene if ResourceLoader.exists(PROP_BOULDER) else null

	var monolith_specs := [
		[Vector3(-9.2, 0.0, 2.8), 4.0, 1.30, 14.0, true],
		[Vector3(9.4, 0.0, 2.2), 4.6, 1.35, -22.0, true],
		[Vector3(-8.8, 0.0, -6.4), 5.1, 1.40, 34.0, false],
		[Vector3(9.0, 0.0, -6.8), 3.7, 1.25, -40.0, true],
	]

	for spec in monolith_specs:
		var pos: Vector3 = spec[0]
		var height: float = spec[1]
		var width: float = spec[2]
		var yaw: float = spec[3]
		var has_grave_blade: bool = spec[4]

		var body := StaticBody3D.new()
		body.position = pos
		body.rotation_degrees.y = yaw
		cover_root.add_child(body)

		var col := CollisionShape3D.new()
		var cshape := CylinderShape3D.new()
		cshape.radius = width * 0.60
		cshape.height = height
		col.shape = cshape
		col.position = Vector3(0.0, height * 0.5, 0.0)
		body.add_child(col)

		body.add_child(_box_mesh(Vector3(width * 1.35, 0.55, width * 1.35), Vector3(0.0, 0.275, 0.0), dark_stone_mat))

		var shaft := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = width * 0.42
		sm.bottom_radius = width * 0.58
		sm.height = height
		sm.radial_segments = 6
		shaft.mesh = sm
		shaft.position = Vector3(0.0, height * 0.5, 0.0)
		shaft.rotation_degrees = Vector3(randf_range(-3.0, 3.0), 0.0, randf_range(-3.5, 3.5))
		shaft.material_override = stone_mat
		body.add_child(shaft)

		var cap := MeshInstance3D.new()
		var cm := PrismMesh.new()
		cm.size = Vector3(width * 0.82, 0.95, width * 0.82)
		cap.mesh = cm
		cap.position = Vector3(0.0, height + 0.25, 0.0)
		cap.rotation_degrees = Vector3(randf_range(-10.0, 10.0), randf_range(0.0, 60.0), randf_range(-12.0, 12.0))
		cap.material_override = stone_mat
		body.add_child(cap)

		if boulder_scene != null:
			var b := boulder_scene.instantiate() as Node3D
			b.position = Vector3(width * 0.58, -0.18, width * 0.35)
			b.scale = Vector3(0.75, 0.55, 0.75)
			b.rotation_degrees.y = randf_range(0.0, 360.0)
			body.add_child(b)

		if has_grave_blade:
			var grave := Node3D.new()
			grave.position = Vector3(-width * 0.78, 0.0, width * 0.42)
			grave.rotation_degrees = Vector3(randf_range(-10.0, 10.0), randf_range(0.0, 180.0), randf_range(-12.0, 12.0))
			body.add_child(grave)
			grave.add_child(_box_mesh(Vector3(0.025, 1.35, 0.11), Vector3(0.0, 0.65, 0.0), iron_mat))
			grave.add_child(_box_mesh(Vector3(0.045, 0.055, 0.44), Vector3(0.0, 1.32, 0.0), iron_mat))
			var grip := MeshInstance3D.new()
			var grm := CylinderMesh.new()
			grm.top_radius = 0.024
			grm.bottom_radius = 0.028
			grm.height = 0.32
			grip.mesh = grm
			grip.position = Vector3(0.0, 1.48, 0.0)
			grip.material_override = iron_mat
			grave.add_child(grip)


func _build_story_beacons() -> void:
	## Places the 2 voiced Gemini story beacons safely near Kael's causeway entry so the player can
	## inspect & listen to Bram's Black-Box Shard and the Pale Tithe Drop-Spike before engaging Marshal Varn.
	if not ResourceLoader.exists(BEACON_SCENE):
		return
	var packed := load(BEACON_SCENE) as PackedScene
	if packed == null:
		return

	var specs := [
		[BEACON_FATHER_01, Vector3(-4.2, 0.0, 10.6)],
		[BEACON_RIVAL_01, Vector3(4.2, 0.0, 10.6)],
	]
	for sp in specs:
		if not ResourceLoader.exists(sp[0]):
			continue
		var data := load(sp[0]) as BeaconLogData
		if data == null:
			continue
		var inst := packed.instantiate() as Node3D
		inst.position = sp[1]
		inst.set("beacon_data", data)
		add_child(inst)
		if inst.has_signal("interacted"):
			inst.interacted.connect(func(bd: BeaconLogData) -> void:
				if hud and hud.has_method("show_lore_panel") and bd.lore_entry:
					hud.show_lore_panel(bd.lore_entry)
			)


func _build_photogrammetry_cliff_amphitheater() -> void:
	var env_root := Node3D.new()
	env_root.name = "PhotogrammetryCliffs"
	add_child(env_root)

	var rock_crag_scene: PackedScene = load(PROP_ROCK_C) as PackedScene if ResourceLoader.exists(PROP_ROCK_C) else null
	var giant_coast_a: PackedScene = load(PROP_CLIFF_A) as PackedScene if ResourceLoader.exists(PROP_CLIFF_A) else null
	var giant_coast_b: PackedScene = load(PROP_CLIFF_B) as PackedScene if ResourceLoader.exists(PROP_CLIFF_B) else null
	var boulder_scene: PackedScene = load(PROP_BOULDER) as PackedScene if ResourceLoader.exists(PROP_BOULDER) else null

	# Frame the outer chasm edges beyond the bridge parapets
	if rock_crag_scene != null:
		var ring_count := 14
		for i in range(ring_count):
			var angle := float(i) * TAU / float(ring_count)
			var north_delta := absf(wrapf(angle - (-PI * 0.5), -PI, PI))
			if north_delta < 0.45:
				continue
			var r := 25.5
			var inst := rock_crag_scene.instantiate() as Node3D
			inst.position = Vector3(cos(angle) * r, -1.2, sin(angle) * r)
			inst.rotation_degrees = Vector3(randf_range(-5.0, 5.0), rad_to_deg(-angle) + 90.0 + randf_range(-18.0, 18.0), randf_range(-6.0, 6.0))
			inst.scale = Vector3(1.2, randf_range(3.6, 6.5), 1.1)
			env_root.add_child(inst)

	if giant_coast_a != null:
		var c1 := giant_coast_a.instantiate() as Node3D
		c1.position = Vector3(-54.0, -6.0, -68.0)
		c1.scale = Vector3(1.2, 4.4, 1.2)
		c1.rotation_degrees.y = 28.0
		env_root.add_child(c1)
	if giant_coast_b != null:
		var c2 := giant_coast_b.instantiate() as Node3D
		c2.position = Vector3(58.0, -6.0, -72.0)
		c2.scale = Vector3(1.25, 4.8, 1.25)
		c2.rotation_degrees.y = -42.0
		env_root.add_child(c2)

	if boulder_scene != null:
		for sp in [
			[Vector3(-12.6, -0.25, -11.8), 1.6, 20.0],
			[Vector3(12.8, -0.25, -11.4), 1.7, 145.0],
			[Vector3(-12.8, -0.25, 11.2), 1.6, -50.0],
			[Vector3(12.6, -0.25, 11.5), 1.5, 78.0],
		]:
			var b := boulder_scene.instantiate() as Node3D
			b.position = sp[0]
			var s: float = sp[1]
			b.scale = Vector3(s, s * 0.8, s)
			b.rotation_degrees.y = sp[2]
			env_root.add_child(b)


func _build_arena_boundary_collider() -> void:
	# Clean rectangular bridge collision bounds matching the gothic stone parapets (X: ±13.8m, Z: ±15.6m)
	var wall_root := StaticBody3D.new()
	wall_root.name = "ArenaBoundary"
	add_child(wall_root)
	var walls := [
		[Vector3(-13.8, 4.0, 0.0), Vector3(1.2, 8.0, 32.0)],
		[Vector3(13.8, 4.0, 0.0), Vector3(1.2, 8.0, 32.0)],
		[Vector3(0.0, 4.0, -15.6), Vector3(29.0, 8.0, 1.2)],
		[Vector3(0.0, 4.0, 15.8), Vector3(29.0, 8.0, 1.2)],
	]
	for w in walls:
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = w[1]
		col.shape = box
		col.position = w[0]
		wall_root.add_child(col)


func _build_sculpted_fire_pits() -> void:
	var fire_root := Node3D.new()
	fire_root.name = "SculptedFirePits"
	add_child(fire_root)

	var pit_scene: PackedScene = load(PROP_FIREPIT) as PackedScene if ResourceLoader.exists(PROP_FIREPIT) else null
	var spots := [
		Vector3(-11.4, 0.0, -10.8),
		Vector3(11.4, 0.0, -10.8),
		Vector3(-11.4, 0.0, 7.6),
		Vector3(11.4, 0.0, 7.6),
	]
	for pos in spots:
		var pit := Node3D.new()
		pit.position = pos
		if ResourceLoader.exists(BRAZIER_SCRIPT):
			pit.set_script(load(BRAZIER_SCRIPT))
		fire_root.add_child(pit)

		if pit_scene != null:
			var mesh_inst := pit_scene.instantiate() as Node3D
			mesh_inst.scale = Vector3(1.45, 1.45, 1.45)
			mesh_inst.rotation_degrees.y = randf_range(0.0, 360.0)
			pit.add_child(mesh_inst)

		var coals := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.50
		cm.bottom_radius = 0.58
		cm.height = 0.12
		coals.mesh = cm
		coals.position = Vector3(0.0, 0.09, 0.0)
		var cmat := StandardMaterial3D.new()
		cmat.albedo_color = Color(0.24, 0.06, 0.02)
		cmat.emission_enabled = true
		cmat.emission = Color(1.0, 0.30, 0.04)
		cmat.emission_energy_multiplier = 2.6
		cmat.roughness = 0.95
		coals.material_override = cmat
		pit.add_child(coals)

		var light := OmniLight3D.new()
		light.name = "FireLight"
		light.position = Vector3(0.0, 1.35, 0.0)
		light.light_color = Color(1.0, 0.50, 0.16)
		light.light_energy = 5.4
		light.omni_range = 19.0
		light.shadow_enabled = true
		pit.add_child(light)
		_fire_lights.append(light)

		var flames := GPUParticles3D.new()
		flames.position = Vector3(0.0, 0.24, 0.0)
		flames.amount = 28
		flames.lifetime = 0.52
		var fmat := ParticleProcessMaterial.new()
		fmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		fmat.emission_sphere_radius = 0.32
		fmat.direction = Vector3(0.10, 1.0, 0.04)
		fmat.spread = 14.0
		fmat.initial_velocity_min = 1.4
		fmat.initial_velocity_max = 2.8
		fmat.gravity = Vector3(0.0, 1.4, 0.0)
		fmat.scale_min = 0.35
		fmat.scale_max = 0.85
		flames.process_material = fmat
		var fmesh := PrismMesh.new()
		fmesh.size = Vector3(0.14, 0.42, 0.14)
		var flm := StandardMaterial3D.new()
		flm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		flm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		flm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		flm.albedo_color = Color(1.0, 0.44, 0.08, 0.34)
		fmesh.material = flm
		flames.draw_pass_1 = fmesh
		pit.add_child(flames)

		var embers := GPUParticles3D.new()
		embers.position = Vector3(0.0, 0.52, 0.0)
		embers.amount = 36
		embers.lifetime = 2.1
		var pmat := ParticleProcessMaterial.new()
		pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pmat.emission_sphere_radius = 0.55
		pmat.direction = Vector3(0.28, 1.0, 0.12)
		pmat.spread = 26.0
		pmat.initial_velocity_min = 1.6
		pmat.initial_velocity_max = 3.8
		pmat.gravity = Vector3(0.0, 0.5, 0.0)
		pmat.scale_min = 0.45
		pmat.scale_max = 1.15
		embers.process_material = pmat
		var emesh := BoxMesh.new()
		emesh.size = Vector3(0.05, 0.05, 0.05)
		var emat := StandardMaterial3D.new()
		emat.albedo_color = Color(1.0, 0.62, 0.20)
		emat.emission_enabled = true
		emat.emission = Color(1.0, 0.42, 0.08)
		emat.emission_energy_multiplier = 4.8
		emesh.material = emat
		embers.draw_pass_1 = emesh
		pit.add_child(embers)


func _build_ground_mist_and_ash() -> void:
	var ash := GPUParticles3D.new()
	ash.name = "WindBlownAsh"
	ash.position = Vector3(0.0, 4.5, 0.0)
	ash.amount = 180
	ash.lifetime = 5.5
	ash.preprocess = 3.0
	ash.visibility_aabb = AABB(Vector3(-26, -6, -26), Vector3(52, 16, 52))

	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(22.0, 5.0, 22.0)
	pmat.direction = Vector3(1.0, -0.18, 0.35)
	pmat.spread = 20.0
	pmat.initial_velocity_min = 1.8
	pmat.initial_velocity_max = 3.6
	pmat.gravity = Vector3(0.0, -0.25, 0.0)
	pmat.scale_min = 0.5
	pmat.scale_max = 1.25
	ash.process_material = pmat

	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.04, 0.02, 0.085)
	var mmat := StandardMaterial3D.new()
	mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mmat.albedo_color = Color(0.80, 0.76, 0.70, 0.55)
	mmat.emission_enabled = true
	mmat.emission = Color(0.95, 0.54, 0.22)
	mmat.emission_energy_multiplier = 0.38
	mesh.material = mmat
	ash.draw_pass_1 = mesh
	add_child(ash)
	_ash_particles = ash

	# Real Godot 4.7 3D Volumetric Ground Fog (smooth wind-drifting 3D fBM wisps that physically
	# scatter the bridge lantern & fire-pit lights — zero flat circles or billboard edges!)
	var fog_vol := FogVolume.new()
	fog_vol.name = "VolumetricGroundMist"
	fog_vol.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	fog_vol.size = Vector3(38.0, 2.15, 40.0)
	fog_vol.position = Vector3(0.0, 0.80, 0.0)
	if ResourceLoader.exists(GROUND_MIST_SHADER):
		var fmat := ShaderMaterial.new()
		fmat.shader = load(GROUND_MIST_SHADER)
		fmat.set_shader_parameter("base_density", 0.28)
		fmat.set_shader_parameter("fog_albedo", Color(0.50, 0.56, 0.64))
		fmat.set_shader_parameter("fog_emission", Color(0.020, 0.024, 0.032))
		fog_vol.material = fmat
		_ground_fog_mat = fmat
	else:
		var fallback := FogMaterial.new()
		fallback.density = 0.08
		fallback.albedo = Color(0.34, 0.39, 0.46)
		fallback.edge_fade = 0.35
		fog_vol.material = fallback
	add_child(fog_vol)


func _start_dread_ambient() -> void:
	if not ResourceLoader.exists(AUDIO_DREAD):
		return
	var stream := load(AUDIO_DREAD) as AudioStream
	if stream == null:
		return
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * float(wav.mix_rate))
	var player_audio := AudioStreamPlayer.new()
	player_audio.name = "DreadAmbientAudio"
	player_audio.stream = stream
	player_audio.volume_db = -14.0
	add_child(player_audio)
	player_audio.play()
