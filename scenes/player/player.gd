extends CharacterBody3D

signal stamina_changed(current: float, max_val: float)
signal resolve_changed(current: float, max_val: float)
signal awakening_changed(current: float, max_val: float, is_active: bool)
signal stance_changed(is_vane: bool)
signal sheath_changed(is_sheathed: bool)
signal weapon_changed(weapon: WeaponData, index: int)
signal combat_banner(text: String, color: Color)
signal lock_on_changed(target: Node3D)
signal player_healed()
signal clash_struggle_updated(active: bool, progress: float)
signal execution_state_changed(active: bool)

const SFX_SLASH := "res://assets/audio/weapons/light_steel_swing_01.wav"
const SFX_DEFLECT := "res://assets/audio/weapons/light_steel_deflect_01.wav"
const SFX_HIT := "res://assets/audio/weapons/light_steel_impact_01.wav"
const SFX_DODGE := "res://assets/audio/dodge_whoosh.wav"
const SFX_AWAKENING := "res://assets/audio/awakening_surge.wav"
const SFX_STEP := "res://assets/audio/player_footstep.wav"

const SFX_BLADE_CLASH := "res://assets/audio/combat/blade_clash_ring.wav"
const SFX_BLADE_LOCK := "res://assets/audio/combat/blade_lock_grind.wav"
const SFX_POSTURE_SHATTER := "res://assets/audio/combat/posture_shatter_gong.wav"
const SFX_VISCERAL := "res://assets/audio/combat/critical_visceral_stab.wav"
const SFX_CRESCENT_WAVE := "res://assets/audio/combat/bio_crescent_wave.wav"
const SFX_BONE_ERUPT := "res://assets/audio/combat/bone_earth_eruption.wav"
const SFX_MIKIRI := "res://assets/audio/combat/mikiri_stomp_boom.wav"

const DEFAULT_WEAPONS := [
	"res://data/weapons/weapon_vanguard.tres",
	"res://data/weapons/weapon_marrow_cleaver.tres",
	"res://data/weapons/weapon_vein_pike.tres",
]

# Real-stride calibrated locomotion speeds (human athletic cadence)
const NATIVE_1H_WALK_SPEED := 1.45
const NATIVE_1H_RUN_SPEED := 4.20
const NATIVE_1H_STRAFE_SPEED := 3.15
const NATIVE_SPRINT_SPEED := 5.40
const NATIVE_2H_WALK_SPEED := 1.50
const NATIVE_2H_RUN_SPEED := 4.45
const NATIVE_2H_STRAFE_SPEED := 3.45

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
var weapons: Array[WeaponData] = []
var current_weapon_index: int = 0
var current_weapon: WeaponData = null
var stamina: float = 100.0
var stamina_regen_timer: float = 0.0

# The Vane Stance (House Vane Ancestral Lineage Form) & 3-Charge Cadence Resolve Resource
var is_vane_stance: bool = false
var vane_stance_unlocked: bool = true
var is_weapon_sheathed: bool = false
var resolve: float = 0.0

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

# Shift Tap-to-Dodge / Hold-to-Sprint
var _shift_held: bool = false
var _shift_hold_time: float = 0.0
var _is_sprinting_now: bool = false

# Attack, Weapon Art, Critical Execution & Blade-Lock State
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
var _hit_grace_timer: float = 0.0
var _super_armor_timer: float = 0.0
var _morph_cooldown: float = 0.0

# Special Combat States: Visceral Execution, Blade Clash & Interactive Blade-Lock
var is_executing: bool = false
var is_blade_locked: bool = false
var _blade_lock_opponent: Node3D = null
var _blade_lock_timer: float = 0.0
var _blade_lock_taps: int = 0
var _blade_lock_cooldown: float = 0.0
var _blade_lock_spark_timer: float = 0.0
var _clash_count: int = 0
var _clash_counter_timer: float = 0.0
var _input_locked: bool = false
var _active_art_tag: String = ""

# Input buffer so early button presses never drop during recovery
var _buffered_action: String = ""
var _buffer_timer: float = 0.0
var _footstep_timer: float = 0.0

# Smooth Souls Camera, Directional Kick, Hit-Stop & Grounded Clean-Cut Dolly Cinema Camera
var locked_target: Node3D = null
var shake_intensity: float = 0.0
var _base_cam_offset: Vector3 = Vector3.ZERO
var _cam_kick_offset: Vector3 = Vector3.ZERO
var _target_fov: float = 66.0
var _hit_stop_token: int = 0

var _cine_camera: Camera3D = null
var _cine_cam_active: bool = false
var _cine_end_pos: Vector3 = Vector3.ZERO
var _cine_look_target: Vector3 = Vector3.ZERO
var _cine_cam_fov: float = 50.0
var _cine_dolly_speed: float = 1.4

var _steel_blade_mat: StandardMaterial3D
var _vane_blade_mat: StandardMaterial3D
var _deflect_blade_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("player")
	if stats == null:
		stats = PlayerStats.new()

	health_comp.max_health = stats.max_health
	health_comp.max_posture = stats.max_posture
	health_comp.reset()
	stamina = stats.max_stamina
	resolve = 0.0

	_ensure_input_actions()
	_setup_materials()
	_base_cam_offset = camera.position

	spring_arm.add_excluded_object(get_rid())
	camera_pivot.top_level = true
	camera_pivot.global_position = global_position + Vector3(0.0, 1.65, 0.0)

	# Dedicated CinematicCamera outside SpringArm3D so SpringArm3D can NEVER override cutscene transforms!
	_cine_camera = Camera3D.new()
	_cine_camera.name = "CinematicCamera"
	_cine_camera.top_level = true
	_cine_camera.fov = 50.0
	add_child(_cine_camera)

	visuals.setup_rig()
	_load_weapons()
	visuals.attach_weapon_to_right_palm(weapon_root, Vector3(90.0, 0.0, 0.0))

	ribbon_trail = SwordRibbonTrail.new()
	ribbon_trail.name = "SwordRibbonTrail"
	add_child(ribbon_trail)
	ribbon_trail.setup(weapon_root, 0.14, 1.18, Color(0.84, 0.85, 0.88, 0.30), Color(0.94, 0.94, 0.96, 0.42))

	equip_weapon(0, false)
	visuals.play_anim(_get_weapon_idle_anim(), 0.0)

	hurtbox.owner_node = self
	hurtbox.hit_received.connect(_on_hit_received)
	hitbox.hit_landed.connect(_on_hit_landed)
	health_comp.died.connect(_on_died)
	health_comp.posture_broken.connect(_on_posture_broken)

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	stamina_changed.emit(stamina, stats.max_stamina)
	_emit_resolve()
	stance_changed.emit(is_vane_stance)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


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
		"weapon_art": KEY_Z,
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
	_steel_blade_mat.albedo_color = Color(0.64, 0.66, 0.70)
	_steel_blade_mat.metallic = 0.92
	_steel_blade_mat.roughness = 0.26

	# The Vane Stance: burnished cold forged silver-iron (ZERO neon blue glow!)
	_vane_blade_mat = StandardMaterial3D.new()
	_vane_blade_mat.albedo_color = Color(0.76, 0.78, 0.81)
	_vane_blade_mat.metallic = 0.96
	_vane_blade_mat.roughness = 0.16

	_deflect_blade_mat = StandardMaterial3D.new()
	_deflect_blade_mat.albedo_color = Color(0.95, 0.88, 0.68)
	_deflect_blade_mat.metallic = 0.94
	_deflect_blade_mat.roughness = 0.18
	_deflect_blade_mat.emission_enabled = true
	_deflect_blade_mat.emission = Color(1.0, 0.82, 0.45)
	_deflect_blade_mat.emission_energy_multiplier = 1.2


func _apply_stance_visuals() -> void:
	if blade_mesh:
		blade_mesh.material_override = _vane_blade_mat if is_vane_stance else _steel_blade_mat
		blade_mesh.scale = Vector3.ONE
	if weapon_root and not is_weapon_sheathed:
		# Distinct diagonal braced blade hold in The Vane Stance vs standard Iron Ward grip
		weapon_root.rotation_degrees = Vector3(76.0, -14.0, 20.0) if is_vane_stance else Vector3(90.0, 0.0, 0.0)
	if hitbox:
		var base_s := current_weapon.hitbox_scale if current_weapon else Vector3.ONE
		var stance_mult := Vector3(1.18, 1.12, 1.18) if is_vane_stance else Vector3.ONE
		hitbox.scale = base_s * stance_mult


func unlock_vane_stance(auto_enter: bool = false) -> void:
	vane_stance_unlocked = true
	if auto_enter and not is_vane_stance:
		is_vane_stance = true
		_apply_stance_visuals()
		stance_changed.emit(true)
		CombatVFX.spawn_dodge_dust(self, global_position)
		CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, -3.5, 0.88, 0.96)
		visuals.play_anim(_get_weapon_idle_anim(), 0.14, 1.0, true)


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
		_vane_blade_mat = _steel_blade_mat.duplicate() as StandardMaterial3D
		_vane_blade_mat.albedo_color = Color(0.78, 0.80, 0.83)
		_vane_blade_mat.metallic = 0.96
		_vane_blade_mat.roughness = 0.16
		_vane_blade_mat.emission_enabled = false
	if ribbon_trail:
		ribbon_trail.setup(weapon_root, 0.14, current_weapon.trail_tip_y, Color(0.82, 0.83, 0.86, 0.28), Color(0.94, 0.94, 0.96, 0.40))
	_apply_stance_visuals()
	weapon_changed.emit(current_weapon, current_weapon_index)
	if not is_attacking and not is_dodging and not is_jump_attacking and not is_executing and not is_blade_locked and hit_react_timer <= 0.0 and is_on_floor():
		if Vector2(velocity.x, velocity.z).length() <= 0.28:
			visuals.play_anim(_get_weapon_idle_anim(), 0.14, 1.0)
	if announce:
		CombatVFX.play_sfx_2d(self, current_weapon.deflect_sfx, -5.0, 1.06, 1.18)


func _get_weapon_style() -> WeaponData.WeaponStyle:
	return current_weapon.style if current_weapon else WeaponData.WeaponStyle.LONGSWORD


func set_weapon_sheathed(sheathed: bool, play_sfx: bool = true) -> void:
	if is_weapon_sheathed == sheathed:
		return
	is_weapon_sheathed = sheathed
	if is_weapon_sheathed:
		is_guarding = false
		if hitbox:
			hitbox.deactivate()
		if visuals and weapon_root:
			# Mount blade flush along Kael's LEFT HIP/THIGH (pelvis) — hilt at left waist, blade hanging naturally down by his coat!
			visuals.attach_to_bone("pelvis", weapon_root, Vector3(-0.21, 0.04, 0.06), Vector3(-158.0, 6.0, -5.0))
	else:
		if visuals and weapon_root:
			var rot := Vector3(76.0, -14.0, 20.0) if is_vane_stance else Vector3(90.0, 0.0, 0.0)
			visuals.attach_weapon_to_right_palm(weapon_root, rot)
			_apply_stance_visuals()
	if play_sfx and weapon_root:
		CombatVFX.play_sfx_2d(self, SFX_DEFLECT, -11.5, 0.78 if sheathed else 1.15, 0.86 if sheathed else 1.26)
	sheath_changed.emit(is_weapon_sheathed)
	if not is_attacking and not is_dodging and not is_executing and not is_blade_locked and not _input_locked:
		if Vector2(velocity.x, velocity.z).length() <= 0.28:
			visuals.play_anim(_get_weapon_idle_anim(), 0.14, 1.0, true)


