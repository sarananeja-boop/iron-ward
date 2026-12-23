extends CharacterBody3D

signal subtitle_spoken(speaker: String, text: String, duration: float)
signal trial_ui_updated(title: String, goal: String, controls_hint: String, active: bool)
signal interact_requested()
signal gauntlet_intro_requested()
signal spar_progress_changed(deflects: int, required: int)
signal vane_lesson_requested()
signal guard_break_progress(breaks: int, required: int)
signal spar_completed()

enum State { IDLE, APPROACH, STRAFE, BACKSTEP, TELEGRAPH, SWING, GUARD_BRACE, RECOIL, RECOVER, CUTSCENE, DONE }

enum Trial {
	NONE,
	TRIAL_1_COMBO_HEAVY,
	TRIAL_2_DODGE_COUNTER,
	TRIAL_3_IRON_CADENCE,
	TRIAL_4_WEAPON_ART,
	TRIAL_5_VANE_MASTERY,
	COMPLETE,
}

const SFX_SLASH := "res://assets/audio/weapons/light_steel_swing_01.wav"
const SFX_DEFLECT := "res://assets/audio/weapons/light_steel_deflect_01.wav"
const SFX_CLASH := "res://assets/audio/combat/blade_clash_ring.wav"
const SFX_POSTURE_SHATTER := "res://assets/audio/combat/posture_shatter_gong.wav"
const SFX_PERILOUS := "res://assets/audio/combat/perilous_kanji_sting.wav"
const SFX_STEP := "res://assets/audio/player_footstep.wav"

# Calibrated native stride speeds at Orrik's 1.04x rig scale (eliminates foot-sliding / gliding)
const NATIVE_WALK_1H := 1.48
const NATIVE_RUN_1H := 3.95
const NATIVE_STRAFE_1H := 2.35

# Chalk sparring ring geometry (overridable via ring_center export for seamless Valen Courtyard arena!)
@export var ring_center: Vector3 = Vector3(0.5, 0.0, -0.5)
const RING_SOFT_RADIUS := 4.35
const RING_HARD_RADIUS := 4.85

# Existing real Gemini Orrik VO files (preserved 100% intact)
const VO_SPAR_START := "res://assets/audio/dialogue/orrik_spar_start.wav"
const VO_SPAR_COMPLETE := "res://assets/audio/dialogue/orrik_spar_complete.wav"
const VO_DEFLECTS := [
	"res://assets/audio/dialogue/orrik_deflect_01.wav",
	"res://assets/audio/dialogue/orrik_deflect_02.wav",
	"res://assets/audio/dialogue/orrik_deflect_03.wav",
]
const VO_HITS := [
	"res://assets/audio/dialogue/orrik_hit_01.wav",
	"res://assets/audio/dialogue/orrik_hit_02.wav",
	"res://assets/audio/dialogue/orrik_hit_03.wav",
]

# Sliced Gemini VO clips for the 5-Trial Combat Mastery Gauntlet
const VO_TRIAL1_START := "res://assets/audio/dialogue/orrik_trial1_start.wav"
const VO_TRIAL1_CLEAR := "res://assets/audio/dialogue/orrik_trial1_clear.wav"
const VO_TRIAL2_START := "res://assets/audio/dialogue/orrik_trial2_start.wav"
const VO_TRIAL2_CLEAR := "res://assets/audio/dialogue/orrik_trial2_clear.wav"
const VO_TRIAL4_START := "res://assets/audio/dialogue/orrik_trial4_start.wav"
const VO_TRIAL4_CLEAR := "res://assets/audio/dialogue/orrik_trial4_clear.wav"
const VO_TRIAL5_BREAK := "res://assets/audio/dialogue/orrik_trial5_break.wav"

const BARKS_DEFLECT := [
	"Good! Feel that ring in your wrist? That's his balance breaking.",
	"Again. Hold your ground—never trade weight with a bigger man.",
	"Clean steel. Your father had that exact timing.",
]
const BARKS_HIT := [
	"Too early. You're flinching at the wind-up.",
	"Don't roll backward into a corner. Step through the arc.",
	"Up. In a real duel, you don't get a second breath.",
]

@export var display_name: String = "ORRIK — MASTER-AT-ARMS"
@export var defer_interact_to_controller: bool = true
@export var required_dodge_counters: int = 2
@export var required_deflects: int = 4
@export var required_guard_breaks: int = 3

@onready var visuals: HumanoidRigController = $Visuals
@onready var weapon_root: Node3D = $Visuals/WeaponRoot
@onready var hitbox: Hitbox3D = $Visuals/WeaponRoot/Hitbox3D
@onready var hurtbox: Hurtbox3D = $Hurtbox3D
@onready var prompt_label: Label3D = $PromptLabel
@onready var talk_area: Area3D = $TalkArea

var state: State = State.IDLE
var current_trial: Trial = Trial.NONE
var target: Node3D = null
var _player_near: bool = false
var _spar_active: bool = false
var _spar_done: bool = false

# Per-trial progression counters
var trial1_combo_done: bool = false
var trial1_heavy_done: bool = false
var dodge_counter_count: int = 0
var deflect_count: int = 0
var trial4_art_done: bool = false
var guard_break_count: int = 0

var _seq_id: int = 0
var _state_timer: float = 0.0
var _swing_idx: int = 0
var _cadence_variant: int = 0
var _strafe_dir: float = 1.0
var _trial5_counter_pending: bool = false
var _lunge_vel: Vector3 = Vector3.ZERO
var _knockback_vel: Vector3 = Vector3.ZERO
var _footstep_timer: float = 0.25
var _home_pos: Vector3 = Vector3.ZERO
var _bark_idx: int = 0
var _vo_player: AudioStreamPlayer = null


