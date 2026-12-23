extends Node3D

## District 1: Valen Poor Quarter Market Plaza — Multi-Tiered Highland Canyon Marketplace
## Matches concept_art/valen_districts/d1_poor_quarter_market.png & 14_valen_quarter_house.png
## - 15 lightweight modular Blender 5.3 GLBs sharing ONE 2K Poly Haven PBR material library
## - Real Poly Haven 1K PBR props stocking every market stall & draft cart (barrels, crates, wine bottles, ceramic/brass pots, baskets, jugs, lanterns)
## - Recessed plank-and-iron-strap doors & recessed dark reflective timber-mullioned windows
## - Tovin's Open-Air Stone Forge with dark banked charcoal coals, controlled amber fire core, soft radial sparks & dense dark chimney smoke
## - Carved sandstone pedestal plinth with AldricStatueSocket ready for a real sculpted/TRELLIS.2 bronze statue mesh
## - Chunky world-space sandstone flagstone plaza shader with macro dirt/wear variation
## - Heavily folded catenary linen canopies, high-contrast banded Planet Orun with crisp icy rings, canon-clean NPC placement (1 un-tinted Harl)

# --- Modular District 1 Architecture & Props ---
const PATH_PLAZA := "res://assets/models/valen_d1/d1_grand_steps_and_plaza.glb"
const PATH_BRIDGE_ARCH := "res://assets/models/valen_d1/d1_north_bridge_arch.glb"
const PATH_CANYON_BOWL := "res://assets/models/valen_d1/d1_canyon_bowl.glb"
const PATH_FORGE := "res://assets/models/valen_d1/d1_tovin_forge.glb"
# Carved sandstone plinth + TRELLIS.2 sculpted bronze statue mounted flush on AldricStatueSocket!
const PATH_ALDRIC_PLINTH := "res://assets/models/valen_d1/d1_aldric_statue.glb"
const PATH_ALDRIC_STATUE_T2 := "res://assets/models/valen_d1/d1_aldric_statue_t2.glb"

const PATH_H_GABLE := "res://assets/models/valen_d1/d1_house_timber_gable.glb"
const PATH_H_INN := "res://assets/models/valen_d1/d1_house_balcony_inn.glb"
const PATH_H_SHOP := "res://assets/models/valen_d1/d1_house_overhang_shop.glb"
const PATH_H_TERRACE := "res://assets/models/valen_d1/d1_house_terrace_flat.glb"
const PATH_H_TOWER := "res://assets/models/valen_d1/d1_house_tower_corner.glb"

const PATH_STALL_APOTH := "res://assets/models/valen_d1/d1_stall_apothecary.glb"
const PATH_STALL_OIL := "res://assets/models/valen_d1/d1_stall_oil_rigging.glb"
const PATH_STALL_CLOTH := "res://assets/models/valen_d1/d1_stall_cloth_spice.glb"
const PATH_DRAFT_CART := "res://assets/models/valen_d1/d1_draft_cart.glb"
const PATH_CANOPY := "res://assets/models/valen_d1/d1_street_canopy.glb"

# --- Shared District 2 Sculpted Cliffs, 360° Mountain Ring & Highland Foliage ---
const PATH_MOUNTAIN_RING := "res://assets/models/valen_d2/viaduct_mountain_ring_360.glb"
const PATH_CLIFF_WALL := "res://assets/models/valen_d2/cliff_strata_wall_hero.glb"
const PATH_CLIFF_MESA := "res://assets/models/valen_d2/cliff_tiered_mesa_buttress.glb"
const PATH_CLIFF_PEAK := "res://assets/models/valen_d2/cliff_jagged_peak_spire.glb"
const PATH_CLIFF_OVERHANG := "res://assets/models/valen_d2/cliff_overhang_crag.glb"
const PATH_PH_MOUNTAIN := "res://assets/models/valen_d2/cliff_ph_mountainside.glb"
const PATH_PH_ROCKFACE := "res://assets/models/valen_d2/cliff_ph_rockface.glb"

const PATH_CYPRESS := "res://assets/models/valen_d2/highland_cypress_tree.glb"
const PATH_PINE := "res://assets/models/valen_d2/highland_windswept_pine.glb"
const PATH_BUSH := "res://assets/models/valen_d2/highland_cliff_bush.glb"
const PATH_GRASS := "res://assets/models/valen_d2/viaduct_dry_grass_tuft.glb"
const PATH_AQUEDUCT := "res://assets/models/valen_d2/viaduct_ruined_aqueduct.glb"

# --- Real CC0 Poly Haven 1K Market Props ---
const PATH_PH_BARREL := "res://assets/props/valen_ph/wine_barrel_01/wine_barrel_01.gltf"
const PATH_PH_CRATE := "res://assets/props/valen_ph/wooden_crate_01/wooden_crate_01.gltf"
const PATH_PH_CRATE_02 := "res://assets/props/valen_ph/wooden_crate_02/wooden_crate_02.gltf"
const PATH_PH_BASKET := "res://assets/props/valen_ph/wicker_basket_01/wicker_basket_01.gltf"
const PATH_PH_JUG := "res://assets/props/valen_ph/jug_01/jug_01.gltf"
const PATH_PH_VASE := "res://assets/props/valen_ph/antique_ceramic_vase_01/antique_ceramic_vase_01.gltf"
const PATH_PH_LANTERN := "res://assets/props/valen_ph/Lantern_01/Lantern_01.gltf"
const PATH_PH_BOTTLES := "res://assets/props/valen_ph/wine_bottles_01/wine_bottles_01.gltf"
const PATH_PH_CERAMIC_POT := "res://assets/props/valen_ph/ceramic_pot/ceramic_pot.gltf"
const PATH_PH_BRASS_POT := "res://assets/props/valen_ph/brass_pot_01/brass_pot_01.gltf"
const PATH_VALEN_OIL_CRATE := "res://assets/props/valen/valen_oil_crate.glb"
const PATH_VALEN_CHIME := "res://assets/props/valen/valen_memorial_chime.glb"

# --- Canon Valen Character Rigs (Strictly 1 Harl + distinct non-boss clothed merchant rig for Tovin & Maren; ZERO Varn/Orrik/Sera clones!) ---
const PATH_NPC_HARL := "res://assets/characters/harl_t2_rigged.glb"
const PATH_NPC_MERCHANT := "res://assets/characters/protagonist_rigged.glb"
const SCRIPT_RIG := "res://scripts/combat/humanoid_rig_controller.gd"

# --- Shared 2K Poly Haven PBR Textures ---
const TEX_SANDSTONE_DIFF := "res://assets/textures/valen/large_sandstone_blocks_01_diff.jpg"
const TEX_SANDSTONE_NOR := "res://assets/textures/valen/large_sandstone_blocks_01_nor.jpg"
const TEX_SANDSTONE_ROUGH := "res://assets/textures/valen/large_sandstone_blocks_01_rough.jpg"

const TEX_TRIM_DIFF := "res://assets/textures/medieval_blocks_05_diffuse.jpg"
const TEX_TRIM_NOR := "res://assets/textures/medieval_blocks_05_nor_gl.jpg"
const TEX_TRIM_ROUGH := "res://assets/textures/medieval_blocks_05_rough.jpg"

const TEX_PLASTER_DIFF := "res://assets/textures/valen/clay_plaster_diff.jpg"
const TEX_PLASTER_NOR := "res://assets/textures/valen/clay_plaster_nor.jpg"
const TEX_PLASTER_ROUGH := "res://assets/textures/valen/clay_plaster_rough.jpg"

const TEX_ROOF_DIFF := "res://assets/textures/valen/clay_roof_tiles_02_diff.jpg"
const TEX_ROOF_NOR := "res://assets/textures/valen/clay_roof_tiles_02_nor.jpg"
const TEX_ROOF_ROUGH := "res://assets/textures/valen/clay_roof_tiles_02_rough.jpg"

const TEX_WOOD_DIFF := "res://assets/textures/valen/oak_wood_planks_diff.jpg"
const TEX_WOOD_NOR := "res://assets/textures/valen/oak_wood_planks_nor.jpg"
const TEX_WOOD_ROUGH := "res://assets/textures/valen/oak_wood_planks_rough.jpg"

const TEX_COBBLE_DIFF := "res://assets/textures/cobblestone_02_diffuse.jpg"
const TEX_COBBLE_NOR := "res://assets/textures/cobblestone_02_nor_gl.jpg"
const TEX_COBBLE_ROUGH := "res://assets/textures/cobblestone_02_rough.jpg"

const TEX_STEPS_DIFF := "res://assets/textures/valen/red_sandstone_pavement_diff.jpg"
const TEX_STEPS_NOR := "res://assets/textures/valen/red_sandstone_pavement_nor.jpg"
const TEX_STEPS_ROUGH := "res://assets/textures/valen/red_sandstone_pavement_rough.jpg"

const TEX_LINEN_DIFF := "res://assets/textures/valen/rough_linen_diff.jpg"
const TEX_LINEN_NOR := "res://assets/textures/valen/rough_linen_nor.jpg"
const TEX_LINEN_ROUGH := "res://assets/textures/valen/rough_linen_rough.jpg"

const TEX_METAL_DIFF := "res://assets/textures/metal_plate_02_diffuse.jpg"
const TEX_METAL_NOR := "res://assets/textures/metal_plate_02_nor_gl.jpg"
const TEX_METAL_ROUGH := "res://assets/textures/metal_plate_02_rough.jpg"

const TEX_PINE_BOUGH := "res://assets/textures/valen/foliage_pine_bough.png"
const TEX_CYPRESS_FROND := "res://assets/textures/valen/foliage_cypress_frond.png"
const TEX_ORUN_BANDS := "res://assets/textures/orun_planet_bands.png"
const TEX_ORUN_RINGS := "res://assets/textures/orun_rings_alpha.png"

@onready var player: CharacterBody3D = $Player
@onready var hud: Node = $CombatHUD
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var mid_plaza_cam: Camera3D = $MidPlazaCamera
@onready var rear_check_cam: Camera3D = $RearCheckCamera
@onready var sun_light: DirectionalLight3D = $SunLight

var _d1_mats: Dictionary = {}
var _cliff_shader_mat: ShaderMaterial = null
var _ring_shader_mat: ShaderMaterial = null
var _forge_light: OmniLight3D = null
var _monument_lights: Array[OmniLight3D] = []
var _orun_sphere: MeshInstance3D = null
var _time: float = 0.0
var _cam_mode: int = 0 # 0 = hero steps gameplay cam, 1 = mid plaza, 2 = rear check
var _screenshot_path: String = ""
var _screenshot_frames: int = 0

# Connected Act 0 World Flow (Spawns, Gates, NPCs, Inspectables, Lore Overlay)
var _spawn_from_courtyard: Marker3D = null
var _spawn_from_d2: Marker3D = null
var _near_gate: String = ""
var _gate_labels: Dictionary = {}
var _near_inspectable: String = ""
var _inspect_labels: Dictionary = {}
var _npc_harl: ValenTownNPC = null
var _npc_tovin: ValenTownNPC = null
var _npc_maren: ValenTownNPC = null
var _dialogue_busy: bool = false
var _lore_panel_layer: CanvasLayer = null
var _lore_panel_active: bool = false
const CHIME_POS := Vector3(4.6, 0.0, -34.8)
const REAR_GATE_POS := Vector3(0.0, 4.2, 18.8)
const NORTH_GATE_POS := Vector3(0.0, 0.0, -49.0)


func _ready() -> void:
	# Enable TAA so SSIL + SSAO + VolumetricFog temporal denoisers stay silky-clean!
	get_viewport().use_taa = true

	var nm := get_node_or_null("/root/NarrativeManager")
	var cli_spawn := ""
	var cli_tod := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			_screenshot_path = arg.substr("--screenshot=".length())
		elif arg == "--mid-plaza":
			_cam_mode = 1
		elif arg == "--rear-cam":
			_cam_mode = 2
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

	# Align morning grazing sun (~45° elevation from upper-right-northeast) pouring golden shafts into plaza!
	if sun_light:
		sun_light.look_at_from_position(Vector3(0.0, 42.0, 0.0), Vector3(-5.2, 34.4, 4.0), Vector3.UP)

	_build_shared_d1_materials()
	_cliff_shader_mat = _create_stratified_cliff_material(false)
	_ring_shader_mat = _create_stratified_cliff_material(true)

	_build_plaza_bridge_and_forge()
	_build_tiered_valen_houses()
	_build_aldric_plinth_stalls_and_canopies()
	_build_memorial_chime_shrine()
	_build_continuous_360_canyon_and_cliffs()
	_scatter_market_clutter_grass_and_foliage()
	_add_market_weathering_decals()
	_spawn_market_townsfolk()
	_build_planet_orun()
	_build_canyon_dust_motes()
	_build_enclosed_collision()
	_build_spawn_markers_and_gates()
	_align_player_and_cameras()

	if hud != null and player != null:
		hud.bind_player(player)
		Act0Shared.refresh_hud_quest_tracker(hud, nm)
		Act0Shared.refresh_sidequest_tracker(hud, nm)

	var tod_preset: String = nm.act0_time_of_day if nm != null else "morning"
	Act0Shared.apply_time_of_day_environment(self, sun_light, world_env, tod_preset, true, true)
	_sync_monument_lights_for_tod(tod_preset)
	_update_d1_waypoints()

	call_deferred("_apply_camera_mode", _cam_mode)


func _process(delta: float) -> void:
	_time += delta

	if _orun_sphere:
		_orun_sphere.rotate_y(0.0018 * delta)

	if _forge_light:
		_forge_light.light_energy = 2.65 + sin(_time * 7.8) * 0.32 + cos(_time * 13.4) * 0.18

	if _screenshot_path != "":
		_screenshot_frames += 1
		if _screenshot_frames == 26:
			_save_viewport_screenshot(_screenshot_path)
			get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if _lore_panel_active and (event.keycode == KEY_SPACE or event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_E or event.physical_keycode == KEY_X):
		_close_lore_panel()
		return
	if event.keycode == KEY_F2:
		_cam_mode = (_cam_mode + 1) % 3
		_apply_camera_mode(_cam_mode)
		return
	if event.keycode == KEY_F12:
		_save_viewport_screenshot("user://d1_market_capture.png")
		return
	if event.physical_keycode == KEY_E and not _dialogue_busy:
		var nm := get_node_or_null("/root/NarrativeManager")
		if nm != null and nm.is_scene_transitioning():
			return
		_handle_d1_interact()


