class_name CombatVFX
extends Node

## Grounded Sekiro / Bloodborne dark-fantasy combat VFX:
## forged-iron sparks, cobblestone rubble, billowing dust/ash clouds, matte weathered bone shards,
## dark burgundy blood mist, steel specular weapon glints, and 3D combat SFX with pitch variation.
## Zero neon/arcade colored glow rings or cartoon floor telegraphs.

const SFX_BLADE_CLASH := "res://assets/audio/combat/blade_clash_ring.wav"
const SFX_BONE_ERUPT := "res://assets/audio/combat/bone_earth_eruption.wav"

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
	var host: Node = parent.get_tree().current_scene
	if host == null:
		host = parent.get_tree().root
	host.add_child(player)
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
	var host: Node = parent.get_tree().current_scene
	if host == null:
		host = parent.get_tree().root
	host.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


static func spawn_weapon_glint(parent: Node, world_pos: Vector3) -> void:
	## Crisp Sekiro-style cold-white steel specular catchlight glint (replaces neon red glowsticks!)
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos

	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.98, 0.96, 0.90, 0.95)

	var bars: Array[MeshInstance3D] = []
	for rot_z: float in [0.0, 90.0]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.15 if rot_z == 0.0 else 0.72, 0.028, 0.028)
		mi.mesh = bm
		mi.material_override = mat
		mi.rotation_degrees = Vector3(0.0, randf_range(-20.0, 20.0), rot_z)
		fx.add_child(mi)
		bars.append(mi)

	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.95, 0.86)
	flash.light_energy = 4.2
	flash.omni_range = 4.0
	fx.add_child(flash)

	var tw := fx.create_tween()
	tw.set_parallel(true)
	for b in bars:
		tw.tween_property(b, "scale", Vector3(1.6, 0.15, 0.15), 0.22).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.22)
	tw.tween_property(flash, "light_energy", 0.0, 0.20)
	fx.get_tree().create_timer(0.28, true, false, true).timeout.connect(fx.queue_free)


static func spawn_deflect_sparks(parent: Node, world_pos: Vector3) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos

	# Sharp hot-iron sparks like angle-grinder steel impact
	var particles := _create_spark_emitter(
		42,
		0.42,
		Color(1.0, 0.90, 0.62, 1.0),
		Color(1.0, 0.64, 0.22, 1.0),
		6.2,
		12.5,
		0.036
	)
	fx.add_child(particles)
	particles.emitting = true

	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.84, 0.52)
	flash.light_energy = 5.8
	flash.omni_range = 6.2
	fx.add_child(flash)

	var tw := fx.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	fx.get_tree().create_timer(0.55, true, false, true).timeout.connect(fx.queue_free)


static func spawn_hit_sparks(parent: Node, world_pos: Vector3, _is_heavy_steel: bool = false) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos

	var particles := _create_spark_emitter(24, 0.32, Color(1.0, 0.88, 0.64, 1.0), Color(0.95, 0.62, 0.24, 1.0), 4.0, 8.8, 0.030)
	fx.add_child(particles)
	particles.emitting = true

	var flash := OmniLight3D.new()
	flash.light_color = Color(0.96, 0.86, 0.68)
	flash.light_energy = 2.4
	flash.omni_range = 3.8
	fx.add_child(flash)

	var tw := fx.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.07)
	fx.get_tree().create_timer(0.45, true, false, true).timeout.connect(fx.queue_free)