func _ready() -> void:
	add_to_group("enemies")
	_home_pos = global_position
	_vo_player = AudioStreamPlayer.new()
	_vo_player.name = "OrrikVoicePlayer"
	_vo_player.volume_db = 4.5
	add_child(_vo_player)
	visuals.setup_rig()
	CharacterWardrobe.build_weapon_mesh(weapon_root, WeaponData.WeaponStyle.LONGSWORD)
	visuals.attach_weapon_to_right_palm(weapon_root, Vector3(90.0, 0.0, 0.0))
	visuals.play_anim("mixamo/Orrik_Master_Idle", 0.0, 0.92)

	hurtbox.owner_node = self
	hurtbox.hit_received.connect(_on_hit_received)
	hitbox.hit_landed.connect(_on_spar_hit_player)
	talk_area.body_entered.connect(_on_body_entered)
	talk_area.body_exited.connect(_on_body_exited)
	if prompt_label:
		prompt_label.visible = false


func is_alive() -> bool:
	return _spar_active and not _spar_done and state != State.CUTSCENE


func _unhandled_input(event: InputEvent) -> void:
	if _player_near and not _spar_active and state != State.CUTSCENE and event is InputEventKey and event.pressed and event.physical_keycode == KEY_E:
		if defer_interact_to_controller and interact_requested.get_connections().size() > 0:
			interact_requested.emit()
		else:
			request_gauntlet_start()


func set_prompt_text(txt: String) -> void:
	if prompt_label != null:
		prompt_label.text = txt


func stop_voice() -> void:
	if _vo_player != null and _vo_player.playing:
		_vo_player.stop()


func speak_line(text: String, duration: float, vo_path: String = "") -> float:
	var eff_dur := duration
	if vo_path != "" and ResourceLoader.exists(vo_path) and _vo_player != null:
		var stream := load(vo_path) as AudioStream
		if stream != null:
			_vo_player.stream = stream
			_vo_player.volume_db = 4.5
			_vo_player.play()
			eff_dur = maxf(eff_dur, stream.get_length() + 0.35)
	subtitle_spoken.emit("ORRIK", text, eff_dur)
	return eff_dur


func request_gauntlet_start() -> void:
	if _spar_active or state == State.CUTSCENE:
		return
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	target = players[0] as Node3D
	state = State.CUTSCENE
	if prompt_label:
		prompt_label.visible = false
	gauntlet_intro_requested.emit()


func start_sparring() -> void:
	## Begins the 5-Trial Combat Mastery Gauntlet at Trial 1 inside the chalk ring.
	if target == null:
		var players := get_tree().get_nodes_in_group("player")
		if players.is_empty():
			return
		target = players[0] as Node3D
	_spar_active = true
	_spar_done = false
	trial1_combo_done = false
	trial1_heavy_done = false
	dodge_counter_count = 0
	deflect_count = 0
	trial4_art_done = false
	guard_break_count = 0
	_trial5_counter_pending = false
	_lunge_vel = Vector3.ZERO
	_knockback_vel = Vector3.ZERO
	_clamp_inside_ring()
	if prompt_label:
		prompt_label.visible = false
	begin_trial(Trial.TRIAL_1_COMBO_HEAVY)


func begin_trial(trial: Trial) -> void:
	if target == null:
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			target = players[0] as Node3D
	_seq_id += 1
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	_knockback_vel = Vector3.ZERO
	current_trial = trial
	_spar_active = true
	_spar_done = false
	if prompt_label:
		prompt_label.visible = false

	match trial:
		Trial.TRIAL_1_COMBO_HEAVY:
			trial1_combo_done = false
			trial1_heavy_done = false
			state = State.STRAFE
			_state_timer = 1.95
			speak_line(
				"Trial One: Steel and weight. Lock on, chain a full three-hit combo, then break my poise with a heavy cleave.",
				6.0,
				VO_TRIAL1_START
			)
		Trial.TRIAL_2_DODGE_COUNTER:
			dodge_counter_count = 0
			state = State.STRAFE
			_state_timer = 0.85
			speak_line(
				"Trial Two: Footwork. A heavy sweep will crush a static guard. Quickstep through my arc and punish with two counter-cuts.",
				6.2,
				VO_TRIAL2_START
			)
		Trial.TRIAL_3_IRON_CADENCE:
			deflect_count = 0
			state = State.APPROACH
			speak_line(
				"No wild swings. Watch my shoulder, not my edge. Steel meets steel on the beat—that's the Iron Cadence.",
				6.2,
				VO_SPAR_START
			)
			spar_progress_changed.emit(deflect_count, required_deflects)
		Trial.TRIAL_4_WEAPON_ART:
			trial4_art_done = false
			if target != null and target.get("resolve") != null and float(target.get("resolve")) < 100.0:
				target.set("resolve", 100.0)
				if target.has_signal("resolve_changed") and target.get("stats") != null:
					target.resolve_changed.emit(100.0, float(target.stats.max_resolve))
			state = State.STRAFE
			_state_timer = 1.45
			speak_line(
				"Trial Four: Spend what you earned. You've built a full charge of Resolve—unleash Ashen Cross and stagger me clean.",
				6.2,
				VO_TRIAL4_START
			)
		Trial.TRIAL_5_VANE_MASTERY:
			guard_break_count = 0
			_trial5_counter_pending = false
			state = State.GUARD_BRACE
			_state_timer = 3.0
			visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.14, 0.92, true)
			guard_break_progress.emit(guard_break_count, required_guard_breaks)
		_:
			pass

	_emit_trial_ui()


