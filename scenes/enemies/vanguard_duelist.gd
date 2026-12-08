extends CharacterBody3D

signal boss_health_changed(current: float, max_val: float)
signal boss_posture_changed(current: float, max_val: float)
signal boss_banner(text: String, color: Color)
signal phase_two_entered()
signal boss_defeated()

enum State { DORMANT, STALK, CHASE, STRAFE, TELEGRAPH, ATTACK, RECOIL, RECOVER, STAGGERED, DEAD }

const SFX_SLASH := "res://assets/audio/weapons/heavy_cleaver_swing_01.wav"
const SFX_DODGE := "res://assets/audio/dodge_whoosh.wav"
const SFX_AWAKENING := "res://assets/audio/awakening_surge.wav"
const SFX_HIT := "res://assets/audio/weapons/heavy_cleaver_impact_01.wav"
const SFX_STEP := "res://assets/audio/boss_footstep.wav"
const VO_BOSS_INTRO := "res://assets/audio/bosses/boss_varn_intro.wav"
const VO_BOSS_INTRO_PLACEHOLDER := "res://assets/audio/bosses/boss_varn_intro_placeholder.wav"

# Calibrated from warlord_rigged.glb at 1.62x scale (zero gliding!)
const NATIVE_BOSS_WALK_SPEED := 1.54
const NATIVE_BOSS_JOG_SPEED := 4.15

@export var display_name: String = "MARSHAL VARN — PALE TITHE VANGUARD"
@export var max_health: float = 520.0
@export var max_posture: float = 180.0
@export var max_poise: float = 68.0
@export var stalk_speed: float = 2.05
@export var chase_speed: float = 4.4
@export var strafe_speed: float = 1.65
@export var aggro_range: float = 19.0
@export var attack_range: float = 4.25

@onready var visuals: HumanoidRigController = $Visuals
@onready var weapon_root: Node3D = $Visuals/WeaponRoot
@onready var hitbox: Hitbox3D = $Visuals/WeaponRoot/Hitbox3D
@onready var hurtbox: Hurtbox3D = $Hurtbox3D
@onready var health_comp: HealthComponent = $HealthComponent

var sword_mesh: MeshInstance3D = null
var ribbon_trail: SwordRibbonTrail = null
var gravity: float = 22.0
var state: State = State.DORMANT
var target: Node3D = null
var phase_two: bool = false
var state_timer: float = 0.0
var strafe_dir: float = 1.0
var _last_attack: int = -1
var _attack_seq_id: int = 0
var _spawn_pos: Vector3 = Vector3.ZERO
var _knockback_vel: Vector3 = Vector3.ZERO
var _lunge_vel: Vector3 = Vector3.ZERO
var _step_timer: float = 0.3
var _poise_damage: float = 0.0
var _poise_reset_timer: float = 0.0
var _riposte_consumed: bool = false
var _heal_punish_cd: float = 0.0

var _armor_mat: StandardMaterial3D
var _stagger_mat: StandardMaterial3D
var _sword_mat: StandardMaterial3D
var _telegraph_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("enemies")
	_spawn_pos = global_position
	_setup_materials()

	# Setup 1.62x sculpted rigged Warlord & attach forged bone-iron greatsword to exact palm
	visuals.setup_rig()
	sword_mesh = CharacterWardrobe.build_sculpted_sword(weapon_root, true)
	if sword_mesh and sword_mesh.material_override is StandardMaterial3D:
		_sword_mat = sword_mesh.material_override as StandardMaterial3D
		_telegraph_mat = _sword_mat.duplicate() as StandardMaterial3D
		_telegraph_mat.albedo_color = Color(0.50, 0.46, 0.43)
		_telegraph_mat.roughness = 0.20
		_telegraph_mat.rim_enabled = true
		_telegraph_mat.rim = 0.55
		_telegraph_mat.rim_tint = 0.72
	visuals.attach_weapon_to_right_palm(weapon_root, Vector3(90.0, 0.0, 0.0))

	ribbon_trail = SwordRibbonTrail.new()
	ribbon_trail.name = "BossSwordRibbonTrail"
	add_child(ribbon_trail)
	ribbon_trail.setup(weapon_root, 0.16, 1.46, Color(0.76, 0.70, 0.64, 0.34), Color(0.95, 0.86, 0.74, 0.46))
	visuals.play_anim("Sword_Idle", 0.0, 0.72)

	health_comp.max_health = max_health
	health_comp.max_posture = max_posture
	health_comp.posture_decay_rate = 10.0
	health_comp.reset()

	hurtbox.owner_node = self
	hurtbox.hit_received.connect(_on_hit_received)
	health_comp.health_changed.connect(func(c: float, _g: float, m: float) -> void:
		boss_health_changed.emit(c, m)
		if not phase_two and c > 0.0 and c <= m * 0.55:
			_enter_phase_two()
	)
	health_comp.posture_changed.connect(func(c: float, m: float) -> void:
		boss_posture_changed.emit(c, m)
	)
	health_comp.posture_broken.connect(_on_posture_broken)
	health_comp.died.connect(_on_died)


