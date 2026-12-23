extends Node3D

## District 2: The Viaduct Toll Gate — Sealed 360° Highland Gorge & 60-FPS MacBook Air Build
## - Continuous 920m x 960m sculpted canyon basin + 360° distant mountain/mesa ring (1.5km out)
## - Enclosed South Bridgehead Plaza & District 1 portal behind player (zero falling into void!)
## - Deep Barbican foundation buttresses anchored directly into canyon walls (zero floating masonry!)
## - Narrow carved canyon river + recessed cliff-chute frothy-alpha waterfall + mist plume
## - 40% smaller, muted dusty olive-sage foliage grounded cleanly via analytic terrain height (0 runtime trimesh lag!)
## - Smooth #D6C4A5 exponential distance fog + temporal VolumetricFog + 38° grazing sun + low ambient (0.26)
## - Distant massive white-sailed sky-caravel crossing the far gorge sky (~380m out in aerial haze)

# --- Modular Architecture & Props ---
const PATH_SPAN := "res://assets/models/valen_d2/viaduct_span_8m.glb"
const PATH_BARBICAN := "res://assets/models/valen_d2/viaduct_barbican_gatehouse.glb"
const PATH_BARBICAN_ANCHORS := "res://assets/models/valen_d2/viaduct_barbican_anchors.glb"
const PATH_SOUTH_PLAZA := "res://assets/models/valen_d2/viaduct_south_approach.glb"
const PATH_LANTERN := "res://assets/models/valen_d2/viaduct_marrow_lantern.glb"
const PATH_BANNER := "res://assets/models/valen_d2/viaduct_banner_tall.glb"
const PATH_BARRIER := "res://assets/models/valen_d2/viaduct_toll_barrier.glb"
const PATH_CART := "res://assets/models/valen_d2/viaduct_oil_cart.glb"
const PATH_GRASS := "res://assets/models/valen_d2/viaduct_dry_grass_tuft.glb"

# --- Continuous 360° Ground, Mountain Ring, Sculpted Cliffs, Water & Landmarks ---
const PATH_GORGE_BASIN := "res://assets/models/valen_d2/viaduct_gorge_basin.glb"
const PATH_MOUNTAIN_RING := "res://assets/models/valen_d2/viaduct_mountain_ring_360.glb"
const PATH_CLIFF_WALL := "res://assets/models/valen_d2/cliff_strata_wall_hero.glb"
const PATH_CLIFF_MESA := "res://assets/models/valen_d2/cliff_tiered_mesa_buttress.glb"
const PATH_CLIFF_PEAK := "res://assets/models/valen_d2/cliff_jagged_peak_spire.glb"
const PATH_CLIFF_OVERHANG := "res://assets/models/valen_d2/cliff_overhang_crag.glb"
const PATH_BOULDER_A := "res://assets/models/valen_d2/canyon_boulder_scree_a.glb"
const PATH_BOULDER_B := "res://assets/models/valen_d2/canyon_boulder_scree_b.glb"
const PATH_PH_MOUNTAIN := "res://assets/models/valen_d2/cliff_ph_mountainside.glb"
const PATH_PH_ROCKFACE := "res://assets/models/valen_d2/cliff_ph_rockface.glb"

const PATH_CYPRESS := "res://assets/models/valen_d2/highland_cypress_tree.glb"
const PATH_PINE := "res://assets/models/valen_d2/highland_windswept_pine.glb"
const PATH_BUSH := "res://assets/models/valen_d2/highland_cliff_bush.glb"
const PATH_PH_SHRUB := "res://assets/props/valen_ph/shrub_01/shrub_01.gltf"
const PATH_PH_BOULDER := "res://assets/props/boulder_01/boulder_01.gltf"

const PATH_AQUEDUCT := "res://assets/models/valen_d2/viaduct_ruined_aqueduct.glb"
const PATH_RIVER := "res://assets/models/valen_d2/viaduct_canyon_river.glb"
const PATH_WATERFALL := "res://assets/models/valen_d2/viaduct_waterfall_chute.glb"

const PATH_HOUSE := "res://assets/props/valen/valen_quarter_house.glb"
const PATH_WINDMILL := "res://assets/props/valen/valen_windmill.glb"
const PATH_CARAVEL := "res://assets/props/valen/ashen_reed_galleon.glb"
const PATH_WARDEN := "res://assets/characters/orrik_t2_rigged.glb"
const PATH_PORTER := "res://assets/characters/harl_t2_rigged.glb"
const PATH_SERA := "res://assets/characters/sera_t2_rigged.glb"
const PATH_PH_LANTERN := "res://assets/props/valen_ph/Lantern_01/Lantern_01.gltf"
const SCRIPT_RIG := "res://scripts/combat/humanoid_rig_controller.gd"

const TEX_ORUN_BANDS := "res://assets/textures/orun_planet_bands.png"
const TEX_ORUN_RINGS := "res://assets/textures/orun_rings_alpha.png"
const TEX_BANNER := "res://assets/textures/valen/d2_upper_house_banner.png"
const TEX_TAPESTRY := "res://assets/textures/valen/d2_tower_tapestry.png"
const TEX_ROCK_ALBEDO := "res://assets/textures/valen/large_sandstone_blocks_01_diff.jpg"
const TEX_ROCK_NORMAL := "res://assets/textures/valen/large_sandstone_blocks_01_nor.jpg"
const TEX_TRIM_ALBEDO := "res://assets/textures/medieval_blocks_05_diffuse.jpg"
const TEX_TRIM_NORMAL := "res://assets/textures/medieval_blocks_05_nor_gl.jpg"
const TEX_LINEN_ALBEDO := "res://assets/textures/valen/rough_linen_diff.jpg"
const TEX_BARK_ALBEDO := "res://assets/textures/valen/oak_wood_planks_diff.jpg"
const TEX_BARK_NORMAL := "res://assets/textures/valen/oak_wood_planks_nor.jpg"
const TEX_PINE_BOUGH := "res://assets/textures/valen/foliage_pine_bough.png"
const TEX_CYPRESS_FROND := "res://assets/textures/valen/foliage_cypress_frond.png"

const RIVER_SURFACE_Y := -18.2
const BASIN_Y_OFFSET := -1.5
const WATERFALL_POS := Vector3(-43.0, -18.4, -46.0)
const SOUTH_GATE_POS := Vector3(0.0, 0.06, 32.2)
const OVERLOOK_BENCH_POS := Vector3(-5.8, 0.02, 22.8)
const OVERLOOK_BENCH_YAW_DEG := 24.0

@onready var player: CharacterBody3D = $Player
@onready var hud: Node = $CombatHUD
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var left_cam: Camera3D = $LeftParapetCamera
@onready var right_cam: Camera3D = $RightParapetCamera
@onready var rear_cam: Camera3D = $RearApproachCamera
@onready var sun_light: DirectionalLight3D = $SunLight

var _orun_sphere: MeshInstance3D = null
var _caravel: Node3D = null
# Massive ship gliding 3.5x further back & high across the distant misty highland gorge!
var _caravel_base_pos := Vector3(-156.0, 134.0, -370.0)
var _torch_light: OmniLight3D = null
var _bench_lantern_light: OmniLight3D = null
var _marrow_lights: Array[OmniLight3D] = []
var _plasma_orbs: Array[Node3D] = []
var _cliff_shader_mat: ShaderMaterial = null
var _ring_shader_mat: ShaderMaterial = null
var _time: float = 0.0
var _cam_mode: int = 0 # 0=gameplay, 1=left parapet, 2=right parapet, 3=rear plaza, 4=sera overlook
var _sera_cam: Camera3D = null
var _screenshot_path: String = ""
var _screenshot_frames: int = 0

# Connected Act 0 World Flow (South Gate, SpawnFromD1, Sera Overlook & Sunset Cutscene)
var _spawn_from_d1: Marker3D = null
var _overlook_bench: Node3D = null
var _npc_sera: ValenTownNPC = null
var _near_south_gate: bool = false
var _south_gate_label: Label3D = null
var _dialogue_busy: bool = false
var _cine_playing: bool = false
var _cine_token: int = 0


func _ready() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	var cli_spawn := ""
	var cli_tod := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			_screenshot_path = arg.substr("--screenshot=".length())
		elif arg == "--left-cam":
			_cam_mode = 1
		elif arg == "--right-cam":
			_cam_mode = 2
		elif arg == "--rear-cam":
			_cam_mode = 3
		elif arg == "--sera-cam":
			_cam_mode = 4
		elif arg.begins_with("--spawn="):
			cli_spawn = arg.substr("--spawn=".length())
		elif arg.begins_with("--tod="):
			cli_tod = arg.substr("--tod=".length())

	if nm != null:
		nm.ensure_act0_quest_started()
		nm.ensure_act0_ambient_music()
		if cli_spawn != "":
			nm.act0_next_spawn_id = cli_spawn
		if cli_tod != "":
			nm.act0_time_of_day = cli_tod
			if cli_tod == "sunset":
				nm.act0_phase = nm.Act0Phase.GOLDEN_DUSK

	_cliff_shader_mat = _create_stratified_cliff_material(false)
	_ring_shader_mat = _create_stratified_cliff_material(true)

	_build_modular_viaduct_and_south_plaza()
	_build_barbican_and_grounded_anchors()
	_build_continuous_360_canyon_world()
	_build_narrow_river_and_cliff_chute_waterfall()
	_build_distant_ruins_and_rooftops()
	_build_lanterns_plasma_and_banners()
	_build_checkpoint_props_and_npcs()
	_build_sera_overlook_bench_and_npc()
	_scatter_highland_foliage_grounded()
	_add_roadway_dust_decals()
	_add_architecture_weathering_decals()
	_build_gorge_mist_and_dust_particles()
	_build_planet_orun()
	_build_distant_sky_caravel()
	_build_enclosed_collision()
	_build_spawn_and_south_gate()
	_align_player_and_cameras()

	if hud != null and player != null:
		hud.bind_player(player)
		Act0Shared.refresh_hud_quest_tracker(hud, nm)
		Act0Shared.refresh_sidequest_tracker(hud, nm)

	var tod_preset: String = nm.act0_time_of_day if nm != null else "morning"
	Act0Shared.apply_time_of_day_environment(self, sun_light, world_env, tod_preset, false, true)
	if _bench_lantern_light != null:
		_bench_lantern_light.light_energy = 3.2 if tod_preset == "sunset" else 1.5
	_update_d2_waypoints()

	call_deferred("_apply_camera_mode", _cam_mode)


func _process(delta: float) -> void:
	_time += delta

	if _orun_sphere:
		_orun_sphere.rotate_y(0.002 * delta)

	if _caravel:
		_caravel.position.x = _caravel_base_pos.x + sin(_time * 0.05) * 14.0
		_caravel.position.y = _caravel_base_pos.y + sin(_time * 0.28) * 1.2
		_caravel.rotation.z = deg_to_rad(1.2 + sin(_time * 0.22) * 0.9)

	if _torch_light:
		_torch_light.light_energy = 5.0 + sin(_time * 7.3) * 0.45 + cos(_time * 13.1) * 0.25

	for i in range(_marrow_lights.size()):
		var ml := _marrow_lights[i]
		if is_instance_valid(ml):
			ml.light_energy = 2.6 + sin(_time * 2.6 + float(i) * 1.3) * 0.22

	for i in range(_plasma_orbs.size()):
		var orb := _plasma_orbs[i]
		if is_instance_valid(orb):
			orb.position.y = 1.88 + sin(_time * 2.2 + float(i) * 1.7) * 0.025
			orb.rotate_y(0.65 * delta)

	if _screenshot_path != "":
		_screenshot_frames += 1
		if _screenshot_frames == 20:
			_save_viewport_screenshot(_screenshot_path)
			get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if _cine_playing and event.keycode == KEY_SPACE:
		_finish_sera_sunset_steps()
		return
	if event.keycode == KEY_F2 and not _cine_playing:
		_cam_mode = (_cam_mode + 1) % 5
		_apply_camera_mode(_cam_mode)
		return
	if event.keycode == KEY_F12:
		_save_viewport_screenshot("user://d2_viaduct_capture.png")
		return
	if event.physical_keycode == KEY_E and not _cine_playing and not _dialogue_busy:
		var nm := get_node_or_null("/root/NarrativeManager")
		if nm != null and nm.is_scene_transitioning():
			return
		_handle_d2_interact()


func _apply_camera_mode(mode: int) -> void:
	_cam_mode = mode
	if left_cam:
		left_cam.current = (mode == 1)
	if right_cam:
		right_cam.current = (mode == 2)
	if rear_cam:
		rear_cam.current = (mode == 3)
	if _sera_cam:
		_sera_cam.current = (mode == 4)
	if mode == 0 and player:
		var pcam := player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
		if pcam:
			pcam.current = true