static func spawn_dodge_dust(parent: Node, world_pos: Vector3) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var particles := GPUParticles3D.new()
	particles.one_shot = true
	particles.explosiveness = 0.9
	particles.amount = 16
	particles.lifetime = 0.50

	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 68.0
	pmat.initial_velocity_min = 1.2
	pmat.initial_velocity_max = 3.2
	pmat.gravity = Vector3(0.0, -2.2, 0.0)
	pmat.scale_min = 0.55
	pmat.scale_max = 1.35
	pmat.color = Color(0.50, 0.48, 0.45, 0.50)
	particles.process_material = pmat

	var mesh := SphereMesh.new()
	mesh.radius = 0.11
	mesh.height = 0.22
	var mmat := StandardMaterial3D.new()
	mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mmat.albedo_color = Color(0.48, 0.46, 0.44, 0.40)
	mmat.roughness = 1.0
	mesh.material = mmat
	particles.draw_pass_1 = mesh

	root.add_child(particles)
	particles.global_position = world_pos + Vector3(0.0, 0.12, 0.0)
	particles.emitting = true
	particles.get_tree().create_timer(0.65, true, false, true).timeout.connect(particles.queue_free)


static func spawn_ground_shockwave(
	parent: Node,
	world_pos: Vector3,
	max_radius: float = 6.5,
	_ring_color: Color = Color(0.58, 0.56, 0.54, 0.24),
	duration: float = 0.42
) -> void:
	## Grounded stone-cracking impact: flying cobblestone rubble chunks + grey dust plume + subtle wind-shear ripple (NO neon donuts!)
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos + Vector3(0.0, 0.12, 0.0)

	# Subtle desaturated ash-wind ripple (unlit low-alpha dust wave, ZERO neon emission)
	var ring_mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.88
	torus.outer_radius = 1.0
	torus.rings = 32
	torus.ring_segments = 8
	ring_mi.mesh = torus
	ring_mi.scale = Vector3(0.45, 0.12, 0.45)

	var rmat := StandardMaterial3D.new()
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.albedo_color = Color(0.62, 0.60, 0.57, 0.26)
	rmat.roughness = 0.95
	ring_mi.material_override = rmat
	fx.add_child(ring_mi)

	# Billowing grey stone-dust cloud spreading across the flagstones
	var dust := GPUParticles3D.new()
	dust.one_shot = true
	dust.explosiveness = 0.92
	dust.amount = 34
	dust.lifetime = 0.65
	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0.0, 0.22, 0.0)
	pmat.spread = 88.0
	pmat.initial_velocity_min = max_radius * 0.75
	pmat.initial_velocity_max = max_radius * 1.35
	pmat.gravity = Vector3(0.0, -4.5, 0.0)
	pmat.damping_min = 3.2
	pmat.damping_max = 5.5
	pmat.scale_min = 0.7
	pmat.scale_max = 1.65
	dust.process_material = pmat
	var dmesh := SphereMesh.new()
	dmesh.radius = 0.18
	dmesh.height = 0.30
	var dmat := StandardMaterial3D.new()
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.albedo_color = Color(0.44, 0.42, 0.40, 0.42)
	dmat.roughness = 1.0
	dmesh.material = dmat
	dust.draw_pass_1 = dmesh
	fx.add_child(dust)
	dust.emitting = true

	# Flying dark cobblestone rubble chunks
	var rubble := GPUParticles3D.new()
	rubble.one_shot = true
	rubble.explosiveness = 0.96
	rubble.amount = 22
	rubble.lifetime = 0.72
	var r_pmat := ParticleProcessMaterial.new()
	r_pmat.direction = Vector3(0.0, 1.0, 0.0)
	r_pmat.spread = 62.0
	r_pmat.initial_velocity_min = 3.8
	r_pmat.initial_velocity_max = 8.4
	r_pmat.gravity = Vector3(0.0, -18.0, 0.0)
	r_pmat.angular_velocity_min = -180.0
	r_pmat.angular_velocity_max = 180.0
	r_pmat.scale_min = 0.5
	r_pmat.scale_max = 1.35
	rubble.process_material = r_pmat
	var rmesh := BoxMesh.new()
	rmesh.size = Vector3(0.11, 0.07, 0.09)
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.28, 0.27, 0.26)
	rock_mat.roughness = 0.92
	rmesh.material = rock_mat
	rubble.draw_pass_1 = rmesh
	fx.add_child(rubble)
	rubble.emitting = true

	var tw := fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring_mi, "scale", Vector3(max_radius, 0.08, max_radius), duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(rmat, "albedo_color:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fx.get_tree().create_timer(duration + 0.5, true, false, true).timeout.connect(fx.queue_free)


static func create_awakening_aura(parent: Node3D) -> Node3D:
	# Kept as clean hidden stub for backward scene compatibility (no glowing blue box aura)
	var aura_root := Node3D.new()
	aura_root.name = "AwakeningAura"
	aura_root.visible = false
	parent.add_child(aura_root)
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
	pmat.direction = Vector3(0.0, 0.55, 0.0)
	pmat.spread = 110.0
	pmat.initial_velocity_min = vel_min
	pmat.initial_velocity_max = vel_max
	pmat.gravity = Vector3(0.0, -15.5, 0.0)
	pmat.damping_min = 1.6
	pmat.damping_max = 3.5
	pmat.scale_min = 0.45
	pmat.scale_max = 1.15
	pmat.color = col_a
	particles.process_material = pmat

	var mesh := BoxMesh.new()
	mesh.size = Vector3(spark_size * 0.35, spark_size * 0.35, spark_size * 3.4)
	var mmat := StandardMaterial3D.new()
	mmat.albedo_color = col_a
	mmat.emission_enabled = true
	mmat.emission = col_b
	mmat.emission_energy_multiplier = 2.4
	mmat.roughness = 0.2
	mesh.material = mmat
	particles.draw_pass_1 = mesh
	return particles


static func spawn_directional_slash_impact(
	parent: Node,
	world_pos: Vector3,
	swing_dir: Vector3,
	_is_vane: bool = false,
	is_crit: bool = false
) -> void:
	## Grounded steel-on-armor slash impact: thin white-silver flash, forged iron sparks & dark dried-crimson blood mist.
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos

	var dir := swing_dir.normalized() if swing_dir.length_squared() > 0.001 else Vector3.RIGHT
	var core_col := Color(1.0, 0.92, 0.72, 0.85) if is_crit else Color(0.92, 0.90, 0.86, 0.72)
	var spark_col := Color(1.0, 0.76, 0.34, 1.0) if is_crit else Color(1.0, 0.82, 0.48, 1.0)

	# Razor-thin 3D steel impact streak aligned with swing vector
	var slash_mi := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(1.55 if is_crit else 0.95, 0.028 if is_crit else 0.020, 0.06)
	slash_mi.mesh = sm
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.albedo_color = core_col
	slash_mi.material_override = smat
	slash_mi.rotation = Vector3(randf_range(-0.32, 0.32), atan2(-dir.x, -dir.z) + PI * 0.5, randf_range(-0.42, 0.42))
	fx.add_child(slash_mi)

	# Directional sharp hot-iron sparks spraying along blade path
	var sparks := GPUParticles3D.new()
	sparks.one_shot = true
	sparks.explosiveness = 0.96
	sparks.amount = 46 if is_crit else 26
	sparks.lifetime = 0.38 if is_crit else 0.28
	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(dir.x, 0.22, dir.z).normalized()
	pmat.spread = 42.0 if not is_crit else 64.0
	pmat.initial_velocity_min = 6.2 if is_crit else 4.6
	pmat.initial_velocity_max = 14.2 if is_crit else 9.8
	pmat.gravity = Vector3(0.0, -16.0, 0.0)
	pmat.damping_min = 1.6
	pmat.damping_max = 3.2
	pmat.scale_min = 0.55
	pmat.scale_max = 1.25 if is_crit else 1.0
	sparks.process_material = pmat
	var sp_mesh := BoxMesh.new()
	sp_mesh.size = Vector3(0.016, 0.016, 0.16 if is_crit else 0.12)
	var sp_mat := StandardMaterial3D.new()
	sp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sp_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sp_mat.albedo_color = spark_col
	sp_mesh.material = sp_mat
	sparks.draw_pass_1 = sp_mesh
	fx.add_child(sparks)
	sparks.emitting = true

	# Desaturated dark burgundy blood/dust mist (Bloodborne realism, NOT bright cartoon red!)
	var mist := GPUParticles3D.new()
	mist.one_shot = true
	mist.explosiveness = 0.92
	mist.amount = 14 if is_crit else 8
	mist.lifetime = 0.38
	var m_pmat := ParticleProcessMaterial.new()
	m_pmat.direction = Vector3(dir.x, 0.28, dir.z).normalized()
	m_pmat.spread = 54.0
	m_pmat.initial_velocity_min = 1.6
	m_pmat.initial_velocity_max = 4.2
	m_pmat.gravity = Vector3(0.0, -5.5, 0.0)
	mist.process_material = m_pmat
	var mm := SphereMesh.new()
	mm.radius = 0.09
	mm.height = 0.18
	var mmat := StandardMaterial3D.new()
	mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mmat.albedo_color = Color(0.22, 0.03, 0.03, 0.50)
	mmat.roughness = 0.95
	mm.material = mmat
	mist.draw_pass_1 = mm
	fx.add_child(mist)
	mist.emitting = true

	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.88, 0.68)
	flash.light_energy = 5.4 if is_crit else 2.8
	flash.omni_range = 5.5 if is_crit else 3.8
	fx.add_child(flash)

	var tw := fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(slash_mi, "scale", Vector3(2.0, 0.18, 1.2), 0.11).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(smat, "albedo_color:a", 0.0, 0.11)
	tw.tween_property(flash, "light_energy", 0.0, 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	fx.get_tree().create_timer(0.50, true, false, true).timeout.connect(fx.queue_free)


static func spawn_blade_clash_burst(parent: Node, world_pos: Vector3, heavy_clash: bool = false) -> void:
	## Realistic forged steel-on-steel collision: blinding white-gold sparks + thin glint + subtle air-pressure ripple.
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos

	# Sharp thin steel-white cross glint
	var flare_mat := StandardMaterial3D.new()
	flare_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flare_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flare_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flare_mat.albedo_color = Color(1.0, 0.94, 0.78, 0.92)
	var flare_len := 2.1 if heavy_clash else 1.5
	var flare_nodes: Array[MeshInstance3D] = []
	for ang_z: float in [42.0, -42.0]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(flare_len, 0.032, 0.032)
		mi.mesh = bm
		mi.material_override = flare_mat
		mi.rotation_degrees = Vector3(0.0, randf_range(-20.0, 20.0), ang_z)
		fx.add_child(mi)
		flare_nodes.append(mi)

	# 75 hot white-amber iron sparks erupting radially
	var sparks := _create_spark_emitter(
		80 if heavy_clash else 64,
		0.52,
		Color(1.0, 0.95, 0.76, 1.0),
		Color(1.0, 0.64, 0.18, 1.0),
		7.8,
		16.5,
		0.038
	)
	fx.add_child(sparks)
	sparks.emitting = true

	# Subtle translucent air-pressure shock ripple (pale silver-grey, zero cartoon yellow!)
	var ring_mat := StandardMaterial3D.new()
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.albedo_color = Color(0.84, 0.84, 0.86, 0.34)
	var ring_mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.90
	torus.outer_radius = 1.0
	torus.rings = 28
	torus.ring_segments = 8
	ring_mi.mesh = torus
	ring_mi.scale = Vector3(0.22, 0.22, 0.22)
	ring_mi.rotation_degrees = Vector3(72.0, randf_range(0.0, 180.0), 0.0)
	ring_mi.material_override = ring_mat
	fx.add_child(ring_mi)

	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.88, 0.62)
	flash.light_energy = 9.5 if heavy_clash else 7.2
	flash.omni_range = 8.5
	fx.add_child(flash)

	play_sfx(parent, SFX_BLADE_CLASH, world_pos, 3.0 if heavy_clash else 1.8, 0.92, 1.06)

	var tw := fx.create_tween()
	tw.set_parallel(true)
	for fn in flare_nodes:
		tw.tween_property(fn, "scale", Vector3(2.1, 0.10, 0.10), 0.15).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(flare_mat, "albedo_color:a", 0.0, 0.15)
	var target_r := 3.2 if heavy_clash else 2.4
	tw.tween_property(ring_mi, "scale", Vector3(target_r, target_r, target_r), 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring_mat, "albedo_color:a", 0.0, 0.20)
	tw.tween_property(flash, "light_energy", 0.0, 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	fx.get_tree().create_timer(0.68, true, false, true).timeout.connect(fx.queue_free)


static func spawn_bone_spike_pillar(
	parent: Node,
	ground_pos: Vector3,
	height: float = 2.4,
	tint: Color = Color(0.68, 0.64, 0.56),
	is_stone_rubble: bool = false
) -> void:
	## Matte weathered fossilized bone / dark basalt stone spires bursting out of grey dust (ZERO neon glow!)
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = Vector3(ground_pos.x, ground_pos.y, ground_pos.z)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.31, 0.32) if is_stone_rubble else tint
	mat.roughness = 0.88 if is_stone_rubble else 0.80
	mat.metallic = 0.06
	mat.emission_enabled = false

	var cluster := Node3D.new()
	cluster.position = Vector3(0.0, -height, 0.0)
	fx.add_child(cluster)

	var specs := [
		[Vector3(0.0, height * 0.5, 0.0), Vector3(0.50, height, 0.50), Vector3(0.0, randf_range(0.0, 180.0), 0.0)],
		[Vector3(0.26, height * 0.34, 0.18), Vector3(0.34, height * 0.72, 0.34), Vector3(14.0, 42.0, -18.0)],
		[Vector3(-0.24, height * 0.32, -0.16), Vector3(0.32, height * 0.66, 0.32), Vector3(-16.0, -55.0, 15.0)],
	]
	for sp in specs:
		var mi := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = sp[1]
		mi.mesh = pm
		mi.position = sp[0]
		mi.rotation_degrees = sp[2]
		mi.material_override = mat
		cluster.add_child(mi)

	spawn_dodge_dust(parent, ground_pos)

	var tw := fx.create_tween()
	tw.tween_property(cluster, "position:y", 0.0, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.55)
	tw.tween_property(cluster, "position:y", -height * 1.15, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.finished.connect(fx.queue_free)


static func spawn_ground_fissure_telegraph(
	parent: Node,
	start_pos: Vector3,
	dir: Vector3,
	length: float = 8.5,
	delay: float = 0.55,
	_color: Color = Color(0.42, 0.40, 0.38, 0.60)
) -> void:
	## Grounded cracking cobblestone dust vents & rattling stone pebbles (NO neon orange rectangle!)
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var flat := Vector3(dir.x, 0.0, dir.z).normalized()
	if flat.length_squared() < 0.001:
		flat = Vector3.FORWARD

	for i in range(5):
		var pt := start_pos + flat * (2.0 + float(i) * (length / 5.0))
		pt.y = start_pos.y + 0.06
		var vent := GPUParticles3D.new()
		vent.one_shot = true
		vent.explosiveness = 0.45
		vent.amount = 14
		vent.lifetime = maxf(0.35, delay)
		var pmat := ParticleProcessMaterial.new()
		pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pmat.emission_sphere_radius = 0.35
		pmat.direction = Vector3(0.0, 1.0, 0.0)
		pmat.spread = 32.0
		pmat.initial_velocity_min = 1.6
		pmat.initial_velocity_max = 3.6
		pmat.gravity = Vector3(0.0, -9.0, 0.0)
		pmat.scale_min = 0.45
		pmat.scale_max = 1.1
		vent.process_material = pmat
		var pm := BoxMesh.new()
		pm.size = Vector3(0.07, 0.06, 0.07)
		var rock_mat := StandardMaterial3D.new()
		rock_mat.albedo_color = Color(0.34, 0.32, 0.30)
		rock_mat.roughness = 0.94
		pm.material = rock_mat
		vent.draw_pass_1 = pm
		root.add_child(vent)
		vent.global_position = pt
		vent.emitting = true
		vent.get_tree().create_timer(delay + 0.45, true, false, true).timeout.connect(vent.queue_free)


static func spawn_cross_slash_aftercut(
	parent: Node,
	world_pos: Vector3,
	facing_dir: Vector3,
	_color: Color = Color(0.86, 0.88, 0.92, 0.72)
) -> void:
	## Thin cold-steel silver-white wind-shear X-cuts (Sekiro Ashina Cross feel, zero neon cyan)
	if parent == null or not parent.is_inside_tree():
		return
	var root := parent.get_tree().current_scene
	if root == null:
		return
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = world_pos
	var flat := Vector3(facing_dir.x, 0.0, facing_dir.z).normalized()
	if flat.length_squared() > 0.001:
		fx.rotation.y = atan2(-flat.x, -flat.z)

	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.88, 0.89, 0.92, 0.74)
	var bars: Array[MeshInstance3D] = []
	for rz: float in [36.0, -36.0]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.4, 0.028, 0.04)
		mi.mesh = bm
		mi.material_override = mat
		mi.rotation_degrees = Vector3(0.0, 0.0, rz)
		fx.add_child(mi)
		bars.append(mi)

	var tw := fx.create_tween()
	tw.set_parallel(true)
	for b in bars:
		tw.tween_property(b, "scale", Vector3(1.5, 0.12, 0.2), 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.24)
	tw.finished.connect(fx.queue_free)


