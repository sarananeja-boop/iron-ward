extends CharacterBody3D

signal boss_health_changed(current: float, max_val: float)
signal boss_posture_changed(current: float, max_val: float)
signal boss_banner(text: String, color: Color)
signal phase_two_entered()
signal boss_defeated()
signal perilous_telegraph(kind: String)
signal deathblow_available_changed(available: bool)
signal boss_intro_triggered()
signal phase_two_cinematic_triggered()

enum State { DORMANT, CINEMATIC, STALK, CHASE, STRAFE, TELEGRAPH, ATTACK, RECOIL, RECOVER, STAGGERED, BLADE_LOCKED, EXECUTED, DEAD }

const SFX_SLASH := "res://assets/audio/weapons/heavy_cleaver_swing_01.wav"
const SFX_DODGE := "res://assets/audio/dodge_whoosh.wav"
const SFX_AWAKENING := "res://assets/audio/awakening_surge.wav"
const SFX_HIT := "res://assets/audio/weapons/heavy_cleaver_impact_01.wav"
const SFX_STEP := "res://assets/audio/boss_footstep.wav"
const VO_BOSS_INTRO := "res://assets/audio/bosses/boss_varn_intro.wav"
const VO_BOSS_PHASE2 := "res://assets/audio/bosses/boss_varn_phase2.wav"
const VO_BOSS_DEFEAT := "res://assets/audio/bosses/boss_varn_defeat.wav"

const SFX_PERILOUS := "res://assets/audio/combat/perilous_kanji_sting.wav"
const SFX_POSTURE_SHATTER := "res://assets/audio/combat/posture_shatter_gong.wav"
const SFX_VISCERAL := "res://assets/audio/combat/critical_visceral_stab.wav"
const SFX_CRESCENT_WAVE := "res://assets/audio/combat/bio_crescent_wave.wav"
const SFX_BONE_ERUPT := "res://assets/audio/combat/bone_earth_eruption.wav"

# Real-stride calibrated at 1.62x giant boss scale
const NATIVE_BOSS_WALK_SPEED := 2.35
const NATIVE_BOSS_1H_RUN_SPEED := 6.40
const NATIVE_BOSS_2H_RUN_SPEED := 6.60
const NATIVE_BOSS_STRAFE_SPEED := 4.80

@export var display_name: String = "MARSHAL VARN — PALE TITHE VANGUARD"
@export var max_health: float = 560.0
@export var max_posture: float = 180.0
@export var max_poise: float = 64.0
@export var stalk_speed: float = 2.05
@export var chase_speed: float = 4.30
@export var strafe_speed: float = 1.65
@export var aggro_range: float = 18.0
@export var attack_range: float = 4.35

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
var _vulnerable_window: float = 0.0
var _meteor_dive_cd: float = 0.0
var _ranged_attack_cd: float = 0.0
var _is_airborne_dive: bool = false
var _intro_played_once: bool = false
var _phase_two_props: Array[Node] = []

var _sword_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("enemies")
	_spawn_pos = global_position

	visuals.setup_rig()
	sword_mesh = CharacterWardrobe.build_sculpted_sword(weapon_root, true)
	if sword_mesh and sword_mesh.material_override is StandardMaterial3D:
		_sword_mat = sword_mesh.material_override as StandardMaterial3D
	else:
		_sword_mat = StandardMaterial3D.new()
		_sword_mat.albedo_color = Color(0.28, 0.29, 0.32)
		_sword_mat.metallic = 0.90
		_sword_mat.roughness = 0.34
	visuals.attach_weapon_to_right_palm(weapon_root, Vector3(90.0, 0.0, 0.0))

	ribbon_trail = SwordRibbonTrail.new()
	ribbon_trail.name = "BossSwordRibbonTrail"
	add_child(ribbon_trail)
	ribbon_trail.setup(weapon_root, 0.16, 1.46, Color(0.72, 0.70, 0.68, 0.28), Color(0.86, 0.84, 0.80, 0.38))
	visuals.play_anim("mixamo/Varn_Warlord_Idle", 0.0, 0.86)

	health_comp.max_health = max_health
	health_comp.max_posture = max_posture
	health_comp.posture_decay_rate = 9.5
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


func is_alive() -> bool:
	return state != State.DEAD


func is_staggered_for_deathblow() -> bool:
	return state == State.STAGGERED and not _riposte_consumed


func set_cinematic_pause(paused: bool) -> void:
	if state == State.DEAD:
		return
	if paused:
		_attack_seq_id += 1
		hitbox.deactivate()
		_lunge_vel = Vector3.ZERO
		_is_airborne_dive = false
		state = State.CINEMATIC
		visuals.play_anim("mixamo/Varn_Warlord_Idle", 0.14, 0.86)
	elif state == State.CINEMATIC:
		state = State.STALK
		state_timer = 0.9


func respawn() -> void:
	_attack_seq_id += 1
	global_position = _spawn_pos
	phase_two = false
	state = State.DORMANT
	_knockback_vel = Vector3.ZERO
	_lunge_vel = Vector3.ZERO
	_poise_damage = 0.0
	_vulnerable_window = 0.0
	_meteor_dive_cd = 0.0
	_ranged_attack_cd = 0.0
	_is_airborne_dive = false
	_riposte_consumed = false
	_clear_phase_two_props()
	visuals.set_persistent_overlay(null)
	if sword_mesh:
		sword_mesh.material_override = _sword_mat
	hitbox.deactivate()
	health_comp.reset()
	deathblow_available_changed.emit(false)
	visuals.play_anim("mixamo/Varn_Warlord_Idle", 0.1, 0.86, true)


