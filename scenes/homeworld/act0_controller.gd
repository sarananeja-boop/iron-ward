extends Node3D

## Act 0 — Valen (Sunlit Highland Courtyard Before the Fall):
## - Real 3D ringed gas giant Orun (SphereMesh + atmospheric daylight shader + crisp concentric rings, ZERO skybox distortion!)
## - Sunlit 2K PBR limestone courtyard, carved canyon parapets, ochre shade canopies, Iron Ward weapon rack
## - Distant sunlit sandstone cliffs, noble arcology spire silhouettes, and landed Star-Skiff (The Ashen Reed)
## - Mentor Orrik Iron Cadence sparring tutorial + Quarter Memorial Chime + Sunset Watch-Beacon -> Eclipse Cutscene!

const TEX_COBBLE_DIFF := "res://assets/textures/cobblestone_02_diffuse.jpg"
const TEX_COBBLE_NOR := "res://assets/textures/cobblestone_02_nor_gl.jpg"
const TEX_COBBLE_ROUGH := "res://assets/textures/cobblestone_02_rough.jpg"

const TEX_STONE_DIFF := "res://assets/textures/medieval_blocks_05_diffuse.jpg"
const TEX_STONE_NOR := "res://assets/textures/medieval_blocks_05_nor_gl.jpg"
const TEX_STONE_ROUGH := "res://assets/textures/medieval_blocks_05_rough.jpg"

const TEX_METAL_DIFF := "res://assets/textures/metal_plate_02_diffuse.jpg"
const TEX_METAL_NOR := "res://assets/textures/metal_plate_02_nor_gl.jpg"

const TEX_ORUN_BANDS := "res://assets/textures/orun_planet_bands.png"
const TEX_ORUN_RINGS := "res://assets/textures/orun_rings_alpha.png"

const PROP_CLIFF_A := "res://assets/props/coast_rocks_01/coast_rocks_01.gltf"
const PROP_CLIFF_B := "res://assets/props/coast_rocks_02/coast_rocks_02.gltf"
const PROP_ROCK_C := "res://assets/props/coast_land_rocks_02/coast_land_rocks_02.gltf"
const PROP_BOULDER := "res://assets/props/boulder_01/boulder_01.gltf"

const AUDIO_ACT0_AMBIENT := "res://assets/audio/music/act0_valen_sunlit_ambient.wav"
const VO_ORRIK_INTRO := "res://assets/audio/dialogue/orrik_act0_intro.wav"
const QUEST_ACT0 := "res://data/quests/mq_00_homeworld_vigil.tres"
const ECLIPSE_CUTSCENE := "res://scenes/cutscenes/eclipse_cutscene.tscn"

@onready var player: Node = $Player
@onready var orrik: Node = $MentorOrrik
@onready var chime_beacon: Node = $MentorTaskBeacon
@onready var hud: Node = $CombatHUD

var _orun_sphere: MeshInstance3D = null
var _ambient_player: AudioStreamPlayer = null
var _duck_timer: float = 0.0
var _watch_beacon_near: bool = false
var _watch_prompt: Label3D = null
var _watch_light: OmniLight3D = null
var _spar_done: bool = false


func _ready() -> void:
	_register_act0_quest()
	_style_limestone_floor()
	_build_real_3d_planet_orun()
	_build_highland_courtyard_architecture()
	_build_ashen_reed_skiff_and_watch_beacon()
	_build_distant_canyon_and_spires()
	_build_courtyard_bounds()
	_start_sunlit_ambient()

	hud.bind_player(player)
	if orrik.has_signal("subtitle_spoken"):
		orrik.subtitle_spoken.connect(func(sp: String, txt: String, dur: float) -> void:
			hud.show_subtitle(sp, txt, dur)
			_duck_music(dur)
		)
	if orrik.has_signal("spar_completed"):
		orrik.spar_completed.connect(_on_spar_completed)
	if chime_beacon and chime_beacon.has_signal("interacted"):
		chime_beacon.interacted.connect(func(bd: BeaconLogData) -> void:
			if bd.lore_entry:
				hud.show_lore_panel(bd.lore_entry)
		)

	# Opening Golden-Age morning bark from Orrik (with audible VO + music ducking!)
	get_tree().create_timer(1.0).timeout.connect(func() -> void:
		if is_inside_tree():
			if ResourceLoader.exists(VO_ORRIK_INTRO):
				CombatVFX.play_sfx_2d(self, VO_ORRIK_INTRO, 4.5, 1.0, 1.0)
			_duck_music(6.5)
			hud.show_subtitle("ORRIK", "Sun's already over the ring, Kael. Inspect the memorial chime, then step up and spar—watch my shoulder.", 6.5)
	)


