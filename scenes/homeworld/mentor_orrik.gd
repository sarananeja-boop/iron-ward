extends CharacterBody3D

signal subtitle_spoken(speaker: String, text: String, duration: float)
signal spar_progress_changed(deflects: int, required: int)
signal spar_completed()

enum State { IDLE, APPROACH, TELEGRAPH, SWING, RECOIL, RECOVER, DONE }

const SFX_SLASH := "res://assets/audio/weapons/light_steel_swing_01.wav"
const SFX_STEP := "res://assets/audio/player_footstep.wav"
const NATIVE_WALK_SPEED := 1.02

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
@export var required_deflects: int = 3

@onready var visuals: HumanoidRigController = $Visuals
@onready var weapon_root: Node3D = $Visuals/WeaponRoot
@onready var hitbox: Hitbox3D = $Visuals/WeaponRoot/Hitbox3D
@onready var hurtbox: Hurtbox3D = $Hurtbox3D
@onready var prompt_label: Label3D = $PromptLabel
@onready var talk_area: Area3D = $TalkArea

var state: State = State.IDLE
var target: Node3D = null
var _player_near: bool = false
var _spar_active: bool = false
var _spar_done: bool = false
var deflect_count: int = 0
var _seq_id: int = 0
var _state_timer: float = 0.0
var _swing_idx: int = 0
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
	_dress_mentor_orrik()
	CharacterWardrobe.build_weapon_mesh(weapon_root, WeaponData.WeaponStyle.LONGSWORD)
	visuals.attach_weapon_to_right_palm(weapon_root, Vector3(90.0, 0.0, 0.0))
	visuals.play_anim("Sword_Idle", 0.0, 0.9)

	hurtbox.owner_node = self
	hurtbox.hit_received.connect(_on_hit_received)
	hitbox.hit_landed.connect(_on_spar_hit_player)
	talk_area.body_entered.connect(_on_body_entered)
	talk_area.body_exited.connect(_on_body_exited)
	if prompt_label:
		prompt_label.visible = false


func is_alive() -> bool:
	return _spar_active and not _spar_done


func _dress_mentor_orrik() -> void:
	# Grounded highland master-at-arms attire (warm weathered leather coat + ochre sash + iron bracers)
	var coat_mat := StandardMaterial3D.new()
	coat_mat.albedo_color = Color(0.24, 0.17, 0.12)
	coat_mat.roughness = 0.88
	var sash_mat := StandardMaterial3D.new()
	sash_mat.albedo_color = Color(0.62, 0.46, 0.22)
	sash_mat.roughness = 0.85
	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.36, 0.37, 0.39)
	iron_mat.metallic = 0.85
	iron_mat.roughness = 0.42

	visuals.set_skin_body_tunic_tint(Color(0.30, 0.22, 0.16))
	var torso := Node3D.new()
	var vest := MeshInstance3D.new()
	var vm := CylinderMesh.new()
	vm.top_radius = 0.195; vm.bottom_radius = 0.185; vm.height = 0.44
	vest.mesh = vm; vest.material_override = coat_mat
	torso.add_child(vest)
	var sash := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(0.06, 0.42, 0.26)
	sash.mesh = sm; sash.position = Vector3(0.0, 0.02, 0.02); sash.rotation_degrees = Vector3(0, 0, 32)
	sash.material_override = sash_mat
	torso.add_child(sash)
	visuals.attach_to_bone("spine_03", torso)

	for arm_b: String in ["lowerarm_l", "lowerarm_r"]:
		var br := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.068; bm.bottom_radius = 0.058; bm.height = 0.20
		br.mesh = bm; br.position = Vector3(0.0, 0.11, 0.0); br.material_override = iron_mat
		visuals.attach_to_bone(arm_b, br)


func _unhandled_input(event: InputEvent) -> void:
	if _player_near and not _spar_active and event is InputEventKey and event.pressed and event.physical_keycode == KEY_E:
		start_sparring()


func _speak(text: String, duration: float, vo_path: String = "") -> void:
	if vo_path != "" and ResourceLoader.exists(vo_path) and _vo_player != null:
		_vo_player.stream = load(vo_path) as AudioStream
		_vo_player.volume_db = 4.5
		_vo_player.play()
	subtitle_spoken.emit("ORRIK", text, duration)


