extends CharacterBody3D

signal stamina_changed(current: float, max_val: float)
signal awakening_changed(current: float, max_val: float, is_active: bool)
signal stance_changed(is_alien: bool)
signal weapon_changed(weapon: WeaponData, index: int)
signal combat_banner(text: String, color: Color)
signal lock_on_changed(target: Node3D)
signal player_healed()

const SFX_SLASH := "res://assets/audio/weapons/light_steel_swing_01.wav"
const SFX_DEFLECT := "res://assets/audio/weapons/light_steel_deflect_01.wav"
const SFX_HIT := "res://assets/audio/weapons/light_steel_impact_01.wav"
const SFX_DODGE := "res://assets/audio/dodge_whoosh.wav"
const SFX_AWAKENING := "res://assets/audio/awakening_surge.wav"
const SFX_STEP := "res://assets/audio/player_footstep.wav"

const DEFAULT_WEAPONS := [
	"res://data/weapons/weapon_vanguard.tres",
	"res://data/weapons/weapon_marrow_cleaver.tres",
	"res://data/weapons/weapon_vein_pike.tres",
]

# Calibrated from protagonist_rigged.glb foot-bone kinematics (zero gliding!)
const NATIVE_WALK_SPEED := 0.98
const NATIVE_JOG_SPEED := 3.10
const NATIVE_SPRINT_SPEED := 4.60

@export var stats: PlayerStats
@export var mouse_sensitivity: float = 0.0026
@export var min_pitch_deg: float = -38.0
@export var max_pitch_deg: float = 28.0

@onready var visuals: HumanoidRigController = $Visuals
@onready var weapon_root: Node3D = $Visuals/WeaponRoot
@onready var hitbox: Hitbox3D = $Visuals/WeaponRoot/Hitbox3D
@onready var hurtbox: Hurtbox3D = $Hurtbox3D
@onready var health_comp: HealthComponent = $HealthComponent
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

var blade_mesh: MeshInstance3D = null
var ribbon_trail: SwordRibbonTrail = null
var awakening_aura: Node3D = null
var weapons: Array[WeaponData] = []
var current_weapon_index: int = 0
var current_weapon: WeaponData = null
var stamina: float = 100.0
var stamina_regen_timer: float = 0.0

# Stance & Awakening
var is_alien_stance: bool = false
var awakening: float = 0.0
var is_awakened: bool = false
var awakening_timer: float = 0.0

# Jump & Grounding State
var _was_on_floor: bool = true
var _air_time: float = 0.0
var _coyote_timer: float = 0.0
var _jump_land_timer: float = 0.0
var is_jump_attacking: bool = false

# Dodge / Roll State (Bloodborne Quickstep when Locked-On, Elden Ring Roll when Unlocked)
var is_dead: bool = false
var is_dodging: bool = false
var is_rolling: bool = false
var is_invulnerable: bool = false
var dodge_timer: float = 0.0
var dodge_duration_total: float = 0.26
var dodge_iframe_timer: float = 0.0
var dodge_cooldown_timer: float = 0.0
var dodge_direction: Vector3 = Vector3.ZERO
var _post_dodge_counter_timer: float = 0.0

# Shift Tap-to-Dodge / Hold-to-Sprint (Classic Souls PC Feel)
var _shift_held: bool = false
var _shift_hold_time: float = 0.0
var _is_sprinting_now: bool = false

# Attack & Input Hold State (Tap LMB = Light Combo, Hold LMB / C-Heavy = Heavy Cleave)
var is_attacking: bool = false
var can_dodge_cancel: bool = false
var combo_step: int = 0
var combo_reset_timer: float = 0.0
var attack_lunge_vel: Vector3 = Vector3.ZERO
var _attack_seq_id: int = 0
var _lmb_held: bool = false
var _lmb_hold_time: float = 0.0
var _lmb_heavy_fired: bool = false

var is_guarding: bool = false
var guard_press_time: float = -10.0
var hit_react_timer: float = 0.0
var heal_commit_timer: float = 0.0
var knockback_vel: Vector3 = Vector3.ZERO

# Input buffer so early button presses never drop during recovery
var _buffered_action: String = ""
var _buffer_timer: float = 0.0
var _footstep_timer: float = 0.0