func _setup_materials() -> void:
	_armor_mat = StandardMaterial3D.new()
	_armor_mat.albedo_color = Color(0.11, 0.115, 0.13)
	_armor_mat.metallic = 0.78
	_armor_mat.roughness = 0.44

	_stagger_mat = StandardMaterial3D.new()
	_stagger_mat.albedo_color = Color(0.72, 0.56, 0.36)
	_stagger_mat.metallic = 0.3
	_stagger_mat.roughness = 0.55
	_stagger_mat.emission_enabled = true
	_stagger_mat.emission = Color(0.92, 0.62, 0.22)
	_stagger_mat.emission_energy_multiplier = 0.62

	_sword_mat = StandardMaterial3D.new()
	_sword_mat.albedo_color = Color(0.28, 0.29, 0.32)
	_sword_mat.metallic = 0.90
	_sword_mat.roughness = 0.34

	_telegraph_mat = _sword_mat.duplicate() as StandardMaterial3D
	_telegraph_mat.albedo_color = Color(0.50, 0.46, 0.43)
	_telegraph_mat.roughness = 0.20


func is_alive() -> bool:
	return state != State.DEAD


func respawn() -> void:
	_attack_seq_id += 1
	global_position = _spawn_pos
	phase_two = false
	state = State.DORMANT
	_knockback_vel = Vector3.ZERO
	_lunge_vel = Vector3.ZERO
	_poise_damage = 0.0
	_riposte_consumed = false
	visuals.set_body_material(null)
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	hitbox.deactivate()
	health_comp.reset()
	visuals.play_anim("Sword_Idle", 0.1, 0.72, true)


func _bind_target_if_needed() -> void:
	if target != null and is_instance_valid(target):
		return
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		target = players[0] as Node3D
		if target.has_signal("player_healed") and not target.player_healed.is_connected(_on_player_healed):
			target.player_healed.connect(_on_player_healed)


