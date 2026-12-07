extends CharacterBody3D

signal stamina_changed(current: float, max_val: float)
signal awakening_changed(current: float, max_val: float, is_active: bool)
signal stance_changed(is_alien: bool)
signal combat_banner(text: String, color: Color)
signal lock_on_changed(target: Node3D)

@export var stats: PlayerStats
@export var mouse_sensitivity: float = 0.0028
@export var min_pitch_deg: float = -40.0
@export var max_pitch_deg: float = 35.0

@onready var visuals: Node3D = $Visuals
@onready var body_mesh: MeshInstance3D = $Visuals/BodyMesh
@onready var weapon_pivot: Node3D = $Visuals/WeaponPivot
@onready var blade_mesh: MeshInstance3D = $Visuals/WeaponPivot/BladeMesh
@onready var hitbox: Hitbox3D = $Visuals/WeaponPivot/Hitbox3D
@onready var hurtbox: Hurtbox3D = $Hurtbox3D
@onready var health_comp: HealthComponent = $HealthComponent
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var stamina: float = 100.0
var stamina_regen_timer: float = 0.0

# Stance & Awakening
var is_alien_stance: bool = false
var awakening: float = 0.0
var is_awakened: bool = false
var awakening_timer: float = 0.0

# Dodge / Attack / Guard state
var is_dead: bool = false
var is_dodging: bool = false
var is_invulnerable: bool = false
var dodge_timer: float = 0.0
var dodge_cooldown_timer: float = 0.0
var dodge_direction: Vector3 = Vector3.ZERO

var is_attacking: bool = false
var can_dodge_cancel: bool = false
var combo_step: int = 0
var combo_reset_timer: float = 0.0
var attack_queued: bool = false
var attack_lunge_vel: Vector3 = Vector3.ZERO

var is_guarding: bool = false
var guard_press_time: float = -10.0

# Lock-on & Camera Shake
var locked_target: Node3D = null
var shake_intensity: float = 0.0
var _weapon_tween: Tween = null
var _base_cam_offset: Vector3 = Vector3.ZERO

var _base_mat: StandardMaterial3D
var _alien_mat: StandardMaterial3D
var _dodge_mat: StandardMaterial3D
var _steel_blade_mat: StandardMaterial3D
var _alien_blade_mat: StandardMaterial3D
var _deflect_blade_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("player")
	if stats == null:
		stats = PlayerStats.new()

	health_comp.max_health = stats.max_health
	health_comp.max_posture = stats.max_posture
	health_comp.reset()
	stamina = stats.max_stamina

	_ensure_input_actions()
	_setup_materials()
	_base_cam_offset = camera.position

	hurtbox.owner_node = self
	hurtbox.hit_received.connect(_on_hit_received)
	hitbox.hit_landed.connect(_on_hit_landed)
	health_comp.died.connect(_on_died)
	health_comp.posture_broken.connect(_on_posture_broken)

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	stamina_changed.emit(stamina, stats.max_stamina)
	awakening_changed.emit(awakening, 100.0, is_awakened)
	stance_changed.emit(is_alien_stance)


func _ensure_input_actions() -> void:
	var key_bindings := {
		"move_forward": KEY_W,
		"move_back": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D,
		"dodge": KEY_SPACE,
		"sprint": KEY_SHIFT,
		"toggle_stance": KEY_Q,
		"awakening": KEY_R,
		"heal": KEY_F,
		"lock_on": KEY_TAB,
	}
	for action_name: String in key_bindings:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
			var ev := InputEventKey.new()
			ev.physical_keycode = key_bindings[action_name]
			InputMap.action_add_event(action_name, ev)

	var mouse_bindings := {
		"attack_light": MOUSE_BUTTON_LEFT,
		"guard": MOUSE_BUTTON_RIGHT,
	}
	for action_name: String in mouse_bindings:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
			var ev := InputEventMouseButton.new()
			ev.button_index = mouse_bindings[action_name]
			InputMap.action_add_event(action_name, ev)


