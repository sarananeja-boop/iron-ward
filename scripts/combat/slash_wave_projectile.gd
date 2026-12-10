class_name SlashWaveProjectile
extends Area3D

## Grounded smoky silver-ash compressed air/wind-shear crescent projectile
## (Sekiro Dragon Flash / Bloodborne wind-shear feel — zero neon cartoon colors).

var attacker: Node3D = null
var velocity_vec: Vector3 = Vector3.FORWARD * 15.0
var max_range: float = 16.0
var hit_data: CombatHit = null
var wave_color: Color = Color(0.76, 0.78, 0.82, 0.44)
var tilt_roll_deg: float = 0.0

var _traveled: float = 0.0
var _hit_targets: Array[Node] = []
var _shattered: bool = false
var _mesh_root: Node3D = null


static func spawn(
	parent: Node,
	origin: Vector3,
	direction: Vector3,
	speed: float,
	range_m: float,
	hit: CombatHit,
	color: Color,
	target_hurtbox_mask: int,
	arc_width: float = 2.6,
	roll_deg: float = 0.0
) -> SlashWaveProjectile:
	if parent == null or not parent.is_inside_tree():
		return null
	var proj := SlashWaveProjectile.new()
	proj.attacker = hit.attacker
	var flat_dir := Vector3(direction.x, 0.0, direction.z)
	if flat_dir.length_squared() < 0.0001:
		flat_dir = Vector3.FORWARD
	else:
		flat_dir = flat_dir.normalized()
	proj.velocity_vec = flat_dir * speed
	proj.max_range = range_m
	proj.hit_data = hit
	proj.wave_color = color
	proj.tilt_roll_deg = roll_deg
	proj.collision_layer = 0
	proj.collision_mask = target_hurtbox_mask | 1
	proj.monitoring = true
	proj.monitorable = false

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(arc_width, 1.35, 0.85)
	col.shape = box
	proj.add_child(col)

	proj._build_visuals(arc_width)

	var yaw := atan2(-flat_dir.x, -flat_dir.z)
	proj.position = origin
	proj.rotation = Vector3(0.0, yaw, deg_to_rad(roll_deg))

	var scene_root := parent.get_tree().current_scene
	if scene_root == null:
		scene_root = parent.get_tree().root
	scene_root.call_deferred("add_child", proj)
	return proj


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func _build_visuals(arc_width: float) -> void:
	_mesh_root = Node3D.new()
	add_child(_mesh_root)

	# Razor-thin curved compressed-air / ash-shear crescent
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 18
	var radius := arc_width * 0.56
	var half_span := deg_to_rad(58.0)
	for i in range(segs):
		var u0 := float(i) / float(segs)
		var u1 := float(i + 1) / float(segs)
		var a0 := lerpf(-half_span, half_span, u0)
		var a1 := lerpf(-half_span, half_span, u1)
		var taper0 := sin(u0 * PI)
		var taper1 := sin(u1 * PI)
		var thick0 := 0.06 + 0.24 * taper0
		var thick1 := 0.06 + 0.24 * taper1

		var out0 := Vector3(sin(a0) * radius, 0.0, -cos(a0) * radius * 0.52)
		var in0 := Vector3(sin(a0) * (radius - thick0), 0.0, -cos(a0) * (radius - thick0) * 0.52 + 0.22 * taper0)
		var out1 := Vector3(sin(a1) * radius, 0.0, -cos(a1) * radius * 0.52)
		var in1 := Vector3(sin(a1) * (radius - thick1), 0.0, -cos(a1) * (radius - thick1) * 0.52 + 0.22 * taper1)

		st.add_vertex(in0); st.add_vertex(out0); st.add_vertex(out1)
		st.add_vertex(in0); st.add_vertex(out1); st.add_vertex(in1)
	st.generate_normals()

	var arc_mi := MeshInstance3D.new()
	arc_mi.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(wave_color.r, wave_color.g, wave_color.b, clampf(wave_color.a, 0.28, 0.52))
	arc_mi.material_override = mat
	_mesh_root.add_child(arc_mi)

	# Crisp thin steel-white leading wind-cut edge
	var core_mi := MeshInstance3D.new()
	core_mi.mesh = arc_mi.mesh
	core_mi.scale = Vector3(1.02, 1.0, 0.35)
	core_mi.position = Vector3(0.0, 0.015, -0.04)
	var core_mat := StandardMaterial3D.new()
	core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	core_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core_mat.albedo_color = Color(0.86, 0.86, 0.88, 0.45)
	core_mi.material_override = core_mat
	_mesh_root.add_child(core_mi)

	# Drifting ash / dust shear motes trailing behind the air blade
	var ash := GPUParticles3D.new()
	ash.amount = 20
	ash.lifetime = 0.26
	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(arc_width * 0.44, 0.10, 0.14)
	pmat.direction = Vector3(0.0, 0.12, 1.0)
	pmat.spread = 24.0
	pmat.initial_velocity_min = 1.8
	pmat.initial_velocity_max = 4.2
	pmat.gravity = Vector3(0.0, -1.5, 0.0)
	pmat.scale_min = 0.45
	pmat.scale_max = 1.0
	ash.process_material = pmat
	var pm := BoxMesh.new()
	pm.size = Vector3(0.035, 0.025, 0.12)
	var pm_mat := StandardMaterial3D.new()
	pm_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm_mat.albedo_color = Color(0.62, 0.60, 0.58, 0.48)
	pm_mat.roughness = 0.95
	pm.material = pm_mat
	ash.draw_pass_1 = pm
	_mesh_root.add_child(ash)


func _physics_process(delta: float) -> void:
	if _shattered:
		return
	var step := velocity_vec * delta
	global_position += step
	_traveled += step.length()
	for area in get_overlapping_areas():
		_try_hit_area(area)
	if _traveled >= max_range:
		queue_free()


func _on_area_entered(area: Area3D) -> void:
	_try_hit_area(area)


func _on_body_entered(body: Node3D) -> void:
	if _shattered or body == attacker:
		return
	if body is StaticBody3D and body.name != "Floor":
		CombatVFX.spawn_dodge_dust(self, global_position)
		_shattered = true
		queue_free()


func _try_hit_area(area: Area3D) -> void:
	if _shattered or hit_data == null:
		return
	if area is Hurtbox3D:
		var hb := area as Hurtbox3D
		if hb.owner_node == attacker or hb.owner_node in _hit_targets:
			return
		_hit_targets.append(hb.owner_node)
		var copy := CombatHit.new()
		copy.damage = hit_data.damage
		copy.posture_damage = hit_data.posture_damage
		copy.knockback = hit_data.knockback
		copy.hit_stop = hit_data.hit_stop
		copy.is_alien_energy = hit_data.is_alien_energy
		copy.is_vane_stance = hit_data.is_vane_stance
		copy.is_heavy = hit_data.is_heavy
		copy.is_weapon_art = hit_data.is_weapon_art
		copy.is_projectile = true
		copy.poise_break_mult = hit_data.poise_break_mult
		copy.attacker = attacker
		copy.hit_position = global_position
		copy.swing_dir = velocity_vec.normalized()
		copy.source_projectile = self
		hb.receive_hit(copy)
		if not _shattered:
			CombatVFX.spawn_directional_slash_impact(self, global_position, copy.swing_dir, false, false)
			_shattered = true
			queue_free()


func shatter_on_deflect() -> void:
	if _shattered:
		return
	_shattered = true
	CombatVFX.spawn_blade_clash_burst(self, global_position, false)
	queue_free()
