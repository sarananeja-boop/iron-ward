extends CharacterBody3D

@export var stats: PlayerStats
@export var mouse_sensitivity: float = 0.0028
@export var min_pitch_deg: float = -45.0
@export var max_pitch_deg: float = 35.0

@onready var visuals: Node3D = $Visuals
@onready var body_mesh: MeshInstance3D = $Visuals/BodyMesh
@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var stamina: float = 100.0
var stamina_regen_timer: float = 0.0

var is_dodging: bool = false
var is_invulnerable: bool = false
var dodge_timer: float = 0.0
var dodge_cooldown_timer: float = 0.0
var dodge_direction: Vector3 = Vector3.ZERO

var _base_material: StandardMaterial3D
var _dodge_material: StandardMaterial3D


func _ready() -> void:
	if stats == null:
		stats = PlayerStats.new()
	stamina = stats.max_stamina
	_ensure_input_actions()
	_setup_materials()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _ensure_input_actions() -> void:
	var bindings := {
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
	for action_name: String in bindings:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
			var ev := InputEventKey.new()
			ev.physical_keycode = bindings[action_name]
			InputMap.action_add_event(action_name, ev)


func _setup_materials() -> void:
	_base_material = StandardMaterial3D.new()
	_base_material.albedo_color = Color(0.16, 0.18, 0.22)
	_base_material.metallic = 0.45
	_base_material.roughness = 0.35

	_dodge_material = StandardMaterial3D.new()
	_dodge_material.albedo_color = Color(0.25, 0.75, 0.95)
	_dodge_material.emission_enabled = true
	_dodge_material.emission = Color(0.3, 0.85, 1.0)
	_dodge_material.emission_energy_multiplier = 2.0

	if body_mesh:
		body_mesh.material_override = _base_material


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotate_y(-event.relative.x * mouse_sensitivity)
		spring_arm.rotate_x(-event.relative.y * mouse_sensitivity)
		spring_arm.rotation.x = clampf(
			spring_arm.rotation.x,
			deg_to_rad(min_pitch_deg),
			deg_to_rad(max_pitch_deg)
		)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	elif event is InputEventMouseButton and event.pressed and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_apply_gravity(delta)

	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var cam_basis := camera_pivot.global_transform.basis
	var move_dir := (cam_basis * Vector3(input_vec.x, 0.0, input_vec.y))
	move_dir.y = 0.0
	if move_dir.length() > 0.001:
		move_dir = move_dir.normalized()

	if Input.is_action_just_pressed("dodge") and _can_dodge():
		_start_dodge(move_dir)

	if is_dodging:
		velocity.x = dodge_direction.x * stats.dodge_speed
		velocity.z = dodge_direction.z * stats.dodge_speed
	else:
		var is_sprinting := Input.is_action_pressed("sprint") and move_dir.length() > 0.1 and stamina > 5.0
		var target_speed := stats.sprint_speed if is_sprinting else stats.move_speed
		if is_sprinting:
			stamina = maxf(0.0, stamina - 12.0 * delta)
			stamina_regen_timer = stats.stamina_regen_delay

		velocity.x = lerpf(velocity.x, move_dir.x * target_speed, stats.acceleration * delta)
		velocity.z = lerpf(velocity.z, move_dir.z * target_speed, stats.acceleration * delta)

		if move_dir.length() > 0.1:
			var target_angle := atan2(-move_dir.x, -move_dir.z)
			visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, stats.rotation_speed * delta)

	move_and_slide()


func _update_timers(delta: float) -> void:
	if dodge_cooldown_timer > 0.0:
		dodge_cooldown_timer = maxf(0.0, dodge_cooldown_timer - delta)

	if is_dodging:
		dodge_timer -= delta
		if dodge_timer <= 0.0:
			is_dodging = false
			is_invulnerable = false
			if body_mesh:
				body_mesh.material_override = _base_material

	if stamina_regen_timer > 0.0:
		stamina_regen_timer -= delta
	elif not is_dodging and stamina < stats.max_stamina:
		stamina = minf(stats.max_stamina, stamina + stats.stamina_regen_rate * delta)


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0


func _can_dodge() -> bool:
	return not is_dodging and dodge_cooldown_timer <= 0.0 and stamina >= stats.dodge_stamina_cost


func _start_dodge(move_dir: Vector3) -> void:
	is_dodging = true
	is_invulnerable = true
	dodge_timer = stats.dodge_duration
	dodge_cooldown_timer = stats.dodge_duration + stats.dodge_cooldown
	stamina -= stats.dodge_stamina_cost
	stamina_regen_timer = stats.stamina_regen_delay

	if move_dir.length() > 0.1:
		dodge_direction = move_dir
	else:
		dodge_direction = -visuals.global_transform.basis.z.normalized()

	var target_angle := atan2(-dodge_direction.x, -dodge_direction.z)
	visuals.rotation.y = target_angle
	if body_mesh:
		body_mesh.material_override = _dodge_material