func _on_player_healed() -> void:
	# Father Gascoigne / Elden Ring healing punish! (Duck behind a monolith or wait for recovery!)
	if state == State.DEAD or state == State.STAGGERED or state == State.ATTACK or state == State.TELEGRAPH or _heal_punish_cd > 0.0:
		return
	if target == null:
		return
	var d := global_position.distance_to(target.global_position)
	if d > 4.2 and d < 14.5:
		_heal_punish_cd = 4.0
		_begin_gap_closer_lunge(_dir_to_target())


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y <= 0.0:
		velocity.y = -0.8

	if state == State.DEAD:
		velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
		move_and_slide()
		return

	_bind_target_if_needed()
	if target == null:
		move_and_slide()
		return

	if _heal_punish_cd > 0.0:
		_heal_punish_cd -= delta
	if _poise_reset_timer > 0.0:
		_poise_reset_timer -= delta
		if _poise_reset_timer <= 0.0:
			_poise_damage = 0.0

	var to_player := target.global_position - global_position
	to_player.y = 0.0
	var dist := to_player.length()
	var dir := to_player.normalized() if dist > 0.01 else Vector3.FORWARD

	_knockback_vel = _knockback_vel.lerp(Vector3.ZERO, 9.5 * delta)

	match state:
		State.DORMANT:
			_face_direction(dir, 3.0 * delta)
			velocity.x = _knockback_vel.x
			velocity.z = _knockback_vel.z
			visuals.play_anim("Sword_Idle", 0.15, 0.72)
			if dist < aggro_range:
				_awaken_boss()
		State.STALK:
			# Heavy, foot-planted dread walk (zero sliding!)
			_face_direction(dir, 6.0 * delta)
			velocity.x = lerpf(velocity.x, dir.x * stalk_speed + _knockback_vel.x, 8.0 * delta)
			velocity.z = lerpf(velocity.z, dir.z * stalk_speed + _knockback_vel.z, 8.0 * delta)
			var spd_now := Vector2(velocity.x, velocity.z).length()
			var walk_rate := clampf(spd_now / NATIVE_BOSS_WALK_SPEED, 0.75, 1.55)
			visuals.play_anim("Walk_Loop", 0.18, walk_rate)
			_tick_heavy_footsteps(delta, 0.666 / walk_rate, dist)
			state_timer -= delta
			if dist <= attack_range:
				_begin_attack_sequence(dist)
			elif state_timer <= 0.0 or dist > 10.0:
				state = State.CHASE
		State.CHASE:
			_face_direction(dir, 7.5 * delta)
			var desired_spd := chase_speed * (1.22 if phase_two else 1.0)
			velocity.x = lerpf(velocity.x, dir.x * desired_spd + _knockback_vel.x, 9.0 * delta)
			velocity.z = lerpf(velocity.z, dir.z * desired_spd + _knockback_vel.z, 9.0 * delta)
			var spd_now := Vector2(velocity.x, velocity.z).length()
			if spd_now > 2.8:
				var jog_rate := clampf(spd_now / NATIVE_BOSS_JOG_SPEED, 0.85, 1.48)
				visuals.play_anim("Jog_Fwd_Loop", 0.14, jog_rate)
				_tick_heavy_footsteps(delta, 0.466 / jog_rate, dist)
			else:
				var walk_rate := clampf(spd_now / NATIVE_BOSS_WALK_SPEED, 0.75, 1.55)
				visuals.play_anim("Walk_Loop", 0.14, walk_rate)
				_tick_heavy_footsteps(delta, 0.666 / walk_rate, dist)
			if dist <= attack_range:
				_begin_attack_sequence(dist)
			elif dist > 7.5 and dist < 14.5 and randf() < (0.045 if phase_two else 0.018):
				_begin_gap_closer_lunge(dir)
		State.STRAFE:
			var side := dir.cross(Vector3.UP) * strafe_dir
			# Angle body slightly into travel direction while circling so feet never skate sideways!
			var move_vec := (side * 0.85 + dir * 0.25).normalized()
			_face_direction((dir * 0.65 + move_vec * 0.35).normalized(), 6.5 * delta)
			velocity.x = lerpf(velocity.x, move_vec.x * strafe_speed + _knockback_vel.x, 8.0 * delta)
			velocity.z = lerpf(velocity.z, move_vec.z * strafe_speed + _knockback_vel.z, 8.0 * delta)
			var spd_now := Vector2(velocity.x, velocity.z).length()
			var strafe_rate := clampf(spd_now / NATIVE_BOSS_WALK_SPEED, 0.75, 1.35)
			visuals.play_anim("Walk_Loop", 0.18, strafe_rate)
			_tick_heavy_footsteps(delta, 0.666 / strafe_rate, dist)
			state_timer -= delta
			if dist <= attack_range * 0.88 and state_timer < 0.35:
				_begin_attack_sequence(dist)
			elif state_timer <= 0.0:
				state = State.STALK if (not phase_two and dist < 7.8) else State.CHASE
				state_timer = randf_range(0.7, 1.2)
		State.TELEGRAPH:
			_face_direction(dir, 9.0 * delta)
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 11.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 11.0 * delta)
		State.ATTACK:
			velocity.x = lerpf(velocity.x, _lunge_vel.x + _knockback_vel.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, _lunge_vel.z + _knockback_vel.z, 10.0 * delta)
			_lunge_vel = _lunge_vel.lerp(Vector3.ZERO, 9.5 * delta)
		State.RECOIL:
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 10.0 * delta)
			state_timer -= delta
			if state_timer <= 0.0:
				state = State.CHASE
		State.RECOVER:
			_face_direction(dir, 5.5 * delta)
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 10.0 * delta)
			visuals.play_anim("Sword_Idle", 0.16, 0.82)
			state_timer -= delta
			if state_timer <= 0.0:
				if phase_two and dist <= attack_range * 1.05 and randf() < 0.42:
					# Phase II relentless follow-up aggression!
					_begin_attack_sequence(dist)
				else:
					strafe_dir = 1.0 if randf() > 0.5 else -1.0
					state_timer = randf_range(0.45, 0.90) if not phase_two else randf_range(0.22, 0.46)
					state = State.STRAFE
		State.STAGGERED:
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 10.0 * delta)
			state_timer -= delta
			if state_timer <= 0.0:
				visuals.set_body_material(null)
				_riposte_consumed = false
				state = State.CHASE

	move_and_slide()


