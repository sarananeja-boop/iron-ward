extends Node3D

## Automated 3D In-Engine Trailer Director — Reel 2: Planet 1 (Sable — Great Viaduct & Marshal Varn)
## Duration: 22.5s @ 30fps (675 frames) -> exits cleanly for Godot --write-movie capture.

const DURATION := 22.5
const ARENA_SCENE := preload("res://scenes/planets/planet_01/arena_greybox.tscn")

var _world: Node3D
var _player: Node3D
var _boss: Node3D
var _p_rig: HumanoidRigController
var _b_rig: HumanoidRigController
var _cam: Camera3D
var _t: float = 0.0
var _shake: float = 0.0

var _shot_flags := {}


func _ready() -> void:
	_world = ARENA_SCENE.instantiate() as Node3D
	add_child(_world)

	# Pure cinema frame: hide HUD & floating 3D prompts, mute scene ambient (mixed in post)
	var hud := _world.get_node_or_null("CombatHUD")
	if hud:
		hud.visible = false
	for node in _world.find_children("*", "Label3D", true, false):
		(node as Label3D).visible = false
	for asp in _world.find_children("*", "AudioStreamPlayer", true, false):
		(asp as AudioStreamPlayer).stop()

	_player = _world.get_node("Player") as Node3D
	_boss = _world.get_node("VanguardDuelist") as Node3D

	_player.set_physics_process(false)
	_player.set_process(false)
	_player.set_process_unhandled_input(false)
	_boss.set_physics_process(false)
	_boss.set_process(false)

	_p_rig = _player.get_node("Visuals") as HumanoidRigController
	_b_rig = _boss.get_node("Visuals") as HumanoidRigController

	# Initial positions for Shot 3 (Grand Viaduct Reveal)
	_player.global_position = Vector3(0.0, 0.05, 11.5)
	_boss.global_position = Vector3(0.0, 0.05, -10.8)
	_face_nodes()

	_p_rig.play_anim("Walk_Loop", 0.0, 0.95)
	_b_rig.play_anim("Sword_Idle", 0.0, 0.72)

	_cam = Camera3D.new()
	_cam.name = "TrailerCamera"
	_cam.fov = 48.0
	_cam.near = 0.1
	_cam.far = 1200.0
	add_child(_cam)
	_cam.current = true
	_update_camera(0.0)


func _face_nodes() -> void:
	var d := _boss.global_position - _player.global_position
	d.y = 0.0
	if d.length() > 0.01:
		(_player.get_node("Visuals") as Node3D).rotation.y = atan2(-d.x, -d.z)
		(_boss.get_node("Visuals") as Node3D).rotation.y = atan2(d.x, d.z)


func _once(key: String) -> bool:
	if _shot_flags.has(key):
		return false
	_shot_flags[key] = true
	return true


func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