func _save_viewport_screenshot(path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img:
		var err := img.save_png(path)
		print("[D2Showcase] Saved screenshot to %s (err=%d)" % [path, err])


# =========================================================================
# DETERMINISTIC ANALYTIC CANYON HEIGHT (Exact mirror of Blender's basin_height!)
# Runs in <0.5ms for 400 objects -> ZERO startup lag, ZERO floating trees/boulders!
# =========================================================================
func _smoothstep_f(e0: float, e1: float, x: float) -> float:
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _river_center_x(godot_z: float) -> float:
	var by := -godot_z
	return -14.0 * sin((by - 4.0) * 0.022) - 22.0 * _smoothstep_f(20.0, 220.0, by)


func _basin_height(godot_x: float, godot_z: float) -> float:
	var x := godot_x
	var y := -godot_z
	var rx := -14.0 * sin((y - 4.0) * 0.022) - 22.0 * _smoothstep_f(20.0, 220.0, y)
	var dx_riv := absf(x - rx)

	var raw_climb := _smoothstep_f(8.5, 48.0, dx_riv) * 32.0 + _smoothstep_f(45.0, 145.0, dx_riv) * 38.0 + _smoothstep_f(130.0, 380.0, dx_riv) * 58.0
	var terraces := sin(raw_climb * 0.42 + sin(y * 0.04) * 1.4) * 2.2
	var n1 := (sin(x * 0.031 + y * 0.019) * cos(y * 0.027 - x * 0.013)) * 12.0
	var n2 := (sin(x * 0.083 - y * 0.067) * cos(x * 0.041 + y * 0.071)) * 5.2
	var n3 := (sin(x * 0.19 + y * 0.15) * cos(y * 0.21 - x * 0.17)) * 1.8
	var ridge_amp := _smoothstep_f(22.0, 95.0, dx_riv)
	var h := -21.2 + raw_climb + (terraces + n1 + n2 + n3) * ridge_amp

	var under_bridge := _smoothstep_f(-22.0, -10.0, y) * (1.0 - _smoothstep_f(14.0, 24.0, y))
	if under_bridge > 0.001:
		var gorge_profile := -21.4 + _smoothstep_f(8.5, 36.0, dx_riv) * 22.0 + n2 * 0.45 * _smoothstep_f(10.0, 30.0, dx_riv)
		var blend_x := 1.0 - _smoothstep_f(24.0, 48.0, absf(x))
		var m := under_bridge * blend_x
		h = h * (1.0 - m) + gorge_profile * m

	var barb_y := _smoothstep_f(19.0, 25.5, y) * (1.0 - _smoothstep_f(38.0, 68.0, y))
	var barb_x := 1.0 - _smoothstep_f(18.0, 40.0, absf(x))
	var flank_shoulder := _smoothstep_f(15.5, 28.0, absf(x)) * 9.5
	var barb_target := -1.2 + flank_shoulder + n3 * 0.4
	var bm_w := barb_y * barb_x
	h = h * (1.0 - bm_w) + barb_target * bm_w

	var plaza_x := 1.0 - _smoothstep_f(10.5, 24.0, absf(x))
	var plaza_y := _smoothstep_f(-44.0, -34.0, y) * (1.0 - _smoothstep_f(-18.0, -13.0, y))
	var pm := plaza_x * plaza_y
	h = h * (1.0 - pm) + (-0.25) * pm
	var rear_wall := 1.0 - _smoothstep_f(-95.0, -36.0, y)
	h += rear_wall * (26.0 + absf(n1) * 0.85) * (1.0 - _smoothstep_f(120.0, 260.0, absf(x)))

	if absf(x) < 9.5 and -14.0 < y and y < 22.0:
		h = minf(h, -15.5)
	if absf(x) < 6.0 and 22.0 <= y and y <= 40.0:
		h = minf(h, -0.6)
	return h + BASIN_Y_OFFSET


func _spawn_glb(res_path: String, node_name: String, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, parent: Node = null) -> Node3D:
	if not ResourceLoader.exists(res_path):
		push_warning("[D2Showcase] Missing GLB: " + res_path)
		return null
	var packed := load(res_path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate() as Node3D
	inst.name = node_name
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = scl
	(parent if parent else self).add_child(inst)
	return inst


func _extract_first_mesh(res_path: String) -> Mesh:
	if not ResourceLoader.exists(res_path):
		return null
	var packed := load(res_path) as PackedScene
	if packed == null:
		return null
	var temp := packed.instantiate()
	var found: Mesh = null
	var stack: Array[Node] = [temp]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.mesh:
			found = cur.mesh
			break
		for ch in cur.get_children():
			stack.append(ch)
	temp.free()
	return found


func _override_all_meshes(root_node: Node, mat: Material, cast_shadows: bool = true) -> void:
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			cur.material_override = mat
			cur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for ch in cur.get_children():
			stack.append(ch)


func _build_modular_viaduct_and_south_plaza() -> void:
	var root := Node3D.new()
	root.name = "ViaductAndSouthPlaza"
	add_child(root)
	# Seamless 8m viaduct spans from South Plaza entrance (Z=+16) through the Barbican (Z=-32)
	for z_off in [16.0, 8.0, 0.0, -8.0, -16.0, -24.0, -32.0]:
		_spawn_glb(PATH_SPAN, "ViaductSpan_%d" % int(z_off), Vector3(0.0, 0.0, z_off), Vector3.ZERO, Vector3.ONE, root)

	# Playable enclosed South Bridgehead Plaza & District 1 Stone Portal (Z = +16 .. +35)
	_spawn_glb(PATH_SOUTH_PLAZA, "SouthApproachPlaza", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, root)


func _build_barbican_and_grounded_anchors() -> void:
	var gate := _spawn_glb(PATH_BARBICAN, "BarbicanGatehouse", Vector3(0.0, 0.0, -24.0))
	if gate:
		_apply_wind_shader_to_named_meshes(gate, "Tapestr", TEX_TAPESTRY, true)

	# Deep battered stone foundation anchors seated 100% flush into Barbican turrets & curtain walls (ZERO overhang gap!)
	_spawn_glb(PATH_BARBICAN_ANCHORS, "BarbicanFoundationAnchors", Vector3(0.0, 0.0, -24.0))

	# Warm shadowed inner-gatehouse backdrop wall
	var back_mi := MeshInstance3D.new()
	back_mi.name = "InnerTunnelBackdrop"
	var bm := BoxMesh.new()
	bm.size = Vector3(11.0, 6.0, 0.6)
	back_mi.mesh = bm
	back_mi.position = Vector3(0.0, 3.0, -35.5)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.46, 0.36, 0.26)
	bmat.roughness = 0.92
	back_mi.material_override = bmat
	add_child(back_mi)

	# Warm flickering tunnel torch (unshadowed for 60 FPS on MacBook Air!)
	_torch_light = OmniLight3D.new()
	_torch_light.name = "GatehouseTunnelTorch"
	_torch_light.position = Vector3(0.0, 3.4, -27.2)
	_torch_light.light_color = Color(1.0, 0.60, 0.24)
	_torch_light.light_energy = 5.0
	_torch_light.omni_range = 15.0
	_torch_light.omni_attenuation = 1.4
	_torch_light.shadow_enabled = false
	add_child(_torch_light)


func _create_stratified_cliff_material(is_far_ring: bool) -> ShaderMaterial:
	# Unified world-space triplanar stratified sandstone + wet-riverbank + dusty-sage ledge shader!
	# Uses smooth Godot built-in exponential distance fog (#D6C4A5) -> ZERO grainy dithering!
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D rock_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool far_ring = false;

varying vec3 v_world_pos;
varying vec3 v_world_normal;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * vnoise(p);
		p = p * 2.08 + vec2(17.3, 9.1);
		a *= 0.5;
	}
	return v;
}

vec3 triplanar(sampler2D tex, vec3 wp, vec3 wn, float sc) {
	vec3 b = pow(abs(wn), vec3(4.0));
	b /= max(dot(b, vec3(1.0)), 0.0001);
	return texture(tex, wp.zy * sc).rgb * b.x
		 + texture(tex, wp.xz * sc).rgb * b.y
		 + texture(tex, wp.xy * sc).rgb * b.z;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_world_normal);
	float up = clamp(wn.y, 0.0, 1.0);

	float n_macro = fbm(v_world_pos.xz * 0.018 + vec2(3.1, -2.4));
	float n_detail = fbm(v_world_pos.xz * 0.11);

	// Crisp horizontal Valen terracotta-sandstone strata banding
	float y_warp = v_world_pos.y + n_macro * 4.2;
	float s1 = sin(y_warp * 0.48) * 0.5 + 0.5;
	float s2 = sin(y_warp * 1.45 + n_detail * 1.2) * 0.5 + 0.5;
	float s_dark = smoothstep(0.35, 0.72, sin(y_warp * 0.88 + 1.1) * 0.5 + 0.5);

	vec3 c_terracotta = vec3(0.32, 0.155, 0.088);
	vec3 c_sandstone  = vec3(0.48, 0.310, 0.178);
	vec3 c_pale_band  = vec3(0.58, 0.445, 0.295);
	vec3 c_crevice    = vec3(0.18, 0.105, 0.068);

	vec3 rock_col = mix(c_terracotta, c_sandstone, s1);
	rock_col = mix(rock_col, c_pale_band, smoothstep(0.68, 0.95, s2) * 0.50);
	rock_col = mix(c_crevice, rock_col, 0.58 + 0.42 * s_dark);

	if (!far_ring) {
		// Dual-scale triplanar sandstone & crushed gravel detail (NEVER smooth featureless sand ramps!)
		vec3 r_tex = triplanar(rock_tex, v_world_pos, wn, 0.075);
		vec3 r_fine = triplanar(rock_tex, v_world_pos, wn, 0.24);
		vec3 r_nor = triplanar(rock_nor, v_world_pos, wn, 0.085);
		vec3 r_nor_fine = triplanar(rock_nor, v_world_pos, wn, 0.26);

		rock_col *= mix(vec3(0.74), r_tex * 1.24, 0.68);
		rock_col *= mix(vec3(0.86), r_fine * 1.15, 0.45);

		// Wet dark sandstone rock band right along the narrow river waterline!
		float wet_band = 1.0 - smoothstep(-18.8, -15.6, v_world_pos.y);
		rock_col *= mix(1.0, 0.50, wet_band);

		// Gritty slope-based rock/gravel scree + patchy golden-olive highland scrub (zero bare smooth beige ramps!)
		float patch_n = fbm(v_world_pos.xz * 0.065 + vec2(-8.2, 4.7));
		float scree_n = fbm(v_world_pos.xz * 0.24 + vec2(2.3, -6.1));

		vec3 gravel_scree = mix(vec3(0.30, 0.21, 0.14), vec3(0.44, 0.34, 0.22), scree_n) * mix(vec3(0.76), r_fine * 1.28, 0.72);
		vec3 turf_olive   = vec3(0.145, 0.175, 0.088);
		vec3 turf_gold    = vec3(0.285, 0.240, 0.118);
		vec3 turf_col     = mix(turf_olive, turf_gold, smoothstep(0.22, 0.78, n_macro)) * (0.72 + 0.48 * scree_n);

		// Gentle slopes mix rocky gravel scree & patchy golden-olive highland turf organically!
		float gentle_slope = smoothstep(0.56, 0.84, up) * smoothstep(-16.2, -11.5, v_world_pos.y);
		float turf_patch = smoothstep(0.32, 0.72, patch_n + (up - 0.72) * 0.65);
		vec3 slope_surface = mix(gravel_scree, turf_col, turf_patch * 0.78);

		ALBEDO = mix(rock_col, slope_surface, gentle_slope);
		// Keep crisp triplanar rock & gravel micro-normal relief even across hillsides!
		vec3 blended_nor = normalize(mix(r_nor, r_nor_fine, gentle_slope * 0.62));
		NORMAL_MAP = blended_nor;
		NORMAL_MAP_DEPTH = mix(1.55, 1.35, gentle_slope);
		ROUGHNESS = mix(0.89, 0.36, wet_band);
		SPECULAR = mix(0.26, 0.58, wet_band);
	} else {
		// Distant 360 mountain ring: smooth, crisp geological bands without high-freq shimmering/dithering!
		vec3 ridge_tint = mix(rock_col, vec3(0.45, 0.36, 0.27), 0.32);
		ALBEDO = ridge_tint;
		ROUGHNESS = 0.94;
		SPECULAR = 0.15;
	}
	METALLIC = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("far_ring", is_far_ring)
	if ResourceLoader.exists(TEX_ROCK_ALBEDO):
		mat.set_shader_parameter("rock_tex", load(TEX_ROCK_ALBEDO))
	if ResourceLoader.exists(TEX_ROCK_NORMAL):
		mat.set_shader_parameter("rock_nor", load(TEX_ROCK_NORMAL))
	return mat


