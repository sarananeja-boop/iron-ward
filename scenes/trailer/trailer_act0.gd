extends Node3D

## Automated 3D In-Engine Trailer Director — Reel 1: Act 0 (Valen — Before the Fall)
## Duration: 8.0s @ 30fps (240 frames) -> exits cleanly for Godot --write-movie capture.

const DURATION := 8.0
const ACT0_SCENE := preload("res://scenes/homeworld/act0_courtyard.tscn")

var _world: Node3D
var _player: Node3D
var _orrik: Node3D
var _p_rig: HumanoidRigController
var _o_rig: HumanoidRigController
var _cam: Camera3D
var _t: float = 0.0
var _shake: float = 0.0
var _did_clash: bool = false
var _did_counter: bool = false
var _did_shot2_pose: bool = false


func _ready() -> void:
	_world = ACT0_SCENE.instantiate() as Node3D
	add_child(_world)

	# Hide HUD, floating 3D prompts, and blocky distant placeholder towers so every frame is cinema-clean
	var hud := _world.get_node_or_null("CombatHUD")
	if hud:
		hud.visible = false
	var spires := _world.get_node_or_null("ValenCanyonVista")
	if spires:
		spires.visible = false
	var skiff := _world.get_node_or_null("AshenReedSkiff")
	if skiff:
		skiff.visible = false
	var pad := _world.get_node_or_null("AshenReedLandingPad")
	if pad:
		pad.visible = false
	for node in _world.find_children("*", "Label3D", true, false):
		node.queue_free()
	for asp in _world.find_children("*", "AudioStreamPlayer", true, false):
		(asp as AudioStreamPlayer).stop()

	_player = _world.get_node("Player") as Node3D
	_orrik = _world.get_node("MentorOrrik") as Node3D

	# Disable autonomous scripts so the director choreographs exact camera-synced motion
	_player.set_physics_process(false)
	_player.set_process(false)
	_player.set_process_unhandled_input(false)
	_orrik.set_physics_process(false)
	_orrik.set_process(false)

	_p_rig = _player.get_node("Visuals") as HumanoidRigController
	_o_rig = _orrik.get_node("Visuals") as HumanoidRigController

	# Position Kael & Mentor Orrik face-to-face inside the sunlit sparring ring beneath ringed planet Orun
	_player.global_position = Vector3(-1.35, 0.05, -0.35)
	_orrik.global_position = Vector3(1.15, 0.05, -2.35)
	_face_each_other()

	_p_rig.play_anim("Sword_Idle", 0.0, 0.9)
	_o_rig.play_anim("Sword_Idle", 0.0, 0.85)

	# Dedicated Cinema Camera
	_cam = Camera3D.new()
	_cam.name = "TrailerCamera"
	_cam.fov = 44.0
	_cam.near = 0.1
	_cam.far = 1200.0
	add_child(_cam)
	_cam.current = true
	_update_camera(0.0)


func _face_each_other() -> void:
	var p_to_o := _orrik.global_position - _player.global_position
	p_to_o.y = 0.0
	if p_to_o.length() > 0.01:
		var pv := _player.get_node("Visuals") as Node3D
		pv.rotation.y = atan2(-p_to_o.x, -p_to_o.z)
		var ov := _orrik.get_node("Visuals") as Node3D
		ov.rotation.y = atan2(p_to_o.x, p_to_o.z)


func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