func _bind_target_if_needed() -> void:
	if target != null and is_instance_valid(target):
		return
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		target = players[0] as Node3D
		if target.has_signal("player_healed") and not target.player_healed.is_connected(_on_player_healed):
			target.player_healed.connect(_on_player_healed)


func _on_player_healed() -> void:
	if state in [State.DEAD, State.STAGGERED, State.ATTACK, State.TELEGRAPH, State.CINEMATIC, State.BLADE_LOCKED, State.EXECUTED] or _heal_punish_cd > 0.0:
		return
	if target == null:
		return
	var d := global_position.distance_to(target.global_position)
	if d > 5.0 and d < 15.0:
		_heal_punish_cd = 5.5
		_attack_seq_id += 1
		state = State.TELEGRAPH
		_run_dread_wave_projectile(_attack_seq_id)


func _physics_process(delta: float) -> void:
	if _is_airborne_dive:
		pass
	elif not is_on_floor():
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
	if _vulnerable_window > 0.0:
		_vulnerable_window = maxf(0.0, _vulnerable_window - delta)
	if _meteor_dive_cd > 0.0:
		_meteor_dive_cd = maxf(0.0, _meteor_dive_cd - delta)
	if _ranged_attack_cd > 0.0:
		_ranged_attack_cd = maxf(0.0, _ranged_attack_cd - delta)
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
			visuals.play_anim("mixamo/Varn_Warlord_Idle", 0.15, 0.86)
			if dist < aggro_range:
				_awaken_boss()
		State.CINEMATIC, State.BLADE_LOCKED, State.EXECUTED:
			_face_direction(dir, 8.0 * delta)
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 12.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 12.0 * delta)
		State.STALK:
			_face_direction(dir, 5.5 * delta)
			velocity.x = lerpf(velocity.x, dir.x * stalk_speed + _knockback_vel.x, 8.0 * delta)
			velocity.z = lerpf(velocity.z, dir.z * stalk_speed + _knockback_vel.z, 8.0 * delta)
			var spd_now := Vector2(velocity.x, velocity.z).length()
			var walk_rate := clampf(spd_now / NATIVE_BOSS_WALK_SPEED, 0.72, 1.04)
			visuals.play_anim("Walk", 0.18, walk_rate)
			_tick_heavy_footsteps(delta, 0.666 / walk_rate, dist)
			state_timer -= delta
			if dist <= attack_range:
				_begin_attack_sequence(dist)
			elif state_timer <= 0.0 or dist > 9.5:
				state = State.CHASE
		State.CHASE:
			_face_direction(dir, 6.5 * delta)
			var desired_spd := chase_speed * (1.14 if phase_two else 1.0)
			velocity.x = lerpf(velocity.x, dir.x * desired_spd + _knockback_vel.x, 9.0 * delta)
			velocity.z = lerpf(velocity.z, dir.z * desired_spd + _knockback_vel.z, 9.0 * delta)
			var spd_now := Vector2(velocity.x, velocity.z).length()
			if spd_now > 2.6:
				var native_r := NATIVE_BOSS_2H_RUN_SPEED if phase_two else NATIVE_BOSS_1H_RUN_SPEED
				var run_rate := clampf(spd_now / native_r, 0.72, 1.02)
				var run_anim := "mixamo/Great_Sword_Run" if phase_two else "mixamo/Sword_1H_Run"
				visuals.play_anim(run_anim, 0.14, run_rate)
				_tick_heavy_footsteps(delta, 0.35 / run_rate, dist)
			else:
				var walk_rate := clampf(spd_now / NATIVE_BOSS_WALK_SPEED, 0.72, 1.04)
				visuals.play_anim("Walk", 0.14, walk_rate)
				_tick_heavy_footsteps(delta, 0.666 / walk_rate, dist)
			if dist <= attack_range:
				_begin_attack_sequence(dist)
			elif dist > 5.8 and dist < 15.5 and _ranged_attack_cd <= 0.0 and randf() < (0.042 if phase_two else 0.024):
				_begin_attack_sequence(dist)
		State.STRAFE:
			var side := dir.cross(Vector3.UP) * strafe_dir
			var move_vec := (side * 0.90 + dir * 0.18).normalized()
			_face_direction(dir, 6.0 * delta)
			velocity.x = lerpf(velocity.x, move_vec.x * strafe_speed + _knockback_vel.x, 8.0 * delta)
			velocity.z = lerpf(velocity.z, move_vec.z * strafe_speed + _knockback_vel.z, 8.0 * delta)
			var spd_now := Vector2(velocity.x, velocity.z).length()
			var strafe_rate := clampf(spd_now / NATIVE_BOSS_STRAFE_SPEED, 0.68, 0.96)
			var strafe_anim := ""
			if phase_two:
				strafe_anim = "mixamo/Great_Sword_Strafe_Right" if strafe_dir > 0.0 else "mixamo/Great_Sword_Strafe_Left"
			else:
				strafe_anim = "mixamo/Sword_1H_Strafe_Right" if strafe_dir > 0.0 else "mixamo/Sword_1H_Strafe_Left"
			visuals.play_anim(strafe_anim, 0.14, strafe_rate)
			_tick_heavy_footsteps(delta, 0.46 / strafe_rate, dist)
			state_timer -= delta
			if dist <= attack_range * 0.88 and state_timer < 0.30:
				_begin_attack_sequence(dist)
			elif state_timer <= 0.0:
				state = State.STALK if (not phase_two and dist < 7.8) else State.CHASE
				state_timer = randf_range(0.60, 1.05)
		State.TELEGRAPH:
			_face_direction(dir, 4.0 * delta)
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 11.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 11.0 * delta)
		State.ATTACK:
			_face_direction(dir, 1.8 * delta)
			velocity.x = lerpf(velocity.x, _lunge_vel.x + _knockback_vel.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, _lunge_vel.z + _knockback_vel.z, 10.0 * delta)
			_lunge_vel = _lunge_vel.lerp(Vector3.ZERO, 9.5 * delta)
		State.RECOIL:
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 10.0 * delta)
			state_timer -= delta
			if state_timer <= 0.0:
				state = State.STRAFE
				strafe_dir = 1.0 if randf() > 0.5 else -1.0
				state_timer = 0.42
		State.RECOVER:
			_face_direction(dir, 3.8 * delta)
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 10.0 * delta)
			visuals.play_anim("mixamo/Varn_Warlord_Idle", 0.16, 0.86)
			state_timer -= delta
			if state_timer <= 0.0:
				if phase_two and dist <= attack_range * 0.95 and randf() < 0.30:
					_begin_attack_sequence(dist)
				else:
					strafe_dir = 1.0 if randf() > 0.5 else -1.0
					state_timer = randf_range(0.50, 0.90) if not phase_two else randf_range(0.32, 0.58)
					state = State.STRAFE
		State.STAGGERED:
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 10.0 * delta)
			state_timer -= delta
			if state_timer <= 0.0:
				_riposte_consumed = false
				deathblow_available_changed.emit(false)
				state = State.STRAFE
				state_timer = 0.50

	move_and_slide()