func _process(delta: float) -> void:
	_t += delta
	_shake = maxf(_shake - delta * 2.5, 0.0)

	for asp in _world.find_children("*", "AudioStreamPlayer", true, false):
		if (asp as AudioStreamPlayer).playing:
			(asp as AudioStreamPlayer).stop()

	# SHOT 3 (0.0 -> 4.4s): Sweeping low-angle dolly down the misty Great Viaduct toward War-Gate & dead dreadnoughts
	if _t < 4.4:
		var u := _ease(_t / 4.4)
		_player.global_position = Vector3(0.0, 0.05, 11.8).lerp(Vector3(0.0, 0.05, 7.6), u)
		_boss.global_position = Vector3(0.0, 0.05, -11.2)
		_face_nodes()

	# SHOT 4 (4.4 -> 7.8s): Hero low-angle orbit on Kael striding forward + clean 3-weapon showcase!
	elif _t < 7.8:
		var u := _ease((_t - 4.4) / 3.4)
		_player.global_position = Vector3(0.0, 0.05, 7.6).lerp(Vector3(0.0, 0.05, 4.6), u)
		_face_nodes()
		if _once("s4_w1"):
			_player.call("equip_weapon", 0, false)
			_p_rig.play_anim("Walk_Loop", 0.1, 1.05)
		if _t >= 5.55 and _once("s4_w2"):
			_player.call("equip_weapon", 1, false)  # Marrow-Cleaver
			_p_rig.play_anim("Sword_Idle", 0.1, 1.0)
			_shake = 0.06
		if _t >= 6.65 and _once("s4_w3"):
			_player.call("equip_weapon", 2, false)  # Vein-Pike
			_p_rig.play_anim("Sword_Regular_A", 0.08, 0.95, true)
			_shake = 0.07

	# SHOT 5 (7.8 -> 12.2s): Towering low-angle Boss Reveal — Marshal Varn emerging through the War-Gate mist
	elif _t < 12.2:
		var u := _ease((_t - 7.8) / 4.4)
		_boss.global_position = Vector3(0.0, 0.05, -11.4).lerp(Vector3(0.0, 0.05, -6.2), u)
		_player.global_position = Vector3(0.0, 0.05, 4.2)
		_face_nodes()
		if _once("s5_walk"):
			_b_rig.play_anim("Walk_Loop", 0.1, 0.85)
		if _t >= 10.6 and _once("s5_pose"):
			_b_rig.play_anim("Sword_Block", 0.12, 0.72, true)
			_shake = 0.08

	# SHOT 6 (12.2 -> 14.8s): Over-the-shoulder Eye-to-Eye Duel Standoff
	elif _t < 14.8:
		if _once("s6_setup"):
			_player.call("equip_weapon", 0, false)  # Vanguard Longsword
			_player.global_position = Vector3(0.0, 0.05, -1.6)
			_boss.global_position = Vector3(0.0, 0.05, -5.8)
			_face_nodes()
			_p_rig.play_anim("Sword_Idle", 0.08, 1.0)
			_b_rig.play_anim("Sword_Idle", 0.08, 0.82)

	# SHOT 7 (14.8 -> 17.4s): Action Cut 1 — Varn massive cleave + Kael quickstep dodge + counter-slash!
	elif _t < 17.4:
		var lt := _t - 14.8
		if _once("s7_start"):
			_player.global_position = Vector3(-0.3, 0.05, -2.5)
			_boss.global_position = Vector3(0.0, 0.05, -5.0)
			_face_nodes()
			_b_rig.play_anim("Sword_Attack", 0.06, 0.82, true)
			_p_rig.play_anim("Sword_Idle", 0.05, 1.0)
		if lt >= 0.45 and _once("s7_dodge"):
			_p_rig.play_anim("Roll", 0.05, 2.2, true)
		if lt >= 0.45 and lt < 1.15:
			var du := _ease((lt - 0.45) / 0.70)
			_player.global_position = Vector3(-0.3, 0.05, -2.5).lerp(Vector3(1.85, 0.05, -3.55), du)
			_face_nodes()
		if lt >= 1.20 and _once("s7_slash"):
			_p_rig.play_anim("Sword_Regular_C", 0.05, 1.45, true)
			var hit_p := _boss.global_position + Vector3(0.4, 1.65, 0.5)
			CombatVFX.spawn_hit_sparks(_world, hit_p, false)
			CombatVFX.spawn_deflect_sparks(_world, hit_p)
			_shake = 0.14

	# SHOT 8 (17.4 -> 19.8s): Action Cut 2 — Close-up Steel-on-Steel Golden Deflect Clash!
	elif _t < 19.8:
		var lt := _t - 17.4
		if _once("s8_start"):
			_player.call("equip_weapon", 0, false)
			_player.global_position = Vector3(0.0, 0.05, -3.15)
			_boss.global_position = Vector3(0.0, 0.05, -5.25)
			_face_nodes()
			_b_rig.play_anim("Sword_Regular_A", 0.05, 1.02, true)
			_p_rig.play_anim("Sword_Block", 0.05, 1.1, true)
		if lt >= 0.52 and _once("s8_spark1"):
			var clash := Vector3(0.0, 1.55, -4.10)
			CombatVFX.spawn_deflect_sparks(_world, clash)
			CombatVFX.spawn_deflect_sparks(_world, clash + Vector3(0.15, 0.12, 0.05))
			CombatVFX.spawn_deflect_sparks(_world, clash + Vector3(-0.14, -0.05, 0.08))
			_shake = 0.24
		if lt >= 1.25 and _once("s8_counter"):
			_p_rig.play_anim("Sword_Heavy_Combo", 0.05, 1.65, true)
			_b_rig.play_anim("Hit_Chest", 0.05, 1.15, true)
			CombatVFX.spawn_hit_sparks(_world, Vector3(0.0, 1.75, -4.85), true)
			_shake = 0.18

	# SHOT 9 (19.8 -> 22.5s): Climax — Phase 2 Crimson Mist Escalation + Marrow-Cleaver vs Varn Overhead Slam!
	else:
		var lt := _t - 19.8
		if _once("s9_p2"):
			if _world.has_method("_on_boss_phase_two"):
				_world.call("_on_boss_phase_two")
			_player.call("equip_weapon", 1, false)  # Marrow-Cleaver
			_player.global_position = Vector3(-0.5, 0.05, -1.6)
			_boss.global_position = Vector3(0.2, 0.05, -5.6)
			_face_nodes()
			_p_rig.play_anim("Sprint_Loop", 0.06, 1.35)
			_b_rig.play_anim("Sword_Heavy_Combo", 0.06, 1.05, true)
			CombatVFX.spawn_ground_shockwave(_world, _boss.global_position, 7.5, Color(0.95, 0.28, 0.12, 0.78), 0.55)
			_shake = 0.20
		var cu := _ease(lt / 2.2)
		_player.global_position = Vector3(-0.5, 0.05, -1.6).lerp(Vector3(-0.2, 0.05, -3.7), cu)
		_boss.global_position = Vector3(0.2, 0.05, -5.6).lerp(Vector3(0.1, 0.05, -4.55), cu)
		_face_nodes()
		if lt >= 1.75 and _once("s9_slam"):
			_p_rig.play_anim("Sword_Regular_C", 0.05, 1.8, true)
			var burst := Vector3(0.0, 1.45, -4.1)
			CombatVFX.spawn_deflect_sparks(_world, burst)
			CombatVFX.spawn_hit_sparks(_world, burst, true)
			_shake = 0.35

	_update_camera(_t)

	if _t >= DURATION:
		get_tree().quit()