static func spawn_meteor_target_ring(
	parent: Node,
	ground_pos: Vector3,
	radius: float = 4.6,
	duration: float = 0.72
) -> Node3D:
	## Grounded swirling dust vortex + darkening drop shadow beneath Varn's plunge (NO bright red MMO target ring!)
	if parent == null or not parent.is_inside_tree():
		return null
	var root := parent.get_tree().current_scene
	if root == null:
		return null
	var fx := Node3D.new()
	root.add_child(fx)
	fx.global_position = Vector3(ground_pos.x, ground_pos.y + 0.06, ground_pos.z)

	# Dark shadow disc gathering on the stones as Varn plunges from overhead
	var shadow_mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius * 0.85
	cm.bottom_radius = radius * 0.85
	cm.height = 0.03
	cm.radial_segments = 32
	shadow_mi.mesh = cm
	shadow_mi.scale = Vector3(0.25, 1.0, 0.25)
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.05, 0.05, 0.06, 0.56)
	smat.roughness = 1.0
	shadow_mi.material_override = smat
	fx.add_child(shadow_mi)

	# Swirling wind-blown dust eddy across the drop zone
	var dust := GPUParticles3D.new()
	dust.amount = 36
	dust.lifetime = maxf(0.4, duration)
	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pmat.emission_ring_radius = radius * 0.75
	pmat.emission_ring_inner_radius = radius * 0.25
	pmat.emission_ring_height = 0.15
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 45.0
	pmat.initial_velocity_min = 1.2
	pmat.initial_velocity_max = 3.0
	pmat.gravity = Vector3(0.0, -1.5, 0.0)
	dust.process_material = pmat
	var dm := SphereMesh.new()
	dm.radius = 0.14
	dm.height = 0.24
	var dmat := StandardMaterial3D.new()
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.albedo_color = Color(0.46, 0.44, 0.42, 0.36)
	dmat.roughness = 1.0
	dm.material = dmat
	dust.draw_pass_1 = dm
	fx.add_child(dust)

	var tw := fx.create_tween()
	tw.set_parallel(true)
	tw.tween_property(shadow_mi, "scale", Vector3(1.0, 1.0, 1.0), maxf(0.15, duration)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(smat, "albedo_color:a", 0.0, 0.20).set_delay(duration)
	fx.get_tree().create_timer(duration + 0.35, true, false, true).timeout.connect(fx.queue_free)
	return fx