func _awaken_boss() -> void:
	state = State.STALK
	state_timer = 1.4
	CombatVFX.play_sfx(self, SFX_AWAKENING, global_position, 1.5, 0.48, 0.54)
	if ResourceLoader.exists(VO_BOSS_INTRO):
		CombatVFX.play_sfx_2d(self, VO_BOSS_INTRO, 4.5, 0.98, 1.02)
	elif ResourceLoader.exists(VO_BOSS_INTRO_PLACEHOLDER):
		CombatVFX.play_sfx_2d(self, VO_BOSS_INTRO_PLACEHOLDER, 4.5, 0.98, 1.02)
	if target != null and target.has_method("add_camera_shake"):
		target.add_camera_shake(0.20)
	boss_banner.emit(display_name, Color(0.90, 0.84, 0.74))


func _tick_heavy_footsteps(delta: float, interval: float, dist_to_player: float) -> void:
	if not is_on_floor():
		return
	_step_timer -= delta
	if _step_timer <= 0.0:
		_step_timer = maxf(0.26, interval)
		CombatVFX.play_sfx(self, SFX_STEP, global_position, 4.5, 0.82, 0.98)
		if dist_to_player < 12.5 and target != null and target.has_method("add_camera_shake"):
			target.add_camera_shake(0.042)


func _face_direction(dir: Vector3, weight: float) -> void:
	var target_angle := atan2(-dir.x, -dir.z)
	visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, weight)


func _pick_next_attack() -> int:
	# Unpredictable weighted Bloodborne mixups (never repeats the same move twice in a row)
	var pool: Array[int] = [0, 1, 2, 3]
	if _last_attack in pool:
		pool.erase(_last_attack)
	var choice: int = pool[randi() % pool.size()]
	_last_attack = choice
	return choice


func _begin_attack_sequence(_dist: float) -> void:
	_attack_seq_id += 1
	var my_seq := _attack_seq_id
	var variant := _pick_next_attack()
	state = State.TELEGRAPH

	if sword_mesh:
		sword_mesh.material_override = _telegraph_mat

	match variant:
		0:
			_run_combo_sequence(my_seq)
		1:
			_run_delayed_guillotine(my_seq)
		2:
			_run_jumpable_ground_shockwave(my_seq)
		_:
			_run_heavy_sweep(my_seq)


func _begin_gap_closer_lunge(dir: Vector3) -> void:
	_attack_seq_id += 1
	var my_seq := _attack_seq_id
	state = State.ATTACK
	if sword_mesh:
		sword_mesh.material_override = _telegraph_mat
	_face_direction(dir, 1.0)
	_lunge_vel = dir * (14.5 if phase_two else 12.2)
	visuals.play_anim("ual2/Sword_Dash", 0.07, 1.6, true)
	CombatVFX.play_sfx(self, SFX_DODGE, global_position, 0.5, 0.64, 0.76)
	CombatVFX.spawn_dodge_dust(self, global_position)

	await get_tree().create_timer(0.28).timeout
	if my_seq != _attack_seq_id or state == State.DEAD or state == State.STAGGERED or state == State.RECOIL:
		return
	var fresh_dir := _dir_to_target()
	_face_direction(fresh_dir, 1.0)
	_execute_single_swing(my_seq, fresh_dir, "ual2/Sword_Regular_C", 1.45, 0.13, 0.24, 30.0 if not phase_two else 36.0, 38.0, 9.5, 0.48 if phase_two else 0.64)