func _setup_materials() -> void:
	_base_mat = StandardMaterial3D.new()
	_base_mat.albedo_color = Color(0.15, 0.16, 0.19)
	_base_mat.metallic = 0.35
	_base_mat.roughness = 0.5

	_alien_mat = StandardMaterial3D.new()
	_alien_mat.albedo_color = Color(0.15, 0.22, 0.28)
	_alien_mat.emission_enabled = true
	_alien_mat.emission = Color(0.32, 0.78, 0.96)
	_alien_mat.emission_energy_multiplier = 0.85

	_dodge_mat = StandardMaterial3D.new()
	_dodge_mat.albedo_color = Color(0.35, 0.85, 1.0)
	_dodge_mat.emission_enabled = true
	_dodge_mat.emission = Color(0.45, 0.92, 1.0)
	_dodge_mat.emission_energy_multiplier = 2.4

	_steel_blade_mat = StandardMaterial3D.new()
	_steel_blade_mat.albedo_color = Color(0.72, 0.75, 0.8)
	_steel_blade_mat.metallic = 0.9
	_steel_blade_mat.roughness = 0.25

	_alien_blade_mat = StandardMaterial3D.new()
	_alien_blade_mat.albedo_color = Color(0.45, 0.88, 1.0)
	_alien_blade_mat.metallic = 0.6
	_alien_blade_mat.roughness = 0.2
	_alien_blade_mat.emission_enabled = true
	_alien_blade_mat.emission = Color(0.32, 0.82, 1.0)
	_alien_blade_mat.emission_energy_multiplier = 2.6

	_deflect_blade_mat = StandardMaterial3D.new()
	_deflect_blade_mat.albedo_color = Color(1.0, 0.88, 0.45)
	_deflect_blade_mat.emission_enabled = true
	_deflect_blade_mat.emission = Color(1.0, 0.82, 0.3)
	_deflect_blade_mat.emission_energy_multiplier = 4.0

	_apply_stance_visuals()


func _apply_stance_visuals() -> void:
	if body_mesh and not is_dodging:
		body_mesh.material_override = _alien_mat if (is_alien_stance or is_awakened) else _base_mat
	if blade_mesh:
		blade_mesh.material_override = _alien_blade_mat if (is_alien_stance or is_awakened) else _steel_blade_mat
		blade_mesh.scale = Vector3(1.15, 1.28, 1.15) if is_alien_stance else Vector3.ONE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if locked_target == null:
			camera_pivot.rotate_y(-event.relative.x * mouse_sensitivity)
			spring_arm.rotate_x(-event.relative.y * mouse_sensitivity)
			spring_arm.rotation.x = clampf(
				spring_arm.rotation.x,
				deg_to_rad(min_pitch_deg),
				deg_to_rad(max_pitch_deg)
			)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.set_mouse_mode(
			Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		)
	elif event is InputEventMouseButton and event.pressed and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(delta: float) -> void:
	_update_camera_shake(delta)
	if is_dead:
		velocity.x = lerpf(velocity.x, 0.0, 8.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 8.0 * delta)
		_apply_gravity(delta)
		move_and_slide()
		return

	_update_timers(delta)
	_update_lock_on(delta)
	_handle_combat_inputs()
	_apply_gravity(delta)

	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var cam_basis := camera_pivot.global_transform.basis
	var move_dir := (cam_basis * Vector3(input_vec.x, 0.0, input_vec.y))
	move_dir.y = 0.0
	if move_dir.length() > 0.001:
		move_dir = move_dir.normalized()

	if Input.is_action_just_pressed("dodge") and _can_dodge():
		_start_dodge(move_dir)

	var speed_mult := 1.25 if is_awakened else 1.0
	if is_dodging:
		velocity.x = dodge_direction.x * stats.dodge_speed * speed_mult
		velocity.z = dodge_direction.z * stats.dodge_speed * speed_mult
	elif is_attacking:
		velocity.x = lerpf(velocity.x, attack_lunge_vel.x, 12.0 * delta)
		velocity.z = lerpf(velocity.z, attack_lunge_vel.z, 12.0 * delta)
		attack_lunge_vel = attack_lunge_vel.lerp(Vector3.ZERO, 9.0 * delta)
	else:
		var is_sprinting := Input.is_action_pressed("sprint") and move_dir.length() > 0.1 and stamina > 5.0 and not is_guarding
		var target_speed := stats.sprint_speed if is_sprinting else stats.move_speed
		if is_guarding:
			target_speed *= 0.45
		target_speed *= speed_mult
		if is_sprinting:
			_spend_stamina(12.0 * delta)

		velocity.x = lerpf(velocity.x, move_dir.x * target_speed, stats.acceleration * delta)
		velocity.z = lerpf(velocity.z, move_dir.z * target_speed, stats.acceleration * delta)

		if locked_target != null:
			var to_target := locked_target.global_position - global_position
			to_target.y = 0.0
			if to_target.length() > 0.1:
				var face_angle := atan2(-to_target.x, -to_target.z)
				visuals.rotation.y = lerp_angle(visuals.rotation.y, face_angle, stats.rotation_speed * delta)
		elif move_dir.length() > 0.1:
			var target_angle := atan2(-move_dir.x, -move_dir.z)
			visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, stats.rotation_speed * delta)

	move_and_slide()