# Smooth Souls Camera & Hit-Stop
var locked_target: Node3D = null
var shake_intensity: float = 0.0
var _base_cam_offset: Vector3 = Vector3.ZERO
var _target_fov: float = 66.0
var _hit_stop_token: int = 0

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

	# Smooth decoupled Souls camera follow + exclude own collider
	spring_arm.add_excluded_object(get_rid())
	camera_pivot.top_level = true
	camera_pivot.global_position = global_position + Vector3(0.0, 1.65, 0.0)

	# Setup sculpted rigged Protagonist & load 3 canonical spacefaring martial weapons
	visuals.setup_rig()
	_load_weapons()
	visuals.attach_weapon_to_right_palm(weapon_root, Vector3(90.0, 0.0, 0.0))

	ribbon_trail = SwordRibbonTrail.new()
	ribbon_trail.name = "SwordRibbonTrail"
	add_child(ribbon_trail)
	ribbon_trail.setup(weapon_root, 0.14, 1.18, Color(0.86, 0.88, 0.92, 0.36), Color(0.96, 0.97, 1.0, 0.48))

	awakening_aura = CombatVFX.create_awakening_aura(self)
	equip_weapon(0, false)
	visuals.play_anim("Sword_Idle", 0.0)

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
		"jump": KEY_SPACE,
		"dodge": KEY_C,
		"dodge_alt": KEY_CTRL,
		"sprint": KEY_SHIFT,
		"attack_heavy": KEY_V,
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
	_steel_blade_mat = StandardMaterial3D.new()
	_steel_blade_mat.albedo_color = Color(0.66, 0.69, 0.74)
	_steel_blade_mat.metallic = 0.92
	_steel_blade_mat.roughness = 0.24

	_alien_blade_mat = StandardMaterial3D.new()
	_alien_blade_mat.albedo_color = Color(0.68, 0.78, 0.85)
	_alien_blade_mat.metallic = 0.88
	_alien_blade_mat.roughness = 0.20
	_alien_blade_mat.emission_enabled = true
	_alien_blade_mat.emission = Color(0.40, 0.68, 0.82)
	_alien_blade_mat.emission_energy_multiplier = 0.65

	_deflect_blade_mat = StandardMaterial3D.new()
	_deflect_blade_mat.albedo_color = Color(1.0, 0.88, 0.45)
	_deflect_blade_mat.metallic = 0.88
	_deflect_blade_mat.roughness = 0.20
	_deflect_blade_mat.emission_enabled = true
	_deflect_blade_mat.emission = Color(1.0, 0.78, 0.28)
	_deflect_blade_mat.emission_energy_multiplier = 2.2


func _apply_stance_visuals() -> void:
	var alien_active := is_alien_stance or is_awakened
	if blade_mesh:
		blade_mesh.material_override = _alien_blade_mat if alien_active else _steel_blade_mat
		blade_mesh.scale = Vector3(1.12, 1.22, 1.12) if is_alien_stance else Vector3.ONE
	# Alien Bio-Energy Stance genuinely widens melee hitbox reach on top of the active weapon's reach!
	if hitbox:
		var base_s := current_weapon.hitbox_scale if current_weapon else Vector3.ONE
		var stance_mult := Vector3(1.32, 1.18, 1.32) if is_alien_stance else Vector3.ONE
		hitbox.scale = base_s * stance_mult
	if awakening_aura:
		awakening_aura.visible = is_awakened
		var ap := awakening_aura.get_node_or_null("AuraParticles") as GPUParticles3D
		if ap:
			ap.emitting = is_awakened


func _load_weapons() -> void:
	weapons.clear()
	for p: String in DEFAULT_WEAPONS:
		if ResourceLoader.exists(p):
			var w := load(p) as WeaponData
			if w != null:
				weapons.append(w)
	if weapons.is_empty():
		weapons.append(WeaponData.new())


