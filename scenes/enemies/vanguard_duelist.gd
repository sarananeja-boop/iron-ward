extends CharacterBody3D

signal boss_health_changed(current: float, max_val: float)
signal boss_posture_changed(current: float, max_val: float)
signal boss_banner(text: String, color: Color)
signal boss_defeated()

enum State { IDLE, CHASE, STRAFE, TELEGRAPH, ATTACK, RECOVER, STAGGERED, DEAD }

@export var display_name: String = "RIVAL CLAN VANGUARD"
@export var max_health: float = 280.0
@export var max_posture: float = 120.0
@export var move_speed: float = 4.6
@export var aggro_range: float = 24.0
@export var attack_range: float = 3.5

@onready var visuals: Node3D = $Visuals
@onready var body_mesh: MeshInstance3D = $Visuals/BodyMesh
@onready var weapon_pivot: Node3D = $Visuals/WeaponPivot
@onready var sword_mesh: MeshInstance3D = $Visuals/WeaponPivot/SwordMesh
@onready var hitbox: Hitbox3D = $Visuals/WeaponPivot/Hitbox3D
@onready var hurtbox: Hurtbox3D = $Hurtbox3D
@onready var health_comp: HealthComponent = $HealthComponent

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)
var state: State = State.IDLE
var target: Node3D = null
var phase_two: bool = false
var state_timer: float = 0.0
var strafe_dir: float = 1.0
var attack_variant: int = 0
var _weapon_tween: Tween = null
var _spawn_pos: Vector3 = Vector3.ZERO

var _armor_mat: StandardMaterial3D
var _stagger_mat: StandardMaterial3D
var _sword_mat: StandardMaterial3D
var _telegraph_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("enemies")
	_spawn_pos = global_position
	_setup_materials()

	health_comp.max_health = max_health
	health_comp.max_posture = max_posture
	health_comp.posture_decay_rate = 10.0
	health_comp.reset()

	hurtbox.owner_node = self
	hurtbox.hit_received.connect(_on_hit_received)
	health_comp.health_changed.connect(func(c: float, _g: float, m: float) -> void:
		boss_health_changed.emit(c, m)
		if not phase_two and c > 0.0 and c <= m * 0.5:
			_enter_phase_two()
	)
	health_comp.posture_changed.connect(func(c: float, m: float) -> void:
		boss_posture_changed.emit(c, m)
	)
	health_comp.posture_broken.connect(_on_posture_broken)
	health_comp.died.connect(_on_died)


func _setup_materials() -> void:
	_armor_mat = StandardMaterial3D.new()
	_armor_mat.albedo_color = Color(0.14, 0.12, 0.16)
	_armor_mat.metallic = 0.6
	_armor_mat.roughness = 0.45

	_stagger_mat = StandardMaterial3D.new()
	_stagger_mat.albedo_color = Color(0.95, 0.65, 0.2)
	_stagger_mat.emission_enabled = true
	_stagger_mat.emission = Color(1.0, 0.72, 0.25)
	_stagger_mat.emission_energy_multiplier = 1.5

	_sword_mat = StandardMaterial3D.new()
	_sword_mat.albedo_color = Color(0.6, 0.58, 0.62)
	_sword_mat.metallic = 0.85
	_sword_mat.roughness = 0.3

	_telegraph_mat = StandardMaterial3D.new()
	_telegraph_mat.albedo_color = Color(1.0, 0.28, 0.15)
	_telegraph_mat.emission_enabled = true
	_telegraph_mat.emission = Color(1.0, 0.35, 0.12)
	_telegraph_mat.emission_energy_multiplier = 4.2

	if body_mesh:
		body_mesh.material_override = _armor_mat
	if sword_mesh:
		sword_mesh.material_override = _sword_mat


func is_alive() -> bool:
	return state != State.DEAD


func respawn() -> void:
	global_position = _spawn_pos
	phase_two = false
	state = State.IDLE
	visuals.scale = Vector3.ONE
	weapon_pivot.rotation = Vector3.ZERO
	if body_mesh:
		body_mesh.material_override = _armor_mat
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	hitbox.deactivate()
	health_comp.reset()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	if state == State.DEAD:
		velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
		move_and_slide()
		return

	if target == null:
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			target = players[0] as Node3D

	if target == null:
		move_and_slide()
		return

	var to_player := target.global_position - global_position
	to_player.y = 0.0
	var dist := to_player.length()
	var dir := to_player.normalized() if dist > 0.01 else Vector3.FORWARD

	match state:
		State.IDLE:
			velocity.x = 0.0
			velocity.z = 0.0
			if dist < aggro_range:
				state = State.CHASE
		State.CHASE:
			_face_direction(dir, 7.0 * delta)
			var spd := move_speed * (1.28 if phase_two else 1.0)
			velocity.x = dir.x * spd
			velocity.z = dir.z * spd
			if dist <= attack_range:
				_begin_telegraph()
		State.STRAFE:
			_face_direction(dir, 8.0 * delta)
			var side := dir.cross(Vector3.UP) * strafe_dir
			velocity.x = side.x * (move_speed * 0.65)
			velocity.z = side.z * (move_speed * 0.65)
			state_timer -= delta
			if state_timer <= 0.0:
				state = State.CHASE
		State.TELEGRAPH:
			_face_direction(dir, 9.0 * delta)
			velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
			velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
			state_timer -= delta
			if state_timer <= 0.0:
				_execute_attack(dir)
		State.ATTACK:
			velocity.x = lerpf(velocity.x, 0.0, 5.5 * delta)
			velocity.z = lerpf(velocity.z, 0.0, 5.5 * delta)
		State.RECOVER:
			velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
			velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
			state_timer -= delta
			if state_timer <= 0.0:
				strafe_dir = 1.0 if randf() > 0.5 else -1.0
				state_timer = randf_range(0.45, 0.95) if not phase_two else randf_range(0.25, 0.55)
				state = State.STRAFE
		State.STAGGERED:
			velocity.x = lerpf(velocity.x, 0.0, 12.0 * delta)
			velocity.z = lerpf(velocity.z, 0.0, 12.0 * delta)
			state_timer -= delta
			if state_timer <= 0.0:
				visuals.scale = Vector3.ONE
				if body_mesh:
					body_mesh.material_override = _armor_mat
				state = State.CHASE

	move_and_slide()