func _awaken_boss() -> void:
	state = State.STALK
	state_timer = 1.2
	CombatVFX.play_sfx(self, SFX_AWAKENING, global_position, 1.0, 0.48, 0.54)
	if ResourceLoader.exists(VO_BOSS_INTRO):
		CombatVFX.play_sfx_2d(self, VO_BOSS_INTRO, 4.5, 0.98, 1.02)
	if target != null and target.has_method("add_camera_shake"):
		target.add_camera_shake(0.18)
	if not _intro_played_once:
		_intro_played_once = true
		boss_intro_triggered.emit()


func _tick_heavy_footsteps(delta: float, interval: float, dist_to_player: float) -> void:
	if not is_on_floor():
		return
	_step_timer -= delta
	if _step_timer <= 0.0:
		_step_timer = maxf(0.28, interval)
		CombatVFX.play_sfx(self, SFX_STEP, global_position, 4.2, 0.82, 0.96)
		if dist_to_player < 12.0 and target != null and target.has_method("add_camera_shake"):
			target.add_camera_shake(0.038)


func _face_direction(dir: Vector3, weight: float) -> void:
	var target_angle := atan2(-dir.x, -dir.z)
	visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, clampf(weight, 0.0, 1.0))


func _pick_next_attack(dist: float) -> int:
	if phase_two and _meteor_dive_cd <= 0.0 and dist > 4.2 and randf() < 0.34:
		_last_attack = 6
		return 6

	var pool: Array[int] = []
	if dist > 5.2:
		pool = [1, 2, 3]
	else:
		pool = [0, 1, 2, 4, 5]
		if phase_two:
			pool.append(3)
	if _last_attack in pool and pool.size() > 1:
		pool.erase(_last_attack)
	var choice: int = pool[randi() % pool.size()]
	_last_attack = choice
	return choice


func _begin_attack_sequence(dist: float) -> void:
	_attack_seq_id += 1
	var my_seq := _attack_seq_id
	var variant := _pick_next_attack(dist)
	state = State.TELEGRAPH

	match variant:
		0:
			_run_combo_sequence(my_seq)
		1:
			_run_perilous_impaling_skewer(my_seq)
		2:
			_ranged_attack_cd = 3.4
			_run_bone_spike_fissure(my_seq)
		3:
			_ranged_attack_cd = 3.2
			_run_dread_wave_projectile(my_seq)
		4:
			_run_jumpable_ground_shockwave(my_seq)
		5:
			_run_delayed_guillotine(my_seq)
		6:
			_meteor_dive_cd = 17.0
			_run_drop_spike_meteor_dive(my_seq)


func trigger_meteor_dive_now() -> void:
	if state == State.DEAD or state == State.STAGGERED or state == State.EXECUTED:
		return
	_attack_seq_id += 1
	_meteor_dive_cd = 17.0
	state = State.TELEGRAPH
	_run_drop_spike_meteor_dive(_attack_seq_id)