func _process(delta: float) -> void:
	if _orun_sphere != null:
		_orun_sphere.rotate_y(0.006 * delta)
	if _ambient_player != null:
		if _duck_timer > 0.0:
			_duck_timer = maxf(0.0, _duck_timer - delta)
			_ambient_player.volume_db = lerpf(_ambient_player.volume_db, -25.0, 6.0 * delta)
		else:
			_ambient_player.volume_db = lerpf(_ambient_player.volume_db, -18.0, 2.5 * delta)


func _duck_music(dur: float) -> void:
	_duck_timer = maxf(_duck_timer, dur)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_M:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			get_tree().change_scene_to_file("res://scenes/hub/star_map_menu.tscn")
		elif event.keycode == KEY_P:
			_launch_eclipse_cutscene()
		elif event.physical_keycode == KEY_E and _watch_beacon_near:
			_launch_eclipse_cutscene()


func _on_spar_completed() -> void:
	_spar_done = true
	if _watch_light:
		_watch_light.light_energy = 3.2
	if _watch_prompt and _watch_beacon_near:
		_watch_prompt.text = "[E] Light Watch-Beacon & Board The Ashen Reed (The Eclipse)"


func _launch_eclipse_cutscene() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.report_event(QuestObjectiveData.ObjectiveType.REACH_ZONE, &"zone_act0_landing_pad")
	if ResourceLoader.exists(ECLIPSE_CUTSCENE):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().change_scene_to_file(ECLIPSE_CUTSCENE)


func _register_act0_quest() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm and ResourceLoader.exists(QUEST_ACT0):
		var q := load(QUEST_ACT0) as QuestData
		if q:
			nm.register_quest(q)
			nm.start_quest(q.quest_id)
			nm.tracked_quest_id = q.quest_id
			nm.tracked_quest_changed.emit(q.quest_id)


func _make_limestone_mat(tint: Color = Color(0.84, 0.78, 0.67), uv_s: float = 0.35) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.88
	if ResourceLoader.exists(TEX_STONE_DIFF):
		mat.albedo_texture = load(TEX_STONE_DIFF)
	if ResourceLoader.exists(TEX_STONE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_STONE_NOR)
		mat.normal_scale = 1.4
	if ResourceLoader.exists(TEX_STONE_ROUGH):
		mat.roughness_texture = load(TEX_STONE_ROUGH)
	mat.uv1_scale = Vector3(uv_s, uv_s, uv_s)
	mat.uv1_triplanar = true
	return mat


func _make_metal_mat(tint: Color = Color(0.28, 0.29, 0.31)) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = 0.82
	mat.roughness = 0.44
	if ResourceLoader.exists(TEX_METAL_DIFF):
		mat.albedo_texture = load(TEX_METAL_DIFF)
	if ResourceLoader.exists(TEX_METAL_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_METAL_NOR)
	mat.uv1_triplanar = true
	return mat


func _box(size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	return mi


func _style_limestone_floor() -> void:
	var floor_mesh := get_node_or_null("CourtyardFloor/MeshInstance3D") as MeshInstance3D
	if floor_mesh == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.80, 0.74, 0.63)
	mat.roughness = 0.86
	if ResourceLoader.exists(TEX_COBBLE_DIFF):
		mat.albedo_texture = load(TEX_COBBLE_DIFF)
	if ResourceLoader.exists(TEX_COBBLE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_COBBLE_NOR)
		mat.normal_scale = 1.6
	if ResourceLoader.exists(TEX_COBBLE_ROUGH):
		mat.roughness_texture = load(TEX_COBBLE_ROUGH)
	mat.uv1_scale = Vector3(0.18, 0.18, 0.18)
	mat.uv1_triplanar = true
	floor_mesh.material_override = mat


func _build_real_3d_planet_orun() -> void:
	## Geometrically perfect 3D ringed gas giant Orun floating high in Valen's sunlit sky!
	## Uses a daytime atmospheric scattering shader so the unlit crescent blends smoothly into
	## the blue sky just like a real moon/gas giant seen through daylight atmosphere — ZERO skybox pinching!
	var orun_root := Node3D.new()
	orun_root.name = "PlanetOrun3D"
	orun_root.position = Vector3(115.0, 125.0, -340.0)
	add_child(orun_root)

	# 1. Gas Giant SphereMesh with atmospheric daylight crescent shader
	var planet := MeshInstance3D.new()
	planet.name = "OrunSphere"
	var sm := SphereMesh.new()
	sm.radius = 56.0
	sm.height = 112.0
	sm.radial_segments = 64
	sm.rings = 32
	planet.mesh = sm
	planet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	planet.rotation_degrees = Vector3(12.0, -25.0, 22.0)

	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D band_tex : source_color;