func _update_camera(t: float) -> void:
	var pos := Vector3.ZERO
	var look := Vector3.ZERO
	var fov := 46.0

	if t < 4.4:
		# Shot 3: Sweeping viaduct establish (low, cinematic, dreadnoughts + War-Gate towering above)
		var u := _ease(t / 4.4)
		pos = Vector3(-2.6, 1.15, 14.8).lerp(Vector3(1.8, 1.65, 9.6), u)
		look = Vector3(0.0, 2.8, -12.0).lerp(Vector3(0.0, 3.6, -15.0), u)
		fov = lerpf(54.0, 48.0, u)
	elif t < 7.8:
		# Shot 4: Hero low orbit around Kael showcasing TRELLIS.2 armor & 3-weapon swaps
		var u := _ease((t - 4.4) / 3.4)
		var ang := lerpf(-0.55, 0.72, u)
		var p_c := _player.global_position + Vector3(0.0, 1.15, 0.0)
		pos = p_c + Vector3(sin(ang) * 2.85, 0.15, cos(ang) * 2.85)
		look = p_c + Vector3(0.0, 0.12, 0.0)
		fov = 40.0
	elif t < 12.2:
		# Shot 5: Towering low-angle boss reveal on 10-ft Marshal Varn
		var u := _ease((t - 7.8) / 4.4)
		var b_c := _boss.global_position + Vector3(0.0, 1.65, 0.0)
		pos = b_c + Vector3(lerpf(2.4, -1.6, u), lerpf(-0.95, 0.25, u), lerpf(4.8, 3.6, u))
		look = b_c + Vector3(0.0, lerpf(0.15, 0.45, u), 0.0)
		fov = lerpf(44.0, 36.0, u)
	elif t < 14.8:
		# Shot 6: Over-the-shoulder duel framing Kael vs Varn
		var u := _ease((t - 12.2) / 2.6)
		pos = Vector3(1.55, 1.55, 0.65).lerp(Vector3(1.25, 1.48, -0.35), u)
		look = Vector3(-0.15, 1.65, -5.8)
		fov = lerpf(42.0, 36.0, u)
	elif t < 17.4:
		# Shot 7: Wide-dynamic side action angle capturing Varn cleave + Kael quickstep roll
		var u := _ease((t - 14.8) / 2.6)
		pos = Vector3(4.6, 1.65, -1.4).lerp(Vector3(3.4, 1.35, -3.8), u)
		look = Vector3(0.2, 1.45, -4.1)
		fov = 44.0
	elif t < 19.8:
		# Shot 8: Tight punchy low-angle close-up on the golden spark deflect clash
		var u := _ease((t - 17.4) / 2.4)
		pos = Vector3(-2.45, 1.15, -2.55).lerp(Vector3(-2.15, 1.45, -4.15), u)
		look = Vector3(0.0, 1.55, -4.35)
		fov = lerpf(38.0, 33.0, u)
	else:
		# Shot 9: Dramatic low-angle crimson Phase 2 climax push-in
		var u := _ease((t - 19.8) / 2.7)
		pos = Vector3(2.8, 1.05, -0.8).lerp(Vector3(1.45, 1.25, -2.85), u)
		look = Vector3(0.0, 1.65, -4.6)
		fov = lerpf(48.0, 38.0, u)

	if _shake > 0.001:
		pos += Vector3(
			sin(t * 79.0) * _shake * 0.48,
			cos(t * 67.0) * _shake * 0.36,
			sin(t * 97.0) * _shake * 0.32
		)

	_cam.fov = fov
	_cam.global_position = pos
	_cam.look_at(look, Vector3.UP)