func _handle_combat_inputs() -> void:
	if Input.is_action_just_pressed("lock_on"):
		_toggle_lock_on()

	if Input.is_action_just_pressed("toggle_stance") and not is_attacking:
		is_alien_stance = not is_alien_stance
		_apply_stance_visuals()
		stance_changed.emit(is_alien_stance)
		combat_banner.emit(
			"ALIEN BIO-ENERGY STANCE" if is_alien_stance else "HUMAN KINETIC STANCE",
			Color(0.35, 0.88, 1.0) if is_alien_stance else Color(0.88, 0.88, 0.92)
		)

	if Input.is_action_just_pressed("awakening") and awakening >= 100.0 and not is_awakened:
		_trigger_awakening()

	if Input.is_action_just_pressed("heal") and not is_attacking and not is_dodging:
		if health_comp.use_injector():
			combat_banner.emit("INJECTOR USED", Color(0.4, 0.95, 0.55))

	# Sekiro Guard / Deflect
	if Input.is_action_just_pressed("guard") and not is_dodging and not is_attacking:
		is_guarding = true
		guard_press_time = Time.get_ticks_msec() / 1000.0
		_set_guard_pose(true)
	elif Input.is_action_just_released("guard") and is_guarding:
		is_guarding = false
		_set_guard_pose(false)

	# 3-Hit Melee Combo
	if Input.is_action_just_pressed("attack_light") and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if is_guarding:
			is_guarding = false
			_set_guard_pose(false)
		if is_attacking:
			attack_queued = true
		elif not is_dodging:
			_start_melee_attack()


func _start_melee_attack() -> void:
	var cost := stats.alien_stamina_cost if is_alien_stance else stats.human_stamina_cost
	if stamina < cost:
		return
	_spend_stamina(cost)

	is_attacking = true
	can_dodge_cancel = false
	attack_queued = false
	combo_step = (combo_step % 3) + 1
	combo_reset_timer = 1.15

	# Snap facing toward locked target
	if locked_target != null:
		var to_target := locked_target.global_position - global_position
		to_target.y = 0.0
		if to_target.length() > 0.1:
			visuals.rotation.y = atan2(-to_target.x, -to_target.z)

	var forward := -visuals.global_transform.basis.z.normalized()
	attack_lunge_vel = forward * (6.5 if combo_step == 3 else 4.2)

	var hit := CombatHit.new()
	var dmg := stats.alien_damage if is_alien_stance else stats.human_damage
	var post := stats.alien_posture_damage if is_alien_stance else stats.human_posture_damage
	if combo_step == 3:
		dmg *= 1.45
		post *= 1.5
	if is_awakened:
		dmg *= 1.4
		post *= 1.3
	hit.damage = dmg
	hit.posture_damage = post
	hit.knockback = 5.5 if combo_step == 3 else 2.5
	hit.hit_stop = 0.065 if combo_step == 3 else 0.045
	hit.is_alien_energy = is_alien_stance or is_awakened
	hit.attacker = self

	var speed_scale := 1.25 if is_awakened else 1.0
	var windup := (0.14 if is_alien_stance else 0.09) / speed_scale
	var swing := (0.17 if is_alien_stance else 0.12) / speed_scale
	var recovery := (0.22 if is_alien_stance else 0.15) / speed_scale

	if _weapon_tween and _weapon_tween.is_valid():
		_weapon_tween.kill()

	var start_rot: Vector3
	var end_rot: Vector3
	match combo_step:
		1:
			start_rot = Vector3(deg_to_rad(-15), deg_to_rad(-85), deg_to_rad(-40))
			end_rot = Vector3(deg_to_rad(-10), deg_to_rad(95), deg_to_rad(35))
		2:
			start_rot = Vector3(deg_to_rad(-10), deg_to_rad(95), deg_to_rad(35))
			end_rot = Vector3(deg_to_rad(-20), deg_to_rad(-95), deg_to_rad(-45))
		_:
			start_rot = Vector3(deg_to_rad(85), deg_to_rad(10), deg_to_rad(0))
			end_rot = Vector3(deg_to_rad(-95), deg_to_rad(-15), deg_to_rad(0))

	_weapon_tween = create_tween()
	_weapon_tween.tween_property(weapon_pivot, "rotation", start_rot, windup).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_weapon_tween.tween_callback(func() -> void: hitbox.activate(hit))
	_weapon_tween.tween_property(weapon_pivot, "rotation", end_rot, swing).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_weapon_tween.tween_callback(func() -> void:
		hitbox.deactivate()
		can_dodge_cancel = true
	)
	_weapon_tween.tween_property(weapon_pivot, "rotation", Vector3.ZERO, recovery).set_trans(Tween.TRANS_SINE)
	_weapon_tween.tween_callback(_on_attack_finished)