func toggle_sheath() -> void:
	if is_attacking or is_jump_attacking or is_executing or is_blade_locked or is_dodging or _input_locked:
		return
	set_weapon_sheathed(not is_weapon_sheathed, true)


func _ensure_weapon_drawn() -> void:
	if is_weapon_sheathed:
		set_weapon_sheathed(false, true)


func _get_weapon_idle_anim() -> String:
	if is_weapon_sheathed:
		return "Idle_Loop"
	# The Vane Stance uses a low, coiled braced guard distinct from all 3 Iron Ward weapon stances!
	if is_vane_stance:
		return "mixamo/Sword_And_Shield_Block_Idle"
	match _get_weapon_style():
		WeaponData.WeaponStyle.CLEAVER:
			return "mixamo/Great_Sword_Idle"
		WeaponData.WeaponStyle.POLEARM:
			return "mixamo/Polearm_2H_Idle"
		_:
			return "Sword_Idle"


func set_input_locked(locked: bool) -> void:
	_input_locked = locked
	if locked:
		is_guarding = false
		_lmb_held = false
		_buffered_action = ""


func start_cinematic_shot(
	start_pos: Vector3,
	end_pos: Vector3,
	look_target: Vector3,
	fov: float = 50.0,
	dolly_speed: float = 1.4,
	snap: bool = true
) -> void:
	## Clean-cut + smooth dolly look_at on dedicated CinematicCamera (100% isolated from SpringArm3D!)
	if _cine_camera == null:
		return
	_cine_cam_active = true
	_cine_end_pos = end_pos
	_cine_look_target = look_target
	_cine_cam_fov = fov
	_cine_dolly_speed = dolly_speed
	_cine_camera.make_current()
	if snap:
		_cine_camera.global_position = start_pos
		_cine_camera.fov = fov
		if start_pos.distance_squared_to(look_target) > 0.001:
			_cine_camera.look_at(look_target, Vector3.UP)


func update_cinematic_look(look_target: Vector3) -> void:
	_cine_look_target = look_target


func get_active_camera() -> Camera3D:
	if _cine_cam_active and _cine_camera != null:
		return _cine_camera
	return camera


func release_cinematic_camera() -> void:
	if not _cine_cam_active:
		return
	_cine_cam_active = false
	camera.make_current()
	camera.position = _base_cam_offset
	camera.rotation = Vector3.ZERO
	_target_fov = 66.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if locked_target == null and not _cine_cam_active and not _input_locked:
			camera_pivot.rotate_y(-event.relative.x * mouse_sensitivity)
			spring_arm.rotate_x(-event.relative.y * mouse_sensitivity)
			spring_arm.rotation.x = clampf(
				spring_arm.rotation.x,
				deg_to_rad(min_pitch_deg),
				deg_to_rad(max_pitch_deg)
			)
	elif event is InputEventKey and event.pressed and not is_attacking and not is_jump_attacking and not is_executing and not is_blade_locked and not _input_locked:
		if event.keycode == KEY_1:
			_ensure_weapon_drawn()
			equip_weapon(0, true)
		elif event.keycode == KEY_2:
			_ensure_weapon_drawn()
			equip_weapon(1, true)
		elif event.keycode == KEY_3:
			_ensure_weapon_drawn()
			equip_weapon(2, true)
		elif event.keycode == KEY_X:
			toggle_sheath()
		elif event.keycode == KEY_ESCAPE:
			Input.set_mouse_mode(
				Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
			)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.set_mouse_mode(
			Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and not is_attacking and not is_executing and not is_blade_locked and not _input_locked:
			equip_weapon(current_weapon_index - 1, true)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and not is_attacking and not is_executing and not is_blade_locked and not _input_locked:
			equip_weapon(current_weapon_index + 1, true)
		elif Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(delta: float) -> void:
	_update_camera_follow(delta)
	_update_camera_shake(delta)
	if _cine_cam_active and _cine_camera != null:
		_cine_camera.fov = lerpf(_cine_camera.fov, _cine_cam_fov, 10.0 * delta)
	else:
		camera.fov = lerpf(camera.fov, _target_fov, 10.0 * delta)
	_target_fov = lerpf(_target_fov, 66.0, 5.5 * delta)

	if is_dead:
		velocity.x = lerpf(velocity.x, 0.0, 8.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 8.0 * delta)
		_apply_gravity(delta)
		move_and_slide()
		return

	_update_timers(delta)
	_update_lock_on(delta)

	if is_blade_locked:
		_process_blade_lock(delta)
		_apply_gravity(delta)
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	if is_executing:
		velocity.x = lerpf(velocity.x, attack_lunge_vel.x, 14.0 * delta)
		velocity.z = lerpf(velocity.z, attack_lunge_vel.z, 14.0 * delta)
		attack_lunge_vel = attack_lunge_vel.lerp(Vector3.ZERO, 10.0 * delta)
		_apply_gravity(delta)
		move_and_slide()
		return

	if _input_locked:
		velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
		if not _cine_cam_active:
			_apply_gravity(delta)
			visuals.play_anim(_get_weapon_idle_anim(), 0.14, 1.0)
			move_and_slide()
		return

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
	elif _buffered_action == "weapon_art" and _can_attack_grounded():
		_buffered_action = ""
		_start_weapon_art()
	elif _buffered_action == "heavy" and _can_attack_grounded():
		_buffered_action = ""
		_start_heavy_attack()
	elif _buffered_action == "attack" and _can_attack_grounded():
		_buffered_action = ""
		_start_melee_attack()

	if hit_react_timer > 0.0:
		velocity.x = lerpf(velocity.x, knockback_vel.x, 12.0 * delta)
		velocity.z = lerpf(velocity.z, knockback_vel.z, 12.0 * delta)
		knockback_vel = knockback_vel.lerp(Vector3.ZERO, 9.5 * delta)
	elif heal_commit_timer > 0.0:
		velocity.x = lerpf(velocity.x, move_dir.x * 1.50, 10.0 * delta)
		velocity.z = lerpf(velocity.z, move_dir.z * 1.50, 10.0 * delta)
	elif is_dodging:
		var elapsed_frac := 1.0 - clampf(dodge_timer / maxf(dodge_duration_total, 0.01), 0.0, 1.0)
		var base_spd := stats.roll_speed if is_rolling else stats.dodge_speed
		var curve := lerpf(1.12, 0.25, elapsed_frac * elapsed_frac) if is_rolling else lerpf(1.15, 0.35, elapsed_frac)
		velocity.x = dodge_direction.x * base_spd * curve
		velocity.z = dodge_direction.z * base_spd * curve
	elif is_jump_attacking:
		velocity.x = lerpf(velocity.x, attack_lunge_vel.x, 8.0 * delta)
		velocity.z = lerpf(velocity.z, attack_lunge_vel.z, 8.0 * delta)
		velocity.y = minf(velocity.y, -11.5)
	elif is_attacking:
		velocity.x = lerpf(velocity.x, attack_lunge_vel.x, 14.0 * delta)
		velocity.z = lerpf(velocity.z, attack_lunge_vel.z, 14.0 * delta)
		attack_lunge_vel = attack_lunge_vel.lerp(Vector3.ZERO, 12.0 * delta)
	elif not is_on_floor() and (_air_time > 0.12 or velocity.y > 0.5):
		velocity.x = lerpf(velocity.x, move_dir.x * stats.move_speed * 0.92, 3.8 * delta)
		velocity.z = lerpf(velocity.z, move_dir.z * stats.move_speed * 0.92, 3.8 * delta)
		if move_dir.length() > 0.1:
			var air_angle := atan2(-move_dir.x, -move_dir.z)
			visuals.rotation.y = lerp_angle(visuals.rotation.y, air_angle, 5.0 * delta)
		if velocity.y < 1.2:
			visuals.play_anim("Jump_Loop", 0.14, 1.0)
	else:
		var is_sprinting := _shift_held and _shift_hold_time >= 0.18 and move_dir.length() > 0.1 and stamina > 4.0 and not is_guarding
		_is_sprinting_now = is_sprinting
		var target_speed := stats.sprint_speed if is_sprinting else (stats.move_speed * (0.86 if is_vane_stance else 1.0))
		if is_guarding:
			target_speed = stats.guard_move_speed
		if is_sprinting:
			_spend_stamina(13.0 * delta)

		velocity.x = lerpf(velocity.x, move_dir.x * target_speed, stats.acceleration * delta)
		velocity.z = lerpf(velocity.z, move_dir.z * target_speed, stats.acceleration * delta)

		var horiz_speed := Vector2(velocity.x, velocity.z).length()
		var local_strafe_dir := 0

		if locked_target != null and not is_sprinting and move_dir.length() > 0.1:
			var to_t := locked_target.global_position - global_position
			to_t.y = 0.0
			if to_t.length() > 0.2:
				var fwd_t := to_t.normalized()
				var right_t := fwd_t.cross(Vector3.UP).normalized()
				var fwd_dot := move_dir.dot(fwd_t)
				var right_dot := move_dir.dot(right_t)
				if absf(right_dot) > absf(fwd_dot) * 0.85:
					local_strafe_dir = 1 if right_dot > 0.0 else -1
					_face_target(locked_target, stats.rotation_speed * delta)
				elif fwd_dot >= -0.25 or is_guarding:
					_face_target(locked_target, stats.rotation_speed * delta)
				else:
					var retreat_angle := atan2(-move_dir.x, -move_dir.z)
					visuals.rotation.y = lerp_angle(visuals.rotation.y, retreat_angle, stats.rotation_speed * delta)
			else:
				_face_target(locked_target, stats.rotation_speed * delta)
		elif is_guarding and locked_target != null and horiz_speed < 0.35:
			_face_target(locked_target, stats.rotation_speed * delta)
		elif move_dir.length() > 0.1:
			var target_angle := atan2(-move_dir.x, -move_dir.z)
			visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, stats.rotation_speed * delta)
		elif locked_target != null:
			_face_target(locked_target, stats.rotation_speed * delta)

		# Weapon & Vane Stance distinct physical locomotion (relaxed unarmed stride when sheathed!)
		var w_style := _get_weapon_style()
		var use_heavy_stance := (not is_weapon_sheathed) and (is_vane_stance or (w_style == WeaponData.WeaponStyle.CLEAVER))
		var is_one_handed := (not is_weapon_sheathed) and (not is_vane_stance) and (w_style == WeaponData.WeaponStyle.LONGSWORD)
		if _jump_land_timer > 0.0 and horiz_speed < 1.2:
			pass
		elif is_guarding and horiz_speed < 0.30:
			visuals.play_anim("Sword_Block", 0.08, 1.0)
			_footstep_timer = 0.14
		elif horiz_speed > 0.28:
			if is_weapon_sheathed:
				if is_sprinting and horiz_speed > 5.0:
					var sp_r := clampf(horiz_speed / NATIVE_SPRINT_SPEED, 0.96, 1.20)
					visuals.play_anim("Sprint_Loop", 0.12, sp_r)
					_tick_footsteps(delta, 0.36 / sp_r, true)
				elif horiz_speed < 2.25:
					var wk_r := clampf(horiz_speed / 1.50, 0.80, 1.22)
					visuals.play_anim("Walk_Loop", 0.14, wk_r)
					_tick_footsteps(delta, 0.62 / wk_r, false)
				else:
					var jg_r := clampf(horiz_speed / 3.65, 0.88, 1.18)
					visuals.play_anim("Jog_Fwd_Loop", 0.12, jg_r)
					_tick_footsteps(delta, 0.44 / jg_r, false)
			elif local_strafe_dir != 0:
				var native_str := NATIVE_2H_STRAFE_SPEED if use_heavy_stance else NATIVE_1H_STRAFE_SPEED
				var strafe_rate := clampf(horiz_speed / native_str, 0.82, 1.18)
				var strafe_anim := ""
				if use_heavy_stance:
					strafe_anim = "mixamo/Great_Sword_Strafe_Right" if local_strafe_dir > 0 else "mixamo/Great_Sword_Strafe_Left"
				else:
					strafe_anim = "mixamo/Sword_1H_Strafe_Right" if local_strafe_dir > 0 else "mixamo/Sword_1H_Strafe_Left"
				visuals.play_anim(strafe_anim, 0.10, strafe_rate)
				_tick_footsteps(delta, 0.38 / strafe_rate, false)
			elif is_guarding or horiz_speed < 2.05:
				var native_w := NATIVE_2H_WALK_SPEED if use_heavy_stance else NATIVE_1H_WALK_SPEED
				var walk_rate := clampf(horiz_speed / native_w, 0.80, 1.28)
				var walk_anim := "mixamo/Great_Sword_Walk" if use_heavy_stance else "Walk"
				visuals.play_anim(walk_anim, 0.12, walk_rate)
				_tick_footsteps(delta, 0.66 / walk_rate, false)
			elif is_sprinting and horiz_speed > 5.0:
				if use_heavy_stance:
					var h_sprint_rate := clampf(horiz_speed / NATIVE_SPRINT_SPEED, 1.02, 1.22)
					visuals.play_anim("mixamo/Great_Sword_Run", 0.10, h_sprint_rate)
					_tick_footsteps(delta, 0.34 / h_sprint_rate, true)
				else:
					var sprint_rate := clampf(horiz_speed / NATIVE_SPRINT_SPEED, 1.05, 1.28)
					visuals.play_anim("Sprint", 0.10, sprint_rate)
					_tick_footsteps(delta, 0.36 / sprint_rate, true)
			else:
				if use_heavy_stance:
					var h_run_rate := clampf(horiz_speed / NATIVE_2H_RUN_SPEED, 0.84, 1.06)
					visuals.play_anim("mixamo/Great_Sword_Run", 0.12, h_run_rate)
					_tick_footsteps(delta, 0.35 / h_run_rate, false)
				elif is_one_handed:
					var run_rate := clampf(horiz_speed / NATIVE_1H_RUN_SPEED, 0.88, 1.12)
					visuals.play_anim("mixamo/Sword_1H_Run", 0.12, run_rate)
					_tick_footsteps(delta, 0.38 / run_rate, false)
				else:
					var jog_rate := clampf(horiz_speed / 3.45, 0.92, 1.30)
					visuals.play_anim("Jog_Fwd", 0.12, jog_rate)
					_tick_footsteps(delta, 0.48 / jog_rate, false)
		else:
			visuals.play_anim(_get_weapon_idle_anim(), 0.16, 1.0)
			_footstep_timer = 0.14

	move_and_slide()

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
	CombatVFX.play_sfx_2d(self, SFX_STEP, -9.5, 0.72, 0.84)
	if is_jump_attacking:
		is_jump_attacking = false
		_finish_jump_plunge_slam()
	elif not is_attacking and not is_dodging and hit_react_timer <= 0.0:
		_jump_land_timer = 0.16
		visuals.play_anim("Jump_Land", 0.06, 2.2, true)