func _run_combo_sequence(my_seq: int) -> void:
	# Relentless 2-hit (Phase I) or 4-hit Blood Oath Flurry (Phase II)
	var windup := 0.34 if phase_two else 0.44
	visuals.play_anim("ual2/Sword_Block", 0.08, 0.80, true)
	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return

	# Swing 1
	state = State.ATTACK
	var d1 := _dir_to_target()
	_face_direction(d1, 1.0)
	_lunge_vel = d1 * (6.2 if phase_two else 5.0)
	visuals.play_anim("ual2/Sword_Regular_A", 0.06, 1.02 if phase_two else 0.88, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -0.5, 0.72, 0.82)
	await get_tree().create_timer(0.13).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	hitbox.activate(_make_hit(20.0 if not phase_two else 24.0, 26.0, 5.5))
	_flash_slash_trail(0.19)
	await get_tree().create_timer(0.19).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if state != State.ATTACK:
		return

	# Swing 2
	await get_tree().create_timer(0.13 if phase_two else 0.20).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	var d2 := _dir_to_target()
	_face_direction(d2, 1.0)
	if not phase_two:
		_execute_single_swing(my_seq, d2, "ual2/Sword_Regular_B", 0.92, 0.12, 0.21, 25.0, 30.0, 7.2, 0.68)
		return

	# Phase II Swing 2 -> Swing 3 -> Delayed 4th Finisher Crush!
	_lunge_vel = d2 * 6.4
	visuals.play_anim("ual2/Sword_Regular_B", 0.06, 1.08, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -0.5, 0.70, 0.80)
	await get_tree().create_timer(0.12).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	hitbox.activate(_make_hit(24.0, 28.0, 6.5))
	_flash_slash_trail(0.19)
	await get_tree().create_timer(0.19).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if state != State.ATTACK:
		return

	# Phase II Swing 3 (Quick cross-slash)
	await get_tree().create_timer(0.12).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	var d3 := _dir_to_target()
	_face_direction(d3, 1.0)
	_lunge_vel = d3 * 6.0
	visuals.play_anim("ual2/Sword_Regular_A", 0.05, 1.15, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -0.5, 0.76, 0.86)
	await get_tree().create_timer(0.11).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	hitbox.activate(_make_hit(22.0, 26.0, 6.0))
	_flash_slash_trail(0.17)
	await get_tree().create_timer(0.17).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if state != State.ATTACK:
		return

	# Phase II Delayed 4th Overhead Finisher (roll-catch timing!)
	await get_tree().create_timer(0.32).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	var d4 := _dir_to_target()
	_face_direction(d4, 1.0)
	_execute_single_swing(my_seq, d4, "ual2/Sword_Regular_C", 1.38, 0.15, 0.24, 36.0, 44.0, 10.0, 0.56)


func _run_delayed_guillotine(my_seq: int) -> void:
	# Elden Ring delayed overhead cleave — punishes panic-rolling!
	var windup := 0.54 if phase_two else 0.68
	visuals.play_anim("Sword_Attack", 0.08, 0.65 if not phase_two else 0.80, true)
	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return
	var fresh_dir := _dir_to_target()
	_face_direction(fresh_dir, 1.0)
	state = State.ATTACK
	_lunge_vel = fresh_dir * (8.5 if phase_two else 6.8)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, 1.0, 0.60, 0.70)
	hitbox.activate(_make_hit(32.0 if not phase_two else 40.0, 40.0 if not phase_two else 48.0, 9.8))
	_flash_slash_trail(0.25)

	await get_tree().create_timer(0.25).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	var slam_pos := global_position + fresh_dir * 2.2
	CombatVFX.spawn_ground_shockwave(self, slam_pos, 3.8, Color(0.95, 0.48, 0.18, 0.72), 0.34)
	if target != null and target.has_method("add_camera_shake") and global_position.distance_to(target.global_position) < 10.0:
		target.add_camera_shake(0.24)
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = 0.50 if phase_two else 0.74