func _run_combo_sequence(my_seq: int) -> void:
	## Move 0 — Weighty Iron Tithe 2-hit (Phase I) / 3-hit (Phase II) sword cadence
	var windup := 0.44 if phase_two else 0.52
	visuals.play_anim("mixamo/Great_Sword_Power_Up", 0.08, 0.84, true)
	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return

	state = State.ATTACK
	var d1 := _dir_to_target()
	_face_direction(d1, 0.72)
	_lunge_vel = d1 * (5.4 if phase_two else 4.5)
	visuals.play_anim("mixamo/Master_Slash_Inward", 0.06, 1.24 if phase_two else 1.12, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -0.5, 0.70, 0.80)
	await get_tree().create_timer(0.25 if phase_two else 0.28).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	hitbox.activate(_make_hit(20.0 if not phase_two else 24.0, 26.0, 5.5))
	_flash_slash_trail(0.24)
	await get_tree().create_timer(0.24).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if state != State.ATTACK:
		return

	# Swing 2 — Colossal warlord horizontal sweep
	await get_tree().create_timer(0.22 if phase_two else 0.28).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	var d2 := _dir_to_target()
	_face_direction(d2, 0.58)
	if not phase_two:
		_execute_single_swing(my_seq, d2, "mixamo/Warlord_Heavy_Sweep", 1.14, 0.30, 0.25, 24.0, 30.0, 7.2, 0.76, 0.58)
		return

	_lunge_vel = d2 * 5.6
	visuals.play_anim("mixamo/Warlord_Heavy_Sweep", 0.06, 1.26, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -0.5, 0.68, 0.78)
	await get_tree().create_timer(0.28).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	hitbox.activate(_make_hit(24.0, 28.0, 6.5))
	_flash_slash_trail(0.24)
	await get_tree().create_timer(0.24).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if state != State.ATTACK:
		return

	# Phase II Swing 3 — Delayed overhead spin finisher
	await get_tree().create_timer(0.30).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	var d3 := _dir_to_target()
	_face_direction(d3, 0.55)
	_execute_single_swing(my_seq, d3, "mixamo/Great_Sword_High_Spin_Attack", 1.12, 0.36, 0.26, 30.0, 38.0, 9.0, 0.84, 0.72)


func _run_perilous_impaling_skewer(my_seq: int) -> void:
	## Move 1 — Impaling Titan-Skewer (silent white steel glint + steel scrape sting, ZERO red paint / ZERO captions!)
	perilous_telegraph.emit("THRUST")
	CombatVFX.play_sfx_2d(self, SFX_PERILOUS, 2.2, 0.96, 1.04)
	CombatVFX.spawn_weapon_glint(self, weapon_root.global_position)
	visuals.play_anim("mixamo/Polearm_2H_Idle", 0.08, 1.05, true)

	var windup := 0.62 if phase_two else 0.70
	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return

	var thrust_dir := _dir_to_target()
	_face_direction(thrust_dir, 0.85)
	state = State.ATTACK
	_lunge_vel = thrust_dir * (15.5 if phase_two else 13.5)
	visuals.play_anim("mixamo/Polearm_Thrust", 0.05, 1.38, true)
	CombatVFX.play_sfx(self, SFX_DODGE, global_position, 2.0, 0.60, 0.70)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, 1.5, 0.62, 0.72)
	CombatVFX.spawn_dodge_dust(self, global_position)

	var hit := _make_hit(30.0 if not phase_two else 35.0, 42.0, 9.5)
	hit.is_perilous_thrust = true
	hit.is_heavy = true
	hit.swing_dir = thrust_dir
	hitbox.activate(hit)
	_flash_slash_trail(0.32)

	await get_tree().create_timer(0.32).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = 0.80 if phase_two else 0.92
		_vulnerable_window = state_timer


func _run_bone_spike_fissure(my_seq: int) -> void:
	## Move 2 — Grounded Pale Tithe Bone-Spike Fissure (cobblestone dust vents -> matte fossilized bone spires!)
	var dir := _dir_to_target()
	_face_direction(dir, 0.85)
	visuals.play_anim("Spell_Simple_Shoot", 0.08, 0.88, true)
	CombatVFX.play_sfx(self, SFX_BONE_ERUPT, global_position, -2.0, 0.65, 0.75)
	CombatVFX.spawn_ground_fissure_telegraph(self, global_position, dir, 10.0, 0.56)

	await get_tree().create_timer(0.56).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return

	state = State.ATTACK
	CombatVFX.play_sfx(self, SFX_BONE_ERUPT, global_position + dir * 3.0, 3.0, 0.88, 0.98)
	if target != null and target.has_method("add_camera_shake"):
		target.add_camera_shake(0.22)

	var already_hit := false
	for i in range(5):
		if my_seq != _attack_seq_id or state != State.ATTACK:
			return
		var p_pos := global_position + dir * (2.2 + float(i) * 1.85)
		p_pos.y = global_position.y
		CombatVFX.spawn_bone_spike_pillar(self, p_pos, 2.3 + float(i) * 0.16, Color(0.68, 0.63, 0.55), false)
		if not already_hit and target != null and is_instance_valid(target):
			var flat_d := Vector2(target.global_position.x - p_pos.x, target.global_position.z - p_pos.z).length()
			if flat_d <= 1.85:
				already_hit = true
				var thb := target.get_node_or_null("Hurtbox3D") as Hurtbox3D
				if thb:
					var h := _make_hit(25.0 if not phase_two else 29.0, 32.0, 8.2)
					h.swing_dir = Vector3.UP + dir * 0.4
					thb.receive_hit(h)
		await get_tree().create_timer(0.09).timeout

	if my_seq != _attack_seq_id:
		return
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = 0.76 if phase_two else 0.88
		_vulnerable_window = state_timer