func _tick_footsteps(delta: float, step_interval: float, is_heavy_stride: bool = false) -> void:
	if not is_on_floor():
		return
	_footstep_timer -= delta
	if _footstep_timer <= 0.0:
		_footstep_timer = maxf(0.24, step_interval)
		var vol := -13.5 if is_heavy_stride else -16.5
		CombatVFX.play_sfx_2d(self, SFX_STEP, vol, 0.84, 1.12)


func _face_target(target_node: Node3D, weight: float) -> void:
	var to_target := target_node.global_position - global_position
	to_target.y = 0.0
	if to_target.length() > 0.1:
		var face_angle := atan2(-to_target.x, -to_target.z)
		visuals.rotation.y = lerp_angle(visuals.rotation.y, face_angle, weight)


func _buffer_action(action_name: String) -> void:
	_buffered_action = action_name
	_buffer_timer = 0.22


func _can_jump() -> bool:
	if is_dead or is_dodging or is_attacking or is_executing or is_blade_locked or hit_react_timer > 0.0 or heal_commit_timer > 0.0:
		return false
	if stamina < stats.jump_stamina_cost:
		return false
	return is_on_floor() or _coyote_timer > 0.0


func _can_attack_grounded() -> bool:
	return not is_attacking and not is_dodging and not is_jump_attacking and not is_executing and not is_blade_locked and hit_react_timer <= 0.0 and heal_commit_timer <= 0.0 and is_on_floor()


func _find_deathblow_target() -> Node3D:
	var best: Node3D = null
	var best_dist: float = 4.1
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node3D and node.has_method("is_staggered_for_deathblow") and node.is_staggered_for_deathblow():
			var d := global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best = node as Node3D
	return best


func _handle_combat_inputs(delta: float, move_dir: Vector3) -> void:
	if Input.is_action_just_pressed("lock_on"):
		_toggle_lock_on()

	if Input.is_action_just_pressed("jump"):
		if _can_jump():
			_start_jump(move_dir)
		else:
			_buffer_action("jump")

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

	# The Vane Stance Shift [Q] (or mid-chain Stance-Shift Strike)
	if Input.is_action_just_pressed("toggle_stance") and not is_jump_attacking and not is_executing:
		if not vane_stance_unlocked:
			CombatVFX.play_sfx_2d(self, SFX_STEP, -6.0, 0.72, 0.78)
		else:
			var can_morph := _morph_cooldown <= 0.0 and is_on_floor() and ((is_attacking and can_dodge_cancel) or _post_dodge_counter_timer > 0.0 or _clash_counter_timer > 0.0)
			if can_morph:
				_start_stance_shift_strike()
			elif not is_attacking:
				is_vane_stance = not is_vane_stance
				_apply_stance_visuals()
				stance_changed.emit(is_vane_stance)
				CombatVFX.spawn_dodge_dust(self, global_position)
				CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, -4.5, 0.86 if is_vane_stance else 1.08, 0.94 if is_vane_stance else 1.16)
				visuals.play_anim(_get_weapon_idle_anim(), 0.14, 1.0, true)

	# Legacy Finisher — Vane Reckoning [R] (Requires all 3 earned Resolve Charges = 300!)
	if Input.is_action_just_pressed("awakening") and not is_executing and not is_blade_locked:
		if resolve >= stats.max_resolve and _can_attack_grounded():
			_start_vane_reckoning()
		else:
			CombatVFX.play_sfx_2d(self, SFX_STEP, -6.0, 0.70, 0.76)

	# Field Injector [F]
	if Input.is_action_just_pressed("heal") and _can_attack_grounded():
		if health_comp.use_injector():
			heal_commit_timer = 0.44
			visuals.play_anim("Consume", 0.08, 1.75, true)
			player_healed.emit()

	# Sekiro Guard / Deflect [RMB]
	if Input.is_action_just_pressed("guard") and not is_dodging and not is_jump_attacking and hit_react_timer <= 0.0 and heal_commit_timer <= 0.0 and is_on_floor():
		if not is_attacking or can_dodge_cancel:
			if is_attacking:
				_attack_seq_id += 1
				is_attacking = false
				hitbox.deactivate()
			_ensure_weapon_drawn()
			is_guarding = true
			guard_press_time = Time.get_ticks_msec() / 1000.0
			visuals.play_anim("Sword_Block", 0.06, 1.25, true)
	elif Input.is_action_just_released("guard") and is_guarding:
		is_guarding = false

	# Dedicated Weapon Art [Z] (Requires 1 Full Resolve Charge = 100!)
	if Input.is_action_just_pressed("weapon_art"):
		_ensure_weapon_drawn()
		if is_guarding:
			is_guarding = false
		if _can_attack_grounded():
			_start_weapon_art()
		else:
			_buffer_action("weapon_art")

	# Heavy Cleave [V]
	if Input.is_action_just_pressed("attack_heavy"):
		_ensure_weapon_drawn()
		if is_guarding:
			is_guarding = false
		if not is_on_floor() and not is_jump_attacking:
			_start_jump_plunge_attack()
		elif _can_attack_grounded():
			_start_heavy_attack()
		else:
			_buffer_action("heavy")

	# LMB: Zero-Lag Light Attack | RMB+LMB = Weapon Art (1 Resolve Charge) | Near Staggered Boss = Visceral Deathblow
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if Input.is_action_just_pressed("attack_light"):
			_ensure_weapon_drawn()
			if is_guarding and _can_attack_grounded():
				is_guarding = false
				_start_weapon_art()
			elif not is_on_floor() and not is_jump_attacking and hit_react_timer <= 0.0:
				is_guarding = false
				_start_jump_plunge_attack()
			else:
				is_guarding = false
				var deathblow_target := _find_deathblow_target() if _can_attack_grounded() else null
				if deathblow_target != null:
					_start_visceral_execution(deathblow_target)
				else:
					_lmb_held = true
					_lmb_hold_time = 0.0
					_lmb_heavy_fired = false
					if _can_attack_grounded():
						_start_melee_attack()
					else:
						_buffer_action("attack")
		elif Input.is_action_pressed("attack_light") and _lmb_held and not _lmb_heavy_fired:
			_lmb_hold_time += delta
			if _lmb_hold_time >= 0.32:
				if _can_attack_grounded():
					_lmb_heavy_fired = true
					_start_heavy_attack()
				else:
					_buffered_action = "heavy"
					_buffer_timer = 0.40
					_lmb_heavy_fired = true
		elif Input.is_action_just_released("attack_light"):
			_lmb_held = false
			_lmb_hold_time = 0.0
			_lmb_heavy_fired = false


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
	visuals.play_anim("Jump_Start", 0.05, 1.9, true)
	CombatVFX.spawn_dodge_dust(self, global_position)
	CombatVFX.play_sfx(self, SFX_DODGE, global_position, -5.0, 1.12, 1.24)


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
	velocity.y = minf(velocity.y, -9.8)

	var hit := CombatHit.new()
	var base_dmg := current_weapon.base_damage if current_weapon else stats.human_damage
	var base_post := current_weapon.posture_damage if current_weapon else stats.human_posture_damage
	hit.damage = base_dmg * (1.75 if is_vane_stance else 1.55)
	hit.posture_damage = base_post * 2.10
	hit.knockback = 8.5
	hit.hit_stop = 0.095
	hit.is_heavy = true
	hit.is_vane_stance = is_vane_stance
	hit.poise_break_mult = 1.8
	hit.attacker = self
	hit.swing_dir = Vector3.DOWN

	visuals.play_anim("mixamo/Great_Sword_Slash", 0.05, 1.45, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -1.0, 0.80, 0.90)
	hitbox.activate(hit)
	_flash_slash_trail(0.34)