func _build_continuous_360_canyon_world() -> void:
	var root := Node3D.new()
	root.name = "Continuous360HighlandGorge"
	add_child(root)

	# 1. LAYER 1: Continuous 920m x 960m Carved Canyon Gorge Basin (offset -1.5m so South Plaza stays 100% clean!)
	var basin := _spawn_glb(PATH_GORGE_BASIN, "ContinuousGorgeBasin", Vector3(0.0, BASIN_Y_OFFSET, 0.0), Vector3.ZERO, Vector3.ONE, root)
	if basin:
		_override_all_meshes(basin, _cliff_shader_mat, true)

	# 2. LAYER 2: Continuous 360-Degree Layered Distant Mountain & Mesa Ring (390m -> 1,520m!)
	var ring := _spawn_glb(PATH_MOUNTAIN_RING, "MountainRing360", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, root)
	if ring:
		_override_all_meshes(ring, _ring_shader_mat, false)

	# 3. LAYER 3: Sculpted Stratified Cliff Outcrops EMBEDDED SOLIDLY INTO THE CANYON WALLS!
	#    Every single piece sinks deeply into the continuous basin slope -> ZERO floating cliffs!
	var embed_cliff := func(path: String, cname: String, pos: Vector3, rot: Vector3, scl: Vector3, shadows: bool = true) -> void:
		var node := _spawn_glb(path, cname, pos, rot, scl, root)
		if node:
			_override_all_meshes(node, _cliff_shader_mat, shadows)

	# Left Canyon Wall Hero Stratified Outcrops & Waterfall Chute Frame
	embed_cliff.call(PATH_PH_MOUNTAIN, "Cliff_L_ForeRock", Vector3(-42.0, -18.5, 2.0), Vector3(0.0, 68.0, 0.0), Vector3(2.8, 2.3, 2.8), true)
	# Craggy rock outcrop covering the smooth left abutment shoulder beside the Barbican
	embed_cliff.call(PATH_PH_ROCKFACE, "Cliff_L_ShoulderCrag", Vector3(-22.0, -18.0, -14.0), Vector3(0.0, 56.0, 0.0), Vector3(3.4, 3.0, 3.4), true)
	embed_cliff.call(PATH_PH_ROCKFACE, "Cliff_L_BarbTieIn", Vector3(-25.5, -14.5, -30.0), Vector3(0.0, 42.0, 0.0), Vector3(3.6, 3.6, 3.6), true)
	# Twin overhanging crags framing the recessed left waterfall chute at (-43.0, -18.4, -46.0)!
	embed_cliff.call(PATH_CLIFF_OVERHANG, "Cliff_L_WaterfallChuteL", Vector3(-56.0, -20.0, -54.0), Vector3(0.0, -18.0, 0.0), Vector3(1.25, 1.15, 1.15), true)
	embed_cliff.call(PATH_CLIFF_WALL, "Cliff_L_WaterfallChuteR", Vector3(-49.0, -21.0, -40.0), Vector3(0.0, 26.0, 0.0), Vector3(0.85, 0.85, 0.80), true)
	embed_cliff.call(PATH_CLIFF_MESA, "Cliff_L_MidStepped", Vector3(-76.0, -14.0, -96.0), Vector3(0.0, 28.0, 0.0), Vector3(1.65, 1.25, 1.55), false)
	embed_cliff.call(PATH_CLIFF_WALL, "Cliff_L_FarStepped", Vector3(-96.0, -8.0, -165.0), Vector3(0.0, 38.0, 0.0), Vector3(2.2, 1.6, 2.0), false)
	# South-left approach canyon cliff behind player
	embed_cliff.call(PATH_CLIFF_MESA, "Cliff_L_SouthWall", Vector3(-34.0, -14.0, 34.0), Vector3(0.0, 45.0, 0.0), Vector3(1.35, 1.1, 1.35), false)

	# Right Canyon Wall Hero Stratified Outcrops & Sunlit Village Terrace
	embed_cliff.call(PATH_PH_MOUNTAIN, "Cliff_R_ForeRock", Vector3(44.0, -18.0, 0.0), Vector3(0.0, -78.0, 0.0), Vector3(2.9, 2.4, 2.9), true)
	embed_cliff.call(PATH_PH_ROCKFACE, "Cliff_R_BarbTieIn", Vector3(25.5, -14.0, -30.0), Vector3(0.0, -48.0, 0.0), Vector3(3.6, 3.6, 3.6), true)
	embed_cliff.call(PATH_CLIFF_MESA, "Cliff_R_VillageShelf", Vector3(58.0, -20.0, -84.0), Vector3(0.0, -145.0, 0.0), Vector3(1.65, 1.10, 1.55), true)
	embed_cliff.call(PATH_CLIFF_OVERHANG, "Cliff_R_MidCrag", Vector3(84.0, -10.0, -134.0), Vector3(0.0, 148.0, 0.0), Vector3(1.95, 1.45, 1.75), false)
	embed_cliff.call(PATH_CLIFF_WALL, "Cliff_R_FarStepped", Vector3(106.0, -4.0, -195.0), Vector3(0.0, -135.0, 0.0), Vector3(2.3, 1.7, 2.1), false)
	# South-right approach canyon cliff behind player
	embed_cliff.call(PATH_CLIFF_MESA, "Cliff_R_SouthWall", Vector3(34.0, -14.0, 34.0), Vector3(0.0, -135.0, 0.0), Vector3(1.35, 1.1, 1.35), false)
	# Dramatic craggy cliff buttress crowning directly behind the South Portal Wall (Z = +44..+68)
	embed_cliff.call(PATH_CLIFF_WALL, "Cliff_RearPortalCrown", Vector3(0.0, -6.0, 56.0), Vector3(0.0, 90.0, 0.0), Vector3(1.85, 1.15, 1.35), false)

	# Mid-distant jagged peaks embedded along the canyon flanks (Z = -195..-340) bridging into the 360° ring!
	var mid_peaks := [
		[Vector3(-155.0, -12.0, -210.0), Vector3(0.0, 22.0, 0.0), Vector3(1.65, 1.15, 1.45)],
		[Vector3(-92.0, -16.0, -255.0), Vector3(0.0, -18.0, 0.0), Vector3(1.80, 1.10, 1.55)],
		[Vector3(96.0, -14.0, -245.0), Vector3(0.0, 152.0, 0.0), Vector3(1.75, 1.18, 1.50)],
		[Vector3(168.0, -12.0, -195.0), Vector3(0.0, -34.0, 0.0), Vector3(1.65, 1.25, 1.45)],
		[Vector3(-165.0, -10.0, -45.0), Vector3(0.0, 75.0, 0.0), Vector3(1.75, 1.15, 1.55)],
		[Vector3(165.0, -10.0, -45.0), Vector3(0.0, -82.0, 0.0), Vector3(1.75, 1.15, 1.55)],
	]
	for idx in range(mid_peaks.size()):
		var mp = mid_peaks[idx]
		embed_cliff.call(PATH_CLIFF_PEAK, "MidGorgePeak_%d" % idx, mp[0], mp[1], mp[2], false)

	# 4. RIVERBANK TALUS + HILLSIDE ROCKY OUTCROPS & SCREE BOULDERS (MultiMeshInstance3D — breaks up ALL smooth slopes!)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9095
	var b_xforms_a: Array[Transform3D] = []
	var b_xforms_b: Array[Transform3D] = []
	# Riverbanks
	for i in range(55):
		var bz := rng.randf_range(-135.0, 24.0)
		var rcx := _river_center_x(bz)
		var side := -1.0 if (i % 2 == 0) else 1.0
		var bx := rcx + side * rng.randf_range(7.2, 18.0)
		var by := _basin_height(bx, bz) - 0.55
		var sc := rng.randf_range(0.65, 1.65)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * sc), Vector3(bx, by, bz))
		if i % 2 == 0: b_xforms_a.append(xf)
		else: b_xforms_b.append(xf)

	# Targeted boulder & rocky outcrop clusters breaking up the LEFT hillside (X=-20..-80, Z=-56..+22)
	# AND the REAR-RIGHT & REAR-LEFT slopes by the South Gate (X=+-12..+-62, Z=+6..+58)!
	var slope_zones := [
		[-78.0, -22.0, -56.0, 20.0, 68],  # Left hillside in angled-left view
		[11.0,   64.0,   8.0, 58.0, 56],  # Right slope by rear gate
		[-62.0, -14.0,  14.0, 56.0, 34],  # Left slope by rear gate
		[22.0,   72.0, -55.0, 14.0, 42],  # Right canyon hillside
	]
	for sz in slope_zones:
		for k in range(int(sz[4])):
			var bx := rng.randf_range(float(sz[0]), float(sz[1]))
			var bz := rng.randf_range(float(sz[2]), float(sz[3]))
			if absf(bx) < 12.5 and bz > -38.0 and bz < 36.0:
				continue
			var by_h := _basin_height(bx, bz)
			# Reject steep sheer cliff walls so boulders NEVER overhang or protrude in mid-air!
			var hx := _basin_height(bx + 2.5, bz)
			var hz := _basin_height(bx, bz + 2.5)
			var slope := sqrt((hx - by_h) * (hx - by_h) + (hz - by_h) * (hz - by_h)) / 2.5
			if slope > 0.78:
				continue
			var sx := rng.randf_range(0.55, 1.55)
			var sy := rng.randf_range(0.45, 1.15)
			var sz_s := rng.randf_range(0.55, 1.55)
			var by := by_h - (0.65 + sy * 0.45)
			var rot := Basis.from_euler(Vector3(rng.randf_range(-0.18, 0.18), rng.randf_range(0, TAU), rng.randf_range(-0.18, 0.18))).scaled(Vector3(sx, sy, sz_s))
			var xf := Transform3D(rot, Vector3(bx, by, bz))
			if k % 3 == 0: b_xforms_b.append(xf)
			else: b_xforms_a.append(xf)

	for p in [Vector3(-37.0, -19.2, -52.0), Vector3(-39.5, -19.0, -49.0), Vector3(-34.0, -19.2, -56.0)]:
		b_xforms_a.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * 1.15), p))

	for pair in [["HillsideBouldersA", PATH_BOULDER_A, b_xforms_a], ["HillsideOutcropsB", PATH_BOULDER_B, b_xforms_b]]:
		var b_mesh := _extract_first_mesh(pair[1])
		var xfs: Array[Transform3D] = pair[2]
		if b_mesh and not xfs.is_empty():
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = b_mesh
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = pair[0]
			mmi.multimesh = mm
			mmi.material_override = _cliff_shader_mat
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(mmi)


func _build_narrow_river_and_cliff_chute_waterfall() -> void:
	var root := Node3D.new()
	root.name = "CanyonWaterSystems"
	add_child(root)

	# 1. Narrow Carved Winding River Ribbon strictly confined inside the gorge floor trough (Y = -18.2)
	var river := _spawn_glb(PATH_RIVER, "CanyonRiver", Vector3(0.0, 0.4, 0.0), Vector3.ZERO, Vector3.ONE, root)
	if river:
		var wsh := Shader.new()
		wsh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float wave_h(vec2 uv, float t) {
	vec2 uv1 = uv * vec2(3.8, 1.4) + vec2(0.0, -t * 0.48);
	vec2 uv2 = uv * vec2(7.2, 2.8) + vec2(t * 0.14, -t * 0.72);
	return vnoise(uv1) * 0.58 + vnoise(uv2) * 0.42;
}

void fragment() {
	float t = TIME;
	float eps = 0.016;
	float h0 = wave_h(UV, t);
	float hx = wave_h(UV + vec2(eps, 0.0), t);
	float hy = wave_h(UV + vec2(0.0, eps), t);

	vec3 n_tan = normalize(vec3((h0 - hx) * 7.0, (h0 - hy) * 7.0, 1.0));
	NORMAL_MAP = n_tan * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.80;

	// Depth-based dark emerald-teal center -> warm amber-turquoise rocky bank edges
	float bank_dist = min(UV.x, 1.0 - UV.x) * 2.0;
	vec3 deep_teal = vec3(0.022, 0.105, 0.125);
	vec3 shallow_amber = vec3(0.155, 0.220, 0.160);
	vec3 water_col = mix(shallow_amber, deep_teal, smoothstep(0.06, 0.55, bank_dist));

	// Crisp Fresnel golden sky reflection
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fres = pow(1.0 - ndotv, 4.0);
	vec3 sky_refl = vec3(0.84, 0.76, 0.62);
	water_col = mix(water_col, sky_refl, fres * 0.68);

	// Frothy white shoreline & rapids foam
	float edge_foam = (1.0 - smoothstep(0.02, 0.20 + h0 * 0.09, bank_dist)) * smoothstep(0.30, 0.65, h0);
	float rapid_foam = smoothstep(0.74, 0.90, h0) * 0.48;
	float foam = clamp(edge_foam + rapid_foam, 0.0, 0.90);

	ALBEDO = mix(water_col, vec3(0.90, 0.91, 0.88), foam);
	ROUGHNESS = mix(0.08, 0.65, foam);
	METALLIC = 0.0;
	SPECULAR = 0.80;
	ALPHA = clamp(0.88 + foam * 0.12, 0.0, 1.0);
}
"""
		var wmat := ShaderMaterial.new()
		wmat.shader = wsh
		_override_all_meshes(river, wmat, false)

	# 2. Recessed Cliff-Chute Waterfall (narrow dual frothy-alpha water ribbons tucked into cliff notch!)
	var wf := _spawn_glb(PATH_WATERFALL, "RecessedCliffWaterfall", WATERFALL_POS, Vector3(0.0, 218.0, 0.0), Vector3(1.15, 1.0, 1.15), root)
	if wf:
		var wfsh := Shader.new()
		wfsh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void fragment() {
	// Scrolling organic frothy vertical water filaments (translucent edges, NOT a solid white wedge!)
	float s1 = vnoise(vec2(UV.x * 7.5, UV.y * 3.8 - TIME * 1.9));
	float s2 = vnoise(vec2(UV.x * 16.0 + 3.7, UV.y * 8.5 - TIME * 3.1));
	float ribbons = smoothstep(0.28, 0.82, s1 * 0.55 + s2 * 0.55);

	float edge_fade = smoothstep(0.0, 0.28, UV.x) * smoothstep(1.0, 0.72, UV.x);
	float top_fade = smoothstep(0.0, 0.08, UV.y);
	float splash_foam = smoothstep(0.78, 1.0, UV.y);

	vec3 wet_teal = vec3(0.18, 0.34, 0.36);
	vec3 froth_col = vec3(0.92, 0.90, 0.84);
	float foam_mix = clamp(ribbons * 0.82 + splash_foam * 0.85, 0.0, 1.0);

	ALBEDO = mix(wet_teal, froth_col, foam_mix);
	ROUGHNESS = 0.25;
	ALPHA = clamp(edge_fade * top_fade * (0.24 + foam_mix * 0.66), 0.0, 0.88);
}
"""
		var wfmat := ShaderMaterial.new()
		wfmat.shader = wfsh
		_override_all_meshes(wf, wfmat, false)

	# 3. Soft Mist Spray Particles rising at waterfall splash base (lightweight GPU particles!)
	var spray := GPUParticles3D.new()
	spray.name = "WaterfallSplashMist"
	spray.position = WATERFALL_POS + Vector3(3.2, 1.5, 2.8)
	spray.amount = 42
	spray.lifetime = 3.0
	spray.visibility_aabb = AABB(Vector3(-10, -2, -10), Vector3(20, 18, 20))
	var spm := ParticleProcessMaterial.new()
	spm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	spm.emission_box_extents = Vector3(3.5, 0.8, 3.5)
	spm.direction = Vector3(0.25, 1.0, 0.2)
	spm.spread = 38.0
	spm.initial_velocity_min = 1.4
	spm.initial_velocity_max = 3.2
	spm.gravity = Vector3(0.0, -0.35, 0.0)
	spm.scale_min = 1.4
	spm.scale_max = 3.8
	spm.color = Color(0.92, 0.89, 0.82, 0.22)
	spray.process_material = spm

	var sqm := QuadMesh.new()
	sqm.size = Vector2(2.2, 2.2)
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smat.albedo_color = Color(0.92, 0.89, 0.82, 0.20)
	sqm.material = smat
	spray.draw_pass_1 = sqm
	root.add_child(spray)