func equip_weapon(index: int, announce: bool = true) -> void:
	if weapons.is_empty():
		return
	var wrapped := wrapi(index, 0, weapons.size())
	current_weapon_index = wrapped
	current_weapon = weapons[wrapped]
	blade_mesh = CharacterWardrobe.build_weapon_mesh(weapon_root, current_weapon.style)
	if blade_mesh and blade_mesh.material_override is StandardMaterial3D:
		_steel_blade_mat = blade_mesh.material_override as StandardMaterial3D
		_alien_blade_mat = _steel_blade_mat.duplicate() as StandardMaterial3D
		_alien_blade_mat.albedo_color = Color(0.68, 0.78, 0.85)
		_alien_blade_mat.emission_enabled = true
		_alien_blade_mat.emission = Color(0.32, 0.56, 0.72)
		_alien_blade_mat.emission_energy_multiplier = 0.55
	if ribbon_trail:
		ribbon_trail.setup(weapon_root, 0.14, current_weapon.trail_tip_y, current_weapon.trail_color, current_weapon.trail_color.lightened(0.15))
	_apply_stance_visuals()
	weapon_changed.emit(current_weapon, current_weapon_index)
	if announce:
		CombatVFX.play_sfx_2d(self, current_weapon.deflect_sfx, -4.0, 1.08, 1.22)
		combat_banner.emit("%s — %s" % [current_weapon.display_name.to_upper(), current_weapon.subtitle], Color(0.90, 0.86, 0.78))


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
	elif event is InputEventKey and event.pressed and not is_attacking and not is_jump_attacking:
		if event.keycode == KEY_1:
			equip_weapon(0, true)
		elif event.keycode == KEY_2:
			equip_weapon(1, true)
		elif event.keycode == KEY_3:
			equip_weapon(2, true)
		elif event.keycode == KEY_ESCAPE:
			Input.set_mouse_mode(
				Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
			)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.set_mouse_mode(
			Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and not is_attacking:
			equip_weapon(current_weapon_index - 1, true)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and not is_attacking:
			equip_weapon(current_weapon_index + 1, true)
		elif Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(delta: float) -> void:
	_update_camera_follow(delta)
	_update_camera_shake(delta)
	camera.fov = lerpf(camera.fov, _target_fov, 10.0 * delta)

	if is_dead:
		velocity.x = lerpf(velocity.x, 0.0, 8.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 8.0 * delta)
		_apply_gravity(delta)
		move_and_slide()
		return

	_update_timers(delta)
	_update_lock_on(delta)

	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var cam_basis := camera_pivot.global_transform.basis
	var move_dir := (cam_basis * Vector3(input_vec.x, 0.0, input_vec.y))
	move_dir.y = 0.0
	if move_dir.length() > 0.001:
		move_dir = move_dir.normalized()

	_handle_combat_inputs(delta, move_dir)
	_apply_gravity(delta)

	# Consume buffered actions as soon as legal
	if _buffered_action == "dodge" and _can_dodge():
		_buffered_action = ""
		_start_dodge(move_dir)
	elif _buffered_action == "jump" and _can_jump():
		_buffered_action = ""
		_start_jump(move_dir)
	elif _buffered_action == "heavy" and _can_attack_grounded():
		_buffered_action = ""
		_start_heavy_attack()
	elif _buffered_action == "attack" and _can_attack_grounded():
		_buffered_action = ""
		_start_melee_attack()

	var speed_mult := 1.18 if is_awakened else 1.0
	if hit_react_timer > 0.0:
		velocity.x = lerpf(velocity.x, knockback_vel.x, 12.0 * delta)
		velocity.z = lerpf(velocity.z, knockback_vel.z, 12.0 * delta)
		knockback_vel = knockback_vel.lerp(Vector3.ZERO, 9.5 * delta)
	elif heal_commit_timer > 0.0:
		# Bloodborne-style slow walk while injecting
		velocity.x = lerpf(velocity.x, move_dir.x * 1.35, 10.0 * delta)
		velocity.z = lerpf(velocity.z, move_dir.z * 1.35, 10.0 * delta)
	elif is_dodging:
		# Smooth speed decay during combat roll so feet plant cleanly on recovery (zero skating!)
		var elapsed_frac := 1.0 - clampf(dodge_timer / maxf(dodge_duration_total, 0.01), 0.0, 1.0)
		var base_spd := stats.roll_speed if is_rolling else stats.dodge_speed
		var curve := lerpf(1.12, 0.25, elapsed_frac * elapsed_frac) if is_rolling else lerpf(1.15, 0.35, elapsed_frac)
		velocity.x = dodge_direction.x * base_spd * curve * speed_mult
		velocity.z = dodge_direction.z * base_spd * curve * speed_mult
	elif is_jump_attacking:
		velocity.x = lerpf(velocity.x, attack_lunge_vel.x, 8.0 * delta)
		velocity.z = lerpf(velocity.z, attack_lunge_vel.z, 8.0 * delta)
		velocity.y = minf(velocity.y, -11.5)
	elif is_attacking:
		velocity.x = lerpf(velocity.x, attack_lunge_vel.x, 14.0 * delta)
		velocity.z = lerpf(velocity.z, attack_lunge_vel.z, 14.0 * delta)
		attack_lunge_vel = attack_lunge_vel.lerp(Vector3.ZERO, 12.0 * delta)
	elif not is_on_floor() and (_air_time > 0.12 or velocity.y > 0.5):
		# Airborne control (slight steering, preserves jump momentum)
		velocity.x = lerpf(velocity.x, move_dir.x * stats.move_speed * 0.92 * speed_mult, 3.8 * delta)
		velocity.z = lerpf(velocity.z, move_dir.z * stats.move_speed * 0.92 * speed_mult, 3.8 * delta)
		if move_dir.length() > 0.1:
			var air_angle := atan2(-move_dir.x, -move_dir.z)
			visuals.rotation.y = lerp_angle(visuals.rotation.y, air_angle, 5.0 * delta)
		if velocity.y < 1.2:
			visuals.play_anim("Jump_Loop", 0.14, 1.0)
	else:
		var is_sprinting := _shift_held and _shift_hold_time >= 0.18 and move_dir.length() > 0.1 and stamina > 4.0 and not is_guarding
		_is_sprinting_now = is_sprinting
		var target_speed := stats.sprint_speed if is_sprinting else stats.move_speed
		if is_guarding:
			target_speed = stats.guard_move_speed
		target_speed *= speed_mult
		if is_sprinting:
			_spend_stamina(13.0 * delta)

		velocity.x = lerpf(velocity.x, move_dir.x * target_speed, stats.acceleration * delta)
		velocity.z = lerpf(velocity.z, move_dir.z * target_speed, stats.acceleration * delta)

		var horiz_speed := Vector2(velocity.x, velocity.z).length()

		# Turn cleanly in movement direction so feet never walk sideways/backwards while playing forward loop
		if is_guarding and locked_target != null and horiz_speed < 0.35:
			_face_target(locked_target, stats.rotation_speed * delta)
		elif move_dir.length() > 0.1:
			var target_angle := atan2(-move_dir.x, -move_dir.z)
			visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, stats.rotation_speed * delta)
		elif locked_target != null:
			_face_target(locked_target, stats.rotation_speed * delta)

		# Exact stride-calibrated locomotion playback (ZERO gliding!)
		if _jump_land_timer > 0.0 and horiz_speed < 1.2:
			pass
		elif is_guarding and horiz_speed < 0.30:
			visuals.play_anim("Sword_Block", 0.08, 1.0)
			_footstep_timer = 0.14
		elif horiz_speed > 0.28:
			if is_guarding or horiz_speed < 2.15:
				var walk_rate := clampf(horiz_speed / NATIVE_WALK_SPEED, 0.72, 2.0)
				visuals.play_anim("Walk_Loop", 0.12, walk_rate)
				_tick_footsteps(delta, 0.666 / walk_rate)
			elif is_sprinting and horiz_speed > 5.0:
				var sprint_rate := clampf(horiz_speed / NATIVE_SPRINT_SPEED, 1.0, 1.65)
				visuals.play_anim("Sprint_Loop", 0.12, sprint_rate)
				_tick_footsteps(delta, 0.334 / sprint_rate)
			else:
				var jog_rate := clampf(horiz_speed / NATIVE_JOG_SPEED, 0.82, 1.68)
				visuals.play_anim("Jog_Fwd_Loop", 0.12, jog_rate)
				_tick_footsteps(delta, 0.466 / jog_rate)
		else:
			visuals.play_anim("Sword_Idle", 0.16, 1.0)
			_footstep_timer = 0.12

	move_and_slide()

	# Detect landing from Jump or Jumping Plunge Attack
	var now_on_floor := is_on_floor()
	if now_on_floor:
		_coyote_timer = 0.10
		if not _was_on_floor and (_air_time > 0.22 or is_jump_attacking):
			_on_landed()
		_air_time = 0.0
	else:
		_air_time += delta
	_was_on_floor = now_on_floor