func _finish_jump_plunge_slam() -> void:
	var my_seq := _attack_seq_id
	CombatVFX.spawn_ground_shockwave(self, global_position - visuals.global_transform.basis.z.normalized() * 0.9, 3.4)
	add_camera_shake(0.24)
	await get_tree().create_timer(0.11).timeout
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
	var cost := (w_stam * 1.55) if is_vane_stance else w_stam
	if stamina < cost:
		return
	_spend_stamina(cost)

	is_attacking = true
	can_dodge_cancel = false
	_active_art_tag = ""
	var is_clash_counter := _clash_counter_timer > 0.0
	var is_dodge_counter := _post_dodge_counter_timer > 0.0 and not is_clash_counter
	var is_running_slash := _is_sprinting_now and not is_dodge_counter and not is_clash_counter
	_post_dodge_counter_timer = 0.0
	_clash_counter_timer = 0.0

	if is_dodge_counter or is_running_slash or is_clash_counter:
		combo_step = 1
	else:
		combo_step = (combo_step % 3) + 1
	combo_reset_timer = 1.35
	_attack_seq_id += 1
	var my_seq := _attack_seq_id

	if locked_target != null:
		_face_target(locked_target, 1.0)

	var forward := -visuals.global_transform.basis.z.normalized()
	var right := visuals.global_transform.basis.x.normalized()
	if is_clash_counter:
		attack_lunge_vel = forward * 5.8
	elif is_running_slash:
		attack_lunge_vel = forward * 5.4
	elif is_dodge_counter:
		attack_lunge_vel = forward * 4.4
	else:
		attack_lunge_vel = forward * (4.4 if (combo_step == 3 or is_vane_stance) else 2.5)

	var hit := CombatHit.new()
	var base_dmg := current_weapon.base_damage if current_weapon else stats.human_damage
	var base_post := current_weapon.posture_damage if current_weapon else stats.human_posture_damage
	var dmg := (base_dmg * 1.28) if is_vane_stance else base_dmg
	var post := (base_post * 1.35) if is_vane_stance else base_post
	if is_clash_counter:
		dmg *= 1.35
		post *= 1.45
		hit.poise_break_mult = 1.55
	elif is_running_slash:
		dmg *= 1.20
		post *= 1.22
	elif is_dodge_counter:
		dmg *= 1.18
		post *= 1.22
	elif combo_step == 3:
		dmg *= 1.36
		post *= 1.45
		hit.poise_break_mult = 1.40
	if is_vane_stance:
		hit.poise_break_mult *= 1.35
	hit.damage = dmg
	hit.posture_damage = post
	var base_kb := current_weapon.knockback if current_weapon else 4.0
	hit.knockback = base_kb * (1.55 if (combo_step == 3 or is_vane_stance) else 1.0)
	hit.hit_stop = (current_weapon.hit_stop if current_weapon else 0.055) * (1.45 if (combo_step == 3 or is_vane_stance) else 1.12)
	hit.is_vane_stance = is_vane_stance
	hit.is_heavy = is_vane_stance and combo_step == 3
	hit.is_dodge_counter = is_dodge_counter
	hit.combo_step = combo_step
	hit.attacker = self
	hit.swing_dir = (right if (combo_step % 2 == 1) else -right) + forward * 0.35

	# Weighty, deliberate Soulsborne martial timing (NOT frantic 2.2x-2.6x speed!)
	var w_spd := current_weapon.swing_speed_mult if current_weapon else 1.0
	var w_style := _get_weapon_style()
	var anim_name := "mixamo/Master_Slash_Inward"
	var anim_speed := 1.55 * w_spd
	var windup := 0.16 / w_spd
	var active := 0.20 / w_spd
	var recovery := 0.18 / w_spd

	if is_vane_stance:
		# Custom 3-Hit Ancestral Vane Lineage Combo: Lunging Draw-Cut -> Turning Bone-Breaker -> Spinning Overhead Guillotine!
		match combo_step:
			1:
				anim_name = "Sword_Dash"
				anim_speed = 1.24
				windup = 0.21
				active = 0.22
				recovery = 0.20
			2:
				anim_name = "mixamo/Warlord_Heavy_Sweep"
				anim_speed = 1.32
				windup = 0.23
				active = 0.22
				recovery = 0.21
			_:
				anim_name = "mixamo/Great_Sword_High_Spin_Attack"
				anim_speed = 1.26
				windup = 0.27
				active = 0.24
				recovery = 0.26
	elif is_running_slash or is_clash_counter:
		match w_style:
			WeaponData.WeaponStyle.CLEAVER:
				anim_name = "mixamo/Great_Sword_Slash"
				anim_speed = 1.32
				windup = 0.22
				active = 0.22
				recovery = 0.20
			WeaponData.WeaponStyle.POLEARM:
				anim_name = "mixamo/Polearm_Thrust"
				anim_speed = 1.65
				windup = 0.16
				active = 0.21
				recovery = 0.18
			_:
				anim_name = "mixamo/Sword_And_Shield_Attack"
				anim_speed = 1.68
				windup = 0.15
				active = 0.20
				recovery = 0.17
	elif is_dodge_counter:
		match w_style:
			WeaponData.WeaponStyle.CLEAVER:
				anim_name = "mixamo/Warlord_Heavy_Sweep"
				anim_speed = 1.38
				windup = 0.21
				active = 0.22
				recovery = 0.20
			WeaponData.WeaponStyle.POLEARM:
				anim_name = "mixamo/Polearm_Thrust"
				anim_speed = 1.68
				windup = 0.15
				active = 0.20
				recovery = 0.17
			_:
				anim_name = "mixamo/Master_Slash_Outward"
				anim_speed = 1.68
				windup = 0.14
				active = 0.19
				recovery = 0.16
	elif w_style == WeaponData.WeaponStyle.CLEAVER:
		match combo_step:
			1:
				anim_name = "mixamo/Great_Sword_Slash"
				anim_speed = 1.20
				windup = 0.25
				active = 0.24
				recovery = 0.24
			2:
				anim_name = "mixamo/Great_Sword_High_Spin_Attack"
				anim_speed = 1.32
				windup = 0.28
				active = 0.25
				recovery = 0.24
			_:
				anim_name = "mixamo/Great_Sword_Slash"
				anim_speed = 1.14
				windup = 0.28
				active = 0.26
				recovery = 0.26
	elif w_style == WeaponData.WeaponStyle.POLEARM:
		match combo_step:
			1:
				anim_name = "mixamo/Polearm_Thrust"
				anim_speed = 1.56
				windup = 0.17
				active = 0.21
				recovery = 0.19
			2:
				anim_name = "mixamo/Warlord_Heavy_Sweep"
				anim_speed = 1.42
				windup = 0.22
				active = 0.22
				recovery = 0.20
			_:
				anim_name = "mixamo/Polearm_Thrust"
				anim_speed = 1.44
				windup = 0.20
				active = 0.23
				recovery = 0.22
	else:
		# Vanguard 1H Iron Ward Form: crisp, grounded Highland bladework
		match combo_step:
			1:
				anim_name = "mixamo/Master_Slash_Inward"
				anim_speed = 1.58
				windup = 0.15
				active = 0.19
				recovery = 0.16
			2:
				anim_name = "mixamo/Master_Slash_Outward"
				anim_speed = 1.58
				windup = 0.14
				active = 0.19
				recovery = 0.16
			_:
				anim_name = "mixamo/Sword_And_Shield_Attack"
				anim_speed = 1.54
				windup = 0.18
				active = 0.21
				recovery = 0.20

	visuals.play_anim(anim_name, 0.06, anim_speed, true)
	var sw_sfx := (current_weapon.swing_sfx_a if (combo_step % 2 == 1) else current_weapon.swing_sfx_b) if current_weapon else SFX_SLASH
	CombatVFX.play_sfx(self, sw_sfx, weapon_root.global_position, -1.5, 0.84 if is_vane_stance else 0.94, 0.92 if is_vane_stance else 1.04)
	_run_attack_windows(my_seq, hit, windup, active, recovery, is_vane_stance and combo_step == 3, false)


func _start_heavy_attack() -> void:
	var h_cost := current_weapon.heavy_stamina_cost if current_weapon else stats.heavy_stamina_cost
	if stamina < h_cost:
		return
	_spend_stamina(h_cost)

	is_attacking = true
	can_dodge_cancel = false
	_active_art_tag = ""
	combo_step = 0
	_attack_seq_id += 1
	var my_seq := _attack_seq_id

	if locked_target != null:
		_face_target(locked_target, 1.0)

	var forward := -visuals.global_transform.basis.z.normalized()
	attack_lunge_vel = forward * 5.0

	# Vane Stance Heavy spends 35 Resolve to launch a grounded silver Wind-Shear Crescent!
	var fire_wind_wave := is_vane_stance and resolve >= stats.vane_wave_resolve_cost
	if fire_wind_wave:
		_spend_resolve(stats.vane_wave_resolve_cost)

	var hit := CombatHit.new()
	var base_dmg := current_weapon.base_damage if current_weapon else stats.human_damage
	var base_post := current_weapon.posture_damage if current_weapon else stats.human_posture_damage
	hit.damage = base_dmg * (1.85 if is_vane_stance else 1.65)
	hit.posture_damage = base_post * (2.15 if is_vane_stance else 1.85)
	hit.knockback = (current_weapon.knockback if current_weapon else 5.0) * 1.95
	hit.hit_stop = 0.105
	hit.is_heavy = true
	hit.is_vane_stance = is_vane_stance
	hit.poise_break_mult = 1.95
	hit.attacker = self
	hit.swing_dir = forward + visuals.global_transform.basis.x.normalized() * 0.65

	var w_style := _get_weapon_style()
	var heavy_anim := "mixamo/Sword_And_Shield_Slash"
	var heavy_anim_spd := 1.30
	var h_windup := 0.28
	if is_vane_stance:
		heavy_anim = "mixamo/Great_Sword_Slash"
		heavy_anim_spd = 1.18
		h_windup = 0.30
	else:
		match w_style:
			WeaponData.WeaponStyle.CLEAVER:
				heavy_anim = "mixamo/Great_Sword_High_Spin_Attack"
				heavy_anim_spd = 1.18
				h_windup = 0.34
			WeaponData.WeaponStyle.POLEARM:
				heavy_anim = "mixamo/Warlord_Heavy_Sweep"
				heavy_anim_spd = 1.24
				h_windup = 0.29
			_:
				heavy_anim = "mixamo/Sword_And_Shield_Slash"
				heavy_anim_spd = 1.32
				h_windup = 0.26
	visuals.play_anim(heavy_anim, 0.07, heavy_anim_spd, true)
	var h_sfx := current_weapon.swing_sfx_b if current_weapon else SFX_SLASH
	CombatVFX.play_sfx(self, h_sfx, weapon_root.global_position, 0.6, 0.78, 0.88)
	_run_attack_windows(my_seq, hit, h_windup, 0.24, 0.26, true, fire_wind_wave)