func _build_distant_ruins_and_rooftops() -> void:
	var root := Node3D.new()
	root.name = "DistantWorldLandmarks"
	add_child(root)

	# Ancient Broken Multi-Arch Stone Aqueducts perched cleanly on the stepped canyon terraces!
	_spawn_glb(PATH_AQUEDUCT, "RuinedAqueduct_LeftRidge", Vector3(-54.0, _basin_height(-54.0, -94.0) + 1.5, -94.0), Vector3(0.0, 24.0, 0.0), Vector3(1.15, 1.15, 1.15), root)
	_spawn_glb(PATH_AQUEDUCT, "RuinedAqueduct_FarGorge", Vector3(38.0, _basin_height(38.0, -148.0) + 1.0, -148.0), Vector3(0.0, -18.0, 0.0), Vector3(1.30, 1.30, 1.30), root)

	# Hazy Distant Terraced Canyon Rooftop Cluster & Windmills grounded on the sunlit right cliff shelf!
	var house_coords := [
		[56.0, -82.0, 145.0, 1.15],
		[64.0, -88.0, 162.0, 1.08],
		[51.0, -90.0, 125.0, 1.02],
		[69.0, -94.0, 175.0, 1.12],
		[59.0, -98.0, 138.0, 1.05],
	]
	for idx in range(house_coords.size()):
		var hc = house_coords[idx]
		var hy := _basin_height(float(hc[0]), float(hc[1])) - 0.6
		_spawn_glb(PATH_HOUSE, "DistantTerraceHouse_%d" % idx, Vector3(float(hc[0]), hy, float(hc[1])), Vector3(0.0, float(hc[2]), 0.0), Vector3.ONE * float(hc[3]), root)

	_spawn_glb(PATH_WINDMILL, "DistantWindmill_Right", Vector3(68.0, _basin_height(68.0, -98.0) - 0.5, -98.0), Vector3(0.0, -135.0, 0.0), Vector3.ONE * 1.20, root)
	_spawn_glb(PATH_WINDMILL, "DistantWindmill_Left", Vector3(-76.0, _basin_height(-76.0, -106.0) - 0.5, -106.0), Vector3(0.0, 42.0, 0.0), Vector3.ONE * 1.25, root)


func _scatter_highland_foliage_grounded() -> void:
	# Scaled-down (~40% smaller!), muted dusty olive-sage highland trees & scrub
	# grounded analytically onto _basin_height(x, z) -> ZERO floating trunks, ZERO startup lag!
	var root := Node3D.new()
	root.name = "HighlandFoliageDensity"
	add_child(root)

	var rng := RandomNumberGenerator.new()
	rng.seed = 202611

	# Muted dusty olive/sage highland foliage shader (harmonizes naturally with warm Valen sandstone!)
	var make_leaf_mat := func(tex_path: String, sway_amp: float) -> ShaderMaterial:
		var lsh := Shader.new()
		lsh.code = """
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap;
uniform float sway_amount = 0.10;

void vertex() {
	float h = clamp(VERTEX.y * 0.14, 0.0, 1.0);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(TIME * 2.0 + wp.x * 0.35 + wp.z * 0.35) * sway_amount * h * h;
	VERTEX.x += w;
	VERTEX.z += w * 0.45;
}

void fragment() {
	vec4 c = texture(leaf_tex, UV);
	if (c.a < 0.42) {
		discard;
	}
	// Shift bright green -> muted dusty Mediterranean olive-sage to blend with warm sandstone!
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 dusty_sage = vec3(lum) * vec3(0.95, 1.02, 0.66);
	ALBEDO = mix(c.rgb, dusty_sage, 0.62) * 0.92;
	ROUGHNESS = 0.88;
	METALLIC = 0.0;
	BACKLIGHT = vec3(0.18, 0.19, 0.09);
}
"""
		var lm := ShaderMaterial.new()
		lm.shader = lsh
		lm.set_shader_parameter("sway_amount", sway_amp)
		if ResourceLoader.exists(tex_path):
			lm.set_shader_parameter("leaf_tex", load(tex_path))
		return lm

	var cyp_leaf_mat: ShaderMaterial = make_leaf_mat.call(TEX_CYPRESS_FROND, 0.10)
	var pine_leaf_mat: ShaderMaterial = make_leaf_mat.call(TEX_PINE_BOUGH, 0.12)
	var bush_leaf_mat: ShaderMaterial = make_leaf_mat.call(TEX_PINE_BOUGH, 0.06)

	# Dark weathered conifer bark PBR material for surface 0 of all cypress & pine trees (fixes white placeholder trunks!)
	var bark_mat := StandardMaterial3D.new()
	bark_mat.albedo_color = Color(0.28, 0.20, 0.14)
	bark_mat.roughness = 0.92
	bark_mat.metallic = 0.0
	if ResourceLoader.exists(TEX_BARK_ALBEDO):
		bark_mat.albedo_texture = load(TEX_BARK_ALBEDO)
	if ResourceLoader.exists(TEX_BARK_NORMAL):
		bark_mat.normal_enabled = true
		bark_mat.normal_texture = load(TEX_BARK_NORMAL)

	var make_mmi := func(mname: String, mesh: Mesh, transforms: Array[Transform3D], mat_override: Material = null, surf0_mat: Material = null, surf1_mat: Material = null, shadows: bool = false) -> void:
		if mesh == null or transforms.is_empty():
			return
		var dup_mesh := mesh.duplicate() as Mesh
		if surf0_mat != null and dup_mesh.get_surface_count() > 0:
			dup_mesh.surface_set_material(0, surf0_mat)
		if surf1_mat != null and dup_mesh.get_surface_count() > 1:
			dup_mesh.surface_set_material(1, surf1_mat)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = dup_mesh
		mm.instance_count = transforms.size()
		for i in range(transforms.size()):
			mm.set_instance_transform(i, transforms[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = mname
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mat_override:
			mmi.material_override = mat_override
		root.add_child(mmi)

	# Helper: skip locations directly on bridge deck, inside river water, or on sheer vertical walls!
	var valid_ground_spot := func(x: float, z: float, min_y: float = -18.2) -> Variant:
		# Keep clear of viaduct deck & south plaza flagstones
		if absf(x) < 10.5 and z > -38.0 and z < 36.0:
			return null
		# Keep clear of narrow river channel center
		if absf(x - _river_center_x(z)) < 10.2:
			return null
		var h := _basin_height(x, z)
		if h < min_y:
			return null
		# Reject overly sheer cliffs via finite-difference slope check
		var hx := _basin_height(x + 2.0, z)
		var hz := _basin_height(x, z + 2.0)
		var slope := sqrt((hx - h) * (hx - h) + (hz - h) * (hz - h)) / 2.0
		if slope > 1.25:
			return null
		return Vector3(x, h - 0.55, z)

	# --- 1. MUTED HIGHLAND CYPRESSES (40% smaller: 0.46 - 0.85 scale, plus denser clusters on left & rear-right slopes!) ---
	var cypress_xforms: Array[Transform3D] = []
	for i in range(155):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var tz := rng.randf_range(-135.0, 56.0)
		var tx := side * rng.randf_range(12.5, 82.0)
		var pos = valid_ground_spot.call(tx, tz)
		if pos != null:
			var near_factor := _smoothstep_f(14.0, 52.0, absf(tx))
			var sc := rng.randf_range(0.46, 0.72) + near_factor * rng.randf_range(0.12, 0.28)
			cypress_xforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.92, 1.18), sc)), pos as Vector3))
	make_mmi.call("HighlandCypressGroves", _extract_first_mesh(PATH_CYPRESS), cypress_xforms, null, bark_mat, cyp_leaf_mat, true)

	# --- 2. MUTED WINDSWEPT CLIFF PINES (40% smaller: 0.44 - 0.80 scale) ---
	var pine_xforms: Array[Transform3D] = []
	for i in range(135):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var tz := rng.randf_range(-125.0, 56.0)
		var tx := side * rng.randf_range(13.5, 78.0)
		var pos = valid_ground_spot.call(tx, tz)
		if pos != null:
			var near_factor := _smoothstep_f(14.0, 52.0, absf(tx))
			var sc := rng.randf_range(0.44, 0.68) + near_factor * rng.randf_range(0.10, 0.24)
			pine_xforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * sc), pos as Vector3))
	make_mmi.call("WindsweptCliffPines", _extract_first_mesh(PATH_PINE), pine_xforms, null, bark_mat, pine_leaf_mat, true)

	# --- 3. DENSE DUSTY HIGHLAND SCRUB & BUSHES (concentrated heavily across left & rear-right slopes!) ---
	var bush_xforms: Array[Transform3D] = []
	for i in range(360):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var tz := rng.randf_range(-118.0, 58.0)
		var tx := side * rng.randf_range(11.0, 74.0)
		var pos = valid_ground_spot.call(tx, tz)
		if pos != null:
			var sc := rng.randf_range(0.85, 2.05)
			bush_xforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * sc), (pos as Vector3) + Vector3(0.0, 0.28, 0.0)))
	# Extra dense scrub blankets right on the left mid-hillside & right rear-gate hillside!
	for zbox in [[-74.0, -20.0, -52.0, 18.0, 110], [11.0, 58.0, 10.0, 54.0, 95]]:
		for k in range(int(zbox[4])):
			var tx := rng.randf_range(float(zbox[0]), float(zbox[1]))
			var tz := rng.randf_range(float(zbox[2]), float(zbox[3]))
			var pos = valid_ground_spot.call(tx, tz)
			if pos != null:
				var sc := rng.randf_range(1.0, 2.35)
				bush_xforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * sc), (pos as Vector3) + Vector3(0.0, 0.25, 0.0)))
	make_mmi.call("HighlandCliffScrub", _extract_first_mesh(PATH_BUSH), bush_xforms, bush_leaf_mat, null, null, false)

	# --- 4. SWAYING GOLDEN-OLIVE GRASS TUFTS (parapets + dense hillside grass clusters breaking up slopes!) ---
	var grass_xforms: Array[Transform3D] = []
	for i in range(115):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var gz := rng.randf_range(-23.5, 33.5)
		var gx := side * (rng.randf_range(2.95, 3.55) if gz < 16.0 else rng.randf_range(7.2, 8.3))
		var sc := rng.randf_range(0.62, 1.25)
		var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.85, 1.25), sc))
		grass_xforms.append(Transform3D(b, Vector3(gx, 0.03, gz)))
	# Dense hillside golden-olive highland grass blankets across the left & rear-right slopes!
	for gbox in [[-76.0, -18.0, -56.0, 22.0, 240], [11.0, 62.0, 8.0, 56.0, 210], [20.0, 68.0, -52.0, 12.0, 110]]:
		for k in range(int(gbox[4])):
			var gx := rng.randf_range(float(gbox[0]), float(gbox[1]))
			var gz := rng.randf_range(float(gbox[2]), float(gbox[3]))
			var pos = valid_ground_spot.call(gx, gz)
			if pos != null:
				var sc := rng.randf_range(2.2, 4.4)
				var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.75, 1.15), sc))
				grass_xforms.append(Transform3D(b, (pos as Vector3) + Vector3(0.0, 0.45, 0.0)))
	var gsh := Shader.new()
	gsh.code = """
shader_type spatial;
render_mode cull_disabled;

void vertex() {
	float h = clamp(VERTEX.y * 2.4, 0.0, 1.0);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = sin(TIME * 2.6 + wp.z * 0.75 + wp.x * 0.5) * 0.065 * h * h;
	VERTEX.x += sway;
	VERTEX.z += sway * 0.4;
}

void fragment() {
	float h = clamp(UV.y, 0.0, 1.0);
	ALBEDO = mix(vec3(0.22, 0.21, 0.12), vec3(0.40, 0.35, 0.19), h);
	ROUGHNESS = 0.90;
	METALLIC = 0.0;
}
"""
	var gmat := ShaderMaterial.new()
	gmat.shader = gsh
	make_mmi.call("ParapetSwayingGrass", _extract_first_mesh(PATH_GRASS), grass_xforms, gmat, null, null, false)