func _on_landed() -> void:
	CombatVFX.spawn_dodge_dust(self, global_position)
	CombatVFX.play_sfx_2d(self, SFX_STEP, 2.5, 0.70, 0.82)
	if is_jump_attacking:
		is_jump_attacking = false
		_finish_jump_plunge_slam()
	elif not is_attacking and not is_dodging and hit_react_timer <= 0.0:
		_jump_land_timer = 0.16
		visuals.play_anim("Jump_Land", 0.06, 2.6, true)


func _tick_footsteps(delta: float, step_interval: float) -> void:
	if not is_on_floor():
		return
	_footstep_timer -= delta
	if _footstep_timer <= 0.0:
		_footstep_timer = maxf(0.18, step_interval)
		CombatVFX.play_sfx_2d(self, SFX_STEP, 1.0, 0.86, 1.14)


func _face_target(target_node: Node3D, weight: float) -> void:
	var to_target := target_node.global_position - global_position
	to_target.y = 0.0
	if to_target.length() > 0.1:
		var face_angle := atan2(-to_target.x, -to_target.z)
		visuals.rotation.y = lerp_angle(visuals.rotation.y, face_angle, weight)


func _buffer_action(action_name: String) -> void:
	_buffered_action = action_name
	_buffer_timer = 0.20


func _can_jump() -> bool:
	if is_dead or is_dodging or is_attacking or hit_react_timer > 0.0 or heal_commit_timer > 0.0:
		return false
	if stamina < stats.jump_stamina_cost:
		return false
	return is_on_floor() or _coyote_timer > 0.0


func _can_attack_grounded() -> bool:
	return not is_attacking and not is_dodging and not is_jump_attacking and hit_react_timer <= 0.0 and heal_commit_timer <= 0.0 and is_on_floor()


func _handle_combat_inputs(delta: float, move_dir: Vector3) -> void:
	if Input.is_action_just_pressed("lock_on"):
		_toggle_lock_on()

	# Jump [Space]
	if Input.is_action_just_pressed("jump"):
		if _can_jump():
			_start_jump(move_dir)
		else:
			_buffer_action("jump")

	# Dedicated Instant Dodge / Roll [C] or [Ctrl]
	if Input.is_action_just_pressed("dodge") or Input.is_action_just_pressed("dodge_alt"):
		if _can_dodge():
			_start_dodge(move_dir)
		else:
			_buffer_action("dodge")

	# Souls-style Shift: Quick-Tap = Dodge/Roll, Hold = Sprint
	if Input.is_action_just_pressed("sprint"):
		_shift_held = true
		_shift_hold_time = 0.0
	elif Input.is_action_pressed("sprint") and _shift_held:
		_shift_hold_time += delta
	elif Input.is_action_just_released("sprint") and _shift_held:
		if _shift_hold_time < 0.22:
			if _can_dodge():
				_start_dodge(move_dir)
			else:
				_buffer_action("dodge")
		_shift_held = false
		_shift_hold_time = 0.0
		_is_sprinting_now = false

	if Input.is_action_just_pressed("toggle_stance") and not is_attacking and not is_jump_attacking:
		is_alien_stance = not is_alien_stance
		_apply_stance_visuals()
		stance_changed.emit(is_alien_stance)
		combat_banner.emit(
			"ALIEN BIO-ENERGY STANCE" if is_alien_stance else "HUMAN KINETIC STANCE",
			Color(0.58, 0.85, 0.96) if is_alien_stance else Color(0.88, 0.86, 0.82)
		)

	if Input.is_action_just_pressed("awakening") and awakening >= 100.0 and not is_awakened:
		_trigger_awakening()

	if Input.is_action_just_pressed("heal") and _can_attack_grounded():
		if health_comp.use_injector():
			heal_commit_timer = 0.55
			visuals.play_anim("Consume", 0.08, 1.5, true)
			combat_banner.emit("INJECTOR USED", Color(0.45, 0.92, 0.58))
			player_healed.emit()

	# Sekiro Guard / Deflect [RMB]
	if Input.is_action_just_pressed("guard") and not is_dodging and not is_jump_attacking and hit_react_timer <= 0.0 and heal_commit_timer <= 0.0 and is_on_floor():
		if not is_attacking or can_dodge_cancel:
			if is_attacking:
				_attack_seq_id += 1
				is_attacking = false
				hitbox.deactivate()
			is_guarding = true
			guard_press_time = Time.get_ticks_msec() / 1000.0
			visuals.play_anim("Sword_Block", 0.06, 1.2, true)
	elif Input.is_action_just_released("guard") and is_guarding:
		is_guarding = false

	# Dedicated Heavy Cleave key [V]
	if Input.is_action_just_pressed("attack_heavy"):
		if is_guarding:
			is_guarding = false
		if not is_on_floor() and not is_jump_attacking:
			_start_jump_plunge_attack()
		elif _can_attack_grounded():
			_start_heavy_attack()
		else:
			_buffer_action("heavy")

	# LMB: Mid-air = Jumping Plunge Attack | Tap = 3-Hit / Running / Dodge Counter | Hold (0.28s) = Charged Heavy Cleave
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if Input.is_action_just_pressed("attack_light"):
			if is_guarding:
				is_guarding = false
			if not is_on_floor() and not is_jump_attacking and hit_react_timer <= 0.0:
				_start_jump_plunge_attack()
			else:
				_lmb_held = true
				_lmb_hold_time = 0.0
				_lmb_heavy_fired = false
		elif Input.is_action_pressed("attack_light") and _lmb_held and not _lmb_heavy_fired:
			_lmb_hold_time += delta
			if _lmb_hold_time >= 0.28:
				_lmb_heavy_fired = true
				if _can_attack_grounded():
					_start_heavy_attack()
				else:
					_buffer_action("heavy")
		elif Input.is_action_just_released("attack_light") and _lmb_held:
			var was_tap := not _lmb_heavy_fired
			_lmb_held = false
			_lmb_hold_time = 0.0
			if was_tap:
				if _can_attack_grounded():
					_start_melee_attack()
				else:
					_buffer_action("attack")