func _run_dread_wave_projectile(my_seq: int) -> void:
	## Move 3 — Smoky Dark-Ash Wind-Shear Cleave (deflectable with RMB, zero neon red!)
	var windup := 0.44 if phase_two else 0.54
	visuals.play_anim("mixamo/Great_Sword_Power_Up", 0.08, 1.0, true)
	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return

	state = State.ATTACK
	var waves := 2 if phase_two else 1
	for wi in range(waves):
		if my_seq != _attack_seq_id or state != State.ATTACK:
			return
		var fire_dir := _dir_to_target()
		_face_direction(fire_dir, 0.80)
		var anim := "mixamo/Warlord_Heavy_Sweep" if wi == 0 else "mixamo/Master_Slash_Outward"
		visuals.play_anim(anim, 0.05, 1.28, true)
		CombatVFX.play_sfx(self, SFX_CRESCENT_WAVE, weapon_root.global_position, 2.0, 0.70, 0.82)
		_flash_slash_trail(0.24)

		await get_tree().create_timer(0.22).timeout
		if my_seq != _attack_seq_id or state != State.ATTACK:
			return
		var wh := _make_hit(23.0 if not phase_two else 27.0, 28.0, 6.5)
		wh.is_projectile = true
		wh.swing_dir = fire_dir
		SlashWaveProjectile.spawn(
			self,
			global_position + fire_dir * 2.0 + Vector3(0.0, 1.35, 0.0),
			fire_dir,
			14.2 if not phase_two else 16.0,
			18.5,
			wh,
			Color(0.56, 0.52, 0.50, 0.46),
			2,
			2.9,
			-14.0 if wi == 0 else 14.0
		)
		if wi < waves - 1:
			await get_tree().create_timer(0.36).timeout

	if my_seq != _attack_seq_id:
		return
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = 0.68 if phase_two else 0.82
		_vulnerable_window = 0.58


func _run_jumpable_ground_shockwave(my_seq: int) -> void:
	## Move 4 — Ground-cracking Seismic Ring Slam (glint + sting, stone rubble & dust ripple, ZERO neon ring!)
	perilous_telegraph.emit("SWEEP")
	CombatVFX.play_sfx_2d(self, SFX_PERILOUS, 1.8, 0.88, 0.96)
	CombatVFX.spawn_weapon_glint(self, weapon_root.global_position)
	var windup := 0.58 if phase_two else 0.68
	visuals.play_anim("mixamo/Great_Sword_High_Spin_Attack", 0.08, 1.06 if phase_two else 0.96, true)

	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return
	var fresh_dir := _dir_to_target()
	_face_direction(fresh_dir, 0.75)
	state = State.ATTACK
	_lunge_vel = fresh_dir * 4.5
	CombatVFX.play_sfx(self, SFX_BONE_ERUPT, weapon_root.global_position, 2.2, 0.86, 0.96)

	var hit := _make_hit(25.0 if not phase_two else 31.0, 34.0, 8.6)
	hit.is_perilous_sweep = true
	hitbox.activate(hit)
	_flash_slash_trail(0.26)

	var shock_radius := 6.8 if phase_two else 5.8
	CombatVFX.spawn_ground_shockwave(self, global_position, shock_radius)
	if target != null and target.has_method("add_camera_shake"):
		target.add_camera_shake(0.26)
	_apply_jumpable_shockwave_hit(shock_radius)

	await get_tree().create_timer(0.26).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = 0.72 if phase_two else 0.86
		_vulnerable_window = 0.68


func _apply_jumpable_shockwave_hit(radius: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	var flat_dist := Vector2(target.global_position.x - global_position.x, target.global_position.z - global_position.z).length()
	var height_above_ground := target.global_position.y - global_position.y
	if flat_dist <= radius and height_above_ground < 0.72:
		var target_hurt := target.get_node_or_null("Hurtbox3D") as Hurtbox3D
		if target_hurt:
			var h := _make_hit(24.0 if not phase_two else 29.0, 34.0, 8.8)
			h.is_perilous_sweep = true
			target_hurt.receive_hit(h)


func _run_delayed_guillotine(my_seq: int) -> void:
	## Move 5 — Delayed Executioner Guillotine
	var windup := 0.58 if phase_two else 0.70
	visuals.play_anim("mixamo/Great_Sword_Slash", 0.08, 0.94 if phase_two else 0.84, true)
	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.TELEGRAPH:
		return
	var fresh_dir := _dir_to_target()
	_face_direction(fresh_dir, 0.65)
	state = State.ATTACK
	_lunge_vel = fresh_dir * (7.2 if phase_two else 6.0)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, 1.2, 0.60, 0.70)
	var hit := _make_hit(30.0 if not phase_two else 35.0, 38.0, 9.2)
	hit.is_heavy = true
	hitbox.activate(hit)
	_flash_slash_trail(0.25)

	await get_tree().create_timer(0.25).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	var slam_pos := global_position + fresh_dir * 2.2
	CombatVFX.spawn_ground_shockwave(self, slam_pos, 3.8)
	CombatVFX.play_sfx(self, SFX_BONE_ERUPT, slam_pos, 1.2, 1.02, 1.12)
	if target != null and target.has_method("add_camera_shake") and global_position.distance_to(target.global_position) < 10.0:
		target.add_camera_shake(0.24)
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = 0.80 if phase_two else 0.92
		_vulnerable_window = state_timer