func start_sparring() -> void:
	if _spar_active:
		return
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	target = players[0] as Node3D
	_spar_active = true
	_spar_done = false
	deflect_count = 0
	state = State.APPROACH
	if prompt_label:
		prompt_label.visible = false
	_speak("No wild swings. Watch my shoulder, not my edge. Steel meets steel on the beat—that's the Iron Cadence.", 6.0, VO_SPAR_START)
	spar_progress_changed.emit(deflect_count, required_deflects)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 22.0 * delta
	elif velocity.y <= 0.0:
		velocity.y = -0.8

	if not _spar_active or _spar_done or target == null:
		velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
		if target != null:
			_face_target(target, 4.0 * delta)
		visuals.play_anim("Sword_Idle", 0.16, 0.9)
		move_and_slide()
		return

	var to_p := target.global_position - global_position
	to_p.y = 0.0
	var dist := to_p.length()
	var dir := to_p.normalized() if dist > 0.01 else Vector3.FORWARD

	match state:
		State.APPROACH:
			_face_target(target, 7.0 * delta)
			if dist > 2.35:
				velocity.x = lerpf(velocity.x, dir.x * 2.1, 8.0 * delta)
				velocity.z = lerpf(velocity.z, dir.z * 2.1, 8.0 * delta)
				var spd := Vector2(velocity.x, velocity.z).length()
				visuals.play_anim("Walk", 0.14, clampf(spd / NATIVE_WALK_SPEED, 0.85, 1.8))
			else:
				velocity.x = 0.0
				velocity.z = 0.0
				_begin_practice_swing()
		State.TELEGRAPH:
			_face_target(target, 8.5 * delta)
			velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
			velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
		State.SWING:
			velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
			velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
		State.RECOIL, State.RECOVER:
			_face_target(target, 6.0 * delta)
			velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
			velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH

	move_and_slide()


func _begin_practice_swing() -> void:
	_seq_id += 1
	var my_seq := _seq_id
	state = State.TELEGRAPH
	_swing_idx = (_swing_idx + 1) % 2
	# Clear, rhythmic Iron Cadence windup so Kael can time RMB cleanly
	visuals.play_anim("Sword_Block", 0.08, 0.85, true)
	await get_tree().create_timer(0.52).timeout
	if my_seq != _seq_id or state != State.TELEGRAPH or _spar_done:
		return

	state = State.SWING
	var anim := "Sword_Regular_A" if _swing_idx == 0 else "Sword_Regular_B"
	visuals.play_anim(anim, 0.06, 0.92, true)
	CombatVFX.play_sfx(self, SFX_SLASH, weapon_root.global_position, -2.0)

	await get_tree().create_timer(0.14).timeout
	if my_seq != _seq_id or state != State.SWING or _spar_done:
		return
	var hit := CombatHit.new()
	# Practice steel: light non-lethal tap so sparring teaches timing safely
	hit.damage = 6.0
	hit.posture_damage = 16.0
	hit.knockback = 2.8
	hit.attacker = self
	hitbox.activate(hit)

	await get_tree().create_timer(0.22).timeout
	if my_seq != _seq_id:
		return
	hitbox.deactivate()
	if state == State.SWING:
		state = State.RECOVER
		_state_timer = 1.05
		visuals.play_anim("Sword_Idle", 0.14, 0.9)


func on_attack_deflected(_posture_damage: float, _attacker_pos: Vector3 = Vector3.ZERO) -> void:
	if _spar_done:
		return
	_seq_id += 1
	hitbox.deactivate()
	deflect_count += 1
	spar_progress_changed.emit(deflect_count, required_deflects)

	if deflect_count >= required_deflects:
		_complete_sparring()
		return

	state = State.RECOIL
	_state_timer = 1.15
	visuals.play_anim("Hit_Knockback", 0.05, 1.2, true)
	var idx := (deflect_count - 1) % BARKS_DEFLECT.size()
	var line: String = BARKS_DEFLECT[idx]
	_speak("%s  (%d / %d Deflects)" % [line, deflect_count, required_deflects], 4.2, VO_DEFLECTS[idx])


func _on_spar_hit_player(_hurtbox: Hurtbox3D, _hit: CombatHit) -> void:
	if _spar_done:
		return
	# Keep Kael safely alive in practice sparring
	if target != null:
		var hc := target.get_node_or_null("HealthComponent") as HealthComponent
		if hc and hc.health < 35.0:
			hc.health = 50.0
			hc.health_changed.emit(hc.health, hc.ghost_health, hc.max_health)
	var idx := _bark_idx % BARKS_HIT.size()
	var line: String = BARKS_HIT[idx]
	_bark_idx += 1
	_speak(line, 3.8, VO_HITS[idx])


func _on_hit_received(_hit: CombatHit) -> void:
	if not _spar_active or _spar_done:
		return
	visuals.play_anim("Sword_Block", 0.05, 1.2, true)
	CombatVFX.spawn_deflect_sparks(self, weapon_root.global_position)
	_speak("Watch my swing and deflect with [RMB]—steel meets steel on the beat.", 3.5)


func _complete_sparring() -> void:
	_spar_done = true
	_spar_active = false
	state = State.DONE
	hitbox.deactivate()
	visuals.play_anim("Sword_Idle", 0.15, 0.9, true)
	_speak(
		"Enough. Your hands remember, even if your head still doubts. Your father wrapped Vanguard in oilcloth before Sable—light the parapet watch-beacon before dusk.",
		8.0,
		VO_SPAR_COMPLETE
	)
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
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
		if prompt_label and not _spar_active:
			prompt_label.text = "[E] Spar Again with Orrik" if _spar_done else "[E] Spar with Orrik (Iron Cadence — Deflect 3x with RMB)"
			prompt_label.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_near = false
		if prompt_label:
			prompt_label.visible = false