func _on_attack_finished() -> void:
	is_attacking = false
	can_dodge_cancel = false
	if attack_queued and not is_dead and not is_dodging:
		attack_queued = false
		_start_melee_attack()


func _set_guard_pose(active: bool) -> void:
	if _weapon_tween and _weapon_tween.is_valid():
		_weapon_tween.kill()
	_weapon_tween = create_tween()
	var target_rot := Vector3(deg_to_rad(-35), deg_to_rad(55), deg_to_rad(65)) if active else Vector3.ZERO
	_weapon_tween.tween_property(weapon_pivot, "rotation", target_rot, 0.08)


func _on_hit_landed(_hurtbox: Hurtbox3D, hit: CombatHit) -> void:
	health_comp.siphon_heal(stats.siphon_per_hit)
	_add_awakening(stats.awakening_per_hit)
	add_camera_shake(0.18 if combo_step == 3 else 0.1)
	_apply_hit_stop(hit.hit_stop)


func _on_hit_received(hit: CombatHit) -> void:
	if is_dead or is_invulnerable:
		return

	if is_guarding:
		var now := Time.get_ticks_msec() / 1000.0
		var is_perfect_deflect := (now - guard_press_time) <= stats.deflect_window
		if is_perfect_deflect:
			# Sekiro Perfect Deflect: 0 HP damage, huge posture damage back to enemy
			_add_awakening(stats.awakening_per_deflect)
			add_camera_shake(0.24)
			_apply_hit_stop(0.075)
			combat_banner.emit("DEFLECT!", Color(1.0, 0.85, 0.3))
			_flash_deflect_blade()
			if hit.attacker and hit.attacker.has_method("on_attack_deflected"):
				hit.attacker.on_attack_deflected(stats.deflect_posture_reflect)
			return
		else:
			# Normal Guard: reduced damage, posture buildup
			_spend_stamina(18.0)
			health_comp.apply_damage(hit.damage * 0.28, hit.posture_damage * 0.6)
			add_camera_shake(0.12)
			return

	# Clean unblocked hit
	is_attacking = false
	hitbox.deactivate()
	health_comp.apply_damage(hit.damage, hit.posture_damage)
	add_camera_shake(0.28)
	_apply_hit_stop(0.05)


func _flash_deflect_blade() -> void:
	if blade_mesh == null:
		return
	blade_mesh.material_override = _deflect_blade_mat
	get_tree().create_timer(0.18).timeout.connect(_apply_stance_visuals)


func _on_posture_broken() -> void:
	is_guarding = false
	_set_guard_pose(false)
	combat_banner.emit("POSTURE BROKEN!", Color(1.0, 0.35, 0.3))


func _on_died() -> void:
	is_dead = true
	is_attacking = false
	is_guarding = false
	hitbox.deactivate()
	combat_banner.emit("YOU DIED — Press [Enter] to Retry", Color(0.95, 0.22, 0.25))


func _trigger_awakening() -> void:
	is_awakened = true
	awakening_timer = stats.awakening_duration
	awakening = 100.0
	_apply_stance_visuals()
	add_camera_shake(0.32)
	combat_banner.emit("AWAKENING SURGE!", Color(0.35, 0.9, 1.0))
	awakening_changed.emit(awakening, 100.0, true)