func _start_jump(move_dir: Vector3) -> void:
	if is_guarding:
		is_guarding = false
	_coyote_timer = 0.0
	_spend_stamina(stats.jump_stamina_cost)
	velocity.y = stats.jump_velocity
	if move_dir.length() > 0.1:
		var spd := stats.sprint_speed * 0.92 if _is_sprinting_now else stats.move_speed
		velocity.x = move_dir.x * spd
		velocity.z = move_dir.z * spd
		visuals.rotation.y = atan2(-move_dir.x, -move_dir.z)
	visuals.play_anim("Jump_Start", 0.05, 2.2, true)
	CombatVFX.spawn_dodge_dust(self, global_position)
	CombatVFX.play_sfx(self, SFX_DODGE, global_position, -5.0, 1.15, 1.28)


func _start_jump_plunge_attack() -> void:
	if stamina < stats.human_stamina_cost:
		return
	_spend_stamina(stats.human_stamina_cost + 6.0)
	is_jump_attacking = true
	is_attacking = true
	can_dodge_cancel = false
	_attack_seq_id += 1
	if locked_target != null:
		_face_target(locked_target, 1.0)
	var forward := -visuals.global_transform.basis.z.normalized()
	attack_lunge_vel = forward * 5.2
	velocity.y = minf(velocity.y, -9.5)

	var hit := CombatHit.new()
	var dmg := (stats.alien_damage if is_alien_stance else stats.human_damage) * 1.55
	var post := (stats.alien_posture_damage if is_alien_stance else stats.human_posture_damage) * 1.85
	if is_awakened:
		dmg *= 1.35
	hit.damage = dmg
	hit.posture_damage = post
	hit.knockback = 9.0
	hit.hit_stop = 0.085
	hit.is_alien_energy = is_alien_stance or is_awakened
	hit.attacker = self

	visuals.play_anim("Sword_Regular_C", 0.05, 1.65, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -1.0, 0.80, 0.90)
	hitbox.activate(hit)
	_flash_slash_trail(0.36)


func _finish_jump_plunge_slam() -> void:
	var my_seq := _attack_seq_id
	CombatVFX.spawn_ground_shockwave(
		self,
		global_position - visuals.global_transform.basis.z.normalized() * 0.9,
		3.2,
		Color(0.55, 0.86, 1.0, 0.65) if (is_alien_stance or is_awakened) else Color(0.88, 0.78, 0.62, 0.55),
		0.30
	)
	add_camera_shake(0.24)
	await get_tree().create_timer(0.10).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	can_dodge_cancel = true
	await get_tree().create_timer(0.24).timeout
	if my_seq != _attack_seq_id or is_dead:
		return
	is_attacking = false
	can_dodge_cancel = false