func _start_weapon_art() -> void:
	## Earned Weapon Arts: Requires 1 full Resolve Charge (100) + stamina + committed windup (ZERO spam!)
	if resolve < stats.art_resolve_cost:
		CombatVFX.play_sfx_2d(self, SFX_STEP, -5.0, 0.70, 0.76)
		return
	var cost := current_weapon.art_stamina_cost if current_weapon else 24.0
	if stamina < cost:
		return
	_spend_resolve(stats.art_resolve_cost)
	_spend_stamina(cost)

	is_attacking = true
	can_dodge_cancel = false
	combo_step = 0
	_attack_seq_id += 1
	var my_seq := _attack_seq_id

	if locked_target != null:
		_face_target(locked_target, 1.0)

	var style := _get_weapon_style()
	match style:
		WeaponData.WeaponStyle.CLEAVER:
			_run_art_tectonic_sundering(my_seq)
		WeaponData.WeaponStyle.POLEARM:
			_run_art_phantom_impale(my_seq)
		_:
			_run_art_ashen_cross(my_seq)


func _run_art_ashen_cross(my_seq: int) -> void:
	## Vanguard Art (1 Resolve): Committed coiled draw (0.30s) -> fast steel cross-step -> delayed razor after-cut!
	_active_art_tag = "ashen_cross"
	visuals.play_anim("Sword_Block", 0.06, 1.1, true)
	CombatVFX.spawn_weapon_glint(self, weapon_root.global_position)
	CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, -1.0, 1.18, 1.28)

	await get_tree().create_timer(0.30).timeout
	if my_seq != _attack_seq_id or is_dead or not is_attacking:
		return

	if locked_target != null:
		_face_target(locked_target, 1.0)
	var forward := -visuals.global_transform.basis.z.normalized()
	var start_pos := global_position
	attack_lunge_vel = forward * 14.5
	is_invulnerable = true
	_target_fov = 70.5

	var hit := CombatHit.new()
	var base_dmg := current_weapon.base_damage if current_weapon else 19.0
	var base_post := current_weapon.posture_damage if current_weapon else 22.0
	hit.damage = base_dmg * 1.45
	hit.posture_damage = base_post * 1.65
	hit.knockback = 5.8
	hit.hit_stop = 0.095
	hit.is_heavy = true
	hit.is_weapon_art = true
	hit.is_vane_stance = is_vane_stance
	hit.poise_break_mult = 1.9
	hit.attacker = self
	hit.swing_dir = forward + visuals.global_transform.basis.x.normalized()

	visuals.play_anim("mixamo/Master_Slash_Inward", 0.04, 1.85, true)
	CombatVFX.spawn_dodge_dust(self, start_pos)
	CombatVFX.play_sfx(self, SFX_DODGE, global_position, 1.0, 1.08, 1.18)
	CombatVFX.play_sfx(self, SFX_CRESCENT_WAVE, global_position, 0.0, 1.02, 1.12)
	hitbox.activate(hit)
	_flash_slash_trail(0.28)

	await get_tree().create_timer(0.16).timeout
	if my_seq != _attack_seq_id:
		is_invulnerable = false
		return
	visuals.play_anim("mixamo/Master_Slash_Outward", 0.04, 1.85, true)
	var cross_pos := start_pos + forward * 3.0 + Vector3(0.0, 1.35, 0.0)
	CombatVFX.spawn_cross_slash_aftercut(self, cross_pos, forward)

	await get_tree().create_timer(0.12).timeout
	is_invulnerable = false
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	can_dodge_cancel = true

	_trigger_ashen_cross_aftercuts(cross_pos, forward, base_dmg * 0.55, base_post * 0.70)

	await get_tree().create_timer(0.26).timeout
	if my_seq != _attack_seq_id or is_dead:
		return
	is_attacking = false
	can_dodge_cancel = false


func _trigger_ashen_cross_aftercuts(cross_pos: Vector3, forward: Vector3, cut_dmg: float, cut_post: float) -> void:
	await get_tree().create_timer(0.20).timeout
	if not is_inside_tree() or is_dead:
		return
	CombatVFX.spawn_cross_slash_aftercut(self, cross_pos, forward)
	CombatVFX.play_sfx(self, SFX_HIT, cross_pos, 1.0, 1.12, 1.24)
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node3D and node.has_method("is_alive") and node.is_alive():
			var d := Vector2(node.global_position.x - cross_pos.x, node.global_position.z - cross_pos.z).length()
			if d <= 3.8:
				var hb := node.get_node_or_null("Hurtbox3D") as Hurtbox3D
				if hb:
					var h := CombatHit.new()
					h.damage = cut_dmg
					h.posture_damage = cut_post
					h.knockback = 4.0
					h.hit_stop = 0.06
					h.is_weapon_art = true
					h.is_vane_stance = is_vane_stance
					h.poise_break_mult = 1.35
					h.attacker = self
					h.hit_position = node.global_position + Vector3(0.0, 1.5, 0.0)
					h.swing_dir = forward.cross(Vector3.UP)
					hb.receive_hit(h)
					CombatVFX.spawn_directional_slash_impact(self, h.hit_position, h.swing_dir, false, true)
					health_comp.siphon_heal(8.0)


func _run_art_tectonic_sundering(my_seq: int) -> void:
	## Marrow-Cleaver Art (1 Resolve): Committed heavy leap slam -> 3 matte basalt/stone rubble ruptures!
	_active_art_tag = "tectonic_sundering"
	_super_armor_timer = 0.55
	var forward := -visuals.global_transform.basis.z.normalized()
	attack_lunge_vel = forward * 7.2
	visuals.play_anim("mixamo/Great_Sword_High_Spin_Attack", 0.06, 1.24, true)
	CombatVFX.play_sfx(self, current_weapon.swing_sfx_b if current_weapon else SFX_SLASH, weapon_root.global_position, 1.2, 0.72, 0.80)

	var base_dmg := current_weapon.base_damage if current_weapon else 31.0
	var base_post := current_weapon.posture_damage if current_weapon else 38.0
	var hit := CombatHit.new()
	hit.damage = base_dmg * 1.55
	hit.posture_damage = base_post * 1.85
	hit.knockback = 9.8
	hit.hit_stop = 0.12
	hit.is_heavy = true
	hit.is_weapon_art = true
	hit.is_vane_stance = is_vane_stance
	hit.poise_break_mult = 2.4
	hit.attacker = self
	hit.swing_dir = Vector3.DOWN + forward * 0.4

	await get_tree().create_timer(0.36).timeout
	if my_seq != _attack_seq_id or is_dead or not is_attacking:
		return
	hitbox.activate(hit)
	_flash_slash_trail(0.24)
	var slam_origin := global_position + forward * 1.4
	CombatVFX.play_sfx(self, SFX_BONE_ERUPT, slam_origin, 2.5, 0.88, 0.98)
	CombatVFX.spawn_ground_shockwave(self, slam_origin, 4.2)
	add_directional_camera_kick(-forward, 0.28, -2.6)

	_spawn_tectonic_pillar_line(global_position, forward, base_dmg * 0.75, base_post * 0.95)

	await get_tree().create_timer(0.22).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	can_dodge_cancel = true

	await get_tree().create_timer(0.30).timeout
	if my_seq != _attack_seq_id or is_dead:
		return
	is_attacking = false
	can_dodge_cancel = false


func _spawn_tectonic_pillar_line(origin: Vector3, forward: Vector3, pillar_dmg: float, pillar_post: float) -> void:
	var hit_enemies: Array[Node] = []
	for i in range(3):
		var p_pos := origin + forward * (2.4 + float(i) * 2.1)
		p_pos.y = origin.y
		CombatVFX.spawn_bone_spike_pillar(self, p_pos, 1.9 + float(i) * 0.18, Color(0.34, 0.33, 0.33), true)
		for node in get_tree().get_nodes_in_group("enemies"):
			if node is Node3D and node.has_method("is_alive") and node.is_alive() and not (node in hit_enemies):
				var d := Vector2(node.global_position.x - p_pos.x, node.global_position.z - p_pos.z).length()
				if d <= 2.35:
					hit_enemies.append(node)
					var hb := node.get_node_or_null("Hurtbox3D") as Hurtbox3D
					if hb:
						var h := CombatHit.new()
						h.damage = pillar_dmg
						h.posture_damage = pillar_post
						h.knockback = 8.0
						h.hit_stop = 0.08
						h.is_heavy = true
						h.is_weapon_art = true
						h.is_vane_stance = is_vane_stance
						h.poise_break_mult = 2.2
						h.attacker = self
						h.hit_position = node.global_position + Vector3(0.0, 1.4, 0.0)
						h.swing_dir = Vector3.UP + forward * 0.3
						hb.receive_hit(h)
						CombatVFX.spawn_directional_slash_impact(self, h.hit_position, h.swing_dir, false, true)
						health_comp.siphon_heal(stats.siphon_per_hit)
		await get_tree().create_timer(0.09).timeout
		if not is_inside_tree():
			return