func _build_lanterns_plasma_and_banners() -> void:
	var root := Node3D.new()
	root.name = "LanternsAndBanners"
	add_child(root)

	var core_mat := _create_plasma_core_material()
	var corona_mat := _create_plasma_corona_material()
	var halo_mat := _create_plasma_halo_material()

	# First Marrow Pedestal Lanterns along viaduct piers AND South Plaza gatehead (Z = +15.8)
	var lantern_zs := [15.5, 0.5, -6.5, -14.5, -22.0]
	for zi in range(lantern_zs.size()):
		var lz: float = lantern_zs[zi]
		for side in [-1.0, 1.0]:
			var pos := Vector3(side * 3.96, 0.0, lz)
			_spawn_glb(PATH_LANTERN, "MarrowLantern_%d_%d" % [int(side), zi], pos, Vector3.ZERO, Vector3.ONE, root)

			var orb_root := Node3D.new()
			orb_root.name = "MarrowPlasmaOrb_%d_%d" % [int(side), zi]
			orb_root.position = Vector3(side * 3.96, 1.88, lz)
			root.add_child(orb_root)
			_plasma_orbs.append(orb_root)

			var core_mi := MeshInstance3D.new()
			var sm_core := SphereMesh.new()
			sm_core.radius = 0.19; sm_core.height = 0.38; sm_core.radial_segments = 24; sm_core.rings = 16
			core_mi.mesh = sm_core; core_mi.material_override = core_mat
			core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			orb_root.add_child(core_mi)

			var corona_mi := MeshInstance3D.new()
			var sm_cor := SphereMesh.new()
			sm_cor.radius = 0.31; sm_cor.height = 0.62; sm_cor.radial_segments = 24; sm_cor.rings = 16
			corona_mi.mesh = sm_cor; corona_mi.material_override = corona_mat
			corona_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			orb_root.add_child(corona_mi)

			var halo_mi := MeshInstance3D.new()
			var qm := QuadMesh.new(); qm.size = Vector2(1.0, 1.0)
			halo_mi.mesh = qm; halo_mi.material_override = halo_mat
			halo_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			orb_root.add_child(halo_mi)

			# Unshadowed OmniLight3D -> crisp cyan glow on masonry with ZERO cubemap shadow-pass lag!
			var ml := OmniLight3D.new()
			ml.name = "MarrowLight_%d_%d" % [int(side), zi]
			ml.position = Vector3(side * 3.96, 1.88, lz)
			ml.light_color = Color(0.28, 0.84, 1.0)
			ml.light_energy = 2.6
			ml.omni_range = 8.5
			ml.omni_attenuation = 1.6
			ml.shadow_enabled = false
			root.add_child(ml)
			_marrow_lights.append(ml)

	# Upper-House Ivory & Gold Banners (roadway piers, Barbican towers, AND South Plaza flanks!)
	var banner_specs := [
		[Vector3(-3.75, 0.0, -9.2), Vector3(0.0, 5.0, 0.0), 1.04],
		[Vector3(3.75, 0.0, -10.6), Vector3(0.0, -4.0, 0.0), 1.04],
		[Vector3(-3.75, 0.0, -18.2), Vector3(0.0, 3.0, 0.0), 0.92],
		[Vector3(3.75, 0.0, -18.2), Vector3(0.0, -3.0, 0.0), 0.92],
		[Vector3(-5.35, 13.8, -25.6), Vector3(0.0, 4.0, 0.0), 0.72],
		[Vector3(5.35, 13.8, -25.6), Vector3(0.0, -4.0, 0.0), 0.78],
		[Vector3(-8.4, 0.0, 22.0), Vector3(0.0, 12.0, 0.0), 0.96],
		[Vector3(8.4, 0.0, 22.0), Vector3(0.0, -12.0, 0.0), 0.96],
	]
	for idx in range(banner_specs.size()):
		var sp = banner_specs[idx]
		var ban := _spawn_glb(PATH_BANNER, "UpperHouseBanner_%d" % idx, sp[0], sp[1], Vector3.ONE * float(sp[2]), root)
		if ban:
			_apply_wind_shader_to_named_meshes(ban, "Cloth", TEX_BANNER, false)


func _create_plasma_core_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_opaque, cull_back;

varying vec3 v_local_pos;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash31(i), hash31(i+vec3(1,0,0)), f.x), mix(hash31(i+vec3(0,1,0)), hash31(i+vec3(1,1,0)), f.x), f.y),
		mix(mix(hash31(i+vec3(0,0,1)), hash31(i+vec3(1,0,1)), f.x), mix(hash31(i+vec3(0,1,1)), hash31(i+vec3(1,1,1)), f.x), f.y),
		f.z
	);
}

float plasma_fbm(vec3 p) {
	float v = 0.0;
	float a = 0.55;
	for (int i = 0; i < 3; i++) {
		v += a * noise3(p);
		p = p * 2.12 + vec3(1.7, -2.3, 0.9);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	float pulse = sin(TIME * 3.2 + VERTEX.y * 14.0 + VERTEX.x * 11.0) * 0.008;
	VERTEX += NORMAL * pulse;
	v_local_pos = VERTEX;
}

void fragment() {
	vec3 p = normalize(v_local_pos) * 3.8;
	float n1 = plasma_fbm(p + vec3(0.0, -TIME * 1.45, TIME * 0.65));
	float n2 = plasma_fbm(p * 1.9 + vec3(n1 * 2.6, TIME * 1.15, -TIME * 0.85));
	float filament = pow(1.0 - abs(n2 * 2.0 - 1.0), 2.4);
	float energy = clamp(n2 * 0.75 + filament * 0.95, 0.0, 1.0);

	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 col_deep = vec3(0.03, 0.24, 1.85);
	vec3 col_cyan = vec3(0.12, 1.25, 2.95);
	vec3 col_hot  = vec3(2.25, 2.85, 3.65);

	float core_heat = pow(ndotv, 1.45) * (0.45 + filament * 0.95);
	vec3 col = mix(col_deep, col_cyan, smoothstep(0.15, 0.68, energy));
	col = mix(col, col_hot, smoothstep(0.48, 0.88, core_heat));

	ALBEDO = col;
	ALPHA = smoothstep(0.0, 0.42, ndotv);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


func _create_plasma_corona_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;

varying vec3 v_local_pos;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash31(i), hash31(i+vec3(1,0,0)), f.x), mix(hash31(i+vec3(0,1,0)), hash31(i+vec3(1,1,0)), f.x), f.y),
		mix(mix(hash31(i+vec3(0,0,1)), hash31(i+vec3(1,0,1)), f.x), mix(hash31(i+vec3(0,1,1)), hash31(i+vec3(1,1,1)), f.x), f.y),
		f.z
	);
}

void vertex() {
	float w = sin(TIME * 4.0 + VERTEX.x * 9.0 - VERTEX.y * 11.0) * 0.015;
	VERTEX += NORMAL * w;
	v_local_pos = VERTEX;
}