func begin_vane_guard_drill() -> void:
	if target == null:
		var players := get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			target = players[0] as Node3D
	begin_trial(Trial.TRIAL_5_VANE_MASTERY)


func _emit_trial_ui() -> void:
	match current_trial:
		Trial.TRIAL_1_COMBO_HEAVY:
			var c_mark := "[✓]" if trial1_combo_done else "[ ]"
			var h_mark := "[✓]" if trial1_heavy_done else "[ ]"
			trial_ui_updated.emit(
				"TRIAL I / V — STEEL & WEIGHT",
				"%s Land 3-Hit Combo Finisher\n%s Land Heavy Cleave" % [c_mark, h_mark],
				"[Tab] Lock-On  •  [LMB x3] Combo  •  [V] or Hold [LMB] Heavy",
				true
			)
		Trial.TRIAL_2_DODGE_COUNTER:
			trial_ui_updated.emit(
				"TRIAL II / V — FOOTWORK & COUNTER",
				"Evade Orrik's sweep & land Dodge-Counters: %d / %d" % [dodge_counter_count, required_dodge_counters],
				"[Shift] or [C] Quickstep through arc  •  [LMB] Counter-Cut",
				true
			)
		Trial.TRIAL_3_IRON_CADENCE:
			trial_ui_updated.emit(
				"TRIAL III / V — THE IRON CADENCE",
				"Perfect Deflect Orrik's cadence: %d / %d\n(Builds Resolve charges on impact)" % [deflect_count, required_deflects],
				"Tap [RMB] as steel meets steel",
				true
			)
		Trial.TRIAL_4_WEAPON_ART:
			var cur_res := int(floor(float(target.get("resolve")) / 100.0)) if (target and target.get("resolve") != null) else 0
			trial_ui_updated.emit(
				"TRIAL IV / V — WEAPON ART",
				"Strike Orrik with Ashen Cross (Resolve: %d / 3)" % cur_res,
				"[RMB + LMB] or [Z] Weapon Art (1 Resolve)  •  Deflect if empty",
				true
			)
		Trial.TRIAL_5_VANE_MASTERY:
			trial_ui_updated.emit(
				"TRIAL V / V — THE VANE STANCE",
				"Shatter Orrik's Heavy Guard in Vane Stance: %d / %d\n(Deflect his counter-swings between breaks)" % [guard_break_count, required_guard_breaks],
				"[Q] Shift into Vane Stance  •  [LMB / V] Shatter Guard  •  [RMB] Deflect",
				true
			)
		_:
			trial_ui_updated.emit("", "", "", false)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 22.0 * delta
	elif velocity.y <= 0.0:
		velocity.y = -0.8

	if not _spar_active or _spar_done or target == null:
		velocity.x = lerpf(velocity.x, 0.0, 14.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 14.0 * delta)
		if target != null and state != State.CUTSCENE:
			_face_target(target, 4.5 * delta)
		if state != State.CUTSCENE:
			visuals.play_anim("mixamo/Orrik_Master_Idle", 0.16, 0.92)
		move_and_slide()
		return

	var to_p := target.global_position - global_position
	to_p.y = 0.0
	var dist := to_p.length()
	var dir := to_p.normalized() if dist > 0.01 else Vector3.FORWARD
	var right := Vector3(-dir.z, 0.0, dir.x)

	# Soft ring-edge pull keeps Orrik's footwork gracefully inside the chalk ring!
	var from_ring := global_position - ring_center
	from_ring.y = 0.0
	var ring_dist := from_ring.length()
	var inward_pull := Vector3.ZERO
	if ring_dist > RING_SOFT_RADIUS:
		var edge_t := clampf((ring_dist - RING_SOFT_RADIUS) / (RING_HARD_RADIUS - RING_SOFT_RADIUS), 0.0, 1.0)
		inward_pull = -from_ring.normalized() * (1.85 * edge_t)

	var player_attacking := bool(target.get("is_attacking")) if target.get("is_attacking") != null else false

	match state:
		State.CUTSCENE:
			velocity.x = lerpf(velocity.x, 0.0, 16.0 * delta)
			velocity.z = lerpf(velocity.z, 0.0, 16.0 * delta)
			_face_target(target, 6.5 * delta)

		State.GUARD_BRACE:
			# Trial 5 active Heavy Iron Guard: stalks cleanly in guard, then counter-attacks!
			_face_target(target, 9.0 * delta)
			var desired_v := Vector3.ZERO
			if dist > 3.15:
				desired_v = dir * 1.45 + inward_pull
			elif dist < 1.55:
				desired_v = (-dir * 1.15) + inward_pull
			else:
				desired_v = (right * _strafe_dir * 0.85) + inward_pull
			velocity.x = lerpf(velocity.x, desired_v.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, desired_v.z, 10.0 * delta)
			_update_locomotion_anim(Vector3(velocity.x, 0.0, velocity.z), delta, true)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_strafe_dir = -_strafe_dir
				_trial5_counter_pending = true
				state = State.APPROACH

		State.STRAFE:
			_face_target(target, 8.5 * delta)
			# Intelligent duel spacing: circles at blade range, flips strafe near chalk edge, backs off if crowded
			if ring_dist > RING_SOFT_RADIUS + 0.15 and right.dot(from_ring.normalized()) * _strafe_dir > 0.2:
				_strafe_dir = -_strafe_dir
			var ideal_dist := 2.75 if current_trial == Trial.TRIAL_1_COMBO_HEAVY else 3.05
			var radial := clampf(dist - ideal_dist, -1.0, 1.0)
			# If Kael is swinging during Trial 1, hold spacing so his 3-hit combo / heavy cleave lands cleanly!
			var strafe_spd := 0.55 if (current_trial == Trial.TRIAL_1_COMBO_HEAVY and player_attacking and dist < 3.0) else 1.85
			var move_v := (right * _strafe_dir * strafe_spd) + (dir * radial * 1.20) + inward_pull
			if move_v.length() > 2.35:
				move_v = move_v.normalized() * 2.35
			velocity.x = lerpf(velocity.x, move_v.x, 10.0 * delta)
			velocity.z = lerpf(velocity.z, move_v.z, 10.0 * delta)
			_update_locomotion_anim(Vector3(velocity.x, 0.0, velocity.z), delta, false)
			_state_timer -= delta
			if _state_timer <= 0.0:
				_strafe_dir = -_strafe_dir
				state = State.APPROACH

		State.BACKSTEP:
			# Crisp tactical disengage inside the ring after exchanges so fighters never hug/clip
			_face_target(target, 9.0 * delta)
			var back_v := (-dir * 2.15) + (right * _strafe_dir * 0.35) + inward_pull * 1.4
			velocity.x = lerpf(velocity.x, back_v.x, 14.0 * delta)
			velocity.z = lerpf(velocity.z, back_v.z, 14.0 * delta)
			_update_locomotion_anim(Vector3(velocity.x, 0.0, velocity.z), delta, false)
			_state_timer -= delta
			if _state_timer <= 0.0 or dist >= 3.2:
				state = State.STRAFE
				_state_timer = 1.15 if current_trial == Trial.TRIAL_1_COMBO_HEAVY else 0.75

		State.APPROACH:
			_face_target(target, 9.5 * delta)
			# True melee blade reach: Orrik closes into genuine steel-crossing range (<= 1.95m) before committing!
			var reach := 2.05 if current_trial == Trial.TRIAL_2_DODGE_COUNTER else 1.85
			if dist > reach:
				var spd_target := 3.75 if dist > 3.6 else 2.35
				var approach_v := dir * spd_target + inward_pull * 0.65
				velocity.x = lerpf(velocity.x, approach_v.x, 11.0 * delta)
				velocity.z = lerpf(velocity.z, approach_v.z, 11.0 * delta)
				_update_locomotion_anim(Vector3(velocity.x, 0.0, velocity.z), delta, false)
			else:
				velocity.x = 0.0
				velocity.z = 0.0
				_begin_trial_attack()

		State.TELEGRAPH:
			_face_target(target, 10.5 * delta)
			# If Kael backs well out of blade range during windup, abort cleanly instead of swinging at empty air!
			if dist > 3.10:
				_seq_id += 1
				hitbox.deactivate()
				state = State.APPROACH
			elif dist > 1.75:
				# Subtle martial forward pressure step during windup so Kael can't micro-walk out of reach
				var creep := dir * 1.15
				velocity.x = lerpf(velocity.x, creep.x, 10.0 * delta)
				velocity.z = lerpf(velocity.z, creep.z, 10.0 * delta)
			else:
				velocity.x = lerpf(velocity.x, 0.0, 16.0 * delta)
				velocity.z = lerpf(velocity.z, 0.0, 16.0 * delta)

		State.SWING:
			_face_target(target, 4.5 * delta)
			velocity.x = lerpf(velocity.x, _lunge_vel.x, 14.0 * delta)
			velocity.z = lerpf(velocity.z, _lunge_vel.z, 14.0 * delta)
			_lunge_vel = _lunge_vel.lerp(Vector3.ZERO, 7.5 * delta)

		State.RECOIL, State.RECOVER:
			_face_target(target, 7.0 * delta)
			velocity.x = lerpf(velocity.x, _knockback_vel.x, 14.0 * delta)
			velocity.z = lerpf(velocity.z, _knockback_vel.z, 14.0 * delta)
			_knockback_vel = _knockback_vel.lerp(Vector3.ZERO, 11.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				if current_trial == Trial.TRIAL_5_VANE_MASTERY:
					if _trial5_counter_pending:
						state = State.APPROACH
					else:
						state = State.GUARD_BRACE
						_state_timer = 2.65
						visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.14, 0.92, true)
				elif dist < 1.45 and current_trial != Trial.TRIAL_3_IRON_CADENCE:
					state = State.BACKSTEP
					_state_timer = 0.50
				elif current_trial in [Trial.TRIAL_1_COMBO_HEAVY, Trial.TRIAL_4_WEAPON_ART]:
					state = State.STRAFE
					_state_timer = 1.55 if current_trial == Trial.TRIAL_1_COMBO_HEAVY else 1.15
				elif current_trial == Trial.TRIAL_2_DODGE_COUNTER:
					state = State.STRAFE
					_state_timer = 0.65
				else:
					state = State.APPROACH

	move_and_slide()
	_clamp_inside_ring()