func _run_art_phantom_impale(my_seq: int) -> void:
	## Vein-Pike Art (1 Resolve): Committed armor-piercing comet lunge -> steel shock burst!
	_active_art_tag = "phantom_impale"
	var forward := -visuals.global_transform.basis.z.normalized()
	visuals.play_anim("mixamo/Polearm_2H_Idle", 0.06, 1.1, true)
	CombatVFX.spawn_weapon_glint(self, weapon_root.global_position)

	await get_tree().create_timer(0.28).timeout
	if my_seq != _attack_seq_id or is_dead or not is_attacking:
		return
	if locked_target != null:
		_face_target(locked_target, 1.0)
	forward = -visuals.global_transform.basis.z.normalized()
	attack_lunge_vel = forward * 14.0
	visuals.play_anim("mixamo/Polearm_Thrust", 0.05, 1.72, true)
	CombatVFX.play_sfx(self, SFX_CRESCENT_WAVE, weapon_root.global_position, 1.0, 1.06, 1.16)
	CombatVFX.spawn_dodge_dust(self, global_position)

	var base_dmg := current_weapon.base_damage if current_weapon else 23.0
	var base_post := current_weapon.posture_damage if current_weapon else 28.0
	var hit := CombatHit.new()
	hit.damage = base_dmg * 1.45
	hit.posture_damage = base_post * 1.75
	hit.knockback = 7.2
	hit.hit_stop = 0.105
	hit.is_heavy = true
	hit.is_weapon_art = true
	hit.is_vane_stance = is_vane_stance
	hit.poise_break_mult = 2.2
	hit.attacker = self
	hit.swing_dir = forward

	await get_tree().create_timer(0.14).timeout
	if my_seq != _attack_seq_id or is_dead or not is_attacking:
		return
	hitbox.activate(hit)
	_flash_slash_trail(0.24)
	_target_fov = 71.0

	await get_tree().create_timer(0.22).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	can_dodge_cancel = true

	await get_tree().create_timer(0.24).timeout
	if my_seq != _attack_seq_id or is_dead:
		return
	is_attacking = false
	can_dodge_cancel = false


func _schedule_phantom_impale_rupture(target_node: Node3D) -> void:
	if target_node == null or not is_instance_valid(target_node):
		return
	await get_tree().create_timer(0.30).timeout
	if not is_inside_tree() or not is_instance_valid(target_node):
		return
	if target_node.has_method("is_alive") and not target_node.is_alive():
		return
	var pos := target_node.global_position + Vector3(0.0, 1.5, 0.0)
	CombatVFX.spawn_directional_slash_impact(self, pos, Vector3.UP, false, true)
	CombatVFX.spawn_ground_shockwave(self, target_node.global_position, 3.4)
	CombatVFX.play_sfx(self, SFX_VISCERAL, pos, 0.5, 1.08, 1.18)
	var hb := target_node.get_node_or_null("Hurtbox3D") as Hurtbox3D
	if hb:
		var h := CombatHit.new()
		h.damage = 24.0
		h.posture_damage = 28.0
		h.knockback = 6.0
		h.hit_stop = 0.075
		h.is_weapon_art = true
		h.is_vane_stance = is_vane_stance
		h.poise_break_mult = 1.8
		h.attacker = self
		h.hit_position = pos
		h.swing_dir = Vector3.UP
		hb.receive_hit(h)
		health_comp.siphon_heal(18.0)


func _start_stance_shift_strike() -> void:
	## Bloodborne-style Transform Slash [Q] mid-chain: shifts between Iron Ward <-> The Vane Stance in motion!
	_morph_cooldown = 1.25
	is_vane_stance = not is_vane_stance
	_apply_stance_visuals()
	stance_changed.emit(is_vane_stance)

	_attack_seq_id += 1
	var my_seq := _attack_seq_id
	is_attacking = true
	can_dodge_cancel = false
	hitbox.deactivate()
	stamina = minf(stats.max_stamina, stamina + 14.0)
	stamina_changed.emit(stamina, stats.max_stamina)

	visuals.play_anim("mixamo/Master_Slash_Outward" if not is_vane_stance else "mixamo/Warlord_Heavy_Sweep", 0.05, 1.55, true)
	CombatVFX.spawn_dodge_dust(self, global_position)
	CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, -2.0, 0.88 if is_vane_stance else 1.10, 0.96 if is_vane_stance else 1.18)

	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node3D and node.has_method("is_alive") and node.is_alive():
			if global_position.distance_to(node.global_position) <= 3.8:
				var hb := node.get_node_or_null("Hurtbox3D") as Hurtbox3D
				if hb:
					var h := CombatHit.new()
					h.damage = 22.0
					h.posture_damage = 26.0
					h.knockback = 6.0
					h.hit_stop = 0.07
					h.is_vane_stance = is_vane_stance
					h.poise_break_mult = 1.5
					h.attacker = self
					h.hit_position = node.global_position + Vector3(0.0, 1.4, 0.0)
					h.swing_dir = (node.global_position - global_position).normalized()
					hb.receive_hit(h)
					CombatVFX.spawn_directional_slash_impact(self, h.hit_position, h.swing_dir, false, false)
					_add_resolve(stats.resolve_per_hit)

	await get_tree().create_timer(0.20).timeout
	if my_seq != _attack_seq_id:
		return
	can_dodge_cancel = true
	await get_tree().create_timer(0.16).timeout
	if my_seq != _attack_seq_id or is_dead:
		return
	is_attacking = false
	can_dodge_cancel = false


func _start_vane_reckoning() -> void:
	## Earned Legacy Finisher [R] at 3 Full Resolve Charges (300): grounded master-swordsman spinning cleave & shockwave!
	_spend_resolve(stats.max_resolve)
	is_executing = true
	is_attacking = true
	is_guarding = false
	_attack_seq_id += 1
	hitbox.deactivate()
	execution_state_changed.emit(true)

	if locked_target != null:
		_face_target(locked_target, 1.0)
	var fwd := -visuals.global_transform.basis.z.normalized()
	var right := visuals.global_transform.basis.x.normalized()

	# Grounded eye-level clean-cut side shot (NEVER looks at the sky!)
	var cam_start := global_position - fwd * 3.4 + right * 2.1 + Vector3(0.0, 1.72, 0.0)
	var cam_end := global_position - fwd * 2.8 + right * 1.7 + Vector3(0.0, 1.68, 0.0)
	var look_pt := global_position + fwd * 0.8 + Vector3(0.0, 1.38, 0.0)
	start_cinematic_shot(cam_start, cam_end, look_pt, 50.0, 1.5, true)

	visuals.play_anim("mixamo/Great_Sword_High_Spin_Attack", 0.05, 1.20, true)
	CombatVFX.spawn_weapon_glint(self, weapon_root.global_position)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, 2.0, 0.72, 0.80)

	await get_tree().create_timer(0.42, true, false, true).timeout
	if not is_inside_tree() or is_dead:
		release_cinematic_camera()
		is_executing = false
		execution_state_changed.emit(false)
		return

	CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, global_position, 3.0, 0.90, 0.98)
	CombatVFX.play_sfx(self, SFX_BONE_ERUPT, global_position, 2.5, 0.95, 1.05)
	CombatVFX.spawn_ground_shockwave(self, global_position + fwd * 1.5, 6.8)
	CombatVFX.spawn_blade_clash_burst(self, global_position + fwd * 1.6 + Vector3(0.0, 1.3, 0.0), true)
	add_camera_shake(0.42)
	_apply_hit_stop(0.14)

	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node3D and node.has_method("is_alive") and node.is_alive():
			if global_position.distance_to(node.global_position) <= 6.8:
				var hb := node.get_node_or_null("Hurtbox3D") as Hurtbox3D
				if hb:
					var h := CombatHit.new()
					h.damage = 85.0
					h.posture_damage = 74.0
					h.knockback = 10.5
					h.hit_stop = 0.12
					h.is_heavy = true
					h.is_weapon_art = true
					h.is_vane_stance = true
					h.poise_break_mult = 3.2
					h.attacker = self
					h.hit_position = node.global_position + Vector3(0.0, 1.5, 0.0)
					h.swing_dir = (node.global_position - global_position).normalized()
					hb.receive_hit(h)
					CombatVFX.spawn_directional_slash_impact(self, h.hit_position, h.swing_dir, false, true)

	await get_tree().create_timer(0.52, true, false, true).timeout
	release_cinematic_camera()
	is_executing = false
	is_attacking = false
	can_dodge_cancel = false
	execution_state_changed.emit(false)


func _start_visceral_execution(enemy: Node3D) -> void:
	## Sekiro / Bloodborne Grounded Visceral Deathblow (clean eye-level 3/4 cut, zero sky pan!)
	if enemy == null or not is_instance_valid(enemy):
		return
	is_executing = true
	is_attacking = true
	is_guarding = false
	_attack_seq_id += 1
	hitbox.deactivate()
	execution_state_changed.emit(true)

	if enemy.has_method("begin_being_executed"):
		enemy.begin_being_executed(self)

	var to_kael := global_position - enemy.global_position
	to_kael.y = 0.0
	var axis := to_kael.normalized() if to_kael.length() > 0.05 else Vector3.BACK
	global_position = Vector3(enemy.global_position.x + axis.x * 1.95, global_position.y, enemy.global_position.z + axis.z * 1.95)
	_face_target(enemy, 1.0)
	var forward := -visuals.global_transform.basis.z.normalized()
	var right := visuals.global_transform.basis.x.normalized()

	# Clean eye-level side-3/4 shot looking slightly DOWN at the strike midpoint (ZERO sky panning!)
	var mid := (global_position + enemy.global_position) * 0.5 + Vector3(0.0, 1.42, 0.0)
	var cam_start := mid + right * 3.4 - forward * 1.2 + Vector3(0.0, 0.38, 0.0)
	var cam_end := mid + right * 3.0 - forward * 0.8 + Vector3(0.0, 0.34, 0.0)
	start_cinematic_shot(cam_start, cam_end, mid, 48.0, 1.6, true)

	visuals.play_anim("mixamo/Polearm_Thrust", 0.04, 1.65, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, 1.2, 0.80, 0.90)
	await get_tree().create_timer(0.22, true, false, true).timeout
	if not is_inside_tree() or not is_instance_valid(enemy):
		_end_visceral_execution()
		return

	var chest_pos := enemy.global_position + Vector3(0.0, 1.60, 0.0)
	CombatVFX.play_sfx(self, SFX_VISCERAL, chest_pos, 3.8, 0.94, 1.02)
	CombatVFX.spawn_directional_slash_impact(self, chest_pos, forward, false, true)
	add_camera_shake(0.36)
	_apply_hit_stop(0.15)

	await get_tree().create_timer(0.36, true, false, true).timeout
	if not is_inside_tree() or not is_instance_valid(enemy):
		_end_visceral_execution()
		return

	# Clean reverse-angle cut for the rip-out cleave
	var cam2_start := mid - right * 3.3 - forward * 1.4 + Vector3(0.0, 0.42, 0.0)
	var cam2_end := mid - right * 3.6 - forward * 1.7 + Vector3(0.0, 0.45, 0.0)
	start_cinematic_shot(cam2_start, cam2_end, mid, 52.0, 1.2, true)
	visuals.play_anim("mixamo/Master_Slash_Outward", 0.04, 1.75, true)
	CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, chest_pos, 3.4, 0.92, 1.00)
	CombatVFX.spawn_directional_slash_impact(self, chest_pos, right, false, true)
	CombatVFX.spawn_ground_shockwave(self, enemy.global_position, 5.2)
	add_camera_shake(0.46)
	_apply_hit_stop(0.13)

	if enemy.has_method("finish_being_executed"):
		enemy.finish_being_executed(105.0, forward)
	health_comp.siphon_heal(health_comp.max_health)
	_add_resolve(45.0)

	await get_tree().create_timer(0.56, true, false, true).timeout
	_end_visceral_execution()