void fragment() {
	vec3 dir = normalize(v_local_pos);
	float swirl = noise3(dir * 5.0 + vec3(sin(TIME * 1.1), -TIME * 1.9, cos(TIME * 0.9)));
	float tendrils = pow(1.0 - abs(sin(dir.y * 8.0 + swirl * 7.0 - TIME * 2.6)), 3.0);
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float falloff = pow(ndotv, 1.9);
	float intensity = falloff * (0.35 + tendrils * 1.35) * (0.65 + swirl * 0.65);

	vec3 col = mix(vec3(0.04, 0.36, 1.75), vec3(0.35, 1.65, 2.85), tendrils);
	ALBEDO = col * intensity;
	ALPHA = clamp(intensity * 0.90, 0.0, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


func _create_plasma_halo_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0),
		vec4(0.0, 1.0, 0.0, 0.0),
		vec4(normalize(INV_VIEW_MATRIX[2].xyz), 0.0),
		MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 d = UV * 2.0 - vec2(1.0);
	float r2 = dot(d, d);
	float glow = exp(-r2 * 5.8) * 0.56 + exp(-r2 * 18.0) * 0.40;
	glow *= (0.92 + 0.08 * sin(TIME * 4.1));
	vec3 col = mix(vec3(0.12, 0.62, 1.35), vec3(0.65, 0.96, 1.0), exp(-r2 * 14.0));
	ALBEDO = col * glow;
	ALPHA = clamp(glow * smoothstep(1.0, 0.45, sqrt(r2)), 0.0, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


func _apply_wind_shader_to_named_meshes(root_node: Node, name_substr: String, tex_path: String, vertical_hang: bool) -> void:
	var sh := Shader.new()
	if vertical_hang:
		sh.code = """
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color;
uniform float wind_speed = 2.4;
uniform float wind_amp = 0.08;

void vertex() {
	float free_factor = clamp(1.0 - UV.y, 0.0, 1.0);
	float wave = sin(TIME * wind_speed + VERTEX.y * 1.4 + VERTEX.x * 2.1) * wind_amp * free_factor * free_factor;
	VERTEX.z += wave;
}

void fragment() {
	vec3 col = texture(albedo_tex, UV).rgb;
	ALBEDO = col;
	ROUGHNESS = 0.86;
	METALLIC = 0.0;
}
"""
	else:
		sh.code = """
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color;
uniform float wind_speed = 3.8;
uniform float wind_amp = 0.16;

void vertex() {
	float free_factor = clamp(UV.x, 0.0, 1.0);
	float phase = TIME * wind_speed - UV.x * 5.2 + VERTEX.y * 0.9;
	float wave = sin(phase) * wind_amp * free_factor + sin(phase * 2.1 + 0.7) * (wind_amp * 0.28) * free_factor * free_factor;
	VERTEX.z += wave;
	VERTEX.y += cos(phase * 0.85) * 0.04 * free_factor;
}

void fragment() {
	vec3 col = texture(albedo_tex, UV).rgb;
	ALBEDO = col;
	ROUGHNESS = 0.84;
	METALLIC = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	if ResourceLoader.exists(tex_path):
		mat.set_shader_parameter("albedo_tex", load(tex_path))

	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.name.find(name_substr) != -1:
			cur.set_surface_override_material(0, mat)
		for ch in cur.get_children():
			stack.append(ch)


func _build_checkpoint_props_and_npcs() -> void:
	var root := Node3D.new()
	root.name = "CheckpointProps"
	add_child(root)

	_spawn_glb(PATH_BARRIER, "TollBoomBarrier", Vector3(0.15, 0.02, -17.5), Vector3.ZERO, Vector3.ONE, root)
	_spawn_glb(PATH_CART, "PoorQuarterOilCart", Vector3(1.65, 0.04, -13.2), Vector3(0.0, -14.0, 0.0), Vector3.ONE, root)
	# Second waiting oil-cart shifted to the East South Plaza so the scenic West Overlook belongs to Sera's Bench!
	_spawn_glb(PATH_CART, "SouthPlazaOilCart", Vector3(5.6, 0.04, 25.8), Vector3(0.0, -28.0, 0.0), Vector3.ONE, root)

	var w_left := _spawn_animated_npc(PATH_WARDEN, "TollWarden_Left", Vector3(-2.85, 0.02, -7.8), 72.0, 1.04, "Idle_Loop", root)
	var w_right := _spawn_animated_npc(PATH_WARDEN, "TollWarden_Right", Vector3(2.85, 0.02, -9.8), -78.0, 1.04, "Idle_Loop", root)
	for w in [w_left, w_right]:
		if w:
			_tint_character_meshes(w, Color(0.92, 0.90, 0.84))

	_spawn_animated_npc(PATH_PORTER, "OilPorter", Vector3(0.45, 0.02, -13.6), 22.0, 0.98, "Idle_Loop", root)


func _build_sera_overlook_bench_and_npc() -> void:
	# Grounded scenic sandstone overlook bench facing NW across the canyon gorge, river, waterfall, caravel & Orun!
	_overlook_bench = Node3D.new()
	_overlook_bench.name = "ViaductOverlookBench"
	_overlook_bench.position = OVERLOOK_BENCH_POS
	_overlook_bench.rotation_degrees = Vector3(0.0, OVERLOOK_BENCH_YAW_DEG, 0.0)
	add_child(_overlook_bench)

	var ashlar := StandardMaterial3D.new()
	ashlar.albedo_color = Color(0.86, 0.77, 0.64)
	ashlar.roughness = 0.88
	ashlar.uv1_triplanar = true
	ashlar.uv1_scale = Vector3(0.32, 0.32, 0.32)
	if ResourceLoader.exists(TEX_ROCK_ALBEDO):
		ashlar.albedo_texture = load(TEX_ROCK_ALBEDO)
	if ResourceLoader.exists(TEX_ROCK_NORMAL):
		ashlar.normal_enabled = true
		ashlar.normal_texture = load(TEX_ROCK_NORMAL)

	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(0.76, 0.67, 0.55)
	trim.roughness = 0.86
	trim.uv1_triplanar = true
	trim.uv1_scale = Vector3(0.42, 0.42, 0.42)
	if ResourceLoader.exists(TEX_TRIM_ALBEDO):
		trim.albedo_texture = load(TEX_TRIM_ALBEDO)
	if ResourceLoader.exists(TEX_TRIM_NORMAL):
		trim.normal_enabled = true
		trim.normal_texture = load(TEX_TRIM_NORMAL)

	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.24, 0.31, 0.44)
	cloth.roughness = 0.92
	cloth.uv1_triplanar = true
	cloth.uv1_scale = Vector3(1.5, 1.5, 1.5)
	if ResourceLoader.exists(TEX_LINEN_ALBEDO):
		cloth.albedo_texture = load(TEX_LINEN_ALBEDO)

	var make_box := func(sz: Vector3, pos: Vector3, mat: Material, with_col: bool = false) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = sz
		mi.mesh = bm
		mi.position = pos
		mi.material_override = mat
		_overlook_bench.add_child(mi)
		if with_col:
			var sb := StaticBody3D.new()
			sb.collision_layer = 1
			sb.collision_mask = 0
			sb.position = pos
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = sz
			cs.shape = bs
			sb.add_child(cs)
			_overlook_bench.add_child(sb)

	# Exact millimeter match to Sitting_Idle_Loop (pelvis rests on top Y=+0.44..+0.47, boots flush on floor Y=0.0!)
	make_box.call(Vector3(3.4, 0.44, 0.80), Vector3(0.0, 0.22, 0.38), ashlar, true)
	make_box.call(Vector3(3.6, 0.05, 0.86), Vector3(0.0, 0.45, 0.38), trim, false)
	make_box.call(Vector3(2.2, 0.025, 0.68), Vector3(0.0, 0.485, 0.36), cloth, false)
	make_box.call(Vector3(3.2, 0.32, 0.50), Vector3(0.0, 0.16, 0.96), trim, true)

	# Warm brass lantern resting on the eastern stone end of the bench
	_spawn_glb(PATH_PH_LANTERN, "OverlookBenchLantern", Vector3(1.52, 0.48, 0.38), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.15, _overlook_bench)
	_bench_lantern_light = OmniLight3D.new()
	_bench_lantern_light.name = "OverlookBenchLight"
	_bench_lantern_light.position = Vector3(1.52, 1.15, 0.38)
	_bench_lantern_light.light_color = Color(1.0, 0.72, 0.34)
	_bench_lantern_light.light_energy = 1.65
	_bench_lantern_light.omni_range = 8.5
	_bench_lantern_light.shadow_enabled = false
	_overlook_bench.add_child(_bench_lantern_light)

	# Spawn Sera (canon sera_t2_rigged.glb via ValenTownNPC — standing in morning/afternoon, seated solidly in GOLDEN_DUSK!)
	var nm := get_node_or_null("/root/NarrativeManager")
	var is_dusk := nm != null and int(nm.act0_phase) == int(nm.Act0Phase.GOLDEN_DUSK)

	_npc_sera = ValenTownNPC.new()
	_npc_sera.name = "npc_sera"
	_npc_sera.npc_id = &"npc_sera"
	_npc_sera.display_name = "SERA"
	_npc_sera.model_scene_path = PATH_SERA
	_npc_sera.is_trellis_hero = true
	_npc_sera.outfit_tint = Color.WHITE
	_npc_sera.model_scale = 0.94
	_npc_sera.interactable = true

	if is_dusk:
		_npc_sera.role = ValenTownNPC.Role.SITTING
		_npc_sera.position = _overlook_bench.to_global(Vector3(-0.62, 0.0, -0.02))
		_npc_sera.rotation = Vector3(0.0, _overlook_bench.global_rotation.y + deg_to_rad(174.0), 0.0)
		_npc_sera.interact_prompt_text = "[E] Sit with Sera on the Viaduct Overlook (Replay)" if nm.act0_done_sera_sunset_steps else "[E] Sit with Sera on the Viaduct Overlook"
	else:
		_npc_sera.role = ValenTownNPC.Role.IDLE_WATCH
		_npc_sera.position = _overlook_bench.to_global(Vector3(-0.90, 0.0, -1.05))
		_npc_sera.rotation = Vector3(0.0, _overlook_bench.global_rotation.y + deg_to_rad(52.0), 0.0)
		_npc_sera.interact_prompt_text = "[E] Speak with Sera" if (nm != null and nm.act0_done_sera_morning) else "[E] Talk to Sera"

	add_child(_npc_sera)
	if is_dusk:
		_npc_sera.play_pose("Sitting_Idle_Loop", 0.0, 0.90)


func _build_spawn_and_south_gate() -> void:
	_spawn_from_d1 = Marker3D.new()
	_spawn_from_d1.name = "SpawnFromD1"
	_spawn_from_d1.position = Vector3(0.0, 0.12, 28.5)
	_spawn_from_d1.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	add_child(_spawn_from_d1)

	var gate := Act0Shared.create_zone_gate(
		self,
		"GateToDistrict1",
		SOUTH_GATE_POS,
		"[E] Return to District 1 — Poor Quarter Market",
		3.0,
		func() -> void:
			_near_south_gate = true
			if _south_gate_label:
				_south_gate_label.visible = not _cine_playing,
		func() -> void:
			_near_south_gate = false
			if _south_gate_label:
				_south_gate_label.visible = false
	)
	_south_gate_label = gate["label"]


func _handle_d2_interact() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if _near_south_gate and nm != null:
		nm.transition_to_scene(Act0Shared.SCENE_D1_MARKET, "from_d2", player)
		return
	if _npc_sera != null and _npc_sera.is_player_near():
		if nm != null and int(nm.act0_phase) == int(nm.Act0Phase.GOLDEN_DUSK):
			_play_sera_sunset_steps_scene()
		else:
			_interact_with_sera_morning()
		return


func _interact_with_sera_morning() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null or _npc_sera == null:
		return
	_dialogue_busy = true
	if player != null:
		_npc_sera.face_point(player.global_position, true)

	if not nm.act0_done_sera_morning:
		nm.act0_done_sera_morning = true
		nm.act0_sera_sidequest_active = true
		nm.set_flag(&"flag_act0_sera_met", true)
		nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_sera_met")

		var d1: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_PROLOGUE_01, 7.6)
		_npc_sera.speak_vo("", d1)
		if hud != null:
			hud.show_subtitle("SERA", "Running oil flasks for the lower quarter again, Kael? The Upper Houses sit behind stone walls while the Iron Ward plays errand boy.", d1)
		await get_tree().create_timer(d1, true, false, true).timeout
		if not is_inside_tree():
			return

		var dk: float = nm.play_act0_vo_exclusive(Act0Shared.VO_KAEL_SERA_REPLY, 8.0)
		if hud != null:
			hud.show_subtitle("KAEL", "Someone has to keep their lamps lit, Sera. If the Citadel won't spare a single Marrow-core shard, the Ward steps in.", dk)
		await get_tree().create_timer(dk, true, false, true).timeout
		if not is_inside_tree():
			return

		var d2: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_PROLOGUE_02, 10.6)
		_npc_sera.speak_vo("", d2)
		if hud != null:
			hud.show_subtitle("SERA", "Orrik still hasn't taught you Bram's stance, has he? Don't waste it when he does. When the Pale Tithe ships finally drop below the ring, straight iron won't be enough to save Valen.", d2)
		await get_tree().create_timer(d2, true, false, true).timeout
		if not is_inside_tree():
			return

		var d3: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_PROLOGUE_03, 5.8)
		_npc_sera.speak_vo("", d3)
		if hud != null:
			hud.show_subtitle("SERA", "Go on—Orrik's waiting by the chalk ring. Try not to let him knock you onto your back before sunset.", d3)
		await get_tree().create_timer(d3, true, false, true).timeout
		if not is_inside_tree():
			return

		var d4: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SIDEQUEST_ASK, 11.4)
		_npc_sera.speak_vo("", d4)
		if hud != null:
			hud.show_subtitle(
				"SERA",
				"Oh, and if Old Harl finished grinding my brass spyglass lens, grab it — and two cups of Maren's spiced cider. Meet me on these steps at sunset once Orrik's done with you.",
				d4
			)
			if hud.has_method("show_banner"):
				hud.show_banner("SIDE QUEST — SKY-GLASS & WARM CIDER (SERA)", Color(0.88, 0.78, 0.56))
		_npc_sera.set_prompt_text("[E] Speak with Sera")

		if nm.check_act0_morning_duties_complete():
			Act0Shared.apply_time_of_day_environment(self, sun_light, world_env, "afternoon", false, false)
			if hud != null and hud.has_method("show_banner"):
				hud.show_banner("MORNING DUTIES COMPLETE — RETURN TO ORRIK", Color(0.92, 0.84, 0.58))
	else:
		if nm.act0_has_spyglass_lens and nm.act0_has_spiced_cider:
			var dr: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_ITEMS_READY, 8.4)
			_npc_sera.speak_vo("", dr)
			if hud != null:
				hud.show_subtitle("SERA", "You actually found the lens and Maren's cider? Keep them warm — go finish Orrik's trials, then sit with me on these steps at dusk.", dr)
			await get_tree().create_timer(minf(dr, 2.2), true, false, true).timeout
		else:
			var dh: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_IDLE_HINT, 7.5)
			_npc_sera.speak_vo("", dh)
			if hud != null:
				hud.show_subtitle("SERA", "Old Harl's got my brass lens and Maren's pouring spiced cider over by the red awning. Finish up with Orrik — I'll save you a seat at sunset.", dh)
			await get_tree().create_timer(minf(dh, 2.2), true, false, true).timeout

	if is_inside_tree():
		_dialogue_busy = false
		_refresh_d2_ui()


func _play_sera_sunset_steps_scene() -> void:
	## Full 4-shot Golden Dusk heart-to-heart seated solidly on the Viaduct Overlook Bench facing the canyon gorge & Orun!
	var nm := get_node_or_null("/root/NarrativeManager")
	if player == null or _npc_sera == null or _overlook_bench == null or nm == null:
		return

	nm.stop_act0_vo()
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	if player.has_method("set_input_locked"):
		player.call("set_input_locked", true)
	if hud != null and hud.has_method("set_letterbox"):
		hud.call("set_letterbox", true)
	_npc_sera.set_prompt_enabled(false)

	if player.has_method("set_weapon_sheathed"):
		player.call("set_weapon_sheathed", true, false)

	var sera_pos := _overlook_bench.to_global(Vector3(-0.62, 0.0, -0.02))
	var kael_pos := _overlook_bench.to_global(Vector3(0.58, 0.0, -0.02))
	_npc_sera.global_position = sera_pos
	_npc_sera.global_rotation = Vector3(0.0, _overlook_bench.global_rotation.y + deg_to_rad(174.0), 0.0)
	player.global_position = kael_pos
	player.velocity = Vector3.ZERO
	var pvis := player.get_node_or_null("Visuals") as Node3D
	if pvis != null:
		pvis.rotation.y = _overlook_bench.global_rotation.y + deg_to_rad(6.0)
	if player.get("weapon_root") != null:
		player.weapon_root.visible = false
	_npc_sera.play_pose("Sitting_Idle_Loop", 0.12, 0.88)
	if pvis != null and pvis.has_method("play_anim"):
		pvis.call("play_anim", "Sitting_Idle_Loop", 0.12, 0.88, true)

	var brought_gifts := bool(nm.act0_has_spyglass_lens or nm.act0_has_spiced_cider)

	# Shot 1: Wide scenic two-shot behind Kael & Sera looking across the glowing sunset gorge, viaduct, caravel & Orun!
	var cam1_s := _overlook_bench.to_global(Vector3(0.35, 1.65, 3.20))
	var cam1_e := _overlook_bench.to_global(Vector3(-0.05, 1.58, 2.75))
	var look1 := _overlook_bench.to_global(Vector3(-0.20, 1.55, -14.0))
	player.call("start_cinematic_shot", cam1_s, cam1_e, look1, 48.0, 0.25, true)
	_npc_sera.play_pose("Sitting_Talking_Loop", 0.16, 0.88)
	var s1_dur := 0.0
	if brought_gifts:
		s1_dur = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SUNSET_GIFTS, 9.1)
		if hud != null:
			hud.show_subtitle("SERA", "Look at that — Harl's brass lens and Maren's hot cider, both still intact. Maybe Orrik didn't rattle your skull as hard as I hoped.", s1_dur)
	else:
		s1_dur = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SUNSET_SIT, 8.2)
		if hud != null:
			hud.show_subtitle("SERA", "You made it — before the ring dipped. Come on, sit — my legs are still aching from watching the viaduct since noon.", s1_dur)
	await get_tree().create_timer(s1_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 2: Golden-hour side profile on Sera from the inner plaza side
	var cam2_s := _overlook_bench.to_global(Vector3(2.85, 1.25, -0.45))
	var cam2_e := _overlook_bench.to_global(Vector3(2.45, 1.22, -0.75))
	var look2 := sera_pos + Vector3(0.0, 0.95, 0.0)
	player.call("start_cinematic_shot", cam2_s, cam2_e, look2, 42.0, 0.22, true)
	var s2_dur: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SUNSET_SPIRES, 10.7)
	if hud != null:
		hud.show_subtitle("SERA", "Look up at those white spires, Kael. Every lamp down here burns cheap oil while the Upper Houses float on clean Marrow-cores and pretend the canyon doesn't exist.", s2_dur)
	await get_tree().create_timer(s2_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 3: Reverse profile on Kael answering
	var cam3_s := _overlook_bench.to_global(Vector3(-2.10, 1.32, -1.65))
	var cam3_e := _overlook_bench.to_global(Vector3(-1.85, 1.28, -1.45))
	var look3 := kael_pos + Vector3(0.0, 0.95, 0.0)
	player.call("start_cinematic_shot", cam3_s, cam3_e, look3, 42.0, 0.22, true)
	_npc_sera.play_pose("Sitting_Idle_Loop", 0.18, 0.88)
	if pvis != null and pvis.has_method("play_anim"):
		pvis.call("play_anim", "Sitting_Talking_Loop", 0.18, 0.90, true)
	var s3_dur: float = nm.play_act0_vo_exclusive(Act0Shared.VO_KAEL_SUNSET_VOW, 14.8)
	if hud != null:
		hud.show_subtitle("KAEL", "It won't stay like this. Orrik gave me Vanguard today. Once The Ashen Reed's keel-core is topped off, I'm sailing past Orun's rings — to find what happened to my father, and bring back enough Aether-cores to light every terrace down here.", s3_dur)
	await get_tree().create_timer(s3_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 4: Close front-quarter two-shot in warm bench lantern rim light
	var cam4_s := _overlook_bench.to_global(Vector3(0.55, 1.24, -2.35))
	var cam4_e := _overlook_bench.to_global(Vector3(0.15, 1.20, -1.98))
	var look4 := _overlook_bench.to_global(Vector3(0.0, 0.95, 0.0))
	player.call("start_cinematic_shot", cam4_s, cam4_e, look4, 40.0, 0.20, true)
	if pvis != null and pvis.has_method("play_anim"):
		pvis.call("play_anim", "Sitting_Idle_Loop", 0.18, 0.88, true)
	_npc_sera.play_pose("Sitting_Talking_Loop", 0.18, 0.88)
	var s4_dur: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SUNSET_PROMISE, 13.0)
	if hud != null:
		hud.show_subtitle("SERA", "Then don't you dare weigh anchor without me, Kael Vane. One way or another, we're getting Valen out from under the Citadel's shadow. Now go light that watch-beacon before Orrik yells across the whole gorge. ...Same steps tomorrow?", s4_dur)
	await get_tree().create_timer(s4_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	if pvis != null and pvis.has_method("play_anim"):
		pvis.call("play_anim", "Sitting_Talking_Loop", 0.16, 0.90, true)
	var s5_dur: float = nm.play_act0_vo_exclusive(Act0Shared.VO_KAEL_SUNSET_TOMORROW, 2.2)
	if hud != null:
		hud.show_subtitle("KAEL", "Same steps tomorrow, Sera.", s5_dur)
	await get_tree().create_timer(maxf(s5_dur, 2.2), true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	_finish_sera_sunset_steps()


func _finish_sera_sunset_steps() -> void:
	_cine_token += 1
	_cine_playing = false
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.stop_act0_vo()
		nm.act0_done_sera_sunset_steps = true
		nm.set_flag(&"flag_act0_sera_sunset_pact", true)

	if player != null:
		if player.get("weapon_root") != null:
			player.weapon_root.visible = true
		if player.has_method("release_cinematic_camera"):
			player.call("release_cinematic_camera")
		if player.has_method("set_input_locked"):
			player.call("set_input_locked", false)
		if _overlook_bench != null:
			player.global_position = _overlook_bench.to_global(Vector3(0.60, 0.06, -1.85))
		var pvis := player.get_node_or_null("Visuals") as Node3D
		if pvis != null and pvis.has_method("play_anim"):
			pvis.call("play_anim", "Idle_Loop", 0.15, 1.0, true)

	if hud != null:
		if hud.has_method("set_letterbox"):
			hud.call("set_letterbox", false)
		if hud.has_method("show_banner"):
			hud.call("show_banner", "PACT MADE — LIGHT THE PARAPET WATCH-BEACON", Color(0.95, 0.72, 0.36))

	if _npc_sera != null:
		_npc_sera.play_pose("Sitting_Idle_Loop", 0.16, 0.88)
		_npc_sera.set_prompt_enabled(true)
		_npc_sera.set_prompt_text("[E] Sit with Sera on the Viaduct Overlook (Replay)")

	_refresh_d2_ui()


func _refresh_d2_ui() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	Act0Shared.refresh_hud_quest_tracker(hud, nm)
	Act0Shared.refresh_sidequest_tracker(hud, nm)
	_update_d2_waypoints()


func _update_d2_waypoints() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if hud == null or nm == null or not hud.has_method("set_objective_waypoints"):
		return
	var wps: Array = []
	var gold := Color(0.96, 0.84, 0.48)
	var teal := Color(0.72, 0.88, 0.94)
	var orange := Color(1.0, 0.65, 0.30)

	var phase: int = int(nm.act0_phase)
	if phase == int(nm.Act0Phase.MORNING_DUTIES):
		if not nm.act0_done_sera_morning and _npc_sera != null:
			wps.append({"label": "SERA (OVERLOOK)", "pos": _npc_sera.global_position + Vector3(0.0, 2.3, 0.0), "color": gold})
		else:
			var has_main_left: bool = (not nm.act0_done_harl_oil) or (not nm.act0_done_chime)
			var col: Color = gold if has_main_left else teal
			wps.append({"label": "SOUTH GATE -> DISTRICT 1 MARKET", "pos": SOUTH_GATE_POS + Vector3(0.0, 2.5, 0.0), "color": col})
	elif phase == int(nm.Act0Phase.READY_FOR_TRIALS):
		wps.append({"label": "SOUTH GATE -> COURTYARD (ORRIK)", "pos": SOUTH_GATE_POS + Vector3(0.0, 2.5, 0.0), "color": gold})
	elif phase == int(nm.Act0Phase.GOLDEN_DUSK):
		if not nm.act0_done_sera_sunset_steps and _npc_sera != null:
			wps.append({"label": "SERA (SUNSET OVERLOOK)", "pos": _npc_sera.global_position + Vector3(0.0, 2.1, 0.0), "color": gold})
		else:
			wps.append({"label": "SOUTH GATE -> WATCH-BEACON", "pos": SOUTH_GATE_POS + Vector3(0.0, 2.5, 0.0), "color": orange})
	hud.call("set_objective_waypoints", wps)


func _spawn_animated_npc(glb_path: String, node_name: String, pos: Vector3, yaw_deg: float, scl: float, idle_anim: String, parent: Node) -> Node3D:
	if not ResourceLoader.exists(glb_path):
		return null
	var root := Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)

	var vis := Node3D.new()
	vis.name = "Visuals"
	if ResourceLoader.exists(SCRIPT_RIG):
		vis.set_script(load(SCRIPT_RIG))
		vis.set("model_node_path", NodePath("RigModel"))
	root.add_child(vis)

	var packed := load(glb_path) as PackedScene
	if packed:
		var inst := packed.instantiate() as Node3D
		inst.name = "RigModel"
		inst.scale = Vector3.ONE * scl
		vis.add_child(inst)
		if vis.has_method("setup_rig"):
			vis.call("setup_rig")
		if vis.has_method("play_anim"):
			vis.call("play_anim", idle_anim, 0.0, 1.0, true)
	return root


func _tint_character_meshes(root_node: Node, tint: Color) -> void:
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.mesh:
			for s in range(cur.mesh.get_surface_count()):
				var sm: Material = cur.mesh.surface_get_material(s)
				if sm is StandardMaterial3D:
					var dup := sm.duplicate() as StandardMaterial3D
					dup.albedo_color = dup.albedo_color.lerp(tint, 0.45)
					dup.metallic = maxf(dup.metallic, 0.55)
					dup.roughness = clampf(dup.roughness, 0.28, 0.48)
					cur.set_surface_override_material(s, dup)
		for ch in cur.get_children():
			stack.append(ch)


func _add_roadway_dust_decals() -> void:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	for y in range(128):
		for x in range(128):
			var dx := (float(x) - 63.5) / 63.5
			var dy := (float(y) - 63.5) / 63.5
			var d := sqrt(dx * dx + dy * dy)
			var n := rng.randf_range(-0.08, 0.08)
			var alpha := clampf((1.0 - smoothstep(0.25, 0.95, d + n)) * 0.34, 0.0, 1.0)
			img.set_pixel(x, y, Color(0.68, 0.54, 0.38, alpha))
	var tex := ImageTexture.create_from_image(img)

	var root := Node3D.new()
	root.name = "RoadwayDustDecals"
	add_child(root)
	for i in range(12):
		var dec := Decal.new()
		var side := -1.0 if (i % 2 == 0) else 1.0
		dec.position = Vector3(side * rng.randf_range(2.2, 3.2), 0.15, rng.randf_range(-22.0, 14.0))
		dec.size = Vector3(rng.randf_range(2.2, 3.6), 0.8, rng.randf_range(2.6, 4.8))
		dec.texture_albedo = tex
		dec.upper_fade = 0.25
		dec.lower_fade = 0.25
		root.add_child(dec)


func _add_architecture_weathering_decals() -> void:
	# Subtle ancient masonry weathering Decals (vertical rain streaks below crenelations/corbels,
	# dark torch-soot above the Barbican gateway arch, and damp moss/grime along stone bases!)
	var root := Node3D.new()
	root.name = "MasonryWeatheringDecals"
	add_child(root)

	# 1. Procedural vertical rain-streak stain texture (128x128)
	var streak_img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7711
	var col_strengths: PackedFloat32Array = PackedFloat32Array()
	col_strengths.resize(128)
	for x in range(128):
		var edge_x := smoothstep(0.0, 16.0, float(x)) * smoothstep(128.0, 112.0, float(x))
		var band := sin(float(x) * 0.42) * 0.35 + sin(float(x) * 1.15 + 1.4) * 0.25 + rng.randf_range(0.15, 0.48)
		col_strengths[x] = clampf(band * edge_x, 0.0, 1.0)
	for y in range(128):
		var yf := float(y) / 127.0 # 0 = top under crenelation, 1 = faded bottom drip
		var v_fade := smoothstep(0.0, 0.08, yf) * pow(1.0 - yf, 1.45)
		for x in range(128):
			var a := clampf(col_strengths[x] * v_fade * 0.56, 0.0, 0.62)
			streak_img.set_pixel(x, y, Color(0.16, 0.13, 0.09, a))
	var streak_tex := ImageTexture.create_from_image(streak_img)

	# 2. Procedural archway soot & mossy stone base grime texture (128x128)
	var grime_img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var moss_img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var dx := (float(x) - 63.5) / 63.5
			var dy := (float(y) - 63.5) / 63.5
			var d := sqrt(dx * dx + dy * dy)
			var n := sin(float(x) * 0.22) * cos(float(y) * 0.25) * 0.14 + rng.randf_range(-0.08, 0.08)
			var a_g := clampf((1.0 - smoothstep(0.18, 0.96, d + n)) * 0.52, 0.0, 0.58)
			grime_img.set_pixel(x, y, Color(0.14, 0.11, 0.08, a_g))
			var a_m := clampf((1.0 - smoothstep(0.15, 0.94, d + n)) * 0.44, 0.0, 0.50)
			moss_img.set_pixel(x, y, Color(0.19, 0.23, 0.12, a_m))
	var grime_tex := ImageTexture.create_from_image(grime_img)
	var moss_tex := ImageTexture.create_from_image(moss_img)

	# Helper: project a wall decal onto vertical Z-facing masonry (rotate +90° around X so Decal -Y projects into -Z!)
	var add_wall_decal := func(pos: Vector3, sz: Vector3, tex: Texture2D, rot_deg: Vector3 = Vector3(90.0, 0.0, 0.0), mod: Color = Color.WHITE) -> void:
		var d := Decal.new()
		d.position = pos
		d.size = sz
		d.rotation_degrees = rot_deg
		d.texture_albedo = tex
		d.modulate = mod
		d.upper_fade = 0.20
		d.lower_fade = 0.20
		root.add_child(d)

	# Rain streaks weeping beneath Barbican crenelations, corbels, and stringcourses!
	add_wall_decal.call(Vector3(-5.35, 10.6, -23.1), Vector3(4.2, 2.2, 4.4), streak_tex)
	add_wall_decal.call(Vector3(5.35, 10.6, -23.1), Vector3(4.2, 2.2, 4.4), streak_tex)
	add_wall_decal.call(Vector3(0.0, 8.2, -23.8), Vector3(6.2, 2.0, 3.2), streak_tex)
	add_wall_decal.call(Vector3(-11.6, 7.2, -25.1), Vector3(7.6, 2.2, 3.8), streak_tex)
	add_wall_decal.call(Vector3(11.6, 7.2, -25.1), Vector3(7.6, 2.2, 3.8), streak_tex)
	add_wall_decal.call(Vector3(-17.2, 9.2, -24.1), Vector3(4.0, 2.2, 4.2), streak_tex)
	add_wall_decal.call(Vector3(17.2, 9.2, -24.1), Vector3(4.0, 2.2, 4.2), streak_tex)

	# Dark torch-soot & weathered grime around the Barbican archway crown & flanking gate piers!
	add_wall_decal.call(Vector3(0.0, 5.85, -23.85), Vector3(4.8, 2.0, 2.4), grime_tex)
	add_wall_decal.call(Vector3(-2.7, 1.35, -23.85), Vector3(2.4, 2.0, 2.8), grime_tex)
	add_wall_decal.call(Vector3(2.7, 1.35, -23.85), Vector3(2.4, 2.0, 2.8), grime_tex)
	add_wall_decal.call(Vector3(-5.35, 1.25, -23.1), Vector3(4.4, 2.2, 2.6), moss_tex)
	add_wall_decal.call(Vector3(5.35, 1.25, -23.1), Vector3(4.4, 2.2, 2.6), moss_tex)

	# Rain streaks & grime on the Rear South Portal wall!
	add_wall_decal.call(Vector3(0.0, 5.5, 33.4), Vector3(14.0, 2.2, 3.4), streak_tex, Vector3(-90.0, 0.0, 0.0))
	add_wall_decal.call(Vector3(0.0, 4.5, 33.4), Vector3(4.8, 2.0, 2.4), grime_tex, Vector3(-90.0, 0.0, 0.0))

	# Damp moss & weathered grime decals hugging both viaduct parapet bases & lantern plinths!
	for pz in [-20.0, -14.0, -8.0, -2.0, 4.0, 10.0, 15.0]:
		for side in [-1.0, 1.0]:
			var rot_side := Vector3(0.0, 0.0, 90.0 * side)
			add_wall_decal.call(Vector3(side * 3.65, 0.42, pz), Vector3(1.1, 1.4, 3.4), moss_tex if int(absf(pz)) % 4 == 0 else grime_tex, rot_side)


func _build_gorge_mist_and_dust_particles() -> void:
	# Soft warm river-gorge mist ribbon + lightweight sunlit dust motes
	var fv_river := FogVolume.new()
	fv_river.name = "RiverGorgeMist"
	fv_river.position = Vector3(-16.0, -14.0, -78.0)
	fv_river.size = Vector3(145.0, 15.0, 210.0)
	var fm_riv := FogMaterial.new()
	fm_riv.density = 0.014
	fm_riv.albedo = Color(0.84, 0.77, 0.65) # Warm #D6C4A5 canyon haze
	fm_riv.emission = Color(0.22, 0.18, 0.12)
	fm_riv.edge_fade = 0.92
	fv_river.material = fm_riv
	add_child(fv_river)

	var pts := GPUParticles3D.new()
	pts.name = "CanyonDustMotes"
	pts.position = Vector3(0.0, 2.4, -10.0)
	pts.amount = 80
	pts.lifetime = 8.5
	pts.visibility_aabb = AABB(Vector3(-12, -4, -18), Vector3(24, 10, 36))

	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(6.5, 2.8, 16.0)
	pmat.direction = Vector3(1.0, 0.10, 0.15)
	pmat.spread = 22.0
	pmat.initial_velocity_min = 0.35
	pmat.initial_velocity_max = 1.0
	pmat.gravity = Vector3(0.0, -0.03, 0.0)
	pmat.scale_min = 0.022
	pmat.scale_max = 0.055
	pmat.color = Color(1.0, 0.90, 0.68, 0.45)
	pts.process_material = pmat

	var qm := QuadMesh.new()
	qm.size = Vector2(0.06, 0.06)
	var dmat := StandardMaterial3D.new()
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dmat.albedo_color = Color(1.0, 0.92, 0.72, 0.42)
	qm.material = dmat
	pts.draw_pass_1 = qm
	add_child(pts)


func _build_planet_orun() -> void:
	# Colossal pale pearl-ivory ringed Planet Orun perched past the 1.5km mountain ring!
	var orun_root := Node3D.new()
	orun_root.name = "PlanetOrun3D"
	orun_root.position = Vector3(-18.0, 420.0, -1580.0)
	add_child(orun_root)

	var planet := MeshInstance3D.new()
	planet.name = "OrunSphere"
	var sm := SphereMesh.new()
	sm.radius = 230.0; sm.height = 460.0; sm.radial_segments = 48; sm.rings = 24
	planet.mesh = sm
	planet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	planet.rotation_degrees = Vector3(10.0, -18.0, 26.0)

	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D band_tex : source_color;
uniform vec3 sun_dir = vec3(-0.72, 0.60, 0.36);
uniform vec3 sky_tint = vec3(0.76, 0.72, 0.65);

void fragment() {
	vec3 tex_col = texture(band_tex, UV).rgb;
	float lum = dot(tex_col, vec3(0.299, 0.587, 0.114));
	vec3 pearl = mix(vec3(lum) * vec3(1.05, 0.99, 0.89), tex_col, 0.42);
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float ndl = clamp(dot(world_n, normalize(sun_dir)), 0.0, 1.0);
	float lit = smoothstep(0.02, 0.76, ndl);
	vec3 col = mix(sky_tint * 0.92, mix(pearl, sky_tint, 0.25), lit);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.4);
	col = mix(col, sky_tint * 1.08, fres * 0.55);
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

	var rings := MeshInstance3D.new()
	rings.name = "OrunRings"
	var rmesh := PlaneMesh.new()
	rmesh.size = Vector2(1140.0, 1140.0)
	rings.mesh = rmesh
	rings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rings.rotation_degrees = Vector3(24.0, -10.0, -26.0)

	var rmat := StandardMaterial3D.new()
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.disable_fog = true
	rmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rmat.albedo_color = Color(0.96, 0.92, 0.84, 0.64)
	if ResourceLoader.exists(TEX_ORUN_RINGS):
		rmat.albedo_texture = load(TEX_ORUN_RINGS)
	rings.material_override = rmat
	orun_root.add_child(rings)


func _build_distant_sky_caravel() -> void:
	# Pushed 3.5x further back (-355m) & high (+118m) so smooth #D6C4A5 atmospheric fog
	# naturally hazes it into a colossal distant ship gliding across the highland gorge!
	_caravel = _spawn_glb(PATH_CARAVEL, "UpperHouseCaravel", _caravel_base_pos, Vector3(2.0, -34.0, 1.5), Vector3.ONE * 2.95)
	if _caravel == null:
		return

	var sail_mat := StandardMaterial3D.new()
	sail_mat.albedo_color = Color(0.97, 0.94, 0.86)
	sail_mat.roughness = 0.86
	sail_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sail_mat.backlight_enabled = true
	sail_mat.backlight = Color(0.88, 0.80, 0.64)

	var sail_specs := [
		[Vector3(0.0, 7.8, -3.5), Vector2(6.4, 4.6)],
		[Vector3(0.0, 12.2, -3.6), Vector2(4.6, 3.4)],
		[Vector3(0.0, 8.6, 1.8), Vector2(7.4, 5.2)],
		[Vector3(0.0, 13.6, 1.7), Vector2(5.4, 3.8)],
	]
	for idx in range(sail_specs.size()):
		var sp = sail_specs[idx]
		var smi := MeshInstance3D.new()
		smi.name = "BillowSail_%d" % idx
		var pm := PlaneMesh.new()
		pm.size = sp[1]; pm.subdivide_width = 5; pm.subdivide_depth = 5; pm.orientation = PlaneMesh.FACE_Z
		var arr := pm.get_mesh_arrays()
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var sz: Vector2 = sp[1]
		for vi in range(verts.size()):
			var v := verts[vi]
			var ux := v.x / (sz.x * 0.5)
			var uy := v.y / (sz.y * 0.5)
			var belly := maxf(0.0, (1.0 - ux * ux * 0.65) * (1.0 - uy * uy * 0.85))
			verts[vi] = Vector3(v.x, v.y, v.z - belly * 0.95)
		arr[Mesh.ARRAY_VERTEX] = verts
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		smi.mesh = am; smi.material_override = sail_mat; smi.position = sp[0]
		smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_caravel.add_child(smi)


func _build_enclosed_collision() -> void:
	# 100% SEALED playable Jolt StaticBody3D bounds:
	# - Viaduct roadway + Barbican passage + full South Bridgehead Plaza (Z = +34.5 .. -34.5)
	# - Player can NEVER fall off behind spawn, sideways over parapets, or past the far gate!
	var col_body := StaticBody3D.new()
	col_body.name = "ViaductEnclosedCollision"
	col_body.collision_layer = 1
	col_body.collision_mask = 0
	add_child(col_body)

	var add_box := func(pos: Vector3, sz: Vector3, yaw_deg: float = 0.0) -> void:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = sz
		cs.shape = bx
		cs.position = pos
		cs.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
		col_body.add_child(cs)

	# Continuous bridge + Barbican floor (Z = +16 .. -36; collider top at Y=+0.02 matching flagstone median Y=+0.021!)
	add_box.call(Vector3(0.0, -0.48, -10.0), Vector3(8.6, 1.0, 52.0))
	# Continuous South Bridgehead Plaza floor (Z = +16 .. +35.5, X = -9 .. +9; top at Y=+0.02!)
	add_box.call(Vector3(0.0, -0.48, 25.5), Vector3(18.6, 1.0, 20.0))

	# Left & Right bridge parapets (Z = -24 .. +16)
	for side in [-1.0, 1.0]:
		add_box.call(Vector3(side * 3.95, 1.4, -4.0), Vector3(0.95, 2.8, 40.0))
		# Diagonal South Plaza wing walls connecting bridge (X=+-4, Z=+16) to plaza edges (X=+-8.8, Z=+21)
		add_box.call(Vector3(side * 6.4, 1.4, 18.5), Vector3(6.8, 2.8, 1.0), side * 42.0)
		# South Plaza outer side parapet walls (X=+-8.8, Z=+21..+35)
		add_box.call(Vector3(side * 8.8, 1.5, 28.0), Vector3(1.0, 3.0, 15.0))
		# Barbican side gate piers (leaves 4.4m clear arch passage through center!)
		add_box.call(Vector3(side * 9.2, 5.0, -28.5), Vector3(14.0, 10.0, 9.0))

	# Rear District 1 Portal Wall & Iron Gate boundary at Z = +34.0 (NO falling into nothingness behind!)
	add_box.call(Vector3(0.0, 3.5, 34.0), Vector3(19.0, 7.0, 1.4))
	# Far Barbican interior passage stop at Z = -34.2 (prevents walking past tunnel backwall!)
	add_box.call(Vector3(0.0, 3.5, -34.2), Vector3(12.0, 7.0, 1.4))


func _align_player_and_cameras() -> void:
	if player == null:
		return
	var nm := get_node_or_null("/root/NarrativeManager")
	var spawn_id: String = nm.act0_next_spawn_id if nm != null else "default"
	if spawn_id == "from_d1" and _spawn_from_d1 != null:
		Act0Shared.spawn_player_at_marker(player, _spawn_from_d1, nm, 6.0)
	else:
		player.position = Vector3(-1.15, 0.12, 3.8)
		player.rotation_degrees = Vector3.ZERO
		player.velocity = Vector3.ZERO
		if nm != null:
			if player.get("vane_stance_unlocked") != null:
				player.set("vane_stance_unlocked", nm.has_flag(&"flag_vane_stance_learned"))
			if player.has_method("set_weapon_sheathed"):
				player.call("set_weapon_sheathed", bool(nm.act0_weapon_sheathed), false)
			nm.act0_next_spawn_id = "default"
		var pivot := player.get_node_or_null("CameraPivot") as Node3D
		if pivot:
			pivot.global_position = player.global_position + Vector3(0.0, 1.82, 0.0)
			pivot.rotation_degrees = Vector3(11.0, -2.5, 0.0)

	var spring := player.get_node_or_null("CameraPivot/SpringArm3D") as SpringArm3D
	if spring:
		spring.spring_length = 3.60
		spring.position = Vector3(0.42, 0.18, 0.0)
		var pcam := spring.get_node_or_null("Camera3D") as Camera3D
		if pcam:
			pcam.fov = 66.0
			pcam.far = 2600.0

	# Camera 1: Angled LEFT over parapet (verifies river, recessed waterfall, grounded Barbican, 360° mountain horizon)
	if left_cam:
		left_cam.position = Vector3(-2.6, 3.8, 4.0)
		left_cam.look_at(Vector3(-42.0, -4.5, -56.0), Vector3.UP)
		left_cam.fov = 68.0
		left_cam.far = 2600.0

	# Camera 2: Angled RIGHT over parapet (verifies right canyon walls, sunlit rooftop terrace, 360° distant ridges)
	if right_cam:
		right_cam.position = Vector3(2.6, 3.8, 4.0)
		right_cam.look_at(Vector3(46.0, 2.0, -68.0), Vector3.UP)
		right_cam.fov = 68.0
		right_cam.far = 2600.0

	# Camera 3: Looking BEHIND player toward enclosed South Bridgehead Plaza & District 1 portal!
	if rear_cam:
		rear_cam.position = Vector3(0.8, 3.2, 1.5)
		rear_cam.look_at(Vector3(0.0, 3.5, 34.0), Vector3.UP)
		rear_cam.fov = 68.0
		rear_cam.far = 2600.0

	# Camera 4: Dedicated Sera Viaduct Overlook Bench showcase camera (frames bench, Sera, canyon gorge, caravel & Orun!)
	if _overlook_bench != null:
		_sera_cam = Camera3D.new()
		_sera_cam.name = "SeraOverlookCamera"
		_sera_cam.fov = 62.0
		_sera_cam.far = 2600.0
		add_child(_sera_cam)
		_sera_cam.global_position = _overlook_bench.to_global(Vector3(2.15, 1.65, 2.95))
		_sera_cam.look_at(_overlook_bench.to_global(Vector3(-0.65, 1.15, -3.5)), Vector3.UP)