func _clamp_inside_ring() -> void:
	if not _spar_active or _spar_done:
		return
	var offset := global_position - ring_center
	offset.y = 0.0
	if offset.length() > RING_HARD_RADIUS:
		var clamped := offset.normalized() * RING_HARD_RADIUS
		global_position.x = ring_center.x + clamped.x
		global_position.z = ring_center.z + clamped.z


func _update_locomotion_anim(horiz_vel: Vector3, delta: float, is_braced: bool) -> void:
	var spd := horiz_vel.length()
	if spd < 0.24:
		if is_braced:
			visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.14, 0.92)
		else:
			visuals.play_anim("mixamo/Orrik_Master_Idle", 0.14, 0.92)
		_footstep_timer = 0.16
		return

	var fwd := -visuals.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.001 else Vector3.FORWARD
	var right := Vector3(-fwd.z, 0.0, fwd.x)

	var local_fwd := horiz_vel.dot(fwd)
	var local_right := horiz_vel.dot(right)

	if absf(local_right) > absf(local_fwd) * 0.72:
		var strafe_anim := "mixamo/Sword_1H_Strafe_Right" if local_right > 0.0 else "mixamo/Sword_1H_Strafe_Left"
		var rate := clampf(spd / NATIVE_STRAFE_1H, 0.72, 1.32)
		visuals.play_anim(strafe_anim, 0.12, rate)
		_tick_footsteps(delta, 0.38 / rate)
	elif local_fwd < -0.25:
		# Reverse walk cycle when stepping backward so feet match backward motion (zero forward-sliding!)
		var rev_rate := clampf(spd / NATIVE_WALK_1H, 0.75, 1.25)
		visuals.play_anim("mixamo/Sword_1H_Walk", 0.12, -rev_rate)
		_tick_footsteps(delta, 0.44 / rev_rate)
	elif spd > 2.85:
		var run_rate := clampf(spd / NATIVE_RUN_1H, 0.80, 1.22)
		visuals.play_anim("mixamo/Sword_1H_Run", 0.10, run_rate)
		_tick_footsteps(delta, 0.34 / run_rate)
	else:
		var walk_rate := clampf(spd / NATIVE_WALK_1H, 0.78, 1.35)
		visuals.play_anim("mixamo/Sword_1H_Walk", 0.12, walk_rate)
		_tick_footsteps(delta, 0.46 / walk_rate)