func _end_visceral_execution() -> void:
	release_cinematic_camera()
	is_executing = false
	is_attacking = false
	can_dodge_cancel = false
	execution_state_changed.emit(false)


func _trigger_mikiri_counter(attacker: Node3D) -> void:
	## Grounded Sekiro Mikiri Blade-Stomp Counter against Varn's Perilous Thrust!
	if attacker == null or not is_instance_valid(attacker):
		return
	is_executing = true
	is_dodging = false
	is_invulnerable = true
	is_attacking = false
	is_guarding = false
	_attack_seq_id += 1
	hitbox.deactivate()
	execution_state_changed.emit(true)

	_face_target(attacker, 1.0)
	var forward := -visuals.global_transform.basis.z.normalized()
	var right := visuals.global_transform.basis.x.normalized()
	var clash_pt := global_position + forward * 1.15 + Vector3(0.0, 1.05, 0.0)

	visuals.play_anim("Jump_Land", 0.04, 1.5, true)
	CombatVFX.play_sfx(self, SFX_MIKIRI, clash_pt, 3.8, 0.95, 1.04)
	CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, clash_pt, 2.2, 1.06, 1.14)
	CombatVFX.spawn_blade_clash_burst(self, clash_pt, true)
	CombatVFX.spawn_ground_shockwave(self, Vector3(clash_pt.x, global_position.y, clash_pt.z), 4.0)

	# Grounded eye-level clean cut looking slightly downward at the pinned blade
	var cam_pos := global_position + right * 3.1 - forward * 1.6 + Vector3(0.0, 1.65, 0.0)
	start_cinematic_shot(cam_pos, cam_pos - right * 0.3, clash_pt, 50.0, 1.4, true)
	add_camera_shake(0.38)
	_apply_hit_stop(0.14)
	_add_resolve(stats.resolve_per_mikiri)
	stamina = minf(stats.max_stamina, stamina + 20.0)
	stamina_changed.emit(stamina, stats.max_stamina)
	_clash_counter_timer = 0.60

	if attacker.has_method("on_mikiri_countered"):
		attacker.on_mikiri_countered(68.0, global_position)

	await get_tree().create_timer(0.40, true, false, true).timeout
	release_cinematic_camera()
	is_executing = false
	is_invulnerable = false
	execution_state_changed.emit(false)


func on_blade_clash(opponent: Node3D, clash_point: Vector3, my_hit: CombatHit, _other_hit: CombatHit) -> void:
	if is_dead or is_executing or is_blade_locked:
		return
	_attack_seq_id += 1
	is_attacking = false
	is_jump_attacking = false
	can_dodge_cancel = true
	hitbox.deactivate()
	_clash_count += 1

	var trigger_lock := (
		opponent != null
		and is_instance_valid(opponent)
		and opponent.has_method("begin_blade_lock")
		and _blade_lock_cooldown <= 0.0
		and ((my_hit != null and (my_hit.is_heavy or my_hit.is_weapon_art)) or (_clash_count % 3 == 0))
	)

	if trigger_lock:
		_begin_interactive_blade_lock(opponent, clash_point)
		return

	CombatVFX.spawn_blade_clash_burst(self, clash_point, false)
	CombatVFX.spawn_dodge_dust(self, global_position)
	_flash_deflect_blade()
	visuals.play_anim("Sword_Block", 0.04, 1.30, true)

	var push := global_position - (opponent.global_position if opponent else clash_point)
	push.y = 0.0
	if push.length() > 0.01:
		knockback_vel = push.normalized() * 6.5
		add_directional_camera_kick(push.normalized(), 0.28, -3.5)
	hit_react_timer = 0.16
	_clash_counter_timer = 0.55
	_add_resolve(stats.resolve_per_clash)
	stamina = minf(stats.max_stamina, stamina + 14.0)
	stamina_changed.emit(stamina, stats.max_stamina)
	_apply_hit_stop(0.13)


func _begin_interactive_blade_lock(opponent: Node3D, clash_point: Vector3) -> void:
	is_blade_locked = true
	_blade_lock_opponent = opponent
	_blade_lock_timer = 1.35
	_blade_lock_taps = 0
	_blade_lock_cooldown = 16.0
	_blade_lock_spark_timer = 0.0
	is_invulnerable = true

	var to_kael := global_position - opponent.global_position
	to_kael.y = 0.0
	var axis := to_kael.normalized() if to_kael.length() > 0.05 else Vector3.BACK
	global_position = Vector3(opponent.global_position.x + axis.x * 2.05, global_position.y, opponent.global_position.z + axis.z * 2.05)
	_face_target(opponent, 1.0)
	if opponent.has_method("begin_blade_lock"):
		opponent.begin_blade_lock(self)

	visuals.play_anim("Sword_Block", 0.05, 0.45, true)
	CombatVFX.spawn_blade_clash_burst(self, clash_point, true)
	CombatVFX.play_sfx(self, SFX_BLADE_LOCK, clash_point, 2.5, 0.96, 1.04)

	# Grounded eye-level perpendicular profile shot framing locked steel cleanly (ZERO sky pan!)
	var mid := (global_position + opponent.global_position) * 0.5 + Vector3(0.0, 1.42, 0.0)
	var right := visuals.global_transform.basis.x.normalized()
	var cam_start := mid + right * 3.8 + Vector3(0.0, 0.34, 0.0)
	var cam_end := mid + right * 3.3 + Vector3(0.0, 0.30, 0.0)
	start_cinematic_shot(cam_start, cam_end, mid, 48.0, 1.2, true)

	clash_struggle_updated.emit(true, 0.0)


func _process_blade_lock(delta: float) -> void:
	if _blade_lock_opponent == null or not is_instance_valid(_blade_lock_opponent):
		_finish_blade_lock(true)
		return
	_face_target(_blade_lock_opponent, 12.0 * delta)
	_blade_lock_timer -= delta
	_blade_lock_spark_timer -= delta

	var lock_pt := (weapon_root.global_position + _blade_lock_opponent.global_position + Vector3(0.0, 1.55, 0.0)) * 0.5
	if _blade_lock_spark_timer <= 0.0:
		_blade_lock_spark_timer = 0.14
		CombatVFX.spawn_hit_sparks(self, lock_pt, false)
		add_camera_shake(0.12)

	if Input.is_action_just_pressed("attack_light") or Input.is_action_just_pressed("weapon_art"):
		_blade_lock_taps += 1
		CombatVFX.spawn_deflect_sparks(self, lock_pt)
		CombatVFX.play_sfx(self, SFX_DEFLECT, lock_pt, 1.0, 1.04 + float(_blade_lock_taps) * 0.07, 1.10 + float(_blade_lock_taps) * 0.07)
		add_camera_shake(0.22)
		clash_struggle_updated.emit(true, clampf(float(_blade_lock_taps) / 3.0, 0.0, 1.0))
		if _blade_lock_taps >= 3:
			_finish_blade_lock(true)
			return

	if _blade_lock_timer <= 0.0:
		_finish_blade_lock(_blade_lock_taps >= 2)


func _finish_blade_lock(player_won: bool) -> void:
	var opp := _blade_lock_opponent
	is_blade_locked = false
	_blade_lock_opponent = null
	is_invulnerable = false
	clash_struggle_updated.emit(false, 0.0)
	release_cinematic_camera()

	var pt := weapon_root.global_position
	CombatVFX.spawn_blade_clash_burst(self, pt, true)
	_apply_hit_stop(0.14)
	add_camera_shake(0.40)

	if player_won:
		visuals.play_anim("mixamo/Master_Slash_Outward", 0.04, 1.85, true)
		CombatVFX.spawn_ground_shockwave(self, global_position, 4.8)
		CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, pt, 2.8, 0.98, 1.06)
		_add_resolve(70.0)
		stamina = stats.max_stamina
		stamina_changed.emit(stamina, stats.max_stamina)
		_clash_counter_timer = 0.65
		if opp != null and is_instance_valid(opp) and opp.has_method("end_blade_lock"):
			opp.end_blade_lock(true, global_position)
	else:
		var push := global_position - (opp.global_position if opp else pt)
		push.y = 0.0
		if push.length() > 0.01:
			knockback_vel = push.normalized() * 8.5
		hit_react_timer = 0.30
		if opp != null and is_instance_valid(opp) and opp.has_method("end_blade_lock"):
			opp.end_blade_lock(false, global_position)


func _run_attack_windows(seq_id: int, hit: CombatHit, windup: float, active: float, recovery: float, is_heavy: bool, fire_wind_wave: bool) -> void:
	await get_tree().create_timer(windup).timeout
	if seq_id != _attack_seq_id or is_dead or not is_attacking:
		return
	hitbox.activate(hit)
	_flash_slash_trail(active)

	if is_heavy and is_vane_stance:
		var forward := -visuals.global_transform.basis.z.normalized()
		CombatVFX.spawn_ground_shockwave(self, global_position + forward * 1.4, 3.0)
		if fire_wind_wave:
			var wave_hit := CombatHit.new()
			wave_hit.damage = 28.0
			wave_hit.posture_damage = 30.0
			wave_hit.knockback = 6.5
			wave_hit.hit_stop = 0.07
			wave_hit.is_vane_stance = true
			wave_hit.is_heavy = true
			wave_hit.is_projectile = true
			wave_hit.poise_break_mult = 1.55
			wave_hit.attacker = self
			wave_hit.swing_dir = forward
			SlashWaveProjectile.spawn(
				self,
				global_position + forward * 1.35 + Vector3(0.0, 1.25, 0.0),
				forward,
				15.5,
				14.5,
				wave_hit,
				Color(0.76, 0.78, 0.82, 0.44),
				4,
				2.4,
				-8.0
			)
			CombatVFX.play_sfx(self, SFX_CRESCENT_WAVE, weapon_root.global_position, 0.8, 0.94, 1.04)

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
	var col := Color(0.90, 0.91, 0.94, 0.42) if is_vane_stance else Color(0.84, 0.85, 0.88, 0.30)
	ribbon_trail.start_trail(duration, col)


func _on_hit_landed(target_hurtbox: Hurtbox3D, hit: CombatHit) -> void:
	health_comp.siphon_heal(stats.siphon_per_hit)
	_add_resolve(stats.resolve_per_hit * (1.4 if hit.is_vane_stance else 1.0))
	var is_big := hit.is_heavy or hit.is_weapon_art or hit.knockback >= 7.0
	add_directional_camera_kick(hit.swing_dir, 0.24 if is_big else 0.13, -2.2 if is_big else -0.9)
	_apply_hit_stop(hit.hit_stop)
	var impact_pos := target_hurtbox.global_position + Vector3(0.0, 1.45, 0.0)
	CombatVFX.spawn_directional_slash_impact(self, impact_pos, hit.swing_dir, false, is_big)
	var imp_sfx := current_weapon.impact_sfx if current_weapon else SFX_HIT
	CombatVFX.play_sfx(self, imp_sfx, impact_pos, 1.4 if is_big else 0.5)
	if _active_art_tag == "phantom_impale" and target_hurtbox.owner_node != null:
		_active_art_tag = ""
		_schedule_phantom_impale_rupture(target_hurtbox.owner_node)