func _apply_camera_mode(mode: int) -> void:
	_cam_mode = mode
	if mid_plaza_cam:
		mid_plaza_cam.current = (mode == 1)
	if rear_check_cam:
		rear_check_cam.current = (mode == 2)
	if mode == 0 and player:
		var pcam := player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
		if pcam:
			pcam.current = true


func _save_viewport_screenshot(path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img:
		var err := img.save_png(path)
		print("[D1Market] Saved screenshot to %s (err=%d)" % [path, err])


# =========================================================================
# SHARED 2K POLY HAVEN PBR MATERIAL LIBRARY (Zero duplicated GLB textures!)
# =========================================================================
func _make_pbr_mat(diff_path: String, nor_path: String, rough_path: String, tint: Color,
		roughness: float = 0.88, metallic: float = 0.0, nor_scale: float = 1.0,
		double_sided: bool = false, backlight_col: Color = Color(0, 0, 0, 0)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = roughness
	m.metallic = metallic
	if diff_path != "" and ResourceLoader.exists(diff_path):
		m.albedo_texture = load(diff_path)
	if nor_path != "" and ResourceLoader.exists(nor_path):
		m.normal_enabled = true
		m.normal_texture = load(nor_path)
		m.normal_scale = nor_scale
	if rough_path != "" and ResourceLoader.exists(rough_path):
		m.roughness_texture = load(rough_path)
	if double_sided:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if backlight_col.a > 0.01:
		m.backlight_enabled = true
		m.backlight = Color(backlight_col.r, backlight_col.g, backlight_col.b)
	return m


func _build_shared_d1_materials() -> void:
	_d1_mats["D1_Sandstone"] = _make_pbr_mat(TEX_SANDSTONE_DIFF, TEX_SANDSTONE_NOR, TEX_SANDSTONE_ROUGH, Color(0.94, 0.86, 0.74), 0.90, 0.0, 1.25)
	_d1_mats["D1_SandstoneTrim"] = _make_pbr_mat(TEX_TRIM_DIFF, TEX_TRIM_NOR, TEX_TRIM_ROUGH, Color(0.90, 0.81, 0.68), 0.88, 0.0, 1.15)
	_d1_mats["D1_Plaster"] = _make_pbr_mat(TEX_PLASTER_DIFF, TEX_PLASTER_NOR, TEX_PLASTER_ROUGH, Color(0.92, 0.84, 0.72), 0.92, 0.0, 0.95)
	_d1_mats["D1_PlasterWarm"] = _make_pbr_mat(TEX_PLASTER_DIFF, TEX_PLASTER_NOR, TEX_PLASTER_ROUGH, Color(0.84, 0.66, 0.49), 0.92, 0.0, 0.95)
	_d1_mats["D1_RoofTile"] = _make_pbr_mat(TEX_ROOF_DIFF, TEX_ROOF_NOR, TEX_ROOF_ROUGH, Color(0.74, 0.53, 0.39), 0.88, 0.0, 1.35)
	_d1_mats["D1_Timber"] = _make_pbr_mat(TEX_WOOD_DIFF, TEX_WOOD_NOR, TEX_WOOD_ROUGH, Color(0.45, 0.33, 0.23), 0.86, 0.0, 1.15)
	_d1_mats["D1_TimberLight"] = _make_pbr_mat(TEX_WOOD_DIFF, TEX_WOOD_NOR, TEX_WOOD_ROUGH, Color(0.68, 0.55, 0.40), 0.88, 0.0, 1.05)
	_d1_mats["D1_Steps"] = _make_pbr_mat(TEX_STEPS_DIFF, TEX_STEPS_NOR, TEX_STEPS_ROUGH, Color(0.96, 0.87, 0.73), 0.88, 0.0, 1.25)
	_d1_mats["D1_Iron"] = _make_pbr_mat(TEX_METAL_DIFF, TEX_METAL_NOR, TEX_METAL_ROUGH, Color(0.22, 0.21, 0.23), 0.50, 0.84, 0.95)
	_d1_mats["D1_Brass"] = _make_pbr_mat(TEX_METAL_DIFF, TEX_METAL_NOR, TEX_METAL_ROUGH, Color(0.76, 0.58, 0.30), 0.38, 0.85, 0.75)

	# Warm weathered oatmeal/ochre & terracotta linen awnings matching the overhead street canopies!
	_d1_mats["D1_Linen"] = _make_pbr_mat(TEX_LINEN_DIFF, TEX_LINEN_NOR, TEX_LINEN_ROUGH, Color(0.76, 0.63, 0.44), 0.94, 0.0, 1.10, true, Color(0.68, 0.50, 0.26, 1.0))
	_d1_mats["D1_LinenWarm"] = _make_pbr_mat(TEX_LINEN_DIFF, TEX_LINEN_NOR, TEX_LINEN_ROUGH, Color(0.68, 0.41, 0.25), 0.94, 0.0, 1.10, true, Color(0.56, 0.34, 0.18, 1.0))
	_d1_mats["D1_Rope"] = _make_pbr_mat(TEX_LINEN_DIFF, TEX_LINEN_NOR, TEX_LINEN_ROUGH, Color(0.54, 0.43, 0.28), 0.95, 0.0, 1.20)

	# Banked matte dark charcoal chunks for Tovin's Forge hearth
	_d1_mats["D1_Charcoal"] = _make_pbr_mat(TEX_SANDSTONE_DIFF, TEX_SANDSTONE_NOR, TEX_SANDSTONE_ROUGH, Color(0.075, 0.065, 0.060), 0.96, 0.0, 1.45)

	# Recessed dark reflective leaded-glass windows (ZERO neon-orange daytime emission!)
	var m_glass_win := StandardMaterial3D.new()
	m_glass_win.albedo_color = Color(0.045, 0.060, 0.075)
	m_glass_win.roughness = 0.12
	m_glass_win.metallic = 0.14
	m_glass_win.metallic_specular = 0.88
	_d1_mats["D1_GlassWindow"] = m_glass_win
	_d1_mats["D1_DarkWindow"] = m_glass_win
	_d1_mats["D1_WarmWindow"] = m_glass_win

	# Custom Shaders: World-Space Chunky Sandstone Flagstones, Verdigris Bronze, Heavy Folded Canopies, Controlled Ember Core
	_d1_mats["D1_Cobble"] = _create_world_cobble_flagstone_material()
	_d1_mats["D1_Bronze"] = _create_verdigris_bronze_material()
	_d1_mats["D1_CanopyCloth"] = _create_canopy_wind_material()
	_d1_mats["D1_Ember"] = _create_forge_ember_material()


func _create_world_cobble_flagstone_material() -> ShaderMaterial:
	# Chunky 3.5x-4x world-space sandstone flagstones & cobbles with macro dirt/dust wear variation!
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D cobble_diff : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D cobble_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D cobble_rough : filter_linear_mipmap, repeat_enable;
uniform sampler2D flag_diff : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D flag_nor : hint_normal, filter_linear_mipmap, repeat_enable;

varying vec3 v_world_pos;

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
		p = p * 2.05 + vec2(13.7, -8.3);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Chunky irregular sandstone flagstones & cobbles (3.5x-4x larger scale than flat grainy sand!)
	vec2 uv_flag   = v_world_pos.xz * 0.165;
	vec2 uv_cobble = v_world_pos.xz * 0.195 + vec2(0.37, -0.21);

	vec3 c_flag   = texture(flag_diff, uv_flag).rgb;
	vec3 n_flag   = texture(flag_nor, uv_flag).rgb;
	vec3 c_cobble = texture(cobble_diff, uv_cobble).rgb;
	vec3 n_cobble = texture(cobble_nor, uv_cobble).rgb;
	float r_cob   = texture(cobble_rough, uv_cobble).r;

	// Macro world-space dirt drift, wheel-track wear & warm sandstone block patchiness
	float n_macro = fbm(v_world_pos.xz * 0.085 + vec2(4.1, -3.2));
	float n_mid   = fbm(v_world_pos.xz * 0.28 + vec2(-6.4, 2.7));
	float n_dirt  = fbm(v_world_pos.xz * 0.16 + vec2(9.2, 5.1));

	// Mix chunky sandstone flagstone patches with irregular highland cobbles
	float stone_blend = smoothstep(0.32, 0.68, n_macro);
	vec3 stone_col = mix(c_flag * vec3(1.04, 0.94, 0.80), c_cobble * vec3(1.06, 0.93, 0.76), stone_blend * 0.58);
	vec3 stone_nor = normalize(mix(n_flag, n_cobble, stone_blend * 0.58));

	// Subtle per-patch warm ochre / worn grey-sandstone color contrast
	vec3 warm_tint = mix(vec3(0.84, 0.77, 0.68), vec3(1.10, 0.96, 0.78), n_mid);
	stone_col *= warm_tint;

	// Macro dusty earth & swept dirt settling along outer curbs and worn plaza patches
	float curb_dust = smoothstep(5.5, 11.5, abs(v_world_pos.x)) * 0.42;
	float dust_mask = clamp(smoothstep(0.52, 0.84, n_dirt) * 0.45 + curb_dust, 0.0, 0.62);
	vec3 dust_col = vec3(0.56, 0.45, 0.32) * (0.85 + 0.30 * n_mid);

	ALBEDO = mix(stone_col, dust_col, dust_mask);
	NORMAL_MAP = mix(stone_nor, vec3(0.5, 0.5, 1.0), dust_mask * 0.45);
	NORMAL_MAP_DEPTH = 1.65;
	ROUGHNESS = mix(clamp(0.76 + r_cob * 0.22, 0.74, 0.94), 0.96, dust_mask);
	SPECULAR = mix(0.32, 0.14, dust_mask);
	METALLIC = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	if ResourceLoader.exists(TEX_COBBLE_DIFF):
		mat.set_shader_parameter("cobble_diff", load(TEX_COBBLE_DIFF))
	if ResourceLoader.exists(TEX_COBBLE_NOR):
		mat.set_shader_parameter("cobble_nor", load(TEX_COBBLE_NOR))
	if ResourceLoader.exists(TEX_COBBLE_ROUGH):
		mat.set_shader_parameter("cobble_rough", load(TEX_COBBLE_ROUGH))
	if ResourceLoader.exists(TEX_STEPS_DIFF):
		mat.set_shader_parameter("flag_diff", load(TEX_STEPS_DIFF))
	if ResourceLoader.exists(TEX_STEPS_NOR):
		mat.set_shader_parameter("flag_nor", load(TEX_STEPS_NOR))
	return mat


func _create_verdigris_bronze_material() -> ShaderMaterial:
	# Dark antique weathered charcoal-bronze matching d1_aldric_statue_t2.glb (mean RGB [0.183, 0.178, 0.169]) — ZERO blue/cyan tint!
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D metal_nor : hint_normal, filter_linear_mipmap, repeat_enable;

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

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_world_normal);
	float up = clamp(wn.y * 0.5 + 0.5, 0.0, 1.0);
	float n1 = vnoise(v_world_pos.xy * 3.8 + v_world_pos.zy * 2.7);
	float n2 = vnoise(v_world_pos.xz * 9.5 + vec2(4.2, -1.9));

	vec3 dark_bronze = vec3(0.095, 0.088, 0.080);
	vec3 mid_bronze  = vec3(0.175, 0.160, 0.140);
	vec3 worn_edge   = vec3(0.255, 0.228, 0.188);

	vec3 col = mix(dark_bronze, mid_bronze, smoothstep(0.22, 0.78, n1 * 0.65 + up * 0.35));
	col = mix(col, worn_edge, smoothstep(0.55, 0.90, n2 * 0.75 + up * 0.25) * 0.48);

	ALBEDO = col;
	NORMAL_MAP = texture(metal_nor, UV * 1.4).rgb;
	NORMAL_MAP_DEPTH = 0.60;
	METALLIC = 0.64;
	ROUGHNESS = mix(0.46, 0.66, n1);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	if ResourceLoader.exists(TEX_METAL_NOR):
		mat.set_shader_parameter("metal_nor", load(TEX_METAL_NOR))
	return mat


func _create_canopy_wind_material() -> ShaderMaterial:
	# Warmer sun-bleached heavy woven desert linen with crease AO shading & wind flutter!
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform sampler2D linen_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D linen_nor : hint_normal, filter_linear_mipmap, repeat_enable;

varying float v_fold_shade;

void vertex() {
	float pin = sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float wave = sin(TIME * 1.85 + wp.z * 0.42 + UV.x * 4.8) * 0.14 * pin * pin
			   + cos(TIME * 3.1 + UV.y * 5.0 + wp.x * 0.32) * 0.05 * pin;
	VERTEX.y += wave;
	VERTEX.z += wave * 0.22;
	// Pass subtle cloth drapery fold shading from mesh normal & catenary belly
	v_fold_shade = clamp(0.74 + 0.26 * abs(NORMAL.y), 0.65, 1.0);
}

void fragment() {
	vec2 tiled_uv = UV * vec2(6.5, 2.8);
	vec3 col = texture(linen_tex, tiled_uv).rgb;
	vec3 nor = texture(linen_nor, tiled_uv).rgb;
	// Subtle woven stripe + weathered darker hems so canopies feel like heavy sun-baked canvas!
	float stripe = 0.94 + 0.06 * sin(UV.y * 38.0);
	float hem_wear = mix(0.76, 1.0, smoothstep(0.0, 0.11, UV.y) * smoothstep(1.0, 0.89, UV.y));
	float patch_var = 0.92 + 0.14 * sin(UV.x * 11.0 + UV.y * 6.0);
	vec3 bleached_linen = col * vec3(0.95, 0.85, 0.67) * stripe * hem_wear * patch_var * v_fold_shade;
	ALBEDO = bleached_linen;
	NORMAL_MAP = nor;
	NORMAL_MAP_DEPTH = 1.30;
	ROUGHNESS = 0.94;
	METALLIC = 0.0;
	BACKLIGHT = vec3(0.62, 0.48, 0.30);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	if ResourceLoader.exists(TEX_LINEN_DIFF):
		mat.set_shader_parameter("linen_tex", load(TEX_LINEN_DIFF))
	if ResourceLoader.exists(TEX_LINEN_NOR):
		mat.set_shader_parameter("linen_nor", load(TEX_LINEN_NOR))
	return mat


func _create_forge_ember_material() -> ShaderMaterial:
	# Dark banked coals with controlled warm amber-orange inner glow (ZERO white AgX clipping!)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley;

void fragment() {
	float pulse = 0.84 + 0.16 * sin(TIME * 5.8 + UV.x * 7.5) * cos(TIME * 4.1 + UV.y * 8.5);
	float cracks = sin(UV.x * 18.0 + TIME * 0.9) * cos(UV.y * 16.0 - TIME * 0.7) * 0.5 + 0.5;
	float hot_core = smoothstep(0.28, 0.88, cracks) * pulse;
	ALBEDO = vec3(0.045, 0.030, 0.022);
	EMISSION = mix(vec3(0.14, 0.02, 0.0), vec3(1.55, 0.42, 0.05), hot_core);
	ROUGHNESS = 0.92;
	METALLIC = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


func _bind_shared_d1_materials(root_node: Node, double_sided_shadow: bool = false) -> void:
	var fallback: Material = _d1_mats["D1_Sandstone"]
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.mesh:
			var is_canopy := false
			for s in range(cur.mesh.get_surface_count()):
				var sm: Material = cur.mesh.surface_get_material(s)
				var raw_name: String = sm.resource_name if (sm and sm.resource_name != "") else cur.mesh.surface_get_name(s)
				var base_name: String = raw_name.split(".")[0]
				if _d1_mats.has(base_name):
					var mapped: Material = _d1_mats[base_name]
					cur.set_surface_override_material(s, mapped)
					if base_name == "D1_CanopyCloth":
						is_canopy = true
				else:
					push_warning("[D1Market] Unmapped surface material '%s' on %s" % [raw_name, cur.name])
					cur.set_surface_override_material(s, fallback)
			if double_sided_shadow or is_canopy:
				cur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		for ch in cur.get_children():
			stack.append(ch)


func _spawn_d1_glb(res_path: String, node_name: String, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO,
		scl: Vector3 = Vector3.ONE, parent: Node = null, bind_mats: bool = true, double_sided_shadow: bool = false) -> Node3D:
	if not ResourceLoader.exists(res_path):
		push_warning("[D1Market] Missing GLB: " + res_path)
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
	if bind_mats:
		_bind_shared_d1_materials(inst, double_sided_shadow)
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


# =========================================================================
# DETERMINISTIC ANALYTIC CANYON BOWL HEIGHT (1:1 mirror of Blender!)
# =========================================================================
func _smoothstep_f(e0: float, e1: float, x: float) -> float:
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _bowl_height(godot_x: float, godot_z: float) -> float:
	var x := godot_x
	var y := -godot_z
	var axis_x := 6.0 * _smoothstep_f(45.0, 180.0, y)
	var dx := absf(x - axis_x)

	var pass_widen := _smoothstep_f(52.0, 165.0, y) * 24.0
	var wall_start := 15.5 + pass_widen * 0.45
	var wall_climb := (
		_smoothstep_f(wall_start, wall_start + 34.0, dx) * 32.0 +
		_smoothstep_f(wall_start + 30.0, wall_start + 125.0, dx) * 44.0 +
		_smoothstep_f(wall_start + 115.0, wall_start + 340.0, dx) * 58.0
	)

	var n1 := sin(x * 0.029 + y * 0.021) * cos(y * 0.025 - x * 0.015) * 11.5
	var n2 := sin(x * 0.081 - y * 0.063) * cos(x * 0.043 + y * 0.072) * 4.8
	var n3 := sin(x * 0.19 + y * 0.16) * cos(y * 0.22 - x * 0.17) * 1.65
	var strata := sin(wall_climb * 0.45 + sin(y * 0.038) * 1.2) * 2.1

	var ridge_amp := _smoothstep_f(wall_start + 2.0, wall_start + 55.0, dx)
	var h := -0.65 + wall_climb + (strata + n1 + n2 + n3) * ridge_amp

	var rear_w := 1.0 - _smoothstep_f(-95.0, -21.0, y)
	h += rear_w * (32.0 + absf(n1) * 0.9 + n2 * 0.5) * (1.0 - _smoothstep_f(140.0, 320.0, dx))

	var plaza_y := _smoothstep_f(-3.0, 2.0, y) * (1.0 - _smoothstep_f(53.0, 62.0, y))
	var plaza_x := 1.0 - _smoothstep_f(14.5, 22.0, absf(x))
	var pm := plaza_y * plaza_x
	h = h * (1.0 - pm) + (-0.60) * pm

	var step_y := _smoothstep_f(-24.0, -19.0, y) * (1.0 - _smoothstep_f(-1.5, 2.5, y))
	var step_x := 1.0 - _smoothstep_f(14.5, 21.0, absf(x))
	var sm := step_y * step_x
	var step_target := 3.55 * (1.0 - _smoothstep_f(-12.5, 0.5, y)) - 0.55 * _smoothstep_f(-12.5, 0.5, y)
	h = h * (1.0 - sm) + step_target * sm

	var pass_y := _smoothstep_f(55.0, 110.0, y)
	var pass_x := 1.0 - _smoothstep_f(18.0, 62.0, dx)
	var pass_cut := pass_y * pass_x
	h = h * (1.0 - pass_cut * 0.65) + (-4.5 + n2 * 0.4) * (pass_cut * 0.65)
	return h


# =========================================================================
# 1. GRAND STEPS, MAIN PLAZA, NORTH BRIDGE ARCH & TOVIN'S OPEN-AIR FORGE
# =========================================================================
func _build_plaza_bridge_and_forge() -> void:
	var root := Node3D.new()
	root.name = "PlazaAndForge"
	add_child(root)

	_spawn_d1_glb(PATH_PLAZA, "GrandStepsAndMarketPlaza", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, root)
	_spawn_d1_glb(PATH_BRIDGE_ARCH, "NorthBridgeArchToD2", Vector3(0.0, 0.0, -51.0), Vector3.ZERO, Vector3.ONE, root)

	# Tovin's Open-Air Stone Forge on left upper terrace!
	var forge := _spawn_d1_glb(PATH_FORGE, "TovinOpenAirForge", Vector3(-7.45, 4.2, 6.2), Vector3(0.0, -8.0, 0.0), Vector3.ONE, root)
	if forge:
		# Real Poly Haven quench barrel, wooden crates & brass lantern inside Tovin's forge!
		_spawn_d1_glb(PATH_PH_BARREL, "ForgeQuenchBarrel", Vector3(0.95, 0.08, -2.30), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 1.04, forge, false)
		_spawn_d1_glb(PATH_PH_CRATE_02, "ForgeToolCrate", Vector3(1.25, 0.08, 2.38), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 0.92, forge, false)
		_spawn_d1_glb(PATH_PH_LANTERN, "ForgeHangingLantern", Vector3(2.02, 2.15, -1.85), Vector3.ZERO, Vector3.ONE * 1.15, forge, false)

		# Controlled warm amber-orange hearth OmniLight3D (unshadowed, NO white clipping!)
		_forge_light = OmniLight3D.new()
		_forge_light.name = "ForgeHearthFireLight"
		_forge_light.position = Vector3(0.35, 1.48, -0.35)
		_forge_light.light_color = Color(1.0, 0.38, 0.08)
		_forge_light.light_energy = 2.65
		_forge_light.omni_range = 10.5
		_forge_light.omni_attenuation = 1.45
		_forge_light.shadow_enabled = false
		forge.add_child(_forge_light)

		# Darker, denser billowing charcoal chimney smoke rising against the sunlit left canyon cliff!
		var smoke := GPUParticles3D.new()
		smoke.name = "ForgeChimneySmoke"
		smoke.position = Vector3(-1.35, 5.95, -0.35)
		smoke.amount = 68
		smoke.lifetime = 5.2
		smoke.preprocess = 3.0
		smoke.visibility_aabb = AABB(Vector3(-10, -1, -10), Vector3(20, 20, 20))
		var sm_proc := ParticleProcessMaterial.new()
		sm_proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		sm_proc.emission_sphere_radius = 0.34
		sm_proc.direction = Vector3(0.22, 1.0, -0.14)
		sm_proc.spread = 20.0
		sm_proc.initial_velocity_min = 1.5
		sm_proc.initial_velocity_max = 2.4
		sm_proc.gravity = Vector3(0.18, 0.14, 0.0)
		sm_proc.scale_min = 0.85
		sm_proc.scale_max = 2.85
		sm_proc.color = Color(0.08, 0.075, 0.075, 0.82)
		smoke.process_material = sm_proc

		var smoke_tex := _make_radial_soft_texture(Color(0.09, 0.085, 0.082, 0.86), 0.10, 0.96)
		var sq := QuadMesh.new()
		sq.size = Vector2(2.35, 2.35)
		var sm_mat := StandardMaterial3D.new()
		sm_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		sm_mat.albedo_texture = smoke_tex
		sm_mat.albedo_color = Color(0.11, 0.10, 0.10, 0.82)
		sq.material = sm_mat
		smoke.draw_pass_1 = sq
		forge.add_child(smoke)

		# Soft radial circular glow ember sparks drifting out of the hearth (ZERO bare square quads!)
		var embers := GPUParticles3D.new()
		embers.name = "ForgeHearthEmbers"
		embers.position = Vector3(-0.18, 1.42, -0.35)
		embers.amount = 28
		embers.lifetime = 1.85
		embers.preprocess = 1.0
		embers.visibility_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 5, 6))
		var ep := ParticleProcessMaterial.new()
		ep.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		ep.emission_box_extents = Vector3(0.38, 0.18, 0.38)
		ep.direction = Vector3(0.50, 1.0, 0.12)
		ep.spread = 38.0
		ep.initial_velocity_min = 0.55
		ep.initial_velocity_max = 1.35
		ep.gravity = Vector3(0.06, -0.22, 0.0)
		ep.scale_min = 0.45
		ep.scale_max = 1.05
		embers.process_material = ep

		var ember_tex := _make_radial_soft_texture(Color(1.0, 0.58, 0.14, 1.0), 0.0, 0.90)
		var eq := QuadMesh.new()
		eq.size = Vector2(0.09, 0.09)
		var em_mat := StandardMaterial3D.new()
		em_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		em_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		em_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		em_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		em_mat.albedo_texture = ember_tex
		em_mat.albedo_color = Color(1.85, 0.72, 0.14, 0.92)
		eq.material = em_mat
		embers.draw_pass_1 = eq
		forge.add_child(embers)


func _make_radial_soft_texture(base_col: Color, inner_r: float, outer_r: float) -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var dx := (float(x) - 31.5) / 31.5
			var dy := (float(y) - 31.5) / 31.5
			var d := sqrt(dx * dx + dy * dy)
			var a := clampf((1.0 - smoothstep(inner_r, outer_r, d)) * base_col.a, 0.0, 1.0)
			img.set_pixel(x, y, Color(base_col.r, base_col.g, base_col.b, a))
	return ImageTexture.create_from_image(img)


# =========================================================================
# 2. MULTI-TIERED VALEN VILLAGE HOUSES STEPPING UP BOTH CANYON WALLS!
# =========================================================================
func _build_tiered_valen_houses() -> void:
	var root := Node3D.new()
	root.name = "TieredValenHouses"
	add_child(root)

	var placements := [
		# --- FOREGROUND RIGHT STAIR-FRAMING TOWER HOUSE (Recessed plank-and-iron-strap door + balconies!) ---
		[PATH_H_TOWER,   Vector3(7.65, 4.2, 9.4),    -86.0, 1.04],
		[PATH_H_TERRACE, Vector3(11.8, 4.2, 16.5),   -12.0, 1.00],
		[PATH_H_GABLE,   Vector3(-12.8, 4.2, 16.2),   18.0, 0.96],

		# --- LEFT SIDE TIER 1 (Street level Y = 0.0) ---
		[PATH_H_GABLE,   Vector3(-12.6, 0.0, -5.8),   84.0, 1.04],
		[PATH_H_SHOP,    Vector3(-13.1, 0.0, -14.2),  92.0, 1.02],
		[PATH_H_INN,     Vector3(-13.4, 0.0, -23.0),  88.0, 1.00],
		[PATH_H_TERRACE, Vector3(-13.2, 0.0, -32.2),  94.0, 1.05],
		[PATH_H_SHOP,    Vector3(-13.0, 0.0, -40.8),  86.0, 1.00],

		# --- RIGHT SIDE TIER 1 (Street level Y = 0.0) ---
		[PATH_H_SHOP,    Vector3(12.8, 0.0, -5.5),   -88.0, 1.04],
		[PATH_H_INN,     Vector3(13.2, 0.0, -14.8),  -92.0, 1.05],
		[PATH_H_GABLE,   Vector3(13.3, 0.0, -24.2),  -86.0, 1.02],
		[PATH_H_TERRACE, Vector3(13.1, 0.0, -33.2),  -94.0, 1.04],
		[PATH_H_INN,     Vector3(13.0, 0.0, -42.2),  -88.0, 0.98],

		# --- LEFT SIDE TIER 2 (Mid-canyon terrace Y = 3.6) ---
		[PATH_H_GABLE,   Vector3(-16.8, 3.6, -7.2),   72.0, 1.12],
		[PATH_H_TOWER,   Vector3(-19.4, 3.6, -16.8),  88.0, 1.02],
		[PATH_H_TERRACE, Vector3(-19.6, 3.6, -26.5),  94.0, 1.08],
		[PATH_H_INN,     Vector3(-19.2, 3.6, -36.5),  85.0, 1.04],
		[PATH_H_GABLE,   Vector3(-18.6, 3.6, -45.5),  90.0, 1.00],

		# --- RIGHT SIDE TIER 2 (Mid-canyon terrace Y = 3.6) ---
		[PATH_H_INN,     Vector3(18.6, 3.6, -7.8),   -82.0, 1.08],
		[PATH_H_TOWER,   Vector3(19.5, 3.6, -18.2),  -90.0, 1.04],
		[PATH_H_GABLE,   Vector3(19.4, 3.6, -28.0),  -86.0, 1.06],
		[PATH_H_TERRACE, Vector3(19.2, 3.6, -37.8),  -92.0, 1.05],
		[PATH_H_SHOP,    Vector3(18.8, 3.6, -46.2),  -88.0, 1.02],

		# --- TIER 3 UPPER CLIFF OVERLOOK ROW (Y = 8.2) ---
		[PATH_H_TERRACE, Vector3(-25.4, 8.2, -13.5),  82.0, 1.08],
		[PATH_H_GABLE,   Vector3(-25.8, 8.2, -25.0),  92.0, 1.06],
		[PATH_H_TERRACE, Vector3(-25.2, 8.2, -37.0),  86.0, 1.05],
		[PATH_H_GABLE,   Vector3(25.4, 8.2, -12.8),  -84.0, 1.08],
		[PATH_H_TERRACE, Vector3(25.8, 8.2, -24.5),  -92.0, 1.08],
		[PATH_H_TOWER,   Vector3(25.2, 8.2, -36.8),  -86.0, 1.02],
	]

	for i in range(placements.size()):
		var p = placements[i]
		_spawn_d1_glb(p[0], "ValenHouse_%02d" % i, p[1], Vector3(0.0, float(p[2]), 0.0), Vector3.ONE * float(p[3]), root)


# =========================================================================
# 3. ALDRIC CARVED SANDSTONE PLINTH, POLY HAVEN-STOCKED STALLS, CARTS & CANOPIES
# =========================================================================
func _build_aldric_plinth_stalls_and_canopies() -> void:
	var root := Node3D.new()
	root.name = "MarketPlazaHeroProps"
	add_child(root)

	# Carved Sandstone Pedestal Plinth + TRELLIS.2 Sculpted Bronze Statue of Aldric of the First Keel!
	# Carved Sandstone Pedestal Plinth + TRELLIS.2 Sculpted Bronze Statue of Aldric of the First Keel!
	# Centered dead-center on the market avenue (X = 0.0, Z = -18.5, yaw = 0°) aligned with Grand Steps & North Bridge Arch!
	var plinth := _spawn_d1_glb(PATH_ALDRIC_PLINTH, "AldricCarvedPlinth", Vector3(0.0, 0.0, -18.5), Vector3.ZERO, Vector3.ONE * 1.04, root)
	if plinth:
		_restyle_aldric_plinth_monument(plinth)
		var socket := Marker3D.new()
		socket.name = "AldricStatueSocket"
		# Flush top of the bronze mounting cap on the sandstone pedestal (Y = 2.835m local)
		socket.position = Vector3(0.0, 2.835, 0.0)
		plinth.add_child(socket)
		# Offset -0.21m X to compensate for d1_aldric_statue_t2.glb base-plate bbox centroid (+0.208m due to billowing cloak) -> dead-center on podium!
		# Keep bind_mats = false so TRELLIS.2's baked 2K antique bronze PBR maps stay 100% native!
		_spawn_d1_glb(PATH_ALDRIC_STATUE_T2, "AldricBronzeStatue_T2", Vector3(-0.21, 0.0, 0.0), Vector3.ZERO, Vector3.ONE * 0.96, socket, false)

		# Subtle warm unshadowed monument uplights framing Aldric's dark antique bronze silhouette
		for lp in [Vector3(1.55, 2.55, 1.35), Vector3(-1.55, 2.55, -1.35)]:
			var ul := OmniLight3D.new()
			ul.position = lp
			ul.light_color = Color(1.0, 0.78, 0.48)
			ul.light_energy = 1.25
			ul.omni_range = 8.5
			ul.shadow_enabled = false
			plinth.add_child(ul)
			_monument_lights.append(ul)

	# Market Stalls lining both sides of the sunlit cobblestone avenue — populated with REAL Poly Haven PBR props!
	var stalls := [
		# [glb_path, kind, pos, yaw_deg, scale]
		[PATH_STALL_CLOTH, "cloth_spice", Vector3(-7.6, 0.0, -6.8),   78.0, 1.02],
		[PATH_STALL_APOTH, "apothecary",  Vector3(-8.2, 0.0, -14.6),  92.0, 1.02],
		[PATH_STALL_OIL,   "oil_rigging", Vector3(-8.4, 0.0, -23.2),  86.0, 1.04], # Harl's Oil & Rigging Emporium!
		[PATH_STALL_CLOTH, "cloth_spice", Vector3(-8.0, 0.0, -32.0),  94.0, 1.00],
		[PATH_STALL_APOTH, "apothecary",  Vector3(-7.8, 0.0, -40.5),  84.0, 1.00],

		[PATH_STALL_OIL,   "oil_rigging", Vector3(7.4, 0.0, -4.6),   -74.0, 1.02],
		[PATH_STALL_CLOTH, "cloth_spice", Vector3(8.2, 0.0, -12.8),  -92.0, 1.04],
		[PATH_STALL_APOTH, "apothecary",  Vector3(8.4, 0.0, -22.5),  -86.0, 1.02],
		[PATH_STALL_OIL,   "oil_rigging", Vector3(8.2, 0.0, -31.8),  -94.0, 1.02],
		[PATH_STALL_CLOTH, "cloth_spice", Vector3(7.8, 0.0, -40.8),  -84.0, 1.00],
	]
	for i in range(stalls.size()):
		var st = stalls[i]
		var stall_node := _spawn_d1_glb(st[0], "MarketStall_%02d" % i, st[2], Vector3(0.0, float(st[3]), 0.0), Vector3.ONE * float(st[4]), root, true, true)
		if stall_node:
			_populate_stall_with_polyhaven_props(stall_node, st[1], i)

	# Detailed Wooden Merchant Draft Carts loaded with REAL Poly Haven PBR cargo!
	var carts := [
		["DraftCart_PlazaRight", Vector3(4.55, 0.0, -13.2), Vector3(0.0, -38.0, 0.0), 1.05],
		["DraftCart_PlazaLeft",  Vector3(-4.65, 0.0, -27.5), Vector3(0.0, 24.0, 0.0), 1.02],
		["DraftCart_NorthGate",  Vector3(3.40, 0.0, -43.0), Vector3(0.0, -162.0, 0.0), 1.00],
	]
	for ci in range(carts.size()):
		var ct = carts[ci]
		var cart_node := _spawn_d1_glb(PATH_DRAFT_CART, ct[0], ct[1], ct[2], Vector3.ONE * float(ct[3]), root)
		if cart_node:
			_populate_draft_cart_with_polyhaven_props(cart_node, ci)

	# Heavy Folded Overhead Sagging Linen Street Canopies with catenary rope tie-downs!
	var canopies := [
		[Vector3(-4.0, 11.6, 5.4),   Vector3(0.0, 14.0, -11.0), Vector3(1.16, 1.0, 1.15)],
		[Vector3(-0.4, 8.2, -9.8),   Vector3(0.0, -6.0, 3.0),   Vector3(1.40, 1.0, 1.06)],
		[Vector3( 0.5, 8.8, -16.2),  Vector3(0.0, 7.0, -2.5),   Vector3(1.44, 1.0, 1.04)],
		[Vector3(-0.2, 8.4, -25.4),  Vector3(0.0, -5.0, 2.0),   Vector3(1.46, 1.0, 1.10)],
		[Vector3( 0.3, 9.0, -34.6),  Vector3(0.0, 6.0, -2.0),   Vector3(1.44, 1.0, 1.04)],
		[Vector3( 0.0, 9.5, -43.5),  Vector3(0.0, -4.0, 1.5),   Vector3(1.40, 1.0, 1.02)],
	]
	for i in range(canopies.size()):
		var cp = canopies[i]
		_spawn_d1_glb(PATH_CANOPY, "StreetCanopy_%02d" % i, cp[0], cp[1], cp[2], root, true, true)


func _populate_stall_with_polyhaven_props(stall: Node3D, kind: String, idx: int) -> void:
	# Note: Stall front faces +Z in Godot (Blender -Y -> Godot +Z), counter top at Y=0.965, Z=+0.76, rear shelves at Z=-0.90!
	if kind == "apothecary":
		# Stock rear 3-tier shelves with real Poly Haven wine bottles, brass pots, ceramic pots & jugs!
		for sy in [0.98, 1.50, 2.02]:
			_spawn_d1_glb(PATH_PH_BOTTLES, "ShelfBottlesA_%d" % int(sy * 10), Vector3(-1.15, sy, -0.88), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.15, stall, false)
			_spawn_d1_glb(PATH_PH_BOTTLES, "ShelfBottlesB_%d" % int(sy * 10), Vector3( 0.95, sy, -0.88), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.10, stall, false)
		_spawn_d1_glb(PATH_PH_BRASS_POT, "ShelfBrassPot", Vector3(-0.05, 1.50, -0.88), Vector3(0.0, 30.0, 0.0), Vector3.ONE * 1.15, stall, false)
		_spawn_d1_glb(PATH_PH_CERAMIC_POT, "ShelfCeramicPot", Vector3(0.05, 0.98, -0.88), Vector3(0.0, -25.0, 0.0), Vector3.ONE * 0.72, stall, false)
		# Countertop display (Y=0.965, Z=+0.76)
		_spawn_d1_glb(PATH_PH_BOTTLES, "CounterBottles", Vector3(-1.05, 0.965, 0.76), Vector3(0.0, 24.0, 0.0), Vector3.ONE * 1.15, stall, false)
		_spawn_d1_glb(PATH_PH_BRASS_POT, "CounterBrassPot", Vector3(0.25, 0.965, 0.76), Vector3(0.0, 45.0, 0.0), Vector3.ONE * 1.10, stall, false)
		_spawn_d1_glb(PATH_PH_JUG, "CounterJug", Vector3(1.18, 0.965, 0.74), Vector3(0.0, -30.0, 0.0), Vector3.ONE * 1.15, stall, false)
		_spawn_d1_glb(PATH_PH_VASE, "GroundVase", Vector3(1.65, 0.0, 1.38), Vector3(0.0, 20.0, 0.0), Vector3.ONE * 1.25, stall, false)
		_spawn_d1_glb(PATH_PH_BASKET, "GroundBasket", Vector3(-1.55, 0.0, 1.42), Vector3(0.0, 15.0, 0.0), Vector3.ONE * 1.35, stall, false)
		_spawn_d1_glb(PATH_PH_LANTERN, "StallLantern", Vector3(1.52, 2.04, 1.05), Vector3.ZERO, Vector3.ONE * 1.05, stall, false)
	elif kind == "oil_rigging":
		# Real Poly Haven wine barrels, maritime wooden crates, brass lantern & stoneware jugs!
		_spawn_d1_glb(PATH_PH_BARREL, "OilBarrel_L", Vector3(-1.82, 0.0, 1.38), Vector3(0.0, 18.0 * idx, 0.0), Vector3.ONE * 1.02, stall, false)
		_spawn_d1_glb(PATH_PH_BARREL, "OilBarrel_R", Vector3( 1.78, 0.0, 1.32), Vector3(0.0, -24.0 * idx, 0.0), Vector3.ONE * 0.96, stall, false)
		_spawn_d1_glb(PATH_PH_BARREL, "OilBarrel_Back", Vector3(-1.05, 0.0, -0.68), Vector3(0.0, 40.0, 0.0), Vector3.ONE * 1.04, stall, false)
		_spawn_d1_glb(PATH_PH_CRATE_02, "MaritimeCrate_Base", Vector3(0.85, 0.0, -0.62), Vector3(0.0, 12.0, 0.0), Vector3.ONE * 1.05, stall, false)
		_spawn_d1_glb(PATH_PH_CRATE, "MaritimeCrate_Top", Vector3(0.82, 0.48, -0.60), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 0.95, stall, false)
		_spawn_d1_glb(PATH_PH_JUG, "OilJug_A", Vector3(-0.65, 0.965, 0.78), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 1.25, stall, false)
		_spawn_d1_glb(PATH_PH_CERAMIC_POT, "OilPot_B", Vector3(0.62, 0.965, 0.74), Vector3(0.0, -12.0, 0.0), Vector3.ONE * 0.78, stall, false)
		_spawn_d1_glb(PATH_PH_LANTERN, "RiggingLantern", Vector3(1.55, 2.06, 1.08), Vector3.ZERO, Vector3.ONE * 1.12, stall, false)
		if ResourceLoader.exists(PATH_VALEN_OIL_CRATE):
			_spawn_d1_glb(PATH_VALEN_OIL_CRATE, "ValenOilCrate", Vector3(-0.15, 0.0, -0.65), Vector3(0.0, 8.0, 0.0), Vector3.ONE * 0.85, stall, false)
	else: # cloth_spice
		# Real Poly Haven woven wicker baskets, earthenware pots, brass vessels, ceramic vases & crates!
		_spawn_d1_glb(PATH_PH_BASKET, "CounterBasket_L", Vector3(-1.12, 0.965, 0.74), Vector3(0.0, 10.0, 0.0), Vector3.ONE * 1.35, stall, false)
		_spawn_d1_glb(PATH_PH_BASKET, "CounterBasket_C", Vector3(-0.22, 0.965, 0.76), Vector3(0.0, -14.0, 0.0), Vector3.ONE * 1.40, stall, false)
		_spawn_d1_glb(PATH_PH_BRASS_POT, "CounterBrassSpice", Vector3(0.68, 0.965, 0.76), Vector3(0.0, 32.0, 0.0), Vector3.ONE * 1.15, stall, false)
		_spawn_d1_glb(PATH_PH_JUG, "CounterSpiceJug", Vector3(1.38, 0.965, 0.74), Vector3(0.0, -40.0, 0.0), Vector3.ONE * 1.18, stall, false)
		_spawn_d1_glb(PATH_PH_CERAMIC_POT, "GroundSpicePot_L", Vector3(-1.25, 0.0, 1.45), Vector3(0.0, 22.0, 0.0), Vector3.ONE * 0.95, stall, false)
		_spawn_d1_glb(PATH_PH_VASE, "GroundSpiceVase_R", Vector3(1.22, 0.0, 1.42), Vector3(0.0, -28.0, 0.0), Vector3.ONE * 1.30, stall, false)
		_spawn_d1_glb(PATH_PH_BASKET, "GroundSpiceBasket_C", Vector3(0.05, 0.0, 1.52), Vector3(0.0, 8.0, 0.0), Vector3.ONE * 1.45, stall, false)
		_spawn_d1_glb(PATH_PH_CRATE_02, "RearGoodsCrate", Vector3(-0.65, 0.0, -0.58), Vector3(0.0, 6.0, 0.0), Vector3.ONE * 1.0, stall, false)
		_spawn_d1_glb(PATH_PH_LANTERN, "BazaarLantern", Vector3(-1.45, 2.02, 1.04), Vector3.ZERO, Vector3.ONE * 1.05, stall, false)


func _populate_draft_cart_with_polyhaven_props(cart: Node3D, idx: int) -> void:
	# Slatted cart bed floor is at local Y = 0.765, X in [-0.62, +0.62], Z in [-1.05, +1.05]
	_spawn_d1_glb(PATH_PH_BARREL, "CartBarrel", Vector3(-0.22, 0.77, -0.42), Vector3(0.0, 20.0 * idx, 0.0), Vector3.ONE * 0.90, cart, false)
	_spawn_d1_glb(PATH_PH_CRATE_02, "CartCrateLarge", Vector3(0.05, 0.77, 0.45), Vector3(0.0, 82.0, 0.0), Vector3.ONE * 0.88, cart, false)
	_spawn_d1_glb(PATH_PH_CRATE, "CartCrateTop", Vector3(0.08, 1.20, 0.42), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 0.82, cart, false)
	_spawn_d1_glb(PATH_PH_BASKET, "CartBasket", Vector3(0.36, 0.77, -0.35), Vector3(0.0, -18.0, 0.0), Vector3.ONE * 1.25, cart, false)
	_spawn_d1_glb(PATH_PH_CERAMIC_POT, "CartPot", Vector3(0.32, 0.77, -0.82), Vector3(0.0, 35.0, 0.0), Vector3.ONE * 0.76, cart, false)
	_spawn_d1_glb(PATH_PH_JUG, "CartJug", Vector3(-0.34, 0.77, -0.88), Vector3(0.0, -24.0, 0.0), Vector3.ONE * 1.15, cart, false)


# =========================================================================
# 4. CONTINUOUS 360° STRATIFIED SANDSTONE CANYON CLIFFS & DISTANT HORIZON
# =========================================================================
func _create_stratified_cliff_material(is_far_ring: bool) -> ShaderMaterial:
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

	float n_macro = fbm(v_world_pos.xz * 0.020 + vec2(3.1, -2.4));
	float n_detail = fbm(v_world_pos.xz * 0.11);

	float y_warp = v_world_pos.y + n_macro * 3.6;
	float s1 = sin(y_warp * 0.52) * 0.5 + 0.5;
	float s2 = sin(y_warp * 1.55 + n_detail * 1.1) * 0.5 + 0.5;
	float s_dark = smoothstep(0.32, 0.72, sin(y_warp * 0.92 + 1.1) * 0.5 + 0.5);

	vec3 c_terracotta = vec3(0.42, 0.205, 0.118);
	vec3 c_sandstone  = vec3(0.58, 0.365, 0.215);
	vec3 c_pale_band  = vec3(0.68, 0.505, 0.340);
	vec3 c_crevice    = vec3(0.22, 0.125, 0.080);

	vec3 rock_col = mix(c_terracotta, c_sandstone, s1);
	rock_col = mix(rock_col, c_pale_band, smoothstep(0.66, 0.94, s2) * 0.52);
	rock_col = mix(c_crevice, rock_col, 0.60 + 0.40 * s_dark);

	if (!far_ring) {
		vec3 r_tex = triplanar(rock_tex, v_world_pos, wn, 0.085);
		vec3 r_fine = triplanar(rock_tex, v_world_pos, wn, 0.26);
		vec3 r_nor = triplanar(rock_nor, v_world_pos, wn, 0.095);
		vec3 r_nor_fine = triplanar(rock_nor, v_world_pos, wn, 0.28);

		rock_col *= mix(vec3(0.75), r_tex * 1.24, 0.68);
		rock_col *= mix(vec3(0.86), r_fine * 1.16, 0.44);

		float scree_n = fbm(v_world_pos.xz * 0.22 + vec2(2.3, -6.1));
		float patch_n = fbm(v_world_pos.xz * 0.068 + vec2(-8.2, 4.7));
		vec3 gravel_scree = mix(vec3(0.36, 0.25, 0.16), vec3(0.52, 0.39, 0.25), scree_n) * mix(vec3(0.78), r_fine * 1.25, 0.70);
		vec3 turf_olive = vec3(0.175, 0.205, 0.105);
		vec3 turf_gold  = vec3(0.320, 0.268, 0.138);
		vec3 turf_col   = mix(turf_olive, turf_gold, smoothstep(0.22, 0.78, n_macro)) * (0.76 + 0.44 * scree_n);

		float gentle_slope = smoothstep(0.60, 0.88, up);
		float turf_patch = smoothstep(0.34, 0.72, patch_n + (up - 0.72) * 0.55);
		vec3 slope_surface = mix(gravel_scree, turf_col, turf_patch * 0.72);

		ALBEDO = mix(rock_col, slope_surface, gentle_slope);
		NORMAL_MAP = normalize(mix(r_nor, r_nor_fine, gentle_slope * 0.58));
		NORMAL_MAP_DEPTH = mix(1.55, 1.30, gentle_slope);
		ROUGHNESS = 0.89;
		SPECULAR = 0.24;
	} else {
		ALBEDO = mix(rock_col, vec3(0.52, 0.42, 0.31), 0.36);
		ROUGHNESS = 0.94;
		SPECULAR = 0.14;
	}
	METALLIC = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("far_ring", is_far_ring)
	if ResourceLoader.exists(TEX_SANDSTONE_DIFF):
		mat.set_shader_parameter("rock_tex", load(TEX_SANDSTONE_DIFF))
	if ResourceLoader.exists(TEX_SANDSTONE_NOR):
		mat.set_shader_parameter("rock_nor", load(TEX_SANDSTONE_NOR))
	return mat


func _build_continuous_360_canyon_and_cliffs() -> void:
	var root := Node3D.new()
	root.name = "Continuous360CanyonEnclosure"
	add_child(root)

	var bowl := _spawn_d1_glb(PATH_CANYON_BOWL, "D1CanyonBowl", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, root, false)
	if bowl:
		_override_all_meshes(bowl, _cliff_shader_mat, true)

	var ring := _spawn_d1_glb(PATH_MOUNTAIN_RING, "MountainRing360", Vector3(0.0, -8.0, -20.0), Vector3(0.0, 16.0, 0.0), Vector3.ONE, root, false)
	if ring:
		_override_all_meshes(ring, _ring_shader_mat, false)

	var embed := func(path: String, cname: String, pos: Vector3, rot: Vector3, scl: Vector3, shadows: bool = true) -> void:
		var node := _spawn_d1_glb(path, cname, pos, rot, scl, root, false)
		if node:
			_override_all_meshes(node, _cliff_shader_mat, shadows)

	embed.call(PATH_PH_ROCKFACE,   "Cliff_L_ForgeBackWall", Vector3(-22.5, 3.5, 8.2),   Vector3(0.0, 76.0, 0.0),  Vector3(2.8, 3.1, 2.8), true)
	embed.call(PATH_CLIFF_WALL,    "Cliff_L_ForgeCrown",    Vector3(-36.5, 1.5, -5.5),  Vector3(0.0, 18.0, 0.0),  Vector3(1.15, 1.25, 1.10), true)
	embed.call(PATH_CLIFF_MESA,    "Cliff_L_MidMarket",     Vector3(-46.5, 2.0, -28.0), Vector3(0.0, 24.0, 0.0),  Vector3(1.35, 1.30, 1.30), true)
	embed.call(PATH_CLIFF_OVERHANG,"Cliff_L_NorthArch",     Vector3(-39.0, -2.0, -64.0),Vector3(0.0, 12.0, 0.0),  Vector3(1.45, 1.35, 1.35), false)
	embed.call(PATH_CLIFF_WALL,    "Cliff_L_FarNotch",      Vector3(-58.0, -4.0, -125.0),Vector3(0.0, 32.0, 0.0), Vector3(2.15, 1.65, 1.95), false)

	embed.call(PATH_PH_ROCKFACE,   "Cliff_R_ForeBackWall",  Vector3(26.5, 3.0, 8.0),    Vector3(0.0, -82.0, 0.0), Vector3(2.8, 3.0, 2.8), true)
	embed.call(PATH_CLIFF_MESA,    "Cliff_R_MidMarket",     Vector3(44.0, 2.0, -24.0),  Vector3(0.0, -155.0, 0.0),Vector3(1.35, 1.35, 1.30), true)
	embed.call(PATH_CLIFF_WALL,    "Cliff_R_NorthArch",     Vector3(40.0, -2.0, -62.0), Vector3(0.0, -148.0, 0.0),Vector3(1.40, 1.35, 1.35), false)
	embed.call(PATH_CLIFF_OVERHANG,"Cliff_R_FarNotch",      Vector3(64.0, -4.0, -122.0),Vector3(0.0, 150.0, 0.0), Vector3(2.10, 1.65, 1.95), false)

	# Continuation road & distant ruined aqueduct beyond North Bridge Arch toward District 2
	var road_mi := MeshInstance3D.new()
	road_mi.name = "NorthPassRoadToD2"
	var road_box := BoxMesh.new()
	road_box.size = Vector3(14.0, 1.0, 72.0)
	road_mi.mesh = road_box
	road_mi.position = Vector3(0.0, -0.52, -88.0)
	road_mi.material_override = _d1_mats["D1_Cobble"]
	root.add_child(road_mi)
	_spawn_d1_glb(PATH_H_GABLE,   "BeyondArch_HouseL", Vector3(-11.5, 0.0, -64.0), Vector3(0.0, 86.0, 0.0), Vector3.ONE * 1.02, root)
	_spawn_d1_glb(PATH_H_INN,     "BeyondArch_HouseR", Vector3( 11.8, 0.0, -66.0), Vector3(0.0, -88.0, 0.0), Vector3.ONE * 1.04, root)
	_spawn_d1_glb(PATH_H_TERRACE, "BeyondArch_HouseFarL", Vector3(-13.5, 2.2, -78.0), Vector3(0.0, 74.0, 0.0), Vector3.ONE * 1.08, root)
	_spawn_d1_glb(PATH_H_TOWER,   "BeyondArch_HouseFarR", Vector3( 13.5, 2.0, -80.0), Vector3(0.0, -78.0, 0.0), Vector3.ONE * 1.05, root)
	_spawn_d1_glb(PATH_AQUEDUCT,  "DistantD2ViaductSilhouette", Vector3(-8.0, 4.0, -135.0), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 1.35, root, false)

	embed.call(PATH_CLIFF_WALL,    "Cliff_RearCenterCrown", Vector3(0.0, 2.0, 44.0),    Vector3(0.0, 90.0, 0.0),  Vector3(1.85, 1.35, 1.40), false)
	embed.call(PATH_CLIFF_MESA,    "Cliff_RearLeftFlank",   Vector3(-28.0, 0.0, 34.0),  Vector3(0.0, 52.0, 0.0),  Vector3(1.35, 1.25, 1.35), false)
	embed.call(PATH_CLIFF_MESA,    "Cliff_RearRightFlank",  Vector3(28.0, 0.0, 34.0),   Vector3(0.0, -132.0, 0.0),Vector3(1.35, 1.25, 1.35), false)

	embed.call(PATH_CLIFF_PEAK,    "FarPeak_NorthLeft",     Vector3(-92.0, -6.0, -210.0), Vector3(0.0, 22.0, 0.0), Vector3(1.85, 1.30, 1.65), false)
	embed.call(PATH_CLIFF_PEAK,    "FarPeak_NorthRight",    Vector3(106.0, -6.0, -205.0), Vector3(0.0, -28.0, 0.0),Vector3(1.85, 1.35, 1.65), false)
	embed.call(PATH_PH_MOUNTAIN,   "FarMesa_PassMidLeft",   Vector3(-42.0, -8.0, -165.0), Vector3(0.0, 40.0, 0.0), Vector3(3.2, 2.2, 3.2), false)
	embed.call(PATH_PH_MOUNTAIN,   "FarMesa_PassMidRight",  Vector3(56.0, -8.0, -172.0),  Vector3(0.0, -55.0, 0.0),Vector3(3.2, 2.3, 3.2), false)


# =========================================================================
# 5. POLY HAVEN STREET CLUTTER, SEAM GRASS & CLIFF FOLIAGE (Zero box slabs!)
# =========================================================================
func _scatter_market_clutter_grass_and_foliage() -> void:
	var root := Node3D.new()
	root.name = "MarketClutterAndFoliage"
	add_child(root)

	var rng := RandomNumberGenerator.new()
	rng.seed = 14921

	var make_mmi := func(mname: String, mesh: Mesh, transforms: Array[Transform3D], mat_override: Material = null,
			surf0_mat: Material = null, surf1_mat: Material = null, shadows: bool = false) -> void:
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

	# --- A. POLY HAVEN MARKET CLUTTER CLUSTERS along stair foot, curbs & plinth corners ---
	var clutter_spots := [
		Vector3(-5.2, 0.0, -2.4), Vector3(-6.2, 0.0, -10.4), Vector3(-6.4, 0.0, -18.8),
		Vector3(-6.2, 0.0, -27.5), Vector3(-5.8, 0.0, -36.4), Vector3(-5.5, 0.0, -44.8),
		Vector3( 5.0, 0.0, -2.2), Vector3( 6.0, 0.0, -8.8),  Vector3( 6.2, 0.0, -17.5),
		Vector3( 6.0, 0.0, -26.8), Vector3( 5.8, 0.0, -36.2), Vector3( 5.4, 0.0, -45.2),
		Vector3( 4.1, 0.0, -16.8), Vector3(-4.4, 4.2, 3.0),   Vector3( 4.8, 4.2, 4.8),
	]
	var prop_defs := [
		[PATH_PH_BARREL,      0.92, 1.06],
		[PATH_PH_CRATE,       0.88, 1.04],
		[PATH_PH_CRATE_02,    0.85, 0.98],
		[PATH_PH_BASKET,      1.05, 1.32],
		[PATH_PH_CERAMIC_POT, 0.78, 0.96],
		[PATH_PH_JUG,         1.10, 1.35],
		[PATH_PH_VASE,        1.05, 1.28],
	]
	for idx in range(clutter_spots.size()):
		var cpos: Vector3 = clutter_spots[idx]
		for k in range(3):
			var pd = prop_defs[(idx * 3 + k) % prop_defs.size()]
			var off := Vector3(rng.randf_range(-1.05, 1.05), 0.0, rng.randf_range(-1.05, 1.05))
			var sc := rng.randf_range(float(pd[1]), float(pd[2]))
			_spawn_d1_glb(pd[0], "MarketProp_%d_%d" % [idx, k], cpos + off, Vector3(0.0, rng.randf_range(0.0, 360.0), 0.0), Vector3.ONE * sc, root, false)

	# --- B. SWAYING DRY GRASS TUFTS tucked into EVERY sandstone step, parapet & wall seam! ---
	var grass_xfs: Array[Transform3D] = []
	for i in range(96):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var gz := rng.randf_range(0.2, 12.2)
		var stair_y := 4.2 * clampf(gz / 12.0, 0.0, 1.0)
		var gx := side * rng.randf_range(3.35, 4.05)
		var sc := rng.randf_range(0.65, 1.28)
		var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.8, 1.25), sc))
		grass_xfs.append(Transform3D(b, Vector3(gx, stair_y + 0.02, gz)))
	for i in range(44):
		var gx := rng.randf_range(-12.5, -4.4)
		var gz := rng.randf_range(1.6, 12.0)
		if gx > -10.0 and gx < -5.2 and gz > 3.2 and gz < 9.2:
			continue
		var sc := rng.randf_range(0.60, 1.18)
		grass_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * sc), Vector3(gx, 4.22, gz)))
	for i in range(120):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var gz := rng.randf_range(-49.0, 1.0)
		var gx := side * rng.randf_range(9.6, 11.4)
		var sc := rng.randf_range(0.65, 1.32)
		grass_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * sc), Vector3(gx, 0.02, gz)))

	var gsh := Shader.new()
	gsh.code = """
shader_type spatial;
render_mode cull_disabled;

void vertex() {
	float h = clamp(VERTEX.y * 2.4, 0.0, 1.0);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = sin(TIME * 2.4 + wp.z * 0.75 + wp.x * 0.5) * 0.055 * h * h;
	VERTEX.x += sway;
	VERTEX.z += sway * 0.4;
}

void fragment() {
	float h = clamp(UV.y, 0.0, 1.0);
	ALBEDO = mix(vec3(0.22, 0.22, 0.12), vec3(0.42, 0.37, 0.20), h);
	ROUGHNESS = 0.90;
	METALLIC = 0.0;
}
"""
	var gmat := ShaderMaterial.new()
	gmat.shader = gsh
	make_mmi.call("MasonrySeamGrass", _extract_first_mesh(PATH_GRASS), grass_xfs, gmat, null, null, false)

	# --- C. MUTED DUSTY OLIVE-SAGE HIGHLAND SCRUB & CLIFF TREES on upper canyon ledges ---
	var make_leaf_mat := func(tex_path: String, sway_amp: float) -> ShaderMaterial:
		var lsh := Shader.new()
		lsh.code = """
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap;
uniform float sway_amount = 0.08;

void vertex() {
	float h = clamp(VERTEX.y * 0.14, 0.0, 1.0);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(TIME * 1.9 + wp.x * 0.35 + wp.z * 0.35) * sway_amount * h * h;
	VERTEX.x += w;
	VERTEX.z += w * 0.4;
}

void fragment() {
	vec4 c = texture(leaf_tex, UV);
	if (c.a < 0.42) {
		discard;
	}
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

	var bush_mat: ShaderMaterial = make_leaf_mat.call(TEX_PINE_BOUGH, 0.05)
	var cyp_mat: ShaderMaterial = make_leaf_mat.call(TEX_CYPRESS_FROND, 0.09)
	var pine_mat: ShaderMaterial = make_leaf_mat.call(TEX_PINE_BOUGH, 0.10)
	var bark_mat: Material = _d1_mats["D1_Timber"]

	var bush_xfs: Array[Transform3D] = [
		Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 1.15), Vector3(-5.2, 4.3, 2.2)),
		Transform3D(Basis(Vector3.UP, 1.8).scaled(Vector3.ONE * 1.35), Vector3(5.6, 4.3, 4.4)),
		Transform3D(Basis(Vector3.UP, 2.5).scaled(Vector3.ONE * 1.45), Vector3(-13.8, 10.6, 5.2)),
		Transform3D(Basis(Vector3.UP, 0.9).scaled(Vector3.ONE * 1.35), Vector3(-16.2, 13.8, -1.5)),
	]
	var cyp_xfs: Array[Transform3D] = []
	var pine_xfs: Array[Transform3D] = []
	for i in range(180):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var gz := rng.randf_range(-135.0, 52.0)
		var gx := side * rng.randf_range(28.0, 82.0)
		var gy := _bowl_height(gx, gz)
		if gy < 6.0:
			continue
		var sc := rng.randf_range(0.55, 1.15)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * sc), Vector3(gx, gy - 0.5, gz))
		if i % 3 == 0:
			cyp_xfs.append(xf)
		elif i % 3 == 1:
			pine_xfs.append(xf)
		else:
			bush_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * rng.randf_range(1.1, 2.2)), Vector3(gx, gy - 0.25, gz)))

	make_mmi.call("CliffScrubBushes", _extract_first_mesh(PATH_BUSH), bush_xfs, bush_mat, null, null, false)
	make_mmi.call("UpperCliffCypresses", _extract_first_mesh(PATH_CYPRESS), cyp_xfs, null, bark_mat, cyp_mat, true)
	make_mmi.call("UpperCliffPines", _extract_first_mesh(PATH_PINE), pine_xfs, null, bark_mat, pine_mat, true)


# =========================================================================
# 6. WEATHERING, SOOT & DUST DECALS ACROSS STEPS, WALLS & FORGE
# =========================================================================
func _add_market_weathering_decals() -> void:
	var root := Node3D.new()
	root.name = "MarketWeatheringDecals"
	add_child(root)

	var dust_tex := _make_radial_soft_texture(Color(0.68, 0.54, 0.37, 0.36), 0.18, 0.96)
	var soot_tex := _make_radial_soft_texture(Color(0.10, 0.08, 0.07, 0.58), 0.12, 0.95)
	var grime_tex := _make_radial_soft_texture(Color(0.18, 0.15, 0.11, 0.44), 0.15, 0.95)

	var add_dec := func(pos: Vector3, sz: Vector3, tex: Texture2D, rot_deg: Vector3 = Vector3.ZERO) -> void:
		var d := Decal.new()
		d.position = pos
		d.size = sz
		d.rotation_degrees = rot_deg
		d.texture_albedo = tex
		d.upper_fade = 0.25
		d.lower_fade = 0.25
		root.add_child(d)

	add_dec.call(Vector3(-1.4, 3.2, 9.0), Vector3(3.6, 1.4, 4.2), dust_tex)
	add_dec.call(Vector3(1.6, 1.4, 3.8), Vector3(3.8, 1.4, 4.4), dust_tex)
	for gz in [-6.0, -14.0, -24.0, -34.0, -44.0]:
		add_dec.call(Vector3(-4.5, 0.15, gz), Vector3(5.2, 0.9, 5.4), dust_tex)
		add_dec.call(Vector3( 4.5, 0.15, gz - 3.0), Vector3(5.2, 0.9, 5.4), dust_tex)

	add_dec.call(Vector3(-7.0, 4.3, 6.2), Vector3(4.2, 1.2, 4.8), soot_tex)
	add_dec.call(Vector3(-8.5, 5.8, 6.0), Vector3(2.8, 2.2, 3.2), soot_tex, Vector3(0.0, 0.0, -90.0))

	add_dec.call(Vector3(0.0, 0.2, -18.5), Vector3(4.6, 0.9, 4.6), grime_tex)
	add_dec.call(Vector3(0.0, 6.8, -48.3), Vector3(5.6, 2.2, 2.8), grime_tex, Vector3(90.0, 0.0, 0.0))


# =========================================================================
# 7. CANON-CLEAN MARKET NPCs, MEMORIAL CHIME, GATES & ACT 0 INTERACTIONS
# =========================================================================
func _restyle_aldric_plinth_monument(plinth_node: Node) -> void:
	# Dedicated darker weathered carved-monument stone matching Aldric's dark antique charcoal-bronze statue (ZERO blue!)
	var mon_stone := _make_pbr_mat(TEX_SANDSTONE_DIFF, TEX_SANDSTONE_NOR, TEX_SANDSTONE_ROUGH, Color(0.58, 0.52, 0.44), 0.90, 0.0, 1.35)
	var mon_trim := _make_pbr_mat(TEX_TRIM_DIFF, TEX_TRIM_NOR, TEX_TRIM_ROUGH, Color(0.46, 0.41, 0.35), 0.90, 0.0, 1.30)
	var mon_steps := _make_pbr_mat(TEX_STEPS_DIFF, TEX_STEPS_NOR, TEX_STEPS_ROUGH, Color(0.56, 0.50, 0.42), 0.90, 0.0, 1.30)
	var mon_bronze: Material = _d1_mats["D1_Bronze"]

	var stack: Array[Node] = [plinth_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.mesh:
			for s in range(cur.mesh.get_surface_count()):
				var sm: Material = cur.mesh.surface_get_material(s)
				var raw_name: String = sm.resource_name if (sm and sm.resource_name != "") else cur.mesh.surface_get_name(s)
				var base_name: String = raw_name.split(".")[0]
				match base_name:
					"D1_Sandstone":
						cur.set_surface_override_material(s, mon_stone)
					"D1_SandstoneTrim":
						cur.set_surface_override_material(s, mon_trim)
					"D1_Steps":
						cur.set_surface_override_material(s, mon_steps)
					"D1_Bronze":
						cur.set_surface_override_material(s, mon_bronze)
		for ch in cur.get_children():
			stack.append(ch)


func _build_memorial_chime_shrine() -> void:
	var shrine := Node3D.new()
	shrine.name = "QuarterMemorialChimeShrine"
	shrine.position = CHIME_POS
	add_child(shrine)

	# Carved octagonal sandstone dais anchoring the Quarter Memorial Chime cleanly on the plaza flagstones
	var dais := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.45
	cm.bottom_radius = 1.72
	cm.height = 0.24
	cm.radial_segments = 8
	dais.mesh = cm
	dais.position = Vector3(0.0, 0.12, 0.0)
	dais.material_override = _d1_mats["D1_SandstoneTrim"]
	shrine.add_child(dais)

	_spawn_d1_glb(PATH_VALEN_CHIME, "ValenMemorialChime", Vector3(0.0, 0.22, 0.0), Vector3(0.0, -28.0, 0.0), Vector3.ONE, shrine, false)

	var chime_light := OmniLight3D.new()
	chime_light.name = "MemorialChimeLantern"
	chime_light.position = Vector3(-0.35, 1.95, 0.65)
	chime_light.light_color = Color(1.0, 0.78, 0.42)
	chime_light.light_energy = 1.45
	chime_light.omni_range = 7.5
	chime_light.shadow_enabled = false
	shrine.add_child(chime_light)
	_monument_lights.append(chime_light)


func _spawn_market_townsfolk() -> void:
	var root := Node3D.new()
	root.name = "MarketTownsfolk"
	add_child(root)

	var nm := get_node_or_null("/root/NarrativeManager")

	# 1. Old Harl at his Oil & Rigging Emporium (un-tinted canon rig; strictly 1 Harl!)
	var harl_prompt := "[E] Deliver Lamp Oil to Old Harl"
	if nm != null:
		if nm.act0_done_harl_oil:
			if nm.act0_sera_sidequest_active and not nm.act0_has_spyglass_lens:
				harl_prompt = "[E] Ask Old Harl for Sera's Brass Spyglass Lens"
			else:
				harl_prompt = "[E] Speak with Old Harl"
	_npc_harl = _spawn_valen_npc(
		root, &"npc_harl", "OLD HARL", PATH_NPC_HARL,
		Vector3(-6.15, 0.0, -23.2), 88.0, Color.WHITE, 1.0, harl_prompt
	)

	# 2. Blacksmith Tovin at Tovin's Open-Air Stone Forge (distinct non-boss clothed rig!)
	var tovin_prompt := "[E] Hone Blade at Tovin's Smithy"
	if nm != null and nm.act0_smithy_honed:
		tovin_prompt = "[E] Speak with Blacksmith Tovin"
	_npc_tovin = _spawn_valen_npc(
		root, &"npc_tovin", "TOVIN — IRONSMITH", PATH_NPC_MERCHANT,
		Vector3(-5.85, 4.2, 5.85), 82.0, Color(0.72, 0.68, 0.65), 1.04, tovin_prompt
	)

	# 3. Provisioner Maren at her Apothecary / Spice & Cider stall (distinct non-boss clothed rig!)
	var maren_prompt := "[E] Visit Maren's Spice & Cider Stall"
	if nm != null and nm.act0_has_spiced_cider:
		maren_prompt = "[E] Speak with Provisioner Maren"
	_npc_maren = _spawn_valen_npc(
		root, &"npc_maren", "MAREN — PROVISIONER", PATH_NPC_MERCHANT,
		Vector3(-6.25, 0.0, -14.6), 92.0, Color(1.06, 0.84, 0.72), 0.92, maren_prompt
	)


func _spawn_valen_npc(
	parent: Node3D,
	nid: StringName,
	dname: String,
	mpath: String,
	pos: Vector3,
	yaw_deg: float,
	tint: Color,
	scl: float,
	prompt: String
) -> ValenTownNPC:
	var npc := ValenTownNPC.new()
	npc.name = String(nid)
	npc.npc_id = nid
	npc.display_name = dname
	npc.role = ValenTownNPC.Role.STALL_KEEPER
	npc.model_scene_path = mpath
	npc.is_trellis_hero = true
	npc.position = pos
	npc.rotation_degrees.y = yaw_deg
	npc.outfit_tint = tint
	npc.model_scale = scl
	npc.interactable = true
	npc.interact_prompt_text = prompt
	parent.add_child(npc)
	return npc


func _build_spawn_markers_and_gates() -> void:
	_spawn_from_courtyard = Marker3D.new()
	_spawn_from_courtyard.name = "SpawnFromCourtyard"
	_spawn_from_courtyard.position = Vector3(-0.75, 4.21, 11.55)
	_spawn_from_courtyard.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	add_child(_spawn_from_courtyard)

	_spawn_from_d2 = Marker3D.new()
	_spawn_from_d2.name = "SpawnFromD2"
	_spawn_from_d2.position = Vector3(0.0, 0.08, -46.5)
	_spawn_from_d2.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	add_child(_spawn_from_d2)

	var rear_gate := Act0Shared.create_zone_gate(
		self,
		"GateToCourtyard",
		REAR_GATE_POS,
		"[E] Ascend to Iron Ward Courtyard & Sky-Pier",
		2.8,
		func() -> void:
			_near_gate = "courtyard"
			var lbl: Label3D = _gate_labels.get("courtyard")
			if lbl:
				lbl.visible = not _lore_panel_active,
		func() -> void:
			if _near_gate == "courtyard":
				_near_gate = ""
			var lbl: Label3D = _gate_labels.get("courtyard")
			if lbl:
				lbl.visible = false
	)
	_gate_labels["courtyard"] = rear_gate["label"]

	var north_gate := Act0Shared.create_zone_gate(
		self,
		"GateToDistrict2",
		NORTH_GATE_POS,
		"[E] Cross to District 2 — Viaduct Overlook",
		3.0,
		func() -> void:
			_near_gate = "d2"
			var lbl: Label3D = _gate_labels.get("d2")
			if lbl:
				lbl.visible = not _lore_panel_active,
		func() -> void:
			if _near_gate == "d2":
				_near_gate = ""
			var lbl: Label3D = _gate_labels.get("d2")
			if lbl:
				lbl.visible = false
	)
	_gate_labels["d2"] = north_gate["label"]

	_inspect_labels["hero_statue"] = Act0Shared.create_inspect_point(
		self,
		"hero_statue",
		Vector3(0.0, 0.0, -18.5),
		"[E] Inspect Monument — Aldric of the First Keel",
		3.8,
		2.65,
		func() -> void:
			_near_inspectable = "hero_statue"
			var lbl: Label3D = _inspect_labels.get("hero_statue")
			if lbl:
				lbl.visible = not _lore_panel_active,
		func() -> void:
			if _near_inspectable == "hero_statue":
				_near_inspectable = ""
			var lbl: Label3D = _inspect_labels.get("hero_statue")
			if lbl:
				lbl.visible = false
	)

	var nm := get_node_or_null("/root/NarrativeManager")
	var chime_prompt := "[E] Ring Quarter Memorial Chime (Honored)" if (nm != null and nm.act0_done_chime) else "[E] Ring Quarter Memorial Chime"
	_inspect_labels["memorial_chime"] = Act0Shared.create_inspect_point(
		self,
		"memorial_chime",
		CHIME_POS,
		chime_prompt,
		3.1,
		2.35,
		func() -> void:
			_near_inspectable = "memorial_chime"
			var lbl: Label3D = _inspect_labels.get("memorial_chime")
			if lbl:
				lbl.visible = not _lore_panel_active,
		func() -> void:
			if _near_inspectable == "memorial_chime":
				_near_inspectable = ""
			var lbl: Label3D = _inspect_labels.get("memorial_chime")
			if lbl:
				lbl.visible = false
	)


func _handle_d1_interact() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if _near_gate == "courtyard" and nm != null:
		nm.transition_to_scene(Act0Shared.SCENE_COURTYARD, "from_d1", player)
		return
	if _near_gate == "d2" and nm != null:
		nm.transition_to_scene(Act0Shared.SCENE_D2_VIADUCT, "from_d1", player)
		return
	if _near_inspectable == "hero_statue":
		_open_aldric_lore_panel()
		return
	if _near_inspectable == "memorial_chime":
		_ring_memorial_chime()
		return
	if _npc_harl != null and _npc_harl.is_player_near():
		_interact_with_harl()
		return
	if _npc_maren != null and _npc_maren.is_player_near():
		_interact_with_maren()
		return
	if _npc_tovin != null and _npc_tovin.is_player_near():
		_interact_with_tovin()
		return


func _open_aldric_lore_panel() -> void:
	_close_lore_panel()
	_lore_panel_active = true
	_lore_panel_layer = Act0Shared.open_monument_lore_panel(self, player)


func _close_lore_panel() -> void:
	_lore_panel_active = false
	if _lore_panel_layer != null and is_instance_valid(_lore_panel_layer):
		_lore_panel_layer.queue_free()
		_lore_panel_layer = null
	if player != null and player.has_method("set_input_locked"):
		player.call("set_input_locked", false)


func _ring_memorial_chime() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	_dialogue_busy = true
	CombatVFX.play_sfx_2d(self, Act0Shared.SFX_CHIME_RING, -3.5, 0.86, 0.92)
	if nm != null and not nm.act0_done_chime:
		nm.act0_done_chime = true
		nm.set_flag(&"flag_act0_chime_rung", true)
		nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_chime_rung")
		var dur: float = nm.play_act0_vo_exclusive(Act0Shared.VO_KAEL_PROLOGUE_01, 5.8)
		if hud != null:
			hud.show_subtitle("KAEL", "Bram Vane. First Ward. Still waiting for the ship that never came home.", dur)
		var lbl: Label3D = _inspect_labels.get("memorial_chime")
		if lbl:
			lbl.text = "[E] Ring Quarter Memorial Chime (Honored)"
		_on_d1_duty_progressed()
		await get_tree().create_timer(minf(dur, 4.5), true, false, true).timeout
	else:
		if hud != null:
			hud.show_subtitle("MEMORIAL CHIME", "Tarnished bronze tubes ring softly in the canyon breeze, inscribed with the names of fallen Iron Ward sailors.", 4.2)
		await get_tree().create_timer(1.4, true, false, true).timeout
	if is_inside_tree():
		_dialogue_busy = false


func _interact_with_harl() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null or _npc_harl == null:
		return
	_dialogue_busy = true
	if player != null:
		_npc_harl.face_point(player.global_position, true)

	if not nm.act0_done_harl_oil:
		nm.act0_done_harl_oil = true
		nm.set_flag(&"flag_act0_harl_oil", true)
		nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_harl_oil")
		var d1: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_PROLOGUE_01, 11.5)
		_npc_harl.speak_vo("", d1)
		if hud != null:
			hud.show_subtitle("OLD HARL", "Ah, Bram's boy—always on time with the lamp oil. The Upper Citadel forgot we exist down here, but the Iron Ward never did.", d1)
		await get_tree().create_timer(d1, true, false, true).timeout
		if not is_inside_tree():
			return
		var d2: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_PROLOGUE_02, 11.5)
		_npc_harl.speak_vo("", d2)
		if hud != null:
			hud.show_subtitle("OLD HARL", "Your father built half these windmills with his own hands before the war took him. Ring the quarter chime before you head back up—keeps the old names from fading.", d2)
		await get_tree().create_timer(d2, true, false, true).timeout
		if not is_inside_tree():
			return
		if nm.act0_sera_sidequest_active and not nm.act0_has_spyglass_lens:
			_npc_harl.set_prompt_text("[E] Ask Old Harl for Sera's Brass Spyglass Lens")
		else:
			_npc_harl.set_prompt_text("[E] Speak with Old Harl")
		_on_d1_duty_progressed()
	elif nm.act0_sera_sidequest_active and not nm.act0_has_spyglass_lens:
		nm.act0_has_spyglass_lens = true
		var dl: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_LENS, 11.8)
		_npc_harl.speak_vo("", dl)
		CombatVFX.play_sfx_2d(self, Act0Shared.SFX_CHIME_RING, -6.0, 1.35, 1.45)
		if hud != null:
			hud.show_subtitle("OLD HARL", "Sera sent you for the brass spyglass lens? Ha—I ground the rim smooth this morning. Take it up to her. Girl's got eyes bigger than this canyon.", dl)
			if hud.has_method("show_banner"):
				hud.show_banner("RECEIVED — POLISHED BRASS SPYGLASS LENS", Color(0.92, 0.82, 0.54))
		_npc_harl.set_prompt_text("[E] Speak with Old Harl")
		_refresh_d1_ui()
		await get_tree().create_timer(minf(dl, 3.0), true, false, true).timeout
	else:
		var di: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_IDLE, 7.6)
		_npc_harl.speak_vo("", di)
		if hud != null:
			hud.show_subtitle("OLD HARL", "Lamps are burning steady tonight thanks to you, Kael. Don't keep Orrik waiting in that chalk ring.", di)
		await get_tree().create_timer(minf(di, 2.2), true, false, true).timeout

	if is_inside_tree():
		_dialogue_busy = false
		_refresh_d1_ui()


func _interact_with_maren() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null or _npc_maren == null:
		return
	_dialogue_busy = true
	if player != null:
		_npc_maren.face_point(player.global_position, true)

	if not nm.act0_has_spiced_cider:
		nm.act0_has_spiced_cider = true
		var dm: float = nm.play_act0_vo_exclusive(Act0Shared.VO_MAREN_CIDER, 7.6)
		_npc_maren.speak_vo("", dm)
		if hud != null:
			hud.show_subtitle("MAREN — PROVISIONER", "Two stoneware cups of hot ginger cider on the house, Kael. Tell Sera she owes me a story next time she climbs back from the viaduct.", dm)
			if hud.has_method("show_banner"):
				hud.show_banner("RECEIVED — WARM HIGHLAND SPICED CIDER (×2)", Color(0.95, 0.74, 0.42))
		if player != null and player.has_node("HealthComponent"):
			var hc := player.get_node("HealthComponent")
			if hc.has_method("heal"):
				hc.call("heal", 40.0)
		_npc_maren.set_prompt_text("[E] Speak with Provisioner Maren")
		_refresh_d1_ui()
		await get_tree().create_timer(minf(dm, 2.2), true, false, true).timeout
	else:
		var dmi: float = nm.play_act0_vo_exclusive(Act0Shared.VO_MAREN_IDLE, 5.9)
		_npc_maren.speak_vo("", dmi)
		if hud != null:
			hud.show_subtitle("MAREN — PROVISIONER", "Fresh flatbread and saffron salt from the lower terraces. Just keep those cider cups warm till dusk, lad.", dmi)
		await get_tree().create_timer(minf(dmi, 2.0), true, false, true).timeout

	if is_inside_tree():
		_dialogue_busy = false
		_refresh_d1_ui()


func _interact_with_tovin() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null or _npc_tovin == null:
		return
	_dialogue_busy = true
	if player != null:
		_npc_tovin.face_point(player.global_position, true)
	CombatVFX.play_sfx_2d(self, Act0Shared.SFX_SMITHY_CLANG, -4.0, 1.05, 1.15)
	CombatVFX.spawn_deflect_sparks(self, _npc_tovin.global_position + Vector3(0.0, 1.05, 0.35))

	if not nm.act0_smithy_honed:
		nm.act0_smithy_honed = true
		var dt: float = nm.play_act0_vo_exclusive(Act0Shared.VO_TOVIN_HONE, 10.3)
		_npc_tovin.speak_vo("", dt)
		if hud != null:
			hud.show_subtitle("TOVIN — IRONSMITH", "There. Drew a clean whetstone edge down your Null-Iron fuller. Upper Houses laugh at heavy steel till a Marrow-grafted giant comes knocking.", dt)
			if hud.has_method("show_banner"):
				hud.show_banner("BLADE HONED — NULL-IRON EDGE KEEN", Color(0.86, 0.88, 0.92))
		_npc_tovin.set_prompt_text("[E] Speak with Blacksmith Tovin")
		await get_tree().create_timer(minf(dt, 2.4), true, false, true).timeout
	else:
		var dti: float = nm.play_act0_vo_exclusive(Act0Shared.VO_TOVIN_IDLE, 4.3)
		_npc_tovin.speak_vo("", dti)
		if hud != null:
			hud.show_subtitle("TOVIN — IRONSMITH", "Edge is singing true, Kael. Don't let Orrik chip it in the chalk ring.", dti)
		await get_tree().create_timer(minf(dti, 2.0), true, false, true).timeout

	if is_inside_tree():
		_dialogue_busy = false


func _on_d1_duty_progressed() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null and nm.check_act0_morning_duties_complete():
		Act0Shared.apply_time_of_day_environment(self, sun_light, world_env, "afternoon", true, false)
		_sync_monument_lights_for_tod("afternoon")
		if hud != null and hud.has_method("show_banner"):
			hud.show_banner("MORNING DUTIES COMPLETE — RETURN TO ORRIK", Color(0.92, 0.84, 0.58))
	_refresh_d1_ui()


func _refresh_d1_ui() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	Act0Shared.refresh_hud_quest_tracker(hud, nm)
	Act0Shared.refresh_sidequest_tracker(hud, nm)
	_update_d1_waypoints()


func _sync_monument_lights_for_tod(preset: String) -> void:
	var energy := 1.25
	if preset == "afternoon":
		energy = 1.65
	elif preset == "sunset":
		energy = 2.60
	for ml in _monument_lights:
		if is_instance_valid(ml):
			ml.light_energy = energy


func _update_d1_waypoints() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if hud == null or nm == null or not hud.has_method("set_objective_waypoints"):
		return
	var wps: Array = []
	var gold := Color(0.96, 0.84, 0.48)
	var teal := Color(0.72, 0.88, 0.94)
	var orange := Color(1.0, 0.65, 0.30)

	var phase: int = int(nm.act0_phase)
	if phase == int(nm.Act0Phase.MORNING_DUTIES):
		if not nm.act0_done_harl_oil and _npc_harl != null:
			wps.append({"label": "OLD HARL (OIL)", "pos": _npc_harl.global_position + Vector3(0.0, 2.3, 0.0), "color": gold})
		if not nm.act0_done_chime:
			wps.append({"label": "MEMORIAL CHIME", "pos": CHIME_POS + Vector3(0.0, 2.8, 0.0), "color": gold})
		if not nm.act0_done_sera_morning:
			wps.append({"label": "NORTH ARCH -> SERA (D2)", "pos": NORTH_GATE_POS + Vector3(0.0, 2.8, 0.0), "color": gold})
		if nm.act0_sera_sidequest_active and not nm.act0_has_spyglass_lens and _npc_harl != null:
			wps.append({"label": "HARL (SPYGLASS LENS)", "pos": _npc_harl.global_position + Vector3(0.0, 2.3, 0.0), "color": teal})
		if nm.act0_sera_sidequest_active and not nm.act0_has_spiced_cider and _npc_maren != null:
			wps.append({"label": "MAREN (SPICED CIDER)", "pos": _npc_maren.global_position + Vector3(0.0, 2.3, 0.0), "color": teal})
	elif phase == int(nm.Act0Phase.READY_FOR_TRIALS):
		if nm.act0_sera_sidequest_active and not nm.act0_has_spyglass_lens and _npc_harl != null:
			wps.append({"label": "HARL (SPYGLASS LENS)", "pos": _npc_harl.global_position + Vector3(0.0, 2.3, 0.0), "color": teal})
		if nm.act0_sera_sidequest_active and not nm.act0_has_spiced_cider and _npc_maren != null:
			wps.append({"label": "MAREN (SPICED CIDER)", "pos": _npc_maren.global_position + Vector3(0.0, 2.3, 0.0), "color": teal})
		wps.append({"label": "REAR GATE -> ORRIK (COURTYARD)", "pos": REAR_GATE_POS + Vector3(0.0, 2.6, 0.0), "color": gold})
	elif phase == int(nm.Act0Phase.GOLDEN_DUSK):
		if not nm.act0_done_sera_sunset_steps:
			wps.append({"label": "NORTH ARCH -> SERA (SUNSET)", "pos": NORTH_GATE_POS + Vector3(0.0, 2.8, 0.0), "color": gold})
		else:
			wps.append({"label": "REAR GATE -> WATCH-BEACON", "pos": REAR_GATE_POS + Vector3(0.0, 2.6, 0.0), "color": orange})
	hud.call("set_objective_waypoints", wps)


# =========================================================================
# 8. HIGH-CONTRAST BANDED PLANET ORUN & CRISP ICY RINGS + DUST MOTES
# =========================================================================
func _build_planet_orun() -> void:
	var orun_root := Node3D.new()
	orun_root.name = "PlanetOrun3D"
	# Framed prominently right in the sunlit morning canyon V-notch above North Bridge Arch!
	orun_root.position = Vector3(24.0, 358.0, -1500.0)
	add_child(orun_root)

	var planet := MeshInstance3D.new()
	planet.name = "OrunSphere"
	var sm := SphereMesh.new()
	sm.radius = 235.0; sm.height = 470.0; sm.radial_segments = 48; sm.rings = 24
	planet.mesh = sm
	planet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	planet.rotation_degrees = Vector3(14.0, -16.0, -26.0)

	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D band_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 sun_dir = vec3(0.68, 0.58, -0.45);
uniform vec3 sky_haze = vec3(0.76, 0.78, 0.80);

void fragment() {
	vec3 raw_b = texture(band_tex, UV).rgb;
	// Amplify gas-giant atmospheric storm bands (crisp ivory-pearl zones vs warm ochre-taupe belts!)
	float band_l = dot(raw_b, vec3(0.299, 0.587, 0.114));
	float contrasted = clamp((band_l - 0.55) * 2.65 + 0.55, 0.0, 1.0);
	float fine_belt = sin(UV.y * 54.0) * 0.08 + sin(UV.y * 23.0 + 1.2) * 0.10;
	float b_val = clamp(contrasted + fine_belt, 0.0, 1.0);

	vec3 belt_ochre = vec3(0.44, 0.35, 0.26);
	vec3 zone_ivory = vec3(1.04, 0.99, 0.90);
	vec3 planet_col = mix(belt_ochre, zone_ivory, b_val);

	// Crisp upper-right morning sunlit crescent + pale atmospheric shadow limb (matches d1_poor_quarter_market.png!)
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float ndl = dot(world_n, normalize(sun_dir));
	float lit = smoothstep(-0.14, 0.68, ndl);
	vec3 shadow_col = mix(sky_haze * 0.86, planet_col * 0.56, 0.42);
	vec3 col = mix(shadow_col, planet_col, lit);

	// Subtle sunlit atmospheric rim scatter on lit limb only
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.8);
	col = mix(col, vec3(0.94, 0.91, 0.85), fres * (0.28 + 0.25 * lit));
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

	# Crisp sweeping elliptical icy rings tilted at a graceful Saturn angle across Orun's equator!
	var rings := MeshInstance3D.new()
	rings.name = "OrunRings"
	var rmesh := PlaneMesh.new()
	rmesh.size = Vector2(1320.0, 1320.0)
	rings.mesh = rmesh
	rings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rings.rotation_degrees = Vector3(24.0, 16.0, -28.0)

	var rsh := Shader.new()
	rsh.code = """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_mix, depth_draw_never;