func _run_drop_spike_meteor_dive(my_seq: int) -> void:
	## Move 6 (Phase II Signature) — Pale Tithe Drop-Spike Plunge (shadow + dust eddy, matte bone crown, zero bright red rings!)
	perilous_telegraph.emit("METEOR")
	CombatVFX.play_sfx_2d(self, SFX_PERILOUS, 2.4, 0.82, 0.90)
	CombatVFX.spawn_weapon_glint(self, weapon_root.global_position)

	state = State.ATTACK
	_is_airborne_dive = true
	visuals.play_anim("NinjaJump_Start", 0.06, 1.1, true)
	CombatVFX.spawn_ground_shockwave(self, global_position, 4.2)
	CombatVFX.play_sfx(self, SFX_DODGE, global_position, 2.8, 0.55, 0.62)

	var start_pos := global_position
	var apex_pos := Vector3(start_pos.x, start_pos.y + 8.0, start_pos.z)
	var rise_tw := create_tween()
	rise_tw.tween_property(self, "global_position", apex_pos, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(0.40).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		_is_airborne_dive = false
		return

	var drop_target := Vector3(
		clampf(target.global_position.x, -11.5, 11.5),
		_spawn_pos.y,
		clampf(target.global_position.z, -12.8, 12.8)
	) if target != null else _spawn_pos
	CombatVFX.spawn_meteor_target_ring(self, drop_target, 4.6, 0.68)
	visuals.play_anim("mixamo/Great_Sword_Slash", 0.06, 0.32, true)

	await get_tree().create_timer(0.54).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		_is_airborne_dive = false
		return

	var fall_tw := create_tween()
	fall_tw.tween_property(self, "global_position", drop_target, 0.22).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(0.22).timeout
	_is_airborne_dive = false
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return

	CombatVFX.play_sfx(self, SFX_BONE_ERUPT, drop_target, 4.2, 0.78, 0.88)
	CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, drop_target, 2.2, 0.75, 0.82)
	CombatVFX.spawn_ground_shockwave(self, drop_target, 7.2)
	if target != null and target.has_method("add_camera_shake"):
		target.add_camera_shake(0.48)

	for i in range(5):
		var ang := float(i) * TAU / 5.0
		var sp_pos := drop_target + Vector3(cos(ang) * 3.1, 0.0, sin(ang) * 3.1)
		CombatVFX.spawn_bone_spike_pillar(self, sp_pos, 2.6, Color(0.68, 0.63, 0.55), false)

	if target != null and is_instance_valid(target):
		var d_flat := Vector2(target.global_position.x - drop_target.x, target.global_position.z - drop_target.z).length()
		var h_above := target.global_position.y - drop_target.y
		if d_flat <= 4.5 or (d_flat <= 7.2 and h_above < 0.72):
			var thb := target.get_node_or_null("Hurtbox3D") as Hurtbox3D
			if thb:
				var h := _make_hit(35.0 if d_flat <= 4.5 else 25.0, 42.0, 10.5)
				h.is_perilous_sweep = true
				thb.receive_hit(h)

	state = State.RECOVER
	state_timer = 1.05
	_vulnerable_window = 1.05
	visuals.play_anim("ual2/Idle_Shield_Break", 0.08, 0.75, true)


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
	recover_time: float,
	vuln_time: float = 0.0
) -> void:
	state = State.ATTACK
	_lunge_vel = dir * (6.2 if phase_two else 5.2)
	visuals.play_anim(anim_name, 0.06, anim_speed, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, 0.0, 0.68, 0.78)

	await get_tree().create_timer(windup).timeout
	if my_seq != _attack_seq_id or state != State.ATTACK:
		return
	var hit := _make_hit(dmg, posture_dmg, kb)
	hit.swing_dir = dir
	hitbox.activate(hit)
	_flash_slash_trail(active)

	await get_tree().create_timer(active).timeout
	if my_seq != _attack_seq_id:
		return
	hitbox.deactivate()
	if state == State.ATTACK:
		state = State.RECOVER
		state_timer = recover_time
		_vulnerable_window = vuln_time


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
	var col := Color(0.84, 0.80, 0.76, 0.36) if phase_two else Color(0.76, 0.75, 0.73, 0.30)
	ribbon_trail.start_trail(duration, col)


func on_blade_clash(opponent: Node3D, _clash_point: Vector3, _my_hit: CombatHit, _other_hit: CombatHit) -> void:
	if state == State.DEAD or state == State.EXECUTED or state == State.BLADE_LOCKED:
		return
	_attack_seq_id += 1
	hitbox.deactivate()
	_is_airborne_dive = false

	var push := global_position - (opponent.global_position if opponent else global_position)
	push.y = 0.0
	if push.length() > 0.01:
		_knockback_vel = push.normalized() * 6.5
	_lunge_vel = Vector3.ZERO

	if state != State.STAGGERED:
		state = State.RECOIL
		state_timer = 0.52
		_vulnerable_window = 0.52
		visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.20, true)

	health_comp.add_posture(30.0)


func begin_blade_lock(opponent: Node3D) -> void:
	if state == State.DEAD:
		return
	_attack_seq_id += 1
	hitbox.deactivate()
	_is_airborne_dive = false
	_lunge_vel = Vector3.ZERO
	state = State.BLADE_LOCKED
	if opponent != null:
		_face_direction((opponent.global_position - global_position).normalized(), 1.0)
	visuals.play_anim("mixamo/Great_Sword_Slash", 0.06, 0.16, true)


func end_blade_lock(player_won: bool, attacker_pos: Vector3) -> void:
	if state == State.DEAD:
		return
	if player_won:
		var push := global_position - attacker_pos
		push.y = 0.0
		if push.length() > 0.01:
			_knockback_vel = push.normalized() * 10.0
		visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.05, true)
		state = State.RECOIL
		state_timer = 0.85
		_vulnerable_window = 0.85
		health_comp.apply_damage(40.0, 62.0)
	else:
		state = State.CHASE