func _run_jumpable_ground_shockwave(my_seq: int) -> void:
	# Sekiro / Elden Ring low seismic cleave — JUMP [Space] over the ring into a Plunge Attack!
	var windup := 0.48 if phase_two else 0.60
	visuals.play_anim("ual2/Sword_Heavy_Combo", 0.08, 1.35 if phase_two else 1.15, true)
	CombatVFX.play_sfx(self, SFX_AWAKENING, global_position, -2.0, 0.56, 0.64)
	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return
	var fresh_dir := _dir_to_target()
	_face_direction(fresh_dir, 1.0)
	state = State.ATTACK
	_lunge_vel = fresh_dir * 5.2
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, 1.5, 0.55, 0.65)
	hitbox.activate(_make_hit(28.0 if not phase_two else 34.0, 36.0, 9.0))
	_flash_slash_trail(0.26)

	# Radial ground shockwave that ONLY hits grounded targets (jumping over it completely avoids it!)
	var shock_radius := 7.2 if phase_two else 6.0
	var ring_col := Color(0.98, 0.36, 0.14, 0.85) if phase_two else Color(0.92, 0.62, 0.28, 0.78)
	CombatVFX.spawn_ground_shockwave(self, global_position, shock_radius, ring_col, 0.44)
	if target != null and target.has_method("add_camera_shake"):
		target.add_camera_shake(0.28)
	_apply_jumpable_shockwave_hit(shock_radius)

	await get_tree().create_timer(0.26).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = 0.52 if phase_two else 0.76