uniform vec3 sun_dir = vec3(0.55, 0.62, 0.55);
uniform vec3 sky_tint = vec3(0.32, 0.56, 0.82);

void fragment() {
	vec3 tex_col = texture(band_tex, UV).rgb;
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float ndl = clamp(dot(world_n, normalize(sun_dir)), 0.0, 1.0);
	float lit = smoothstep(0.02, 0.72, ndl);
	// Blend shadowed side cleanly into Valen's daytime blue atmosphere (never a black ball!)
	vec3 col = mix(sky_tint * 0.92, mix(tex_col, sky_tint, 0.24), lit);
	// Soft atmospheric limb scattering along the planet edge
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	col = mix(col, sky_tint * 1.08, fres * 0.52);
	ALBEDO = col;
}
"""
	var pmat := ShaderMaterial.new()
	pmat.shader = sh
	if ResourceLoader.exists(TEX_ORUN_BANDS):
		pmat.set_shader_parameter("band_tex", load(TEX_ORUN_BANDS))
	planet.material_override = pmat
	orun_root.add_child(planet)
	_orun_sphere = planet

	# 2. Tilted Concentric Planetary Rings (PlaneMesh with crisp Cassini-gap alpha texture)
	var rings := MeshInstance3D.new()
	rings.name = "OrunRings"
	var rmesh := PlaneMesh.new()
	rmesh.size = Vector2(270.0, 270.0)
	rings.mesh = rmesh
	rings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rings.rotation_degrees = Vector3(24.0, -14.0, 24.0)

	var rmat := StandardMaterial3D.new()
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.disable_fog = true
	rmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rmat.albedo_color = Color(0.96, 0.95, 0.92, 0.78)
	if ResourceLoader.exists(TEX_ORUN_RINGS):
		rmat.albedo_texture = load(TEX_ORUN_RINGS)
	rings.material_override = rmat
	orun_root.add_child(rings)


func _build_highland_courtyard_architecture() -> void:
	## Sunlit Warrior Clan limestone courtyard matching concept_art/03_act0_homeworld_offworld.png
	var arch := Node3D.new()
	arch.name = "HighlandCourtyard"
	add_child(arch)

	var limestone := _make_limestone_mat(Color(0.84, 0.78, 0.67))
	var trim_stone := _make_limestone_mat(Color(0.70, 0.64, 0.54))
	var iron := _make_metal_mat(Color(0.24, 0.25, 0.27))
	var timber := StandardMaterial3D.new()
	timber.albedo_color = Color(0.32, 0.22, 0.14)
	timber.roughness = 0.88
	var ochre_cloth := StandardMaterial3D.new()
	ochre_cloth.albedo_color = Color(0.76, 0.56, 0.22)
	ochre_cloth.roughness = 0.92
	ochre_cloth.cull_mode = BaseMaterial3D.CULL_DISABLED

	# Low carved canyon parapet walls around North/West/East edges (open vista to the spires & Orun!)
	arch.add_child(_box(Vector3(36.0, 1.15, 0.95), Vector3(0.0, 0.575, -14.5), limestone))
	arch.add_child(_box(Vector3(36.4, 0.22, 1.15), Vector3(0.0, 1.24, -14.5), trim_stone))
	arch.add_child(_box(Vector3(0.95, 1.15, 28.0), Vector3(-16.5, 0.575, 0.0), limestone))
	arch.add_child(_box(Vector3(0.95, 1.15, 28.0), Vector3(16.5, 0.575, 0.0), limestone))
	# Metal pipe handrail atop northern parapet (off-world spacefaring detail!)
	arch.add_child(_box(Vector3(34.0, 0.08, 0.08), Vector3(0.0, 1.62, -14.5), iron))
	for xi in range(-7, 8):
		arch.add_child(_box(Vector3(0.10, 0.42, 0.10), Vector3(float(xi) * 2.2, 1.44, -14.5), iron))

	# Carved stone clan pillars flanking the sparring ring
	for px in [-10.5, 10.5]:
		arch.add_child(_box(Vector3(1.8, 4.6, 1.8), Vector3(px, 2.3, -13.6), limestone))
		arch.add_child(_box(Vector3(2.1, 0.4, 2.1), Vector3(px, 4.7, -13.6), trim_stone))

	# Ochre shade canopy awning & timber training alcove on the West edge
	var awning := Node3D.new()
	awning.position = Vector3(-12.5, 0.0, 3.0)
	arch.add_child(awning)
	for lz in [-3.5, 3.5]:
		for lx in [-1.8, 1.8]:
			awning.add_child(_box(Vector3(0.22, 3.6, 0.22), Vector3(lx, 1.8, lz), timber))
	awning.add_child(_box(Vector3(4.4, 0.08, 7.8), Vector3(0.0, 3.65, 0.0), ochre_cloth, Vector3(0, 0, -8)))

	# Iron Ward Weapon Rack beside the sparring ring
	var rack := Node3D.new()
	rack.position = Vector3(-9.2, 0.0, 2.0)
	rack.rotation_degrees.y = 20.0
	arch.add_child(rack)
	rack.add_child(_box(Vector3(2.2, 0.12, 0.55), Vector3(0.0, 0.06, 0.0), iron))
	rack.add_child(_box(Vector3(0.10, 1.65, 0.10), Vector3(-1.0, 0.85, 0.0), iron))
	rack.add_child(_box(Vector3(0.10, 1.65, 0.10), Vector3(1.0, 0.85, 0.0), iron))
	rack.add_child(_box(Vector3(2.1, 0.10, 0.12), Vector3(0.0, 1.25, 0.0), iron))
	for bi in range(-3, 4):
		rack.add_child(_box(Vector3(0.04, 1.35, 0.08), Vector3(float(bi) * 0.26, 0.80, 0.0), iron, Vector3(6, 0, 0)))

	# Sparring ring chalk/stone inlay border
	var ring_mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 5.4
	torus.outer_radius = 5.65
	torus.rings = 48
	ring_mi.mesh = torus
	ring_mi.position = Vector3(0.5, 0.02, -0.5)
	ring_mi.scale = Vector3(1.0, 0.15, 1.0)
	ring_mi.material_override = trim_stone
	arch.add_child(ring_mi)


func _build_ashen_reed_skiff_and_watch_beacon() -> void:
	## Landed rugged transport star-skiff (The Ashen Reed) + Sunset Watch-Beacon on the Eastern pad!
	var pad := Node3D.new()
	pad.name = "AshenReedLandingPad"
	pad.position = Vector3(10.8, 0.0, -5.8)
	add_child(pad)

	var pad_mat := _make_metal_mat(Color(0.26, 0.27, 0.29))
	var hull_mat := _make_metal_mat(Color(0.34, 0.35, 0.37))
	var dark_hull := _make_metal_mat(Color(0.18, 0.19, 0.21))
	var stripe_mat := StandardMaterial3D.new()
	stripe_mat.albedo_color = Color(0.80, 0.62, 0.22)
	stripe_mat.roughness = 0.7

	# Landing pad octagon deck
	var deck := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 4.6; dm.bottom_radius = 4.9; dm.height = 0.22; dm.radial_segments = 8
	deck.mesh = dm; deck.position = Vector3(0, 0.11, 0); deck.material_override = pad_mat
	pad.add_child(deck)

	# Rugged grounded spacefaring star-skiff silhouette (matching concept_art/03_act0_homeworld_offworld.png!)
	var ship := Node3D.new()
	ship.position = Vector3(0.4, 0.22, -0.6)
	ship.rotation_degrees.y = -32.0
	pad.add_child(ship)
	# Central fuselage + angled armored wings + dual dorsal engines + boarding ramp
	ship.add_child(_box(Vector3(3.4, 1.45, 5.2), Vector3(0.0, 1.25, 0.0), hull_mat))
	ship.add_child(_box(Vector3(6.8, 0.45, 2.8), Vector3(0.0, 1.05, 0.4), dark_hull))
	ship.add_child(_box(Vector3(1.1, 0.9, 2.6), Vector3(-1.3, 2.1, 1.1), dark_hull))
	ship.add_child(_box(Vector3(1.1, 0.9, 2.6), Vector3(1.3, 2.1, 1.1), dark_hull))
	ship.add_child(_box(Vector3(1.8, 0.14, 2.2), Vector3(0.0, 0.45, 3.2), stripe_mat, Vector3(24, 0, 0)))

	# Sunset Watch-Beacon right beside the boarding ramp -> Triggers "The Eclipse" Cutscene!
	var beacon_pos := Vector3(-4.2, 0.0, 2.4)
	var watch := Node3D.new()
	watch.position = beacon_pos
	pad.add_child(watch)
	watch.add_child(_box(Vector3(0.65, 0.22, 0.65), Vector3(0, 0.11, 0), dark_hull))
	watch.add_child(_box(Vector3(0.28, 1.55, 0.28), Vector3(0, 0.95, 0), hull_mat))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 1.85, 0)
	lamp.light_color = Color(1.0, 0.68, 0.28)
	lamp.light_energy = 1.4
	lamp.omni_range = 6.5
	watch.add_child(lamp)
	_watch_light = lamp

	_watch_prompt = Label3D.new()
	_watch_prompt.position = Vector3(0, 2.45, 0)
	_watch_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_watch_prompt.font_size = 26
	_watch_prompt.text = "[E] Light Watch-Beacon (Trigger The Eclipse Cutscene)"
	_watch_prompt.visible = false
	watch.add_child(_watch_prompt)

	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 9
	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 3.4
	col.shape = sp
	area.add_child(col)
	watch.add_child(area)
	area.body_entered.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			_watch_beacon_near = true
			if _watch_prompt:
				_watch_prompt.visible = true
	)
	area.body_exited.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			_watch_beacon_near = false
			if _watch_prompt:
				_watch_prompt.visible = false
	)


func _build_distant_canyon_and_spires() -> void:
	## Sunlit sandstone canyon cliffs & distant Upper-House arcology spires across the gorge
	var vista := Node3D.new()
	vista.name = "ValenCanyonVista"
	add_child(vista)

	var mesa_mat := _make_limestone_mat(Color(0.76, 0.66, 0.54), 0.12)
	var spire_mat := _make_limestone_mat(Color(0.86, 0.84, 0.80), 0.25)
	var gold_trim := StandardMaterial3D.new()
	gold_trim.albedo_color = Color(0.78, 0.65, 0.34)
	gold_trim.metallic = 0.65
	gold_trim.roughness = 0.35

	# Distant sunlit canyon mesas
	var giant_a: PackedScene = load(PROP_CLIFF_A) as PackedScene if ResourceLoader.exists(PROP_CLIFF_A) else null
	var giant_b: PackedScene = load(PROP_CLIFF_B) as PackedScene if ResourceLoader.exists(PROP_CLIFF_B) else null
	if giant_a:
		var m1 := giant_a.instantiate() as Node3D
		m1.position = Vector3(-68.0, -14.0, -95.0)
		m1.scale = Vector3(1.6, 4.2, 1.5)
		vista.add_child(m1)
	if giant_b:
		var m2 := giant_b.instantiate() as Node3D
		m2.position = Vector3(64.0, -16.0, -108.0)
		m2.scale = Vector3(1.7, 4.5, 1.5)
		vista.add_child(m2)

	# Upper-House sunlit limestone/gold arcology spires perched on the distant cliff plateau
	var spire_groups := [
		Vector3(-42.0, 2.0, -112.0),
		Vector3(24.0, -2.0, -128.0),
	]
	for gpos in spire_groups:
		var s := Node3D.new()
		s.position = gpos
		vista.add_child(s)
		s.add_child(_box(Vector3(22.0, 14.0, 14.0), Vector3(0, 7, 0), mesa_mat))
		s.add_child(_box(Vector3(8.0, 32.0, 8.0), Vector3(0, 22, 0), spire_mat))
		s.add_child(_box(Vector3(4.5, 22.0, 5.0), Vector3(-7.5, 17, 1.5), spire_mat))
		s.add_child(_box(Vector3(4.5, 20.0, 5.0), Vector3(7.5, 16, -1.0), spire_mat))
		s.add_child(_box(Vector3(1.4, 14.0, 1.4), Vector3(0, 42, 0), gold_trim))


func _build_courtyard_bounds() -> void:
	var wall_root := StaticBody3D.new()
	wall_root.name = "CourtyardBounds"
	add_child(wall_root)
	var walls := [
		[Vector3(-16.2, 3.0, 0.0), Vector3(1.0, 6.0, 32.0)],
		[Vector3(16.2, 3.0, 0.0), Vector3(1.0, 6.0, 32.0)],
		[Vector3(0.0, 3.0, -14.2), Vector3(34.0, 6.0, 1.0)],
		[Vector3(0.0, 3.0, 15.0), Vector3(34.0, 6.0, 1.0)],
	]
	for w in walls:
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = w[1]
		col.shape = box
		col.position = w[0]
		wall_root.add_child(col)


func _start_sunlit_ambient() -> void:
	if not ResourceLoader.exists(AUDIO_ACT0_AMBIENT):
		return
	var stream := load(AUDIO_ACT0_AMBIENT) as AudioStream
	if stream == null:
		return
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * float(wav.mix_rate))
	var ap := AudioStreamPlayer.new()
	ap.name = "ValenSunlitAmbient"
	ap.stream = stream
	ap.volume_db = -18.0
	add_child(ap)
	ap.play()
	_ambient_player = ap