func on_mikiri_countered(posture_dmg: float, attacker_pos: Vector3) -> void:
	if state == State.DEAD:
		return
	_attack_seq_id += 1
	hitbox.deactivate()
	_is_airborne_dive = false
	var push := global_position - attacker_pos
	push.y = 0.0
	if push.length() > 0.01:
		_knockback_vel = push.normalized() * 8.0
	_lunge_vel = Vector3.ZERO
	visuals.trigger_hit_twitch(push, 0.14)
	if state != State.STAGGERED:
		state = State.RECOIL
		state_timer = 0.84
		_vulnerable_window = 0.84
		visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.05, true)
	health_comp.add_posture(posture_dmg)


func begin_being_executed(executor: Node3D) -> void:
	if state == State.DEAD:
		return
	_attack_seq_id += 1
	_riposte_consumed = true
	hitbox.deactivate()
	_is_airborne_dive = false
	_lunge_vel = Vector3.ZERO
	state = State.EXECUTED
	deathblow_available_changed.emit(false)
	if executor != null:
		_face_direction((executor.global_position - global_position).normalized(), 1.0)
	visuals.play_anim("ual2/Idle_Shield_Break", 0.06, 0.65, true)


func finish_being_executed(damage: float, push_dir: Vector3) -> void:
	if state == State.DEAD:
		return
	var flat_push := Vector3(push_dir.x, 0.0, push_dir.z)
	if flat_push.length() > 0.01:
		_knockback_vel = flat_push.normalized() * 9.8
		visuals.trigger_hit_twitch(flat_push.normalized(), 0.15)
	health_comp.apply_damage(damage, 0.0)
	if state != State.DEAD:
		_riposte_consumed = false
		state = State.RECOIL
		state_timer = 0.68
		visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.05, true)


func on_attack_deflected(posture_damage: float, attacker_pos: Vector3 = Vector3.ZERO) -> void:
	_attack_seq_id += 1
	hitbox.deactivate()
	_is_airborne_dive = false

	var push := global_position - attacker_pos
	push.y = 0.0
	if push.length() > 0.01:
		_knockback_vel = push.normalized() * 6.2
		visuals.trigger_hit_twitch(push.normalized(), 0.10)
	_lunge_vel = Vector3.ZERO

	if state != State.DEAD and state != State.STAGGERED and state != State.EXECUTED:
		state = State.RECOIL
		state_timer = 0.44 if phase_two else 0.56
		_vulnerable_window = state_timer
		visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.20, true)

	health_comp.add_posture(posture_damage)


func _on_hit_received(hit: CombatHit) -> void:
	if state == State.DEAD or state == State.EXECUTED or state == State.BLADE_LOCKED:
		return
	if state == State.DORMANT:
		_awaken_boss()

	if state == State.STAGGERED and not _riposte_consumed:
		_riposte_consumed = true
		deathblow_available_changed.emit(false)
		var visceral_dmg := hit.damage * 2.10
		health_comp.apply_damage(visceral_dmg, 0.0)
		CombatVFX.spawn_blade_clash_burst(self, global_position + Vector3(0.0, 1.7, 0.0), true)
		CombatVFX.play_sfx(self, SFX_VISCERAL, global_position + Vector3(0.0, 1.7, 0.0), 3.0, 0.92, 1.02)
		if target != null and target.has_method("add_camera_shake"):
			target.add_camera_shake(0.40)
		state_timer = minf(state_timer, 0.42)
		return

	# Check Backstab / Flank & Vulnerable Counter Criticals (diegetic audio/VFX only, zero captions!)
	var crit_mult := 1.0
	var boss_fwd := -visuals.global_transform.basis.z.normalized()
	boss_fwd.y = 0.0
	var push_dir := Vector3.BACK
	if hit.attacker is Node3D:
		var from_att := global_position - (hit.attacker as Node3D).global_position
		from_att.y = 0.0
		if from_att.length() > 0.01:
			push_dir = from_att.normalized()
			if push_dir.dot(boss_fwd) > 0.42:
				crit_mult = 1.55
	if crit_mult <= 1.0 and _vulnerable_window > 0.0:
		crit_mult = 1.35

	# Pale Tithe Bone-Plate vs. Bram's Vane Stance:
	# Ordinary light strikes chip bone-plate at 0.80x posture; The Vane Stance shatters it at 1.45x posture!
	var bone_posture_mult := 1.45 if hit.is_vane_stance else 0.80

	# Subtle realistic cold-steel recoil flash + skeletal hit-twitch (ZERO neon body paint!)
	visuals.flash_overlay(Color(0.86, 0.84, 0.80, 0.14), 0.07)
	visuals.trigger_hit_twitch(push_dir, 0.11 if (crit_mult > 1.0 or hit.is_heavy or hit.is_vane_stance) else 0.06)

	if crit_mult > 1.0:
		CombatVFX.play_sfx(self, SFX_VISCERAL, global_position + Vector3(0.0, 1.6, 0.0), -1.0, 1.06, 1.16)
		CombatVFX.spawn_directional_slash_impact(self, global_position + Vector3(0.0, 1.6, 0.0), push_dir, false, true)
	elif hit.is_vane_stance:
		CombatVFX.play_sfx(self, SFX_HIT, global_position + Vector3(0.0, 1.5, 0.0), 0.5, 0.78, 0.86)

	var dmg := hit.damage * crit_mult * (1.25 if state == State.STAGGERED else 1.0)
	var eff_posture := hit.posture_damage * bone_posture_mult * (1.20 if crit_mult > 1.0 else 1.0)
	health_comp.apply_damage(dmg, eff_posture)

	var poise_hit := eff_posture * hit.poise_break_mult * (1.25 if (hit.is_heavy or hit.is_vane_stance) else 0.75)
	_poise_damage += poise_hit
	_poise_reset_timer = 3.6

	var kb_mult := 0.85 if _poise_damage >= max_poise else 0.25
	_knockback_vel = push_dir * clampf(hit.knockback * kb_mult, 1.0, 6.5)

	var can_interrupt := not _is_airborne_dive and state != State.STAGGERED and state != State.CINEMATIC
	if _poise_damage >= max_poise and can_interrupt:
		_poise_damage = 0.0
		_attack_seq_id += 1
		hitbox.deactivate()
		state = State.RECOIL
		state_timer = 0.46
		_vulnerable_window = 0.46
		visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.15, true)