func _apply_jumpable_shockwave_hit(radius: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	var flat_dist := Vector2(target.global_position.x - global_position.x, target.global_position.z - global_position.z).length()
	var height_above_ground := target.global_position.y - global_position.y
	# Jumping [Space] clears the ground shockwave cleanly!
	if flat_dist <= radius and height_above_ground < 0.75:
		var target_hurt := target.get_node_or_null("Hurtbox3D") as Hurtbox3D
		if target_hurt:
			target_hurt.receive_hit(_make_hit(26.0 if not phase_two else 32.0, 36.0, 9.2))


func _run_heavy_sweep(my_seq: int) -> void:
	var windup := 0.35 if phase_two else 0.45
	visuals.play_anim("ual2/Sword_Block", 0.08, 0.72, true)
	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return
	var fresh_dir := _dir_to_target()
	_face_direction(fresh_dir, 1.0)
	_execute_single_swing(my_seq, fresh_dir, "ual2/Sword_Regular_C", 1.36 if phase_two else 1.15, 0.14, 0.24, 26.0 if not phase_two else 33.0, 32.0 if not phase_two else 40.0, 8.2, 0.46 if phase_two else 0.68)


func _execute_single_swing(
	my_seq: int,
	dir: Vector3,
	anim_name: String,
	anim_speed: float,
	windup: float,
	active: float,
	dmg: float,
	posture_dmg: float,
	kb: float,
	recover_time: float
) -> void:
	state = State.ATTACK
	_lunge_vel = dir * (7.2 if phase_two else 5.8)
	visuals.play_anim(anim_name, 0.06, anim_speed, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, 0.0, 0.68, 0.78)

	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	hitbox.activate(_make_hit(dmg, posture_dmg, kb))
	_flash_slash_trail(active)

	await get_tree().create_timer(active).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = recover_time


func _make_hit(dmg: float, posture_dmg: float, kb: float) -> CombatHit:
	var hit := CombatHit.new()
	hit.damage = dmg
	hit.posture_damage = posture_dmg
	hit.knockback = kb
	hit.attacker = self
	return hit


func _dir_to_target() -> Vector3:
	if target == null:
		return -visuals.global_transform.basis.z.normalized()
	var v := target.global_position - global_position
	v.y = 0.0
	return v.normalized() if v.length() > 0.01 else Vector3.FORWARD


func _flash_slash_trail(duration: float) -> void:
	if ribbon_trail == null:
		return
	var col := Color(0.95, 0.44, 0.24, 0.50) if phase_two else Color(0.78, 0.74, 0.70, 0.36)
	ribbon_trail.start_trail(duration, col)


func on_attack_deflected(posture_damage: float, attacker_pos: Vector3 = Vector3.ZERO) -> void:
	_attack_seq_id += 1
	hitbox.deactivate()
	if sword_mesh:
		sword_mesh.material_override = _sword_mat

	var push := global_position - attacker_pos
	push.y = 0.0
	if push.length() > 0.01:
		_knockback_vel = push.normalized() * 6.2
	_lunge_vel = Vector3.ZERO

	if state != State.DEAD and state != State.STAGGERED:
		state = State.RECOIL
		state_timer = 0.34 if phase_two else 0.48
		visuals.play_anim("ual2/Hit_Knockback", 0.05, 1.4, true)

	health_comp.add_posture(posture_damage)


func _on_hit_received(hit: CombatHit) -> void:
	if state == State.DEAD:
		return
	if state == State.DORMANT:
		_awaken_boss()

	# Visceral Riposte when Posture-Broken!
	if state == State.STAGGERED and not _riposte_consumed:
		_riposte_consumed = true
		var visceral_dmg := hit.damage * 2.25
		health_comp.apply_damage(visceral_dmg, 0.0)
		CombatVFX.spawn_deflect_sparks(self, global_position + Vector3(0.0, 1.8, 0.0))
		CombatVFX.play_sfx(self, SFX_HIT, global_position + Vector3(0.0, 1.8, 0.0), 3.0, 0.65, 0.75)
		if target != null and target.has_method("add_camera_shake"):
			target.add_camera_shake(0.45)
		boss_banner.emit("VISCERAL RIPOSTE!", Color(1.0, 0.78, 0.22))
		state_timer = minf(state_timer, 0.45)
		return

	var dmg := hit.damage * (1.35 if state == State.STAGGERED else 1.0)
	health_comp.apply_damage(dmg, hit.posture_damage)

	# True Boss Poise: light hits chip HP/posture without stunlocking a 10-ft Warlord!
	var poise_hit := hit.posture_damage * (1.35 if hit.knockback >= 8.5 else 0.75)
	_poise_damage += poise_hit
	_poise_reset_timer = 3.5

	if hit.attacker is Node3D:
		var push := global_position - (hit.attacker as Node3D).global_position
		push.y = 0.0
		if push.length() > 0.01:
			var kb_mult := 0.85 if _poise_damage >= max_poise else 0.22
			_knockback_vel = push.normalized() * clampf(hit.knockback * kb_mult, 0.8, 6.2)

	if _poise_damage >= max_poise and state != State.STAGGERED and state != State.ATTACK:
		_poise_damage = 0.0
		_attack_seq_id += 1
		hitbox.deactivate()
		state = State.RECOIL
		state_timer = 0.34
		visuals.play_anim("Hit_Chest", 0.05, 1.15, true)


func _on_posture_broken() -> void:
	if state == State.DEAD:
		return
	_attack_seq_id += 1
	_riposte_consumed = false
	_poise_damage = 0.0
	state = State.STAGGERED
	state_timer = 2.65
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	visuals.set_body_material(_stagger_mat)
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	visuals.play_anim("ual2/Idle_Shield_Break", 0.08, 0.9, true)
	CombatVFX.spawn_deflect_sparks(self, global_position + Vector3(0.0, 1.8, 0.0))
	boss_banner.emit("POSTURE BROKEN — STRIKE!", Color(1.0, 0.80, 0.24))


func _enter_phase_two() -> void:
	phase_two = true
	_poise_damage = 0.0
	CombatVFX.play_sfx(self, SFX_AWAKENING, global_position, 2.5, 0.62, 0.70)
	CombatVFX.spawn_ground_shockwave(self, global_position, 8.5, Color(0.98, 0.30, 0.14, 0.88), 0.55)
	if target != null and target.has_method("add_camera_shake"):
		target.add_camera_shake(0.38)
	phase_two_entered.emit()
	boss_banner.emit("PHASE II — RIVAL CLAN BLOOD OATH", Color(0.96, 0.32, 0.20))


func _on_died() -> void:
	_attack_seq_id += 1
	state = State.DEAD
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	visuals.set_body_material(null)
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	visuals.play_anim("Death01", 0.1, 0.92, true)
	boss_banner.emit("WARLORD FELLED — [G] Rematch  |  [M] Star Map", Color(0.92, 0.8, 0.35))
	boss_defeated.emit()