func _start_melee_attack() -> void:
	var w_stam := current_weapon.stamina_cost if current_weapon else stats.human_stamina_cost
	var cost := (w_stam * 1.65) if is_alien_stance else w_stam
	if stamina < cost:
		return
	_spend_stamina(cost)

	is_attacking = true
	can_dodge_cancel = false
	var is_dodge_counter := _post_dodge_counter_timer > 0.0
	var is_running_slash := _is_sprinting_now and not is_dodge_counter
	_post_dodge_counter_timer = 0.0

	if is_dodge_counter or is_running_slash:
		combo_step = 1
	else:
		combo_step = (combo_step % 3) + 1
	combo_reset_timer = 1.25
	_attack_seq_id += 1
	var my_seq := _attack_seq_id

	if locked_target != null:
		_face_target(locked_target, 1.0)

	var forward := -visuals.global_transform.basis.z.normalized()
	if is_running_slash:
		attack_lunge_vel = forward * 5.8
	elif is_dodge_counter:
		attack_lunge_vel = forward * 4.8
	else:
		attack_lunge_vel = forward * (4.4 if combo_step == 3 else 2.6)

	var hit := CombatHit.new()
	var base_dmg := current_weapon.base_damage if current_weapon else stats.human_damage
	var base_post := current_weapon.posture_damage if current_weapon else stats.human_posture_damage
	var dmg := (base_dmg * 1.45) if is_alien_stance else base_dmg
	var post := (base_post * 1.45) if is_alien_stance else base_post
	if is_running_slash:
		dmg *= 1.25
		post *= 1.30
	elif is_dodge_counter:
		dmg *= 1.20
		post *= 1.25
	elif combo_step == 3:
		dmg *= 1.45
		post *= 1.50
	if is_awakened:
		dmg *= 1.35
		post *= 1.30
	hit.damage = dmg
	hit.posture_damage = post
	var base_kb := current_weapon.knockback if current_weapon else 4.0
	hit.knockback = base_kb * (1.65 if (combo_step == 3 or is_running_slash) else 1.0)
	hit.hit_stop = (current_weapon.hit_stop if current_weapon else 0.046) * (1.35 if combo_step == 3 else 1.0)
	hit.is_alien_energy = is_alien_stance or is_awakened
	hit.attacker = self

	var w_spd := current_weapon.swing_speed_mult if current_weapon else 1.0
	var speed_scale := w_spd * (1.20 if is_awakened else 1.0) * (0.86 if is_alien_stance else 1.0)
	var anim_name := "Sword_Regular_A"
	var anim_speed := 1.15 * speed_scale
	var windup := 0.10 / speed_scale
	var active := 0.18 / speed_scale
	var recovery := 0.16 / speed_scale

	if is_running_slash:
		anim_name = "Sword_Attack"
		anim_speed = 1.75 * speed_scale
		windup = 0.11 / speed_scale
		active = 0.20 / speed_scale
		recovery = 0.18 / speed_scale
	elif is_dodge_counter:
		anim_name = "Sword_Regular_B"
		anim_speed = 1.35 * speed_scale
		windup = 0.08 / speed_scale
		active = 0.18 / speed_scale
		recovery = 0.14 / speed_scale
	else:
		match combo_step:
			1:
				anim_name = "Sword_Regular_A"
				anim_speed = 1.12 * speed_scale
			2:
				anim_name = "Sword_Regular_B"
				anim_speed = 1.18 * speed_scale
			_:
				anim_name = "Sword_Regular_C"
				anim_speed = 1.9 * speed_scale
				windup = 0.15 / speed_scale
				active = 0.22 / speed_scale
				recovery = 0.21 / speed_scale

	visuals.play_anim(anim_name, 0.06, anim_speed, true)
	var sw_sfx := (current_weapon.swing_sfx_a if (combo_step % 2 == 1) else current_weapon.swing_sfx_b) if current_weapon else SFX_SLASH
	CombatVFX.play_sfx(self, sw_sfx, weapon_root.global_position, -1.5)
	_run_attack_windows(my_seq, hit, windup, active, recovery, false)


func _start_heavy_attack() -> void:
	var h_cost := current_weapon.heavy_stamina_cost if current_weapon else stats.heavy_stamina_cost
	if stamina < h_cost:
		return
	_spend_stamina(h_cost)

	is_attacking = true
	can_dodge_cancel = false
	combo_step = 0
	_attack_seq_id += 1
	var my_seq := _attack_seq_id

	if locked_target != null:
		_face_target(locked_target, 1.0)

	var forward := -visuals.global_transform.basis.z.normalized()
	attack_lunge_vel = forward * 5.2

	var hit := CombatHit.new()
	var base_dmg := current_weapon.base_damage if current_weapon else stats.human_damage
	var base_post := current_weapon.posture_damage if current_weapon else stats.human_posture_damage
	var dmg := base_dmg * (2.45 if is_alien_stance else 1.95)
	var post := base_post * (2.55 if is_alien_stance else 2.15)
	if is_awakened:
		dmg *= 1.45
		post *= 1.35
	hit.damage = dmg
	hit.posture_damage = post
	hit.knockback = (current_weapon.knockback if current_weapon else 5.0) * 2.1
	hit.hit_stop = 0.095
	hit.is_alien_energy = is_alien_stance or is_awakened
	hit.attacker = self

	var w_spd := current_weapon.swing_speed_mult if current_weapon else 1.0
	var speed_scale := w_spd * (1.18 if is_awakened else 1.0)
	visuals.play_anim("Sword_Heavy_Combo", 0.07, 2.35 * speed_scale, true)
	var h_sfx := current_weapon.swing_sfx_b if current_weapon else SFX_SLASH
	CombatVFX.play_sfx(self, h_sfx, weapon_root.global_position, 0.5, 0.78, 0.88)
	_run_attack_windows(my_seq, hit, 0.24 / speed_scale, 0.24 / speed_scale, 0.28 / speed_scale, true)


func _run_attack_windows(seq_id: int, hit: CombatHit, windup: float, active: float, recovery: float, is_heavy: bool) -> void:
	await get_tree().create_timer(windup).timeout
	if seq_id != _attack_seq_id or is_dead or not is_attacking:
		return
	hitbox.activate(hit)
	_flash_slash_trail(active)
	if is_heavy and (is_awakened or is_alien_stance):
		CombatVFX.spawn_ground_shockwave(
			self,
			global_position - visuals.global_transform.basis.z.normalized() * 1.6,
			4.6 if is_awakened else 3.2,
			Color(0.45, 0.85, 1.0, 0.75),
			0.34
		)

	await get_tree().create_timer(active).timeout
	if seq_id != _attack_seq_id:
		return
	hitbox.deactivate()
	can_dodge_cancel = true

	await get_tree().create_timer(recovery).timeout
	if seq_id != _attack_seq_id or is_dead:
		return
	is_attacking = false
	can_dodge_cancel = false