func _process(delta: float) -> void:
	_t += delta
	_shake = maxf(_shake - delta * 2.8, 0.0)

	# Hide any stray label or blocky landing-pad props dynamically created on _ready
	for node in _world.find_children("*", "Label3D", true, false):
		(node as Label3D).visible = false
	for prop_name: String in ["AshenReedPad", "AshenReedSkiff", "WatchBeacon", "SkiffLandingPad"]:
		var pn := _world.get_node_or_null(prop_name)
		if pn:
			pn.visible = false
	for asp in _world.find_children("*", "AudioStreamPlayer", true, false):
		if (asp as AudioStreamPlayer).playing:
			(asp as AudioStreamPlayer).stop()

	# SHOT 1 (0.0 -> 4.2s): Golden-hour low dolly showcasing Kael, Mentor Orrik, and 3D ringed gas giant Orun!
	if _t < 4.2:
		# Subtle martial step-in toward each other
		var u := _ease(_t / 4.2)
		_player.global_position = Vector3(-1.55, 0.05, -0.15).lerp(Vector3(-0.95, 0.05, -0.65), u)
		_orrik.global_position = Vector3(1.35, 0.05, -2.55).lerp(Vector3(0.82, 0.05, -2.08), u)
		_face_each_other()

	# SHOT 2 (4.2 -> 8.0s): Close 3/4 sparring steel-on-steel clash + golden deflect spark shower!
	else:
		if not _did_shot2_pose:
			_did_shot2_pose = true
			_player.global_position = Vector3(-0.62, 0.05, -0.92)
			_orrik.global_position = Vector3(0.62, 0.05, -1.88)
			_face_each_other()
			_o_rig.play_anim("Sword_Regular_A", 0.06, 0.92, true)
			_p_rig.play_anim("Sword_Block", 0.06, 1.0, true)

		if _t >= 4.95 and not _did_clash:
			_did_clash = true
			var mid := (_player.global_position + _orrik.global_position) * 0.5 + Vector3(0.0, 1.32, 0.0)
			CombatVFX.spawn_deflect_sparks(_world, mid)
			CombatVFX.spawn_deflect_sparks(_world, mid + Vector3(0.08, 0.05, -0.04))
			_shake = 0.16

		if _t >= 5.65 and not _did_counter:
			_did_counter = true
			_p_rig.play_anim("Sword_Regular_B", 0.06, 1.15, true)
			_o_rig.play_anim("Sword_Block", 0.06, 0.95, true)
			var mid2 := (_player.global_position + _orrik.global_position) * 0.5 + Vector3(0.15, 1.26, -0.12)
			CombatVFX.spawn_deflect_sparks(_world, mid2)
			_shake = 0.12

	_update_camera(_t)

	if _t >= DURATION:
		get_tree().quit()


func _update_camera(t: float) -> void:
	var pos := Vector3.ZERO
	var look := Vector3.ZERO
	var fov := 44.0

	if t < 4.2:
		var u := _ease(t / 4.2)
		# Clean side-angled 2-shot framing BOTH Kael (left) & Mentor Orrik (right) with 3D ringed planet Orun soaring behind!
		pos = Vector3(-4.1, 1.08, -2.55).lerp(Vector3(-3.05, 1.32, -1.25), u)
		look = Vector3(0.45, 1.55, -1.75).lerp(Vector3(1.15, 2.35, -3.25), u)
		fov = lerpf(46.0, 42.0, u)
	else:
		var u := _ease((t - 4.2) / 3.8)
		# Crisp side 3/4 orbit clearly showing BOTH Kael & Mentor Orrik's faces/blades clashing with golden sparks
		var ang := lerpf(-0.45, 0.45, u)
		var r := lerpf(3.25, 2.65, u)
		var center := Vector3(0.0, 1.28, -1.40)
		pos = center + Vector3(-cos(ang) * r, 0.12 + 0.12 * u, -sin(ang) * r - 0.65)
		look = center + Vector3(0.0, 0.08, 0.0)
		fov = lerpf(38.0, 34.0, u)

	if _shake > 0.001:
		pos += Vector3(
			sin(t * 73.0) * _shake * 0.45,
			cos(t * 61.0) * _shake * 0.35,
			sin(t * 89.0) * _shake * 0.30
		)

	_cam.fov = fov
	_cam.global_position = pos
	_cam.look_at(look, Vector3.UP)
