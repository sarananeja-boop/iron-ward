class_name CombatVFX
extends Node

## Spawns grounded Sekiro/Bloodborne combat VFX (metallic deflect sparks, hit sparks,
## quickstep stone dust, brief impact light flashes) and plays 3D combat SFX with pitch jitter.

static var _audio_cache: Dictionary = {}


static func play_sfx(parent: Node, wav_path: String, world_pos: Vector3, volume_db: float = -2.0, pitch_min: float = 0.92, pitch_max: float = 1.08) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var stream: AudioStream = _audio_cache.get(wav_path, null)
	if stream == null and ResourceLoader.exists(wav_path):
		stream = load(wav_path) as AudioStream
		_audio_cache[wav_path] = stream
	if stream == null:
		return

	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = randf_range(pitch_min, pitch_max)
	player.max_distance = 45.0
	player.unit_size = 12.0
	parent.get_tree().current_scene.add_child(player)
	player.global_position = world_pos
	player.finished.connect(player.queue_free)
	player.play()


static func play_sfx_2d(parent: Node, wav_path: String, volume_db: float = 0.0, pitch_min: float = 0.90, pitch_max: float = 1.12) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var stream: AudioStream = _audio_cache.get(wav_path, null)
	if stream == null and ResourceLoader.exists(wav_path):
		stream = load(wav_path) as AudioStream
		_audio_cache[wav_path] = stream
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = randf_range(pitch_min, pitch_max)
	parent.get_tree().current_scene.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


static func spawn_deflect_sparks(parent: Node, world_pos: Vector3) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos

	# Explosive golden metallic spark shower
	var particles := _create_spark_emitter(
		38,
		0.42,
		Color(1.0, 0.84, 0.36, 1.0),
		Color(1.0, 0.58, 0.14, 1.0),
		5.5,
		11.5,
		0.055
	)
	fx.add_child(particles)
	particles.emitting = true

	# Brief warm amber impact flash
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.78, 0.35)
	flash.light_energy = 7.5
	flash.omni_range = 7.5
	fx.add_child(flash)

	var tw := fx.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.11).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	fx.get_tree().create_timer(0.6).timeout.connect(fx.queue_free)


static func spawn_hit_sparks(parent: Node, world_pos: Vector3, is_alien: bool = false) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos

	var core_col := Color(0.68, 0.88, 0.96, 1.0) if is_alien else Color(0.95, 0.32, 0.22, 1.0)
	var edge_col := Color(0.32, 0.58, 0.74, 1.0) if is_alien else Color(1.0, 0.72, 0.35, 1.0)
	var particles := _create_spark_emitter(26, 0.34, core_col, edge_col, 3.8, 8.5, 0.048)
	fx.add_child(particles)
	particles.emitting = true

	var flash := OmniLight3D.new()
	flash.light_color = core_col
	flash.light_energy = 3.2
	flash.omni_range = 4.5
	fx.add_child(flash)

	var tw := fx.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.08)
	fx.get_tree().create_timer(0.5).timeout.connect(fx.queue_free)


static func spawn_dodge_dust(parent: Node, world_pos: Vector3) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	var particles := GPUParticles3D.new()
	particles.one_shot = true
	particles.explosiveness = 0.9
	particles.amount = 14
	particles.lifetime = 0.45

	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 65.0
	pmat.initial_velocity_min = 1.2
	pmat.initial_velocity_max = 3.0
	pmat.gravity = Vector3(0.0, -2.0, 0.0)
	pmat.scale_min = 0.5
	pmat.scale_max = 1.2
	pmat.color = Color(0.55, 0.54, 0.52, 0.55)
	particles.process_material = pmat

	var mesh := SphereMesh.new()
	mesh.radius = 0.1
	mesh.height = 0.2
	var mmat := StandardMaterial3D.new()
	mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mmat.albedo_color = Color(0.55, 0.53, 0.5, 0.45)
	mmat.roughness = 1.0
	mesh.material = mmat
	particles.draw_pass_1 = mesh

	root.add_child(particles)
	particles.global_position = world_pos + Vector3(0.0, 0.12, 0.0)
	particles.emitting = true
	particles.get_tree().create_timer(0.6).timeout.connect(particles.queue_free)