func _on_posture_broken() -> void:
	if state == State.DEAD:
		return
	_attack_seq_id += 1
	_riposte_consumed = false
	_poise_damage = 0.0
	_is_airborne_dive = false
	state = State.STAGGERED
	state_timer = 2.85
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	visuals.play_anim("ual2/Idle_Shield_Break", 0.08, 0.82, true)
	CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, global_position + Vector3(0.0, 1.8, 0.0), 3.5, 0.94, 1.02)
	CombatVFX.spawn_blade_clash_burst(self, global_position + Vector3(0.0, 1.8, 0.0), true)
	deathblow_available_changed.emit(true)


func _attach_phase_two_props() -> void:
	## Grounded Phase II physical escalation: matte pale fossilized bone spurs + dark ash smoke & subtle hot-iron embers (ZERO neon red!)
	_clear_phase_two_props()
	var bone_mat := StandardMaterial3D.new()
	bone_mat.albedo_color = Color(0.68, 0.63, 0.54)
	bone_mat.roughness = 0.78
	bone_mat.metallic = 0.05
	bone_mat.emission_enabled = false

	for bname: String in ["upperarm_l", "upperarm_r", "spine_03"]:
		var holder := Node3D.new()
		holder.name = "Phase2BoneSpikes_" + bname
		for si in range(2):
			var mi := MeshInstance3D.new()
			var pm := PrismMesh.new()
			pm.size = Vector3(0.09, 0.34 + float(si) * 0.10, 0.09)
			mi.mesh = pm
			mi.material_override = bone_mat
			mi.position = Vector3(0.06 * (1.0 if si == 0 else -1.0), 0.12 + float(si) * 0.08, -0.08 if bname == "spine_03" else 0.0)
			mi.rotation_degrees = Vector3(-28.0 if bname == "spine_03" else 0.0, 0.0, (24.0 if bname == "upperarm_l" else -24.0))
			holder.add_child(mi)
		visuals.attach_to_bone(bname, holder)
		_phase_two_props.append(holder)

	# Dark charcoal ash smoke + tiny sparse iron ember flecks drifting off heated dark steel
	var smoke := GPUParticles3D.new()
	smoke.name = "Phase2SwordAsh"
	smoke.position = Vector3(0.0, 0.80, 0.0)
	smoke.amount = 22
	smoke.lifetime = 0.65
	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(0.04, 0.55, 0.04)
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 28.0
	pmat.initial_velocity_min = 0.5
	pmat.initial_velocity_max = 1.4
	pmat.gravity = Vector3(0.0, 0.8, 0.0)
	pmat.scale_min = 0.5
	pmat.scale_max = 1.1
	smoke.process_material = pmat
	var sm := SphereMesh.new()
	sm.radius = 0.045
	sm.height = 0.09
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.18, 0.17, 0.17, 0.36)
	smat.roughness = 1.0
	sm.material = smat
	smoke.draw_pass_1 = sm
	weapon_root.add_child(smoke)
	_phase_two_props.append(smoke)


func _clear_phase_two_props() -> void:
	for p in _phase_two_props:
		if is_instance_valid(p):
			p.queue_free()
	_phase_two_props.clear()


func _enter_phase_two() -> void:
	phase_two = true
	_poise_damage = 0.0
	_meteor_dive_cd = 2.0
	_attach_phase_two_props()

	if state != State.DEAD and state != State.STAGGERED and state != State.EXECUTED:
		_attack_seq_id += 1
		hitbox.deactivate()
		_is_airborne_dive = false
		_lunge_vel = Vector3.ZERO
		state = State.CINEMATIC
		visuals.play_anim("mixamo/Great_Sword_Power_Up", 0.08, 1.08, true)

	CombatVFX.play_sfx(self, SFX_AWAKENING, global_position, 2.5, 0.58, 0.65)
	CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, global_position, 2.2, 0.72, 0.80)
	if ResourceLoader.exists(VO_BOSS_PHASE2):
		CombatVFX.play_sfx_2d(self, VO_BOSS_PHASE2, 4.5, 0.98, 1.02)
	CombatVFX.spawn_ground_shockwave(self, global_position, 8.5)
	if target != null and target.has_method("add_camera_shake"):
		target.add_camera_shake(0.38)
	phase_two_entered.emit()
	phase_two_cinematic_triggered.emit()


func _on_died() -> void:
	_attack_seq_id += 1
	state = State.DEAD
	_is_airborne_dive = false
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	visuals.set_persistent_overlay(null)
	deathblow_available_changed.emit(false)
	visuals.play_anim("Death01", 0.1, 0.86, true)
	CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, global_position, 3.8, 0.68, 0.76)
	if ResourceLoader.exists(VO_BOSS_DEFEAT):
		CombatVFX.play_sfx_2d(self, VO_BOSS_DEFEAT, 4.5, 0.98, 1.02)
	boss_banner.emit("WARLORD FELLED", Color(0.88, 0.78, 0.52))
	boss_defeated.emit()