func _add_awakening(amount: float) -> void:
	if is_awakened:
		return
	awakening = minf(100.0, awakening + amount)
	awakening_changed.emit(awakening, 100.0, false)


func _spend_stamina(amount: float) -> void:
	stamina = maxf(0.0, stamina - amount)
	stamina_regen_timer = stats.stamina_regen_delay
	stamina_changed.emit(stamina, stats.max_stamina)


func _can_dodge() -> bool:
	if is_dodging or dodge_cooldown_timer > 0.0 or stamina < stats.dodge_stamina_cost:
		return false
	if is_attacking and not can_dodge_cancel:
		return false
	return true


func _start_dodge(move_dir: Vector3) -> void:
	if is_attacking:
		is_attacking = false
		hitbox.deactivate()
		if _weapon_tween and _weapon_tween.is_valid():
			_weapon_tween.kill()
		weapon_pivot.rotation = Vector3.ZERO
	if is_guarding:
		is_guarding = false
		_set_guard_pose(false)

	is_dodging = true
	is_invulnerable = true
	dodge_timer = stats.dodge_duration
	dodge_cooldown_timer = stats.dodge_duration + stats.dodge_cooldown
	_spend_stamina(stats.dodge_stamina_cost)

	if move_dir.length() > 0.1:
		dodge_direction = move_dir
	else:
		dodge_direction = -visuals.global_transform.basis.z.normalized()

	visuals.rotation.y = atan2(-dodge_direction.x, -dodge_direction.z)
	if body_mesh:
		body_mesh.material_override = _dodge_mat


func _toggle_lock_on() -> void:
	if locked_target != null:
		locked_target = null
		lock_on_changed.emit(null)
		return

	var best: Node3D = null
	var best_dist: float = 22.0
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node3D and node.has_method("is_alive") and node.is_alive():
			var d := global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best = node
	locked_target = best
	lock_on_changed.emit(locked_target)


func _update_lock_on(delta: float) -> void:
	if locked_target == null:
		return
	if not is_instance_valid(locked_target) or (locked_target.has_method("is_alive") and not locked_target.is_alive()):
		locked_target = null
		lock_on_changed.emit(null)
		return
	var to_target := locked_target.global_position - camera_pivot.global_position
	to_target.y = 0.0
	if to_target.length() > 0.2:
		var desired_yaw := atan2(-to_target.x, -to_target.z)
		camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, desired_yaw, 8.0 * delta)


func _update_timers(delta: float) -> void:
	if dodge_cooldown_timer > 0.0:
		dodge_cooldown_timer = maxf(0.0, dodge_cooldown_timer - delta)

	if combo_reset_timer > 0.0 and not is_attacking:
		combo_reset_timer -= delta
		if combo_reset_timer <= 0.0:
			combo_step = 0

	if is_dodging:
		dodge_timer -= delta
		if dodge_timer <= 0.0:
			is_dodging = false
			is_invulnerable = false
			_apply_stance_visuals()

	if is_awakened:
		awakening_timer -= delta
		awakening = maxf(0.0, (awakening_timer / stats.awakening_duration) * 100.0)
		awakening_changed.emit(awakening, 100.0, true)
		if awakening_timer <= 0.0:
			is_awakened = false
			awakening = 0.0
			_apply_stance_visuals()
			awakening_changed.emit(0.0, 100.0, false)

	if stamina_regen_timer > 0.0:
		stamina_regen_timer -= delta
	elif not is_dodging and not is_attacking and stamina < stats.max_stamina:
		var regen := stats.stamina_regen_rate * (1.45 if is_awakened else 1.0)
		if is_guarding:
			regen *= 0.35
		stamina = minf(stats.max_stamina, stamina + regen * delta)
		stamina_changed.emit(stamina, stats.max_stamina)


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0


func add_camera_shake(amount: float) -> void:
	shake_intensity = maxf(shake_intensity, amount)


func _update_camera_shake(delta: float) -> void:
	if shake_intensity > 0.005:
		camera.position = _base_cam_offset + Vector3(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity),
			0.0
		)
		shake_intensity = lerpf(shake_intensity, 0.0, 16.0 * delta)
	else:
		camera.position = _base_cam_offset


func _apply_hit_stop(duration: float) -> void:
	Engine.time_scale = 0.08
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