static func spawn_ground_shockwave(
	parent: Node,
	world_pos: Vector3,
	max_radius: float = 6.5,
	ring_color: Color = Color(0.95, 0.56, 0.24, 0.72),
	duration: float = 0.42
) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos + Vector3(0.0, 0.14, 0.0)

	# Expanding ground torus shock-ring (clear jumpable visual cue)
	var ring_mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.82
	torus.outer_radius = 1.0
	torus.rings = 32
	torus.ring_segments = 12
	ring_mi.mesh = torus
	ring_mi.scale = Vector3(0.4, 0.28, 0.4)

	var rmat := StandardMaterial3D.new()
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.albedo_color = ring_color
	rmat.emission_enabled = true
	rmat.emission = Color(ring_color.r, ring_color.g, ring_color.b)
	rmat.emission_energy_multiplier = 2.6
	rmat.roughness = 0.3
	ring_mi.material_override = rmat
	fx.add_child(ring_mi)

	# Dust burst along the ground
	var dust := GPUParticles3D.new()
	dust.one_shot = true
	dust.explosiveness = 0.92
	dust.amount = 28
	dust.lifetime = 0.55
	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0.0, 0.25, 0.0)
	pmat.spread = 88.0
	pmat.initial_velocity_min = max_radius * 0.8
	pmat.initial_velocity_max = max_radius * 1.4
	pmat.gravity = Vector3(0.0, -5.0, 0.0)
	pmat.damping_min = 3.0
	pmat.damping_max = 5.0
	pmat.scale_min = 0.6
	pmat.scale_max = 1.5
	dust.process_material = pmat
	var dmesh := BoxMesh.new()
	dmesh.size = Vector3(0.14, 0.08, 0.14)
	var dmat := StandardMaterial3D.new()
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.albedo_color = Color(0.52, 0.48, 0.44, 0.58)
	dmat.roughness = 1.0
	dmesh.material = dmat
	dust.draw_pass_1 = dmesh
	fx.add_child(dust)
	dust.emitting = true

	var tw := fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring_mi, "scale", Vector3(max_radius, 0.18, max_radius), duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(rmat, "albedo_color:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(rmat, "emission_energy_multiplier", 0.0, duration)
	fx.get_tree().create_timer(duration + 0.3).timeout.connect(fx.queue_free)


static func create_awakening_aura(parent: Node3D) -> Node3D:
	var aura_root := Node3D.new()
	aura_root.name = "AwakeningAura"
	aura_root.visible = false
	parent.add_child(aura_root)

	var light := OmniLight3D.new()
	light.position = Vector3(0.0, 1.15, 0.0)
	light.light_color = Color(0.45, 0.86, 1.0)
	light.light_energy = 2.4
	light.omni_range = 5.5
	aura_root.add_child(light)

	var particles := GPUParticles3D.new()
	particles.name = "AuraParticles"
	particles.position = Vector3(0.0, 0.9, 0.0)
	particles.amount = 36
	particles.lifetime = 0.9
	particles.emitting = false
	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(0.35, 0.75, 0.35)
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 28.0
	pmat.initial_velocity_min = 0.8
	pmat.initial_velocity_max = 2.0
	pmat.gravity = Vector3(0.0, 0.6, 0.0)
	pmat.scale_min = 0.5
	pmat.scale_max = 1.2
	particles.process_material = pmat
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.035, 0.10, 0.035)
	var mmat := StandardMaterial3D.new()
	mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mmat.albedo_color = Color(0.55, 0.88, 1.0, 0.75)
	mmat.emission_enabled = true
	mmat.emission = Color(0.38, 0.82, 1.0)
	mmat.emission_energy_multiplier = 3.2
	mesh.material = mmat
	particles.draw_pass_1 = mesh
	aura_root.add_child(particles)
	return aura_root


static func _create_spark_emitter(
	amount: int,
	lifetime: float,
	col_a: Color,
	col_b: Color,
	vel_min: float,
	vel_max: float,
	spark_size: float
) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.one_shot = true
	particles.explosiveness = 0.95
	particles.amount = amount
	particles.lifetime = lifetime

	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0.0, 0.6, 0.0)
	pmat.spread = 115.0
	pmat.initial_velocity_min = vel_min
	pmat.initial_velocity_max = vel_max
	pmat.gravity = Vector3(0.0, -14.0, 0.0)
	pmat.damping_min = 1.5
	pmat.damping_max = 3.5
	pmat.scale_min = 0.5
	pmat.scale_max = 1.3
	pmat.color = col_a
	particles.process_material = pmat

	var mesh := BoxMesh.new()
	mesh.size = Vector3(spark_size * 0.45, spark_size * 0.45, spark_size * 2.8)
	var mmat := StandardMaterial3D.new()
	mmat.albedo_color = col_a
	mmat.emission_enabled = true
	mmat.emission = col_b
	mmat.emission_energy_multiplier = 3.2
	mmat.roughness = 0.2
	mesh.material = mmat
	particles.draw_pass_1 = mesh
	return particles