func _tick_footsteps(delta: float, interval: float) -> void:
	_footstep_timer -= delta
	if _footstep_timer <= 0.0:
		_footstep_timer = maxf(0.18, interval)
		CombatVFX.play_sfx(self, SFX_STEP, global_position, -12.0, 0.84, 0.96)


func _begin_trial_attack() -> void:
	_seq_id += 1
	var my_seq := _seq_id
	state = State.TELEGRAPH
	_cadence_variant = (_cadence_variant + 1) % 3

	match current_trial:
		Trial.TRIAL_2_DODGE_COUNTER:
			await _execute_perilous_sweep(my_seq)
			if my_seq != _seq_id or _spar_done:
				return
			if state == State.SWING:
				state = State.RECOVER
				_state_timer = 1.10
				visuals.play_anim("mixamo/Orrik_Master_Idle", 0.14, 0.92)

		Trial.TRIAL_3_IRON_CADENCE:
			# Intelligent cadence mix-ups: fast 2-hit, delayed-beat 2-hit, and 3-hit finisher once Kael reaches 2/4!
			var second_delay := 0.42 if _cadence_variant == 1 else 0.24
			await _execute_orrik_swing(my_seq, "mixamo/Master_Slash_Inward", 0.48, 1.62, 8.0, 18.0, 3.2)
			if my_seq != _seq_id or _spar_done or state != State.SWING:
				return
			state = State.TELEGRAPH
			await get_tree().create_timer(second_delay).timeout
			if my_seq != _seq_id or _spar_done or state != State.TELEGRAPH:
				return
			await _execute_orrik_swing(my_seq, "mixamo/Master_Slash_Outward", 0.22, 1.66, 9.0, 20.0, 3.4)
			if my_seq != _seq_id or _spar_done or state != State.SWING:
				return
			if deflect_count >= 2 and _cadence_variant == 2:
				state = State.TELEGRAPH
				await get_tree().create_timer(0.28).timeout
				if my_seq != _seq_id or _spar_done or state != State.TELEGRAPH:
					return
				await _execute_orrik_swing(my_seq, "mixamo/Sword_And_Shield_Attack", 0.26, 1.52, 10.0, 24.0, 4.0)
			if my_seq != _seq_id or _spar_done:
				return
			if state == State.SWING:
				state = State.RECOVER
				_state_timer = 0.95
				visuals.play_anim("mixamo/Orrik_Master_Idle", 0.14, 0.92)

		Trial.TRIAL_5_VANE_MASTERY:
			# Final test: fierce 2-hit counter-combo, mixing in a perilous sweep after the 2nd guard-break!
			_trial5_counter_pending = false
			if guard_break_count >= 2 and _cadence_variant == 1:
				await _execute_perilous_sweep(my_seq)
			else:
				await _execute_orrik_swing(my_seq, "mixamo/Master_Slash_Inward", 0.46, 1.66, 9.0, 20.0, 3.4)
				if my_seq != _seq_id or _spar_done or state != State.SWING:
					return
				state = State.TELEGRAPH
				await get_tree().create_timer(0.26).timeout
				if my_seq != _seq_id or _spar_done or state != State.TELEGRAPH:
					return
				await _execute_orrik_swing(my_seq, "mixamo/Master_Slash_Outward", 0.22, 1.68, 10.0, 22.0, 3.6)
			if my_seq != _seq_id or _spar_done:
				return
			if state == State.SWING:
				state = State.RECOVER
				_state_timer = 0.85
				visuals.play_anim("mixamo/Orrik_Master_Idle", 0.14, 0.92)

		_:
			# Trial 1 & Trial 4: smart check-swing (occasionally delayed beat) to reward spacing & combo timing
			_swing_idx = (_swing_idx + 1) % 2
			var anim := "mixamo/Master_Slash_Inward" if _swing_idx == 0 else "mixamo/Master_Slash_Outward"
			var windup := 0.62 if _cadence_variant == 1 else 0.50
			await _execute_orrik_swing(my_seq, anim, windup, 1.56, 7.0, 16.0, 2.8)
			if my_seq != _seq_id or _spar_done:
				return
			if state == State.SWING:
				state = State.RECOVER
				_state_timer = 1.20
				visuals.play_anim("mixamo/Orrik_Master_Idle", 0.14, 0.92)