uniform sampler2D ring_tex : source_color, filter_linear_mipmap;

void fragment() {
	vec4 rt = texture(ring_tex, UV);
	vec2 d = (UV - vec2(0.5)) * 2.0;
	float r = length(d);
	if (r < 0.42 || r > 0.99 || rt.a < 0.02) {
		discard;
	}
	// Boost concentric icy ring bands & crisp Cassini-style sky divisions!
	float r_bands = 0.55 + 0.45 * sin(r * 68.0) * cos(r * 29.0);
	float cassini = 1.0 - smoothstep(0.015, 0.032, abs(r - 0.74)) * 0.0;
	float gap = smoothstep(0.012, 0.036, abs(r - 0.74)) * smoothstep(0.008, 0.024, abs(r - 0.58));
	// Planetary eclipse shadow across rear-left arc of rings
	float shadow_arc = smoothstep(-0.35, 0.25, d.x * 0.75 + d.y * 0.65);

	vec3 icy_dark  = vec3(0.68, 0.65, 0.60);
	vec3 icy_pearl = vec3(1.12, 1.08, 1.00);
	vec3 col = mix(icy_dark, icy_pearl, clamp(r_bands * 0.85 + 0.15, 0.0, 1.0));
	col *= mix(0.66, 1.0, shadow_arc);

	ALBEDO = col;
	ALPHA = clamp(rt.a * 1.45 * gap * (0.62 + 0.38 * r_bands), 0.0, 0.94);
}
"""
	var rmat := ShaderMaterial.new()
	rmat.shader = rsh
	if ResourceLoader.exists(TEX_ORUN_RINGS):
		rmat.set_shader_parameter("ring_tex", load(TEX_ORUN_RINGS))
	rings.material_override = rmat
	orun_root.add_child(rings)


func _build_canyon_dust_motes() -> void:
	var pts := GPUParticles3D.new()
	pts.name = "MorningCanyonDustMotes"
	pts.position = Vector3(0.0, 4.2, -16.0)
	pts.amount = 96
	pts.lifetime = 9.0
	pts.visibility_aabb = AABB(Vector3(-16, -4, -36), Vector3(32, 14, 56))

	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(11.0, 3.8, 26.0)
	pmat.direction = Vector3(-0.8, 0.14, 0.2)
	pmat.spread = 28.0
	pmat.initial_velocity_min = 0.25
	pmat.initial_velocity_max = 0.75
	pmat.gravity = Vector3(0.0, -0.02, 0.0)
	pmat.scale_min = 0.024
	pmat.scale_max = 0.058
	pmat.color = Color(1.0, 0.92, 0.72, 0.44)
	pts.process_material = pmat

	var mote_tex := _make_radial_soft_texture(Color(1.0, 0.92, 0.74, 0.55), 0.0, 0.92)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.06, 0.06)
	var dmat := StandardMaterial3D.new()
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dmat.albedo_texture = mote_tex
	dmat.albedo_color = Color(1.0, 0.92, 0.74, 0.45)
	qm.material = dmat
	pts.draw_pass_1 = qm
	add_child(pts)


# =========================================================================
# 9. SEALED JOLT STATIC COLLISION (Flush Step Ramp, Forge Terrace, Plaza, Bounds)
# =========================================================================
func _build_enclosed_collision() -> void:
	var col := StaticBody3D.new()
	col.name = "D1EnclosedCollision"
	col.collision_layer = 1
	col.collision_mask = 0
	add_child(col)

	var add_box := func(pos: Vector3, sz: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = sz
		cs.shape = bx
		cs.position = pos
		cs.rotation_degrees = rot_deg
		col.add_child(cs)

	# Main cobblestone market plaza floor (Y = 0.0, Z = 0..-54, X = -14..+14)
	add_box.call(Vector3(0.0, -0.5, -26.0), Vector3(28.0, 1.0, 56.0))
	# Flat upper landing & left forge terrace floor (Y = 4.20, Z = +11.4..+21.0)
	add_box.call(Vector3(0.0, 3.70, 16.2), Vector3(11.0, 1.0, 9.6))
	add_box.call(Vector3(-10.0, 3.70, 8.0), Vector3(11.8, 1.0, 13.0))
	# Flush angled stair ramp riding cleanly across the beveled stair treads from Z=+12 (Y=4.2) down to Z=0 (Y=0.0)!
	add_box.call(Vector3(0.0, 1.76, 6.0), Vector3(8.4, 1.0, 12.8), Vector3(-19.29, 0.0, 0.0))

	# Stair side parapets & forge terrace retaining drop
	add_box.call(Vector3(4.38, 3.2, 6.0), Vector3(0.95, 5.2, 13.0))
	add_box.call(Vector3(-4.38, 2.2, 4.0), Vector3(0.90, 4.4, 8.5))
	add_box.call(Vector3(-10.0, 3.2, 1.5), Vector3(11.5, 4.5, 0.8))

	# Market perimeter building & cliff walls
	add_box.call(Vector3(-10.5, 4.0, -26.0), Vector3(2.0, 8.0, 54.0))
	add_box.call(Vector3( 10.5, 4.0, -26.0), Vector3(2.0, 8.0, 54.0))
	add_box.call(Vector3(0.0, 7.0, 20.8), Vector3(28.0, 8.0, 1.6))
	add_box.call(Vector3(0.0, 4.0, -52.5), Vector3(28.0, 8.0, 2.0))

	# Aldric plinth (centered at X = 0.0), Memorial Chime dais & Tovin forge hearth/anvil blockers
	add_box.call(Vector3(0.0, 1.5, -18.5), Vector3(3.1, 3.0, 3.1))
	add_box.call(CHIME_POS + Vector3(0.0, 1.1, 0.0), Vector3(2.4, 2.2, 2.4))
	add_box.call(Vector3(-8.6, 5.6, 5.8), Vector3(2.6, 3.0, 2.6))


# =========================================================================
# 10. PLAYER & CAMERA ALIGNMENT (Spawn Routing + Upright Grounded Kael!)
# =========================================================================
func _align_player_and_cameras() -> void:
	if player == null:
		return
	var nm := get_node_or_null("/root/NarrativeManager")
	var spawn_id: String = nm.act0_next_spawn_id if nm != null else "default"
	if spawn_id == "from_d2" and _spawn_from_d2 != null:
		Act0Shared.spawn_player_at_marker(player, _spawn_from_d2, nm, 4.0)
	elif _spawn_from_courtyard != null:
		Act0Shared.spawn_player_at_marker(player, _spawn_from_courtyard, nm, 2.8)
		var pivot := player.get_node_or_null("CameraPivot") as Node3D
		if pivot != null:
			pivot.rotation_degrees = Vector3(2.8, 1.8, 0.0)

	var spring := player.get_node_or_null("CameraPivot/SpringArm3D") as SpringArm3D
	if spring:
		spring.spring_length = 3.60
		spring.position = Vector3(0.32, 0.24, 0.0)
		var pcam := spring.get_node_or_null("Camera3D") as Camera3D
		if pcam:
			pcam.fov = 69.0
			pcam.far = 2600.0

	if mid_plaza_cam:
		mid_plaza_cam.position = Vector3(-2.6, 2.45, -6.5)
		mid_plaza_cam.look_at(Vector3(0.0, 3.8, -32.0), Vector3.UP)
		mid_plaza_cam.fov = 66.0
		mid_plaza_cam.far = 2600.0

	if rear_check_cam:
		rear_check_cam.position = Vector3(2.4, 3.1, -9.8)
		rear_check_cam.look_at(Vector3(-1.6, 5.0, 14.5), Vector3.UP)
		rear_check_cam.fov = 68.0
		rear_check_cam.far = 2600.0