func _on_hit_received(hit: CombatHit) -> void:
	if is_dead or is_executing or is_blade_locked:
		return

	# Perilous Thrust Mikiri Counter Check
	if hit.is_perilous_thrust and hit.attacker != null:
		var to_att := hit.attacker.global_position - global_position
		to_att.y = 0.0
		var dir_att := to_att.normalized() if to_att.length() > 0.01 else Vector3.FORWARD
		var forward_dodge := is_dodging and dodge_direction.dot(dir_att) > 0.20
		var now_t := Time.get_ticks_msec() / 1000.0
		var win_t := stats.deflect_window + (current_weapon.deflect_window_bonus if current_weapon else 0.0)
		var perfect_parry := is_guarding and (now_t - guard_press_time) <= win_t
		if forward_dodge or perfect_parry:
			_trigger_mikiri_counter(hit.attacker)
			return

	if is_invulnerable or _hit_grace_timer > 0.0:
		return

	var clash_pos := weapon_root.global_position
	var def_sfx := current_weapon.deflect_sfx if current_weapon else SFX_DEFLECT
	var is_unblockable := hit.is_perilous_thrust or hit.is_perilous_sweep

	if is_guarding and not is_jump_attacking and is_on_floor():
		var now := Time.get_ticks_msec() / 1000.0
		var win := stats.deflect_window + (current_weapon.deflect_window_bonus if current_weapon else 0.0)
		var is_perfect_deflect := (now - guard_press_time) <= win
		if is_perfect_deflect and not is_unblockable:
			if hit.is_projectile and hit.source_projectile != null and hit.source_projectile.has_method("shatter_on_deflect"):
				hit.source_projectile.shatter_on_deflect()
				_add_resolve(24.0)
				add_directional_camera_kick(-visuals.global_transform.basis.z, 0.22, -2.6)
				_apply_hit_stop(0.085)
				_flash_deflect_blade()
				visuals.play_anim("Sword_Block", 0.04, 1.35, true)
				return

			_add_resolve(stats.resolve_per_deflect)
			add_directional_camera_kick(-visuals.global_transform.basis.z, 0.26, -3.2)
			_apply_hit_stop(0.10)
			_clash_counter_timer = 0.50
			_flash_deflect_blade()
			CombatVFX.spawn_blade_clash_burst(self, clash_pos, false)
			CombatVFX.play_sfx(self, def_sfx, clash_pos, 1.8, 0.94, 1.07)
			visuals.play_anim("Sword_Block", 0.04, 1.35, true)
			if hit.attacker and hit.attacker.has_method("on_attack_deflected"):
				hit.attacker.on_attack_deflected(stats.deflect_posture_reflect, global_position)
			return
		elif not is_unblockable:
			_spend_stamina(19.0)
			health_comp.apply_damage(hit.damage * 0.25, hit.posture_damage * 0.60)
			add_camera_shake(0.16)
			CombatVFX.spawn_hit_sparks(self, clash_pos, false)
			CombatVFX.play_sfx(self, def_sfx, clash_pos, -2.5, 0.78, 0.88)
			return

	_hit_grace_timer = 0.36
	var has_hyper := _super_armor_timer > 0.0
	if not has_hyper:
		_attack_seq_id += 1
		is_attacking = false
		is_jump_attacking = false
		heal_commit_timer = 0.0
		hitbox.deactivate()
		hit_react_timer = 0.28
		visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.55, true)

	var push_dir := Vector3.BACK
	if hit.attacker is Node3D:
		var push := (global_position - (hit.attacker as Node3D).global_position)
		push.y = 0.0
		if push.length() > 0.01:
			push_dir = push.normalized()
			if not has_hyper:
				knockback_vel = push_dir * clampf(hit.knockback, 3.6, 8.8)

	visuals.flash_overlay(Color(0.82, 0.80, 0.78, 0.14), 0.08)
	visuals.trigger_hit_twitch(push_dir, 0.09)
	CombatVFX.spawn_directional_slash_impact(self, global_position + Vector3(0.0, 1.25, 0.0), push_dir, false, false)
	CombatVFX.play_sfx(self, SFX_HIT, global_position + Vector3(0.0, 1.2, 0.0), 1.0)
	health_comp.apply_damage(hit.damage * (0.65 if has_hyper else 1.0), hit.posture_damage * (0.5 if has_hyper else 1.0))
	add_directional_camera_kick(push_dir, 0.34, -2.4)
	_apply_hit_stop(0.075)


func _flash_deflect_blade() -> void:
	if blade_mesh == null:
		return
	blade_mesh.material_override = _deflect_blade_mat
	get_tree().create_timer(0.15, true, false, true).timeout.connect(_apply_stance_visuals)


func _on_posture_broken() -> void:
	is_guarding = false
	hit_react_timer = 0.65
	visuals.play_anim("Hit_Knockback", 0.06, 1.2, true)
	CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, global_position, 1.5, 0.85, 0.95)


func _on_died() -> void:
	is_dead = true
	is_executing = false
	is_blade_locked = false
	release_cinematic_camera()
	clash_struggle_updated.emit(false, 0.0)
	_attack_seq_id += 1
	is_attacking = false
	is_jump_attacking = false
	is_guarding = false
	hitbox.deactivate()
	visuals.play_anim("Death01", 0.1, 0.95, true)
	combat_banner.emit("YOU DIED", Color(0.82, 0.16, 0.18))


func _add_resolve(amount: float) -> void:
	resolve = clampf(resolve + amount, 0.0, stats.max_resolve)
	_emit_resolve()


func _spend_resolve(amount: float) -> void:
	resolve = maxf(0.0, resolve - amount)
	_emit_resolve()


func _emit_resolve() -> void:
	resolve_changed.emit(resolve, stats.max_resolve)
	awakening_changed.emit(resolve, stats.max_resolve, resolve >= stats.max_resolve)


func _spend_stamina(amount: float) -> void:
	stamina = maxf(0.0, stamina - amount)
	stamina_regen_timer = stats.stamina_regen_delay
	stamina_changed.emit(stamina, stats.max_stamina)


func _can_dodge() -> bool:
	if is_dead or is_dodging or is_executing or is_blade_locked or dodge_cooldown_timer > 0.0 or hit_react_timer > 0.0 or heal_commit_timer > 0.0 or not is_on_floor():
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

	is_rolling = (locked_target == null)
	is_dodging = true
	is_invulnerable = true
	dodge_duration_total = stats.roll_duration if is_rolling else stats.dodge_duration
	dodge_timer = dodge_duration_total
	dodge_iframe_timer = stats.roll_iframe_duration if is_rolling else stats.dodge_iframe_duration
	dodge_cooldown_timer = dodge_duration_total + stats.dodge_cooldown
	_target_fov = 69.5 if is_rolling else 70.5
	_spend_stamina(stats.roll_stamina_cost if is_rolling else stats.dodge_stamina_cost)

	if move_dir.length() > 0.1:
		dodge_direction = move_dir
	else:
		dodge_direction = -visuals.global_transform.basis.z.normalized()

	visuals.rotation.y = atan2(-dodge_direction.x, -dodge_direction.z)
	if is_rolling:
		visuals.play_anim("mixamo/Stand_To_Roll", 0.05, 2.25, true)
	else:
		visuals.play_anim("Sword_Dash", 0.05, 2.50, true)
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
	if _cine_cam_active and _cine_camera != null:
		var w := clampf(_cine_dolly_speed * delta, 0.0, 1.0)
		_cine_camera.global_position = _cine_camera.global_position.lerp(_cine_end_pos, w)
		if _cine_camera.global_position.distance_squared_to(_cine_look_target) > 0.001:
			_cine_camera.look_at(_cine_look_target, Vector3.UP)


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
	if _clash_counter_timer > 0.0:
		_clash_counter_timer = maxf(0.0, _clash_counter_timer - delta)
	if _hit_grace_timer > 0.0:
		_hit_grace_timer = maxf(0.0, _hit_grace_timer - delta)
	if _super_armor_timer > 0.0:
		_super_armor_timer = maxf(0.0, _super_armor_timer - delta)
	if _morph_cooldown > 0.0:
		_morph_cooldown = maxf(0.0, _morph_cooldown - delta)
	if _blade_lock_cooldown > 0.0:
		_blade_lock_cooldown = maxf(0.0, _blade_lock_cooldown - delta)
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
			_post_dodge_counter_timer = 0.34

	if stamina_regen_timer > 0.0:
		stamina_regen_timer -= delta
	elif not is_dodging and not is_attacking and stamina < stats.max_stamina:
		var regen := stats.stamina_regen_rate
		if is_guarding:
			regen *= 0.35
		stamina = minf(stats.max_stamina, stamina + regen * delta)
		stamina_changed.emit(stamina, stats.max_stamina)


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= stats.jump_gravity * delta
	elif velocity.y <= 0.0:
		velocity.y = -0.8


func add_camera_shake(amount: float) -> void:
	shake_intensity = maxf(shake_intensity, amount)


func add_directional_camera_kick(world_dir: Vector3, strength: float, fov_punch: float = 0.0) -> void:
	add_camera_shake(strength * 0.68)
	var dir := world_dir.normalized() if world_dir.length_squared() > 0.001 else Vector3.RIGHT
	var local_kick := (camera_pivot.global_transform.basis.inverse() * dir) * clampf(strength * 0.45, 0.04, 0.22)
	_cam_kick_offset += Vector3(local_kick.x, clampf(local_kick.y, -0.12, 0.12), clampf(local_kick.z, -0.16, 0.16))
	if absf(fov_punch) > 0.01 and not _cine_cam_active:
		_target_fov = clampf(66.0 + fov_punch, 58.0, 73.0)


func _update_camera_shake(delta: float) -> void:
	_cam_kick_offset = _cam_kick_offset.lerp(Vector3.ZERO, 15.0 * delta)
	var jitter := Vector3.ZERO
	if shake_intensity > 0.005:
		jitter = Vector3(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity),
			0.0
		)
		shake_intensity = lerpf(shake_intensity, 0.0, 16.0 * delta)
	if not _cine_cam_active:
		camera.position = _base_cam_offset + _cam_kick_offset + jitter


func _apply_hit_stop(duration: float) -> void:
	_hit_stop_token += 1
	var token := _hit_stop_token
	Engine.time_scale = 0.08
	await get_tree().create_timer(duration, true, false, true).timeout
	if token == _hit_stop_token:
		Engine.time_scale = 1.0