func _dist_to_target_flat() -> float:
	if target == null:
		return 999.0
	var v := target.global_position - global_position
	v.y = 0.0
	return v.length()


func _execute_perilous_sweep(my_seq: int) -> void:
	# Calm coiled windup (NOT looping Sword_Block swing!) + clear glint & sting cue
	visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.10, 0.95, true)
	CombatVFX.spawn_weapon_glint(self, weapon_root.global_position)
	CombatVFX.play_sfx(self, SFX_PERILOUS, weapon_root.global_position, -1.5, 1.02, 1.10)
	await get_tree().create_timer(0.54).timeout
	if my_seq != _seq_id or state != State.TELEGRAPH or _spar_done:
		return
	# Abort cleanly if Kael backed well out of range during windup (never swing wildly at empty air!)
	var d_now := _dist_to_target_flat()
	if d_now > 3.05:
		state = State.APPROACH
		return
	state = State.SWING
	var fwd := -visuals.global_transform.basis.z.normalized()
	_lunge_vel = fwd * clampf(d_now * 3.1, 4.0, 6.8)
	visuals.play_anim("mixamo/Warlord_Heavy_Sweep", 0.06, 1.30, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -1.0, 0.84, 0.92)
	# Frame-calibrated to Warlord_Heavy_Sweep's actual blade-crossing arc (0.34s..0.68s at 1.30x)
	await get_tree().create_timer(0.32).timeout
	if my_seq != _seq_id or state != State.SWING or _spar_done:
		return
	var sweep := CombatHit.new()
	sweep.damage = 10.0
	sweep.posture_damage = 38.0
	sweep.knockback = 4.6
	sweep.is_perilous_sweep = true
	sweep.attacker = self
	hitbox.activate(sweep)
	await get_tree().create_timer(0.34).timeout
	if my_seq != _seq_id:
		return
	hitbox.deactivate()


func _execute_orrik_swing(my_seq: int, anim: String, windup: float, anim_spd: float, dmg: float, post: float, lunge_spd: float) -> void:
	visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.10, 0.95, true)
	await get_tree().create_timer(windup).timeout
	if my_seq != _seq_id or state != State.TELEGRAPH or _spar_done:
		return
	# Abort cleanly if Kael backed out of blade range before the strike!
	var d_now := _dist_to_target_flat()
	if d_now > 2.95:
		state = State.APPROACH
		return

	state = State.SWING
	var fwd := -visuals.global_transform.basis.z.normalized()
	_lunge_vel = fwd * clampf(maxf(lunge_spd, d_now * 2.8), 3.6, 6.4)
	visuals.play_anim(anim, 0.06, anim_spd, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -2.0)

	# Frame-calibrated to cover Master_Slash_Inward (peak 0.15s) & Outward/Attack (peak 0.28s)
	await get_tree().create_timer(0.12).timeout
	if my_seq != _seq_id or state != State.SWING or _spar_done:
		return
	var hit := CombatHit.new()
	hit.damage = dmg
	hit.posture_damage = post
	hit.knockback = 2.9
	hit.attacker = self
	hitbox.activate(hit)

	await get_tree().create_timer(0.32).timeout
	if my_seq != _seq_id:
		return
	hitbox.deactivate()


func on_blade_clash(_opponent: Node3D, clash_point: Vector3, _my_hit: CombatHit, _other_hit: CombatHit) -> void:
	## Authentic steel-on-steel clash during sparring!
	if _spar_done or state == State.CUTSCENE:
		return
	_seq_id += 1
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	state = State.RECOIL
	_state_timer = 0.72
	var away := (global_position - target.global_position) if target else Vector3.BACK
	away.y = 0.0
	_knockback_vel = (away.normalized() if away.length() > 0.01 else Vector3.BACK) * 3.0
	visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.25, true)
	CombatVFX.spawn_blade_clash_burst(self, clash_point, false)
	CombatVFX.play_sfx(self, SFX_CLASH, clash_point, 0.5, 0.96, 1.06)


func on_attack_deflected(_posture_damage: float, _attacker_pos: Vector3 = Vector3.ZERO) -> void:
	if _spar_done or state == State.CUTSCENE:
		return
	_seq_id += 1
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	state = State.RECOIL
	_state_timer = 0.92
	var away := (global_position - target.global_position) if target else Vector3.BACK
	away.y = 0.0
	_knockback_vel = (away.normalized() if away.length() > 0.01 else Vector3.BACK) * 2.6
	visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.22, true)
	CombatVFX.spawn_deflect_sparks(self, weapon_root.global_position)

	if current_trial == Trial.TRIAL_3_IRON_CADENCE:
		deflect_count += 1
		spar_progress_changed.emit(deflect_count, required_deflects)
		_emit_trial_ui()
		if deflect_count >= required_deflects:
			_transition_after_delay(Trial.TRIAL_4_WEAPON_ART, 1.1)
			return
		var idx := (deflect_count - 1) % BARKS_DEFLECT.size()
		var line: String = BARKS_DEFLECT[idx]
		speak_line("%s  (%d / %d)" % [line, deflect_count, required_deflects], 4.0, VO_DEFLECTS[idx])
	elif current_trial == Trial.TRIAL_4_WEAPON_ART:
		_emit_trial_ui()
		if target and target.get("resolve") != null and float(target.get("resolve")) >= 100.0:
			speak_line("Resolve is full—now spend it! Unleash Ashen Cross with [RMB + LMB] or [Z].", 3.6)
	elif current_trial == Trial.TRIAL_5_VANE_MASTERY:
		_trial5_counter_pending = false
		_state_timer = 0.55