func _flash_slash_trail(duration: float) -> void:
	if ribbon_trail == null:
		return
	var col := Color(0.55, 0.82, 0.95, 0.48) if (is_alien_stance or is_awakened) else Color(0.88, 0.88, 0.92, 0.36)
	ribbon_trail.start_trail(duration, col)


func _on_hit_landed(target_hurtbox: Hurtbox3D, hit: CombatHit) -> void:
	health_comp.siphon_heal(stats.siphon_per_hit)
	_add_awakening(stats.awakening_per_hit)
	add_camera_shake(0.24 if hit.knockback >= 7.0 else 0.12)
	_apply_hit_stop(hit.hit_stop)
	var impact_pos := target_hurtbox.global_position + Vector3(0.0, 1.35, 0.0)
	CombatVFX.spawn_hit_sparks(self, impact_pos, hit.is_alien_energy)
	var imp_sfx := current_weapon.impact_sfx if current_weapon else SFX_HIT
	CombatVFX.play_sfx(self, imp_sfx, impact_pos, 0.5)


func _on_hit_received(hit: CombatHit) -> void:
	if is_dead or is_invulnerable:
		return

	var clash_pos := weapon_root.global_position
	var def_sfx := current_weapon.deflect_sfx if current_weapon else SFX_DEFLECT
	if is_guarding and not is_jump_attacking and is_on_floor():
		var now := Time.get_ticks_msec() / 1000.0
		var win := stats.deflect_window + (current_weapon.deflect_window_bonus if current_weapon else 0.0)
		var is_perfect_deflect := (now - guard_press_time) <= win
		if is_perfect_deflect:
			_add_awakening(stats.awakening_per_deflect)
			add_camera_shake(0.28)
			_apply_hit_stop(0.085)
			combat_banner.emit("DEFLECT!", Color(1.0, 0.84, 0.3))
			_flash_deflect_blade()
			CombatVFX.spawn_deflect_sparks(self, clash_pos)
			CombatVFX.play_sfx(self, def_sfx, clash_pos, 1.5, 0.94, 1.07)
			visuals.play_anim("Sword_Block", 0.04, 1.3, true)
			if hit.attacker and hit.attacker.has_method("on_attack_deflected"):
				hit.attacker.on_attack_deflected(stats.deflect_posture_reflect, global_position)
			return
		else:
			_spend_stamina(20.0)
			health_comp.apply_damage(hit.damage * 0.28, hit.posture_damage * 0.65)
			add_camera_shake(0.16)
			CombatVFX.spawn_hit_sparks(self, clash_pos, false)
			CombatVFX.play_sfx(self, def_sfx, clash_pos, -3.5, 0.78, 0.88)
			return

	_attack_seq_id += 1
	is_attacking = false
	is_jump_attacking = false
	heal_commit_timer = 0.0
	hitbox.deactivate()
	hit_react_timer = 0.30
	if hit.attacker is Node3D:
		var push := (global_position - (hit.attacker as Node3D).global_position)
		push.y = 0.0
		if push.length() > 0.01:
			knockback_vel = push.normalized() * clampf(hit.knockback, 3.8, 9.5)
	visuals.play_anim("Hit_Chest", 0.05, 1.25, true)
	CombatVFX.spawn_hit_sparks(self, global_position + Vector3(0.0, 1.2, 0.0), false)
	CombatVFX.play_sfx(self, SFX_HIT, global_position + Vector3(0.0, 1.2, 0.0), 0.5)
	health_comp.apply_damage(hit.damage, hit.posture_damage)
	add_camera_shake(0.36)
	_apply_hit_stop(0.065)


func _flash_deflect_blade() -> void:
	if blade_mesh == null:
		return
	blade_mesh.material_override = _deflect_blade_mat
	get_tree().create_timer(0.18).timeout.connect(_apply_stance_visuals)


func _on_posture_broken() -> void:
	is_guarding = false
	hit_react_timer = 0.72
	visuals.play_anim("Hit_Knockback", 0.06, 1.2, true)
	combat_banner.emit("POSTURE BROKEN!", Color(1.0, 0.35, 0.3))


func _on_died() -> void:
	is_dead = true
	_attack_seq_id += 1
	is_attacking = false
	is_jump_attacking = false
	is_guarding = false
	hitbox.deactivate()
	visuals.play_anim("Death01", 0.1, 1.0, true)
	combat_banner.emit("YOU DIED — [Enter] Retry  |  [M] Star Map", Color(0.95, 0.22, 0.25))


func _trigger_awakening() -> void:
	is_awakened = true
	awakening_timer = stats.awakening_duration
	awakening = 100.0
	_apply_stance_visuals()
	add_camera_shake(0.36)
	CombatVFX.play_sfx(self, SFX_AWAKENING, global_position, 1.5, 0.96, 1.04)
	CombatVFX.spawn_ground_shockwave(self, global_position, 4.8, Color(0.45, 0.88, 1.0, 0.82), 0.38)
	CombatVFX.spawn_hit_sparks(self, global_position + Vector3(0.0, 1.1, 0.0), true)
	combat_banner.emit("AWAKENING SURGE!", Color(0.55, 0.88, 0.98))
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
	if is_dead or is_dodging or dodge_cooldown_timer > 0.0 or hit_react_timer > 0.0 or heal_commit_timer > 0.0 or not is_on_floor():
		return false
	var needed := stats.dodge_stamina_cost if locked_target != null else stats.roll_stamina_cost
	if stamina < needed:
		return false
	if is_attacking and not can_dodge_cancel:
		return false
	return true