func _face_direction(dir: Vector3, weight: float) -> void:
	var target_angle := atan2(-dir.x, -dir.z)
	visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, weight)


func _begin_telegraph() -> void:
	state = State.TELEGRAPH
	attack_variant = (attack_variant + 1) % 2
	state_timer = 0.44 if phase_two else 0.58

	if sword_mesh:
		sword_mesh.material_override = _telegraph_mat
	if _weapon_tween and _weapon_tween.is_valid():
		_weapon_tween.kill()
	_weapon_tween = create_tween()
	var windup_rot := Vector3(deg_to_rad(75), deg_to_rad(-35), deg_to_rad(-20)) if attack_variant == 0 else Vector3(deg_to_rad(-15), deg_to_rad(-105), deg_to_rad(-45))
	_weapon_tween.tween_property(weapon_pivot, "rotation", windup_rot, state_timer).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _execute_attack(dir: Vector3) -> void:
	state = State.ATTACK
	velocity.x = dir.x * (11.5 if phase_two else 8.5)
	velocity.z = dir.z * (11.5 if phase_two else 8.5)

	var hit := CombatHit.new()
	hit.damage = 28.0 if phase_two else 22.0
	hit.posture_damage = 32.0 if phase_two else 24.0
	hit.knockback = 6.0
	hit.attacker = self

	var swing_time := 0.16 if phase_two else 0.21
	var end_rot := Vector3(deg_to_rad(-90), deg_to_rad(20), deg_to_rad(10)) if attack_variant == 0 else Vector3(deg_to_rad(-10), deg_to_rad(105), deg_to_rad(40))

	if _weapon_tween and _weapon_tween.is_valid():
		_weapon_tween.kill()
	_weapon_tween = create_tween()
	_weapon_tween.tween_callback(func() -> void: hitbox.activate(hit))
	_weapon_tween.tween_property(weapon_pivot, "rotation", end_rot, swing_time).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_weapon_tween.tween_callback(func() -> void:
		hitbox.deactivate()
		if sword_mesh:
			sword_mesh.material_override = _sword_mat
	)
	_weapon_tween.tween_property(weapon_pivot, "rotation", Vector3.ZERO, 0.35).set_trans(Tween.TRANS_SINE)
	_weapon_tween.tween_callback(func() -> void:
		if state == State.ATTACK:
			state = State.RECOVER
			state_timer = 0.45 if phase_two else 0.72
	)


func on_attack_deflected(posture_damage: float) -> void:
	hitbox.deactivate()
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	health_comp.add_posture(posture_damage)


func _on_hit_received(hit: CombatHit) -> void:
	if state == State.DEAD:
		return
	var dmg := hit.damage * (1.8 if state == State.STAGGERED else 1.0)
	health_comp.apply_damage(dmg, hit.posture_damage)
	if state == State.STAGGERED:
		boss_banner.emit("CRITICAL STRIKE!", Color(1.0, 0.75, 0.25))


func _on_posture_broken() -> void:
	if state == State.DEAD:
		return
	state = State.STAGGERED
	state_timer = 2.4
	hitbox.deactivate()
	if _weapon_tween and _weapon_tween.is_valid():
		_weapon_tween.kill()
	weapon_pivot.rotation = Vector3(deg_to_rad(-40), deg_to_rad(65), 0)
	visuals.scale = Vector3(1.0, 0.82, 1.0)
	if body_mesh:
		body_mesh.material_override = _stagger_mat
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	boss_banner.emit("VANGUARD POSTURE BROKEN!", Color(1.0, 0.78, 0.22))


func _enter_phase_two() -> void:
	phase_two = true
	boss_banner.emit("PHASE II — RIVAL CLAN BLOOD OATH", Color(0.95, 0.3, 0.25))


func _on_died() -> void:
	state = State.DEAD
	hitbox.deactivate()
	if _weapon_tween and _weapon_tween.is_valid():
		_weapon_tween.kill()
	visuals.scale = Vector3(1.0, 0.25, 1.0)
	boss_banner.emit("VANGUARD FELLED — Press [G] to Respawn Boss", Color(0.92, 0.8, 0.35))
	boss_defeated.emit()