func _on_spar_hit_player(_hurtbox: Hurtbox3D, _hit: CombatHit) -> void:
	if _spar_done:
		return
	# Keep Kael safely alive in courtyard training
	if target != null:
		var hc := target.get_node_or_null("HealthComponent") as HealthComponent
		if hc and hc.health < 35.0:
			hc.health = 55.0
			hc.health_changed.emit(hc.health, hc.ghost_health, hc.max_health)
	if current_trial == Trial.TRIAL_2_DODGE_COUNTER and _hit != null and _hit.is_perilous_sweep:
		speak_line("A perilous sweep breaks right through a block—quickstep through the arc with [Shift] or [C], then counter-cut!", 4.2)
		return
	var idx := _bark_idx % BARKS_HIT.size()
	var line: String = BARKS_HIT[idx]
	_bark_idx += 1
	speak_line(line, 3.8, VO_HITS[idx])


func demonstrate_vane_stance() -> void:
	state = State.CUTSCENE
	if prompt_label:
		prompt_label.visible = false
	visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.14, 0.92, true)
	CombatVFX.spawn_dodge_dust(self, global_position)
	CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, -3.5, 0.86, 0.94)
	await get_tree().create_timer(1.15, true, false, true).timeout
	if not is_inside_tree() or state != State.CUTSCENE:
		return
	visuals.play_anim("mixamo/Great_Sword_Slash", 0.08, 0.86, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -1.5, 0.78, 0.86)


func _on_hit_received(hit: CombatHit) -> void:
	if not _spar_active or _spar_done or state == State.CUTSCENE or hit == null:
		return
	var push_dir := (global_position - target.global_position) if target else Vector3.BACK
	push_dir.y = 0.0
	var push_n := push_dir.normalized() if push_dir.length() > 0.01 else Vector3.BACK

	match current_trial:
		Trial.TRIAL_1_COMBO_HEAVY:
			_seq_id += 1
			hitbox.deactivate()
			_lunge_vel = Vector3.ZERO
			visuals.trigger_hit_twitch(push_n, 0.10 if hit.is_heavy else 0.05)
			CombatVFX.spawn_deflect_sparks(self, weapon_root.global_position)
			if hit.is_heavy and not hit.is_weapon_art:
				trial1_heavy_done = true
				state = State.RECOIL
				_state_timer = 1.05
				_knockback_vel = push_n * 3.4
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.08, true)
				CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, weapon_root.global_position, 0.5, 1.0, 1.08)
				_emit_trial_ui()
				if trial1_combo_done:
					var d := speak_line("Solid edge. You didn't rush the third cut.", 3.6, VO_TRIAL1_CLEAR)
					_transition_after_delay(Trial.TRIAL_2_DODGE_COUNTER, d)
				else:
					speak_line("Good weight on that cleave! Now chain a full three-hit combo with [LMB x3].", 4.0)
			elif hit.combo_step == 3:
				trial1_combo_done = true
				state = State.RECOIL
				_state_timer = 1.05
				_knockback_vel = push_n * 3.0
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.15, true)
				CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, 0.0, 0.94, 1.04)
				_emit_trial_ui()
				if trial1_heavy_done:
					var d2 := speak_line("Solid edge. You didn't rush the third cut.", 3.6, VO_TRIAL1_CLEAR)
					_transition_after_delay(Trial.TRIAL_2_DODGE_COUNTER, d2)
				else:
					speak_line("Clean three-hit rhythm. Now follow through with a Heavy Cleave—press [V] or hold [LMB].", 4.2)
			else:
				# Brief grounded guard-stagger so Kael can chain LMB 1 -> 2 -> 3 smoothly without pushing Orrik out of reach!
				state = State.RECOIL
				_state_timer = 0.68
				_knockback_vel = push_n * 0.65
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.35, true)

		Trial.TRIAL_2_DODGE_COUNTER:
			if hit.is_dodge_counter:
				_seq_id += 1
				hitbox.deactivate()
				_lunge_vel = Vector3.ZERO
				dodge_counter_count += 1
				state = State.RECOIL
				_state_timer = 1.05
				_knockback_vel = push_n * 3.2
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.15, true)
				visuals.trigger_hit_twitch(push_n, 0.10)
				CombatVFX.spawn_blade_clash_burst(self, weapon_root.global_position, false)
				CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, 0.5, 1.02, 1.10)
				_emit_trial_ui()
				if dodge_counter_count >= required_dodge_counters:
					var d3 := speak_line("Better. Never yield the whole ring when one step puts you at my flank.", 4.6, VO_TRIAL2_CLEAR)
					_transition_after_delay(Trial.TRIAL_3_IRON_CADENCE, d3)
				else:
					speak_line("Clean step! One more—evade my sweep and counter right out of the dash. (%d / %d)" % [dodge_counter_count, required_dodge_counters], 4.2)
			else:
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.35, true)
				CombatVFX.spawn_deflect_sparks(self, weapon_root.global_position)
				CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, -1.0)
				speak_line("Don't trade blows standing still—quickstep through my sweep with [Shift] or [C], then counter-cut!", 4.0)

		Trial.TRIAL_3_IRON_CADENCE:
			visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.35, true)
			CombatVFX.spawn_deflect_sparks(self, weapon_root.global_position)
			CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, -1.0)
			speak_line("Hold your swings—watch my shoulder and deflect with [RMB] on the beat.", 3.6)

		Trial.TRIAL_4_WEAPON_ART:
			if hit.is_weapon_art:
				_seq_id += 1
				hitbox.deactivate()
				_lunge_vel = Vector3.ZERO
				trial4_art_done = true
				state = State.CUTSCENE
				_knockback_vel = push_n * 3.8
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 0.95, true)
				visuals.trigger_hit_twitch(push_n, 0.14)
				CombatVFX.spawn_blade_clash_burst(self, weapon_root.global_position, true)
				CombatVFX.spawn_ground_shockwave(self, global_position, 3.8)
				CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, weapon_root.global_position, 2.0, 0.96, 1.04)
				var d4 := speak_line("Hold! ...That cut carried your father's weight.", 3.8, VO_TRIAL4_CLEAR)
				trial_ui_updated.emit("", "", "", false)
				await get_tree().create_timer(d4).timeout
				if is_inside_tree() and current_trial == Trial.TRIAL_4_WEAPON_ART:
					vane_lesson_requested.emit()
			else:
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.35, true)
				CombatVFX.spawn_deflect_sparks(self, weapon_root.global_position)
				CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, -1.0)
				_emit_trial_ui()
				if target and target.get("resolve") != null and float(target.get("resolve")) < 100.0:
					speak_line("You spent your Resolve—deflect my steel with [RMB] to earn another charge!", 4.0)
				else:
					speak_line("Not a plain cut—spend your Resolve and unleash Ashen Cross with [RMB + LMB] or [Z]!", 4.0)

		Trial.TRIAL_5_VANE_MASTERY:
			if hit.is_vane_stance:
				_seq_id += 1
				hitbox.deactivate()
				_lunge_vel = Vector3.ZERO
				guard_break_count += 1
				state = State.RECOIL
				_state_timer = 1.05
				_knockback_vel = push_n * 3.8
				_trial5_counter_pending = guard_break_count < required_guard_breaks
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.05, 1.02, true)
				visuals.trigger_hit_twitch(push_n, 0.14)
				CombatVFX.spawn_blade_clash_burst(self, weapon_root.global_position, true)
				CombatVFX.spawn_ground_shockwave(self, global_position, 3.6)
				CombatVFX.play_sfx(self, SFX_POSTURE_SHATTER, weapon_root.global_position, 2.2, 0.94, 1.04)
				guard_break_progress.emit(guard_break_count, required_guard_breaks)
				_emit_trial_ui()
				if guard_break_count >= required_guard_breaks:
					_complete_sparring()
				else:
					speak_line(
						"Good! Feel that iron give way? Watch my counter—then drive the Vane Form through my guard again! (%d / %d)" % [guard_break_count, required_guard_breaks],
						4.5,
						VO_TRIAL5_BREAK
					)
			else:
				visuals.play_anim("mixamo/Sword_And_Shield_Impact", 0.04, 1.35, true)
				CombatVFX.spawn_deflect_sparks(self, weapon_root.global_position)
				CombatVFX.play_sfx(self, SFX_DEFLECT, weapon_root.global_position, 0.0, 1.02, 1.12)
				_trial5_counter_pending = true
				state = State.APPROACH
				speak_line("Plain Highland cuts bounce off heavy guard! Shift into the Vane Stance with [Q]—and watch my counter!", 4.2)