func _start_dodge(move_dir: Vector3) -> void:
	if is_attacking:
		_attack_seq_id += 1
		is_attacking = false
		hitbox.deactivate()
	if is_guarding:
		is_guarding = false

	# Bloodborne rule: Locked-On = Snappy Quickstep | Unlocked = Full Combat Roll!
	is_rolling = (locked_target == null)
	is_dodging = true
	is_invulnerable = true
	dodge_duration_total = stats.roll_duration if is_rolling else stats.dodge_duration
	dodge_timer = dodge_duration_total
	dodge_iframe_timer = stats.roll_iframe_duration if is_rolling else stats.dodge_iframe_duration
	dodge_cooldown_timer = dodge_duration_total + stats.dodge_cooldown
	_target_fov = 71.0 if is_rolling else 72.0
	_spend_stamina(stats.roll_stamina_cost if is_rolling else stats.dodge_stamina_cost)

	if move_dir.length() > 0.1:
		dodge_direction = move_dir
	else:
		dodge_direction = -visuals.global_transform.basis.z.normalized()

	visuals.rotation.y = atan2(-dodge_direction.x, -dodge_direction.z)
	if is_rolling:
		visuals.play_anim("Roll", 0.05, 2.55, true)
	else:
		visuals.play_anim("Sword_Dash", 0.05, 2.75, true)
	CombatVFX.spawn_dodge_dust(self, global_position)
	CombatVFX.play_sfx(self, SFX_DODGE, global_position, -2.0, 0.88 if is_rolling else 1.0, 1.02 if is_rolling else 1.15)


func _toggle_lock_on() -> void:
	if locked_target != null:
		locked_target = null
		lock_on_changed.emit(null)
		return

	var best: Node3D = null
	var best_dist: float = 28.0
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node3D and node.has_method("is_alive") and node.is_alive():
			var d := global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best = node
	locked_target = best
	lock_on_changed.emit(locked_target)


func _update_camera_follow(delta: float) -> void:
	var desired := global_position + Vector3(0.0, 1.68, 0.0)
	camera_pivot.global_position = camera_pivot.global_position.lerp(desired, clampf(15.0 * delta, 0.0, 1.0))


func _update_lock_on(delta: float) -> void:
	if locked_target == null:
		return
	if not is_instance_valid(locked_target) or (locked_target.has_method("is_alive") and not locked_target.is_alive()):
		locked_target = null
		lock_on_changed.emit(null)
		return
	var to_target := (locked_target.global_position + Vector3(0.0, 1.6, 0.0)) - camera_pivot.global_position
	var flat := Vector3(to_target.x, 0.0, to_target.z)
	if flat.length() > 0.2:
		var desired_yaw := atan2(-flat.x, -flat.z)
		camera_pivot.rotation.y = lerp_angle(camera_pivot.rotation.y, desired_yaw, 7.5 * delta)
		var desired_pitch := clampf(atan2(to_target.y, flat.length()) - deg_to_rad(13.0), deg_to_rad(-28.0), deg_to_rad(10.0))
		spring_arm.rotation.x = lerp_angle(spring_arm.rotation.x, desired_pitch, 5.0 * delta)


func _update_timers(delta: float) -> void:
	if _buffer_timer > 0.0:
		_buffer_timer -= delta
		if _buffer_timer <= 0.0:
			_buffered_action = ""

	if _coyote_timer > 0.0:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if _jump_land_timer > 0.0:
		_jump_land_timer = maxf(0.0, _jump_land_timer - delta)

	if _post_dodge_counter_timer > 0.0:
		_post_dodge_counter_timer = maxf(0.0, _post_dodge_counter_timer - delta)

	if hit_react_timer > 0.0:
		hit_react_timer = maxf(0.0, hit_react_timer - delta)

	if heal_commit_timer > 0.0:
		heal_commit_timer = maxf(0.0, heal_commit_timer - delta)

	if dodge_cooldown_timer > 0.0:
		dodge_cooldown_timer = maxf(0.0, dodge_cooldown_timer - delta)

	if combo_reset_timer > 0.0 and not is_attacking:
		combo_reset_timer -= delta
		if combo_reset_timer <= 0.0:
			combo_step = 0

	if is_dodging:
		dodge_timer -= delta
		if dodge_iframe_timer > 0.0:
			dodge_iframe_timer -= delta
			if dodge_iframe_timer <= 0.0:
				is_invulnerable = false
		if dodge_timer <= 0.0:
			is_dodging = false
			is_rolling = false
			is_invulnerable = false
			_post_dodge_counter_timer = 0.28
			_target_fov = 66.0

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
			regen *= 0.30
		stamina = minf(stats.max_stamina, stamina + regen * delta)
		stamina_changed.emit(stamina, stats.max_stamina)


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= stats.jump_gravity * delta
	elif velocity.y <= 0.0:
		# Keep a slight downward grounding force so Jolt Physics never detaches is_on_floor() during horizontal movement
		velocity.y = -0.8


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
	_hit_stop_token += 1
	var token := _hit_stop_token
	Engine.time_scale = 0.08
	await get_tree().create_timer(duration, true, false, true).timeout
	if token == _hit_stop_token:
		Engine.time_scale = 1.0