func _transition_after_delay(next_trial: Trial, delay: float) -> void:
	_seq_id += 1
	var my_seq := _seq_id
	state = State.CUTSCENE
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	_knockback_vel = Vector3.ZERO
	visuals.play_anim("mixamo/Orrik_Master_Idle", 0.14, 0.92)
	await get_tree().create_timer(delay).timeout
	if my_seq != _seq_id or not is_inside_tree() or _spar_done:
		return
	begin_trial(next_trial)


func _complete_sparring() -> void:
	_spar_done = true
	_spar_active = false
	current_trial = Trial.COMPLETE
	state = State.DONE
	hitbox.deactivate()
	_lunge_vel = Vector3.ZERO
	_knockback_vel = Vector3.ZERO
	trial_ui_updated.emit("", "", "", false)
	visuals.play_anim("mixamo/Orrik_Master_Idle", 0.15, 0.92, true)
	# When Act0Controller orchestrates the Golden Dusk handover, it speaks Vanguard + Beacon cleanly without overlap!
	if not defer_interact_to_controller:
		speak_line(
			"Enough. Your hands remember, even if your head still doubts. Your father wrapped Vanguard in oil-cloth before Sable. Light the parapet watch-beacon before dusk.",
			9.0,
			VO_SPAR_COMPLETE
		)
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.set_flag(&"flag_vane_stance_learned", true)
		nm.set_flag(&"flag_act0_spar_complete", true)
		nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_spar_complete")
	spar_completed.emit()


func _face_target(t: Node3D, weight: float) -> void:
	var v := t.global_position - global_position
	v.y = 0.0
	if v.length() > 0.1:
		visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-v.x, -v.z), weight)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_near = true
		if prompt_label and not _spar_active and state != State.CUTSCENE:
			prompt_label.text = "[E] Replay Orrik's 5 Combat Trials" if _spar_done else "[E] Begin Combat Trials with Orrik (5 Trials — Unlock The Vane Stance)"
			prompt_label.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_near = false
		if prompt_label:
			prompt_label.visible = false
