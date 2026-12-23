class_name ValenSeamlessWorldBuilder
extends RefCounted

## Unified Seamless Connected Valen World Builder (Zero Loading Gates!)
## Builds ONE continuous ~185m North-South highland canyon world:
##   Zone 1: Iron Ward Courtyard & Cliffside Sky-Pier   (Y = +4.20m, Z = +21.0 .. +55.0)
##   Zone 2: District 1 — Poor Quarter Market Plaza     (Y = +4.20m -> 0.0m, Z = +21.0 .. -51.0)
##   Zone 3: District 2 — Viaduct Overlook & Barbican   (Y =  0.00m, D2 offset Z = -90.5 -> world Z = -54.5 .. -124.5)
## Uses ONE shared 2K Poly Haven PBR material library, ONE unified terrain mesh, ONE 360 mountain ring,
## ONE banded ringed Planet Orun, zero bridge span overlaps, flush Jolt physics colliders, and distance culling groups!

const D2_Z_OFFSET := -90.5
const COURTYARD_Y := 4.20
const COURTYARD_Z := 21.0
const RING_CENTER_WORLD := Vector3(0.0, 4.20, 35.5)
const CHIME_POS := Vector3(4.6, 0.0, -34.8)
const EDICT_BOARD_POS := Vector3(-4.4, 0.0, -46.8)
const BRAZIER_SPOTS := [
	{"id": "brazier_steps", "pos": Vector3(-3.8, 4.20, 13.6), "label": "Upper Steps Brazier"},
	{"id": "brazier_plaza", "pos": Vector3(-4.6, 0.0, -8.5),  "label": "Market Entrance Brazier"},
	{"id": "brazier_arch",  "pos": Vector3( 4.6, 0.0, -42.5), "label": "North Archway Brazier"},
]

# --- Seamless Unified Blender 5.3 Assets ---
const PATH_UNIFIED_TERRAIN := "res://assets/models/valen_seamless/valen_unified_canyon_terrain.glb"
const PATH_COURTYARD_ARENA := "res://assets/models/valen_seamless/valen_courtyard_arena.glb"
const PATH_D1_PLAZA_OPEN := "res://assets/models/valen_seamless/d1_grand_steps_open.glb"
const PATH_D2_SOUTH_OPEN := "res://assets/models/valen_seamless/d2_south_approach_open.glb"
const PATH_SERA_STEPS := "res://assets/models/valen_seamless/d2_sera_overlook_steps.glb"
const PATH_BRAZIER := "res://assets/models/valen_seamless/valen_brazier_stand.glb"
const PATH_EDICT_BOARD := "res://assets/models/valen_seamless/valen_edict_board.glb"

# --- District 1 Modular Architecture & Hero Props ---
const PATH_BRIDGE_ARCH := "res://assets/models/valen_d1/d1_north_bridge_arch.glb"
const PATH_FORGE := "res://assets/models/valen_d1/d1_tovin_forge.glb"
const PATH_ALDRIC_PLINTH := "res://assets/models/valen_d1/d1_aldric_statue.glb"
const PATH_ALDRIC_STATUE_T2 := "res://assets/models/valen_seamless/opt/aldric_statue_opt.glb"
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

# --- District 2 Architecture, Cliffs, Water & Foliage ---
const PATH_SPAN := "res://assets/models/valen_d2/viaduct_span_8m.glb"
const PATH_BARBICAN := "res://assets/models/valen_d2/viaduct_barbican_gatehouse.glb"
const PATH_BARBICAN_ANCHORS := "res://assets/models/valen_d2/viaduct_barbican_anchors.glb"
const PATH_LANTERN := "res://assets/models/valen_d2/viaduct_marrow_lantern.glb"
const PATH_BANNER := "res://assets/models/valen_d2/viaduct_banner_tall.glb"
const PATH_BARRIER := "res://assets/models/valen_d2/viaduct_toll_barrier.glb"
const PATH_OIL_CART_D2 := "res://assets/models/valen_d2/viaduct_oil_cart.glb"
const PATH_MOUNTAIN_RING := "res://assets/models/valen_d2/viaduct_mountain_ring_360.glb"
const PATH_CLIFF_WALL := "res://assets/models/valen_d2/cliff_strata_wall_hero.glb"
const PATH_CLIFF_MESA := "res://assets/models/valen_d2/cliff_tiered_mesa_buttress.glb"
const PATH_CLIFF_PEAK := "res://assets/models/valen_d2/cliff_jagged_peak_spire.glb"
const PATH_CLIFF_OVERHANG := "res://assets/models/valen_d2/cliff_overhang_crag.glb"
const PATH_BOULDER_A := "res://assets/models/valen_d2/canyon_boulder_scree_a.glb"
const PATH_BOULDER_B := "res://assets/models/valen_d2/canyon_boulder_scree_b.glb"
const PATH_PH_MOUNTAIN := "res://assets/models/valen_seamless/opt/ph_mountain_opt.glb"
const PATH_PH_ROCKFACE := "res://assets/models/valen_seamless/opt/ph_rockface_opt.glb"
const PATH_CYPRESS := "res://assets/models/valen_d2/highland_cypress_tree.glb"
const PATH_PINE := "res://assets/models/valen_d2/highland_windswept_pine.glb"
const PATH_BUSH := "res://assets/models/valen_d2/highland_cliff_bush.glb"
const PATH_GRASS := "res://assets/models/valen_d2/viaduct_dry_grass_tuft.glb"
const PATH_AQUEDUCT := "res://assets/models/valen_d2/viaduct_ruined_aqueduct.glb"
const PATH_RIVER := "res://assets/models/valen_d2/viaduct_canyon_river.glb"
const PATH_WATERFALL := "res://assets/models/valen_d2/viaduct_waterfall_chute.glb"

# --- Hero Valen & Poly Haven Props ---
const PATH_ASHEN_REED := "res://assets/models/valen_seamless/opt/ashen_reed_opt.glb"
const PATH_DREADNOUGHT := "res://assets/props/valen/pale_tithe_dreadnought.glb"
const PATH_HOUSE_DISTANT := "res://assets/props/valen/valen_quarter_house.glb"
const PATH_WINDMILL := "res://assets/props/valen/valen_windmill.glb"
const PATH_VALEN_CHIME := "res://assets/props/valen/valen_memorial_chime.glb"
const PATH_VALEN_OIL_CRATE := "res://assets/props/valen/valen_oil_crate.glb"
const PATH_VALEN_CAPSTAN := "res://assets/props/valen/valen_dock_capstan.glb"
const PATH_PH_BARREL := "res://assets/models/valen_seamless/opt/ph_barrel_opt.glb"
const PATH_PH_CRATE := "res://assets/models/valen_seamless/opt/ph_crate_opt.glb"
const PATH_PH_CRATE_02 := "res://assets/models/valen_seamless/opt/ph_crate02_opt.glb"
const PATH_PH_BASKET := "res://assets/models/valen_seamless/opt/ph_basket_opt.glb"
const PATH_PH_JUG := "res://assets/models/valen_seamless/opt/ph_jug_opt.glb"
const PATH_PH_VASE := "res://assets/models/valen_seamless/opt/ph_vase_opt.glb"
const PATH_PH_LANTERN := "res://assets/models/valen_seamless/opt/ph_lantern_opt.glb"
const PATH_PH_BOTTLES := "res://assets/models/valen_seamless/opt/ph_bottles_opt.glb"
const PATH_PH_CERAMIC_POT := "res://assets/models/valen_seamless/opt/ph_ceramic_pot_opt.glb"
const PATH_PH_BRASS_POT := "res://assets/models/valen_seamless/opt/ph_brass_pot_opt.glb"

# --- Canon Valen Character Rigs (ZERO Marshal Varn in town!) ---
const CHAR_HARL := "res://assets/characters/harl_t2_rigged.glb"
const CHAR_SERA := "res://assets/characters/sera_t2_rigged.glb"
const CHAR_ORRIK := "res://assets/characters/orrik_t2_rigged.glb"
const CHAR_MERCHANT := "res://assets/characters/protagonist_rigged.glb"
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
const TEX_BANNER := "res://assets/textures/valen/d2_upper_house_banner.png"
const TEX_TAPESTRY := "res://assets/textures/valen/d2_tower_tapestry.png"

var _mats: Dictionary = {}
var _cliff_mat: ShaderMaterial = null
var _ring_mat: ShaderMaterial = null


func build_seamless_valen(root: Node3D) -> Dictionary:
	var refs := {
		"orun_sphere": null,
		"orun_mat": null,
		"ashen_reed": null,
		"ashen_reed_base_y": COURTYARD_Y + 1.55,
		"dreadnought": null,
		"caravel": null,
		"caravel_base_pos": Vector3(-156.0, 134.0, D2_Z_OFFSET - 370.0),
		"forge_light": null,
		"torch_light": null,
		"watch_light": null,
		"watch_pos": Vector3(23.8, COURTYARD_Y, 35.7),
		"oil_pickup_pos": Vector3(19.2, COURTYARD_Y, 31.8),
		"oil_pickup_node": null,
		"harl_delivered_oil_node": null,
		"harl_lens_prop": null,
		"maren_cider_prop": null,
		"sera_gift_spyglass": null,
		"sera_gift_cider": null,
		"bram_rack_pos": Vector3(-10.8, COURTYARD_Y, 37.2),
		"forge_lore_pos": Vector3(-6.4, COURTYARD_Y, 3.6),
		"chime_pos": CHIME_POS,
		"edict_board_pos": EDICT_BOARD_POS,
		"toll_checkpoint_pos": Vector3(0.0, 0.02, D2_Z_OFFSET - 15.8),
		"sera_steps_node": null,
		"npc_harl": null,
		"npc_maren": null,
		"npc_tovin": null,
		"npc_sera": null,
		"npc_porter": null,
		"villager_npcs": [],
		"braziers": {},
		"marrow_lights": [],
		"plasma_orbs": [],
		"monument_lights": [],
		"cull_groups": {"courtyard": [], "d1": [], "d2": []},
	}

	_build_shared_materials()
	_cliff_mat = _create_stratified_cliff_material(false)
	_ring_mat = _create_stratified_cliff_material(true)

	_build_unified_terrain_and_horizon(root, refs)
	_build_zone1_courtyard_and_skypier(root, refs)
	_build_zone2_district1_market(root, refs)
	_build_zone3_district2_viaduct(root, refs)
	_scatter_unified_foliage_and_grass(root, refs)
	_build_planet_orun(root, refs)
	_build_unified_jolt_collision(root)

	return refs


# =========================================================================
# DETERMINISTIC ANALYTIC TERRAIN HEIGHT (1:1 mirror of Blender generator!)
# =========================================================================
func _smoothstep_f(e0: float, e1: float, x: float) -> float:
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _river_center_x(world_z: float) -> float:
	var d2_y := -(world_z - D2_Z_OFFSET)
	return -14.0 * sin((d2_y - 4.0) * 0.022) - 22.0 * _smoothstep_f(20.0, 220.0, d2_y)


func unified_terrain_height(gx: float, gz: float) -> float:
	var d2_z := gz - D2_Z_OFFSET
	var d2_y := -d2_z

	var rx := -14.0 * sin((d2_y - 4.0) * 0.022) - 22.0 * _smoothstep_f(20.0, 220.0, d2_y)
	var dx_riv := absf(gx - rx)
	var raw_climb := _smoothstep_f(8.5, 48.0, dx_riv) * 32.0 + _smoothstep_f(45.0, 145.0, dx_riv) * 38.0 + _smoothstep_f(130.0, 380.0, dx_riv) * 58.0
	var terraces := sin(raw_climb * 0.42 + sin(d2_y * 0.04) * 1.4) * 2.2
	var n1 := sin(gx * 0.031 + d2_y * 0.019) * cos(d2_y * 0.027 - gx * 0.013) * 12.0
	var n2 := sin(gx * 0.083 - d2_y * 0.067) * cos(gx * 0.041 + d2_y * 0.071) * 5.2
	var n3 := sin(gx * 0.19 + d2_y * 0.15) * cos(d2_y * 0.21 - gx * 0.17) * 1.8
	var ridge_amp := _smoothstep_f(22.0, 95.0, dx_riv)
	var h_d2 := -21.2 + raw_climb + (terraces + n1 + n2 + n3) * ridge_amp

	var under_bridge := _smoothstep_f(-22.0, -10.0, d2_y) * (1.0 - _smoothstep_f(14.0, 24.0, d2_y))
	if under_bridge > 0.001:
		var gorge_profile := -21.4 + _smoothstep_f(8.5, 36.0, dx_riv) * 22.0 + n2 * 0.45 * _smoothstep_f(10.0, 30.0, dx_riv)
		var blend_x := 1.0 - _smoothstep_f(24.0, 48.0, absf(gx))
		var m := under_bridge * blend_x
		h_d2 = h_d2 * (1.0 - m) + gorge_profile * m

	var barb_y := _smoothstep_f(19.0, 25.5, d2_y) * (1.0 - _smoothstep_f(38.0, 68.0, d2_y))
	var barb_x := 1.0 - _smoothstep_f(18.0, 40.0, absf(gx))
	var flank_shoulder := _smoothstep_f(15.5, 28.0, absf(gx)) * 9.5
	var barb_target := -1.2 + flank_shoulder + n3 * 0.4
	var bm_w := barb_y * barb_x
	h_d2 = h_d2 * (1.0 - bm_w) + barb_target * bm_w

	var sp_x := 1.0 - _smoothstep_f(10.5, 22.0, absf(gx))
	var sp_y := _smoothstep_f(-38.0, -32.0, d2_y) * (1.0 - _smoothstep_f(-18.0, -13.0, d2_y))
	var sp_m := sp_x * sp_y
	h_d2 = h_d2 * (1.0 - sp_m) + (-1.6) * sp_m

	if absf(gx) < 9.5 and -14.0 < d2_y and d2_y < 22.0:
		h_d2 = minf(h_d2, -15.5)
	if absf(gx) < 6.0 and 22.0 <= d2_y and d2_y <= 40.0:
		h_d2 = minf(h_d2, -0.6)
	h_d2 -= 1.5

	var d1_y := -gz
	var dx_d1 := absf(gx)
	var wall_climb := _smoothstep_f(15.5, 49.5, dx_d1) * 32.0 + _smoothstep_f(45.5, 140.5, dx_d1) * 44.0 + _smoothstep_f(130.5, 355.5, dx_d1) * 58.0
	var strata_d1 := sin(wall_climb * 0.45 + sin(d1_y * 0.038) * 1.2) * 2.1
	var ridge_d1 := _smoothstep_f(17.5, 70.0, dx_d1)
	var h_d1 := -0.65 + wall_climb + (strata_d1 + n1 * 0.92 + n2 * 0.85 + n3 * 0.9) * ridge_d1

	var plaza_z := _smoothstep_f(-58.0, -51.0, gz) * (1.0 - _smoothstep_f(-1.5, 3.5, gz))
	var plaza_x := 1.0 - _smoothstep_f(14.5, 22.0, dx_d1)
	var pm := plaza_z * plaza_x
	h_d1 = h_d1 * (1.0 - pm) + (-0.75) * pm

	var step_z := _smoothstep_f(-2.0, 2.0, gz) * (1.0 - _smoothstep_f(19.5, 24.0, gz))
	var step_x := 1.0 - _smoothstep_f(14.5, 21.5, dx_d1)
	var sm := step_z * step_x
	var step_target := -0.65 + 4.15 * _smoothstep_f(0.0, 12.5, gz)
	h_d1 = h_d1 * (1.0 - sm) + step_target * sm

	var court_z := _smoothstep_f(19.0, 23.0, gz) * (1.0 - _smoothstep_f(54.0, 64.0, gz))
	var court_x := 1.0 - _smoothstep_f(16.5, 24.0, absf(gx))
	var cm := court_z * court_x
	h_d1 = h_d1 * (1.0 - cm) + 3.45 * cm

	var east_drop_z := _smoothstep_f(14.0, 24.0, gz) * (1.0 - _smoothstep_f(64.0, 102.0, gz))
	var east_drop_x := _smoothstep_f(16.0, 24.0, gx) * (1.0 - _smoothstep_f(125.0, 220.0, gx))
	var ed := east_drop_z * east_drop_x
	h_d1 = h_d1 * (1.0 - ed) + (-24.0 + n2 * 0.85) * ed

	var d1_shelf_z := _smoothstep_f(-50.0, -44.0, gz) * (1.0 - _smoothstep_f(-6.0, 1.0, gz))
	var t2_x := _smoothstep_f(14.8, 17.2, dx_d1) * (1.0 - _smoothstep_f(21.0, 24.0, dx_d1))
	var t3_x := _smoothstep_f(21.2, 23.8, dx_d1) * (1.0 - _smoothstep_f(28.5, 33.0, dx_d1))
	h_d1 = h_d1 * (1.0 - d1_shelf_z * t2_x) + (3.25 + n3 * 0.25) * (d1_shelf_z * t2_x)
	h_d1 = h_d1 * (1.0 - d1_shelf_z * t3_x) + (7.85 + n3 * 0.30) * (d1_shelf_z * t3_x)

	var rear_w := _smoothstep_f(56.0, 118.0, gz)
	h_d1 += rear_w * (36.0 + absf(n1) * 0.85) * (1.0 - _smoothstep_f(140.0, 320.0, dx_d1))

	var w_d1 := _smoothstep_f(-68.0, -52.0, gz)
	var h := h_d2 * (1.0 - w_d1) + h_d1 * w_d1

	var arch_z := _smoothstep_f(-62.0, -56.0, gz) * (1.0 - _smoothstep_f(-49.0, -45.0, gz))
	var arch_x := 1.0 - _smoothstep_f(9.0, 16.0, absf(gx))
	var am := arch_z * arch_x
	h = h * (1.0 - am) + (-1.35) * am
	return h


# =========================================================================
# SHARED 2K POLY HAVEN PBR MATERIAL LIBRARY (Unified across ALL 3 Zones!)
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


func _build_shared_materials() -> void:
	_mats["D1_Sandstone"] = _make_pbr_mat(TEX_SANDSTONE_DIFF, TEX_SANDSTONE_NOR, TEX_SANDSTONE_ROUGH, Color(0.94, 0.86, 0.74), 0.90, 0.0, 1.25)
	_mats["D1_SandstoneTrim"] = _make_pbr_mat(TEX_TRIM_DIFF, TEX_TRIM_NOR, TEX_TRIM_ROUGH, Color(0.90, 0.81, 0.68), 0.88, 0.0, 1.15)
	_mats["D1_Plaster"] = _make_pbr_mat(TEX_PLASTER_DIFF, TEX_PLASTER_NOR, TEX_PLASTER_ROUGH, Color(0.92, 0.84, 0.72), 0.92, 0.0, 0.95)
	_mats["D1_PlasterWarm"] = _make_pbr_mat(TEX_PLASTER_DIFF, TEX_PLASTER_NOR, TEX_PLASTER_ROUGH, Color(0.84, 0.66, 0.49), 0.92, 0.0, 0.95)
	_mats["D1_RoofTile"] = _make_pbr_mat(TEX_ROOF_DIFF, TEX_ROOF_NOR, TEX_ROOF_ROUGH, Color(0.74, 0.53, 0.39), 0.88, 0.0, 1.35)
	_mats["D1_Timber"] = _make_pbr_mat(TEX_WOOD_DIFF, TEX_WOOD_NOR, TEX_WOOD_ROUGH, Color(0.45, 0.33, 0.23), 0.86, 0.0, 1.15)
	_mats["D1_TimberLight"] = _make_pbr_mat(TEX_WOOD_DIFF, TEX_WOOD_NOR, TEX_WOOD_ROUGH, Color(0.68, 0.55, 0.40), 0.88, 0.0, 1.05)
	_mats["D1_Steps"] = _make_pbr_mat(TEX_STEPS_DIFF, TEX_STEPS_NOR, TEX_STEPS_ROUGH, Color(0.96, 0.87, 0.73), 0.88, 0.0, 1.25)
	_mats["D1_Iron"] = _make_pbr_mat(TEX_METAL_DIFF, TEX_METAL_NOR, TEX_METAL_ROUGH, Color(0.22, 0.21, 0.23), 0.50, 0.84, 0.95)
	_mats["D1_Brass"] = _make_pbr_mat(TEX_METAL_DIFF, TEX_METAL_NOR, TEX_METAL_ROUGH, Color(0.76, 0.58, 0.30), 0.38, 0.85, 0.75)
	_mats["D1_Linen"] = _make_pbr_mat(TEX_LINEN_DIFF, TEX_LINEN_NOR, TEX_LINEN_ROUGH, Color(0.76, 0.63, 0.44), 0.94, 0.0, 1.10, true, Color(0.68, 0.50, 0.26, 1.0))
	_mats["D1_LinenWarm"] = _make_pbr_mat(TEX_LINEN_DIFF, TEX_LINEN_NOR, TEX_LINEN_ROUGH, Color(0.32, 0.36, 0.44), 0.94, 0.0, 1.15, true)
	_mats["D1_Rope"] = _make_pbr_mat(TEX_LINEN_DIFF, TEX_LINEN_NOR, TEX_LINEN_ROUGH, Color(0.54, 0.43, 0.28), 0.95, 0.0, 1.20)
	_mats["D1_Charcoal"] = _make_pbr_mat(TEX_SANDSTONE_DIFF, TEX_SANDSTONE_NOR, TEX_SANDSTONE_ROUGH, Color(0.075, 0.065, 0.060), 0.96, 0.0, 1.45)

	var m_glass := StandardMaterial3D.new()
	m_glass.albedo_color = Color(0.045, 0.060, 0.075)
	m_glass.roughness = 0.12
	m_glass.metallic = 0.14
	m_glass.metallic_specular = 0.88
	_mats["D1_GlassWindow"] = m_glass
	_mats["D1_DarkWindow"] = m_glass
	_mats["D1_WarmWindow"] = m_glass

	_mats["D1_Cobble"] = _create_world_cobble_material()
	_mats["D1_Bronze"] = _create_antique_bronze_material()
	_mats["D1_CanopyCloth"] = _create_canopy_wind_material()
	_mats["D1_Ember"] = _create_forge_ember_material()


func _create_world_cobble_material() -> ShaderMaterial:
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
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 3; i++) { v += a * vnoise(p); p = p * 2.05 + vec2(13.7, -8.3); a *= 0.5; }
	return v;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv_flag = v_world_pos.xz * 0.165;
	vec2 uv_cob  = v_world_pos.xz * 0.195 + vec2(0.37, -0.21);
	vec3 c_flag = texture(flag_diff, uv_flag).rgb;
	vec3 n_flag = texture(flag_nor, uv_flag).rgb;
	vec3 c_cob  = texture(cobble_diff, uv_cob).rgb;
	vec3 n_cob  = texture(cobble_nor, uv_cob).rgb;
	float r_cob = texture(cobble_rough, uv_cob).r;

	float n_macro = fbm(v_world_pos.xz * 0.085 + vec2(4.1, -3.2));
	float n_mid   = fbm(v_world_pos.xz * 0.28 + vec2(-6.4, 2.7));
	float n_dirt  = fbm(v_world_pos.xz * 0.16 + vec2(9.2, 5.1));

	float stone_blend = smoothstep(0.32, 0.68, n_macro);
	vec3 stone_col = mix(c_flag * vec3(1.04, 0.94, 0.80), c_cob * vec3(1.06, 0.93, 0.76), stone_blend * 0.58);
	vec3 stone_nor = normalize(mix(n_flag, n_cob, stone_blend * 0.58));
	stone_col *= mix(vec3(0.84, 0.77, 0.68), vec3(1.10, 0.96, 0.78), n_mid);

	float curb_dust = smoothstep(5.5, 11.5, abs(v_world_pos.x)) * 0.38;
	float dust_mask = clamp(smoothstep(0.52, 0.84, n_dirt) * 0.42 + curb_dust, 0.0, 0.58);
	vec3 dust_col = vec3(0.56, 0.45, 0.32) * (0.85 + 0.30 * n_mid);

	// Subtle worn white-chalk dust ring inside the Iron Ward Octagonal Sparring Arena (center (0, 4.2, 35.5), R=5.2m)!
	float dist_ring = length(v_world_pos.xz - vec2(0.0, 35.5));
	float arena_mask = smoothstep(3.8, 4.1, v_world_pos.y);
	float chalk_ring = exp(-pow((dist_ring - 5.15) * 4.5, 2.0)) * (0.55 + 0.45 * n_mid) * arena_mask;
	float chalk_scuff = smoothstep(5.2, 0.8, dist_ring) * smoothstep(0.42, 0.76, n_dirt) * 0.22 * arena_mask;

	vec3 final_col = mix(stone_col, dust_col, dust_mask);
	final_col = mix(final_col, vec3(0.88, 0.84, 0.75), clamp(chalk_ring * 0.62 + chalk_scuff, 0.0, 0.68));

	ALBEDO = final_col;
	NORMAL_MAP = mix(stone_nor, vec3(0.5, 0.5, 1.0), dust_mask * 0.42);
	NORMAL_MAP_DEPTH = 1.60;
	ROUGHNESS = mix(clamp(0.76 + r_cob * 0.22, 0.74, 0.94), 0.96, dust_mask);
	SPECULAR = mix(0.32, 0.14, dust_mask);
	METALLIC = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	if ResourceLoader.exists(TEX_COBBLE_DIFF): mat.set_shader_parameter("cobble_diff", load(TEX_COBBLE_DIFF))
	if ResourceLoader.exists(TEX_COBBLE_NOR): mat.set_shader_parameter("cobble_nor", load(TEX_COBBLE_NOR))
	if ResourceLoader.exists(TEX_COBBLE_ROUGH): mat.set_shader_parameter("cobble_rough", load(TEX_COBBLE_ROUGH))
	if ResourceLoader.exists(TEX_STEPS_DIFF): mat.set_shader_parameter("flag_diff", load(TEX_STEPS_DIFF))
	if ResourceLoader.exists(TEX_STEPS_NOR): mat.set_shader_parameter("flag_nor", load(TEX_STEPS_NOR))
	return mat


func _create_antique_bronze_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D metal_nor : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 v_world_pos;
varying vec3 v_world_normal;
float hash21(vec2 p) { p = fract(p * vec2(127.1, 311.7)); p += dot(p, p + 34.5); return fract(p.x * p.y); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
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
	vec3 col = mix(vec3(0.095, 0.088, 0.080), vec3(0.175, 0.160, 0.140), smoothstep(0.22, 0.78, n1 * 0.65 + up * 0.35));
	col = mix(col, vec3(0.255, 0.228, 0.188), smoothstep(0.55, 0.90, n2 * 0.75 + up * 0.25) * 0.48);
	ALBEDO = col;
	NORMAL_MAP = texture(metal_nor, UV * 1.4).rgb;
	NORMAL_MAP_DEPTH = 0.60;
	METALLIC = 0.64;
	ROUGHNESS = mix(0.46, 0.66, n1);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	if ResourceLoader.exists(TEX_METAL_NOR): mat.set_shader_parameter("metal_nor", load(TEX_METAL_NOR))
	return mat


func _create_canopy_wind_material() -> ShaderMaterial:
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
	float wave = sin(TIME * 1.85 + wp.z * 0.42 + UV.x * 4.8) * 0.14 * pin * pin + cos(TIME * 3.1 + UV.y * 5.0 + wp.x * 0.32) * 0.05 * pin;
	VERTEX.y += wave;
	VERTEX.z += wave * 0.22;
	v_fold_shade = clamp(0.74 + 0.26 * abs(NORMAL.y), 0.65, 1.0);
}
void fragment() {
	vec2 tiled_uv = UV * vec2(6.5, 2.8);
	vec3 col = texture(linen_tex, tiled_uv).rgb;
	vec3 nor = texture(linen_nor, tiled_uv).rgb;
	float stripe = 0.94 + 0.06 * sin(UV.y * 38.0);
	float hem_wear = mix(0.76, 1.0, smoothstep(0.0, 0.11, UV.y) * smoothstep(1.0, 0.89, UV.y));
	float patch_var = 0.92 + 0.14 * sin(UV.x * 11.0 + UV.y * 6.0);
	ALBEDO = col * vec3(0.95, 0.85, 0.67) * stripe * hem_wear * patch_var * v_fold_shade;
	NORMAL_MAP = nor;
	NORMAL_MAP_DEPTH = 1.30;
	ROUGHNESS = 0.94;
	METALLIC = 0.0;
	BACKLIGHT = vec3(0.62, 0.48, 0.30);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	if ResourceLoader.exists(TEX_LINEN_DIFF): mat.set_shader_parameter("linen_tex", load(TEX_LINEN_DIFF))
	if ResourceLoader.exists(TEX_LINEN_NOR): mat.set_shader_parameter("linen_nor", load(TEX_LINEN_NOR))
	return mat


func _create_forge_ember_material() -> ShaderMaterial:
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

float hash21(vec2 p) { p = fract(p * vec2(127.1, 311.7)); p += dot(p, p + 34.5); return fract(p.x * p.y); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 3; i++) { v += a * vnoise(p); p = p * 2.08 + vec2(17.3, 9.1); a *= 0.5; }
	return v;
}
vec3 triplanar(sampler2D tex, vec3 wp, vec3 wn, float sc) {
	vec3 b = pow(abs(wn), vec3(4.0));
	b /= max(dot(b, vec3(1.0)), 0.0001);
	return texture(tex, wp.zy * sc).rgb * b.x + texture(tex, wp.xz * sc).rgb * b.y + texture(tex, wp.xy * sc).rgb * b.z;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_world_normal);
	float up = clamp(wn.y, 0.0, 1.0);
	float n_macro = fbm(v_world_pos.xz * 0.019 + vec2(3.1, -2.4));
	float n_detail = fbm(v_world_pos.xz * 0.11);

	float y_warp = v_world_pos.y + n_macro * 3.8;
	float s1 = sin(y_warp * 0.50) * 0.5 + 0.5;
	float s2 = sin(y_warp * 1.50 + n_detail * 1.1) * 0.5 + 0.5;
	float s_dark = smoothstep(0.32, 0.72, sin(y_warp * 0.90 + 1.1) * 0.5 + 0.5);

	vec3 rock_col = mix(vec3(0.38, 0.185, 0.105), vec3(0.54, 0.340, 0.198), s1);
	rock_col = mix(rock_col, vec3(0.64, 0.475, 0.315), smoothstep(0.66, 0.94, s2) * 0.50);
	rock_col = mix(vec3(0.20, 0.115, 0.074), rock_col, 0.59 + 0.41 * s_dark);

	if (!far_ring) {
		vec3 r_tex = triplanar(rock_tex, v_world_pos, wn, 0.080);
		vec3 r_fine = triplanar(rock_tex, v_world_pos, wn, 0.25);
		vec3 r_nor = triplanar(rock_nor, v_world_pos, wn, 0.090);
		vec3 r_nor_fine = triplanar(rock_nor, v_world_pos, wn, 0.27);

		rock_col *= mix(vec3(0.75), r_tex * 1.24, 0.68);
		rock_col *= mix(vec3(0.86), r_fine * 1.15, 0.44);

		float wet_band = (1.0 - smoothstep(-18.8, -15.6, v_world_pos.y)) * smoothstep(-58.0, -76.0, v_world_pos.z);
		rock_col *= mix(1.0, 0.50, wet_band);

		float patch_n = fbm(v_world_pos.xz * 0.066 + vec2(-8.2, 4.7));
		float scree_n = fbm(v_world_pos.xz * 0.23 + vec2(2.3, -6.1));
		vec3 gravel_scree = mix(vec3(0.33, 0.23, 0.15), vec3(0.48, 0.36, 0.23), scree_n) * mix(vec3(0.77), r_fine * 1.26, 0.71);
		vec3 turf_col = mix(vec3(0.16, 0.19, 0.096), vec3(0.30, 0.255, 0.128), smoothstep(0.22, 0.78, n_macro)) * (0.74 + 0.46 * scree_n);

		float gentle_slope = smoothstep(0.58, 0.86, up) * smoothstep(-16.2, -11.5, v_world_pos.y);
		float turf_patch = smoothstep(0.33, 0.72, patch_n + (up - 0.72) * 0.60);
		vec3 slope_surface = mix(gravel_scree, turf_col, turf_patch * 0.75);

		ALBEDO = mix(rock_col, slope_surface, gentle_slope);
		NORMAL_MAP = normalize(mix(r_nor, r_nor_fine, gentle_slope * 0.60));
		NORMAL_MAP_DEPTH = mix(1.55, 1.32, gentle_slope);
		ROUGHNESS = mix(0.89, 0.36, wet_band);
		SPECULAR = mix(0.25, 0.56, wet_band);
	} else {
		ALBEDO = mix(rock_col, vec3(0.49, 0.40, 0.29), 0.34);
		ROUGHNESS = 0.94;
		SPECULAR = 0.14;
	}
	METALLIC = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("far_ring", is_far_ring)
	if ResourceLoader.exists(TEX_SANDSTONE_DIFF): mat.set_shader_parameter("rock_tex", load(TEX_SANDSTONE_DIFF))
	if ResourceLoader.exists(TEX_SANDSTONE_NOR): mat.set_shader_parameter("rock_nor", load(TEX_SANDSTONE_NOR))
	return mat


# =========================================================================
# GLB & MATERIAL BINDING HELPERS
# =========================================================================
func _bind_shared_mats(root_node: Node, double_sided_shadow: bool = false) -> void:
	var fallback: Material = _mats["D1_Sandstone"]
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.mesh:
			var is_canopy := false
			for s in range(cur.mesh.get_surface_count()):
				var sm: Material = cur.mesh.surface_get_material(s)
				var raw_name: String = sm.resource_name if (sm and sm.resource_name != "") else cur.mesh.surface_get_name(s)
				var base_name: String = raw_name.split(".")[0]
				if _mats.has(base_name):
					var mapped: Material = _mats[base_name]
					cur.set_surface_override_material(s, mapped)
					if base_name == "D1_CanopyCloth":
						is_canopy = true
				elif base_name.begins_with("D1_"):
					cur.set_surface_override_material(s, fallback)
			if double_sided_shadow or is_canopy:
				cur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		for ch in cur.get_children():
			stack.append(ch)


func _spawn_glb(res_path: String, node_name: String, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO,
		scl: Vector3 = Vector3.ONE, parent: Node = null, bind_d1_mats: bool = false, double_sided_shadow: bool = false) -> Node3D:
	if not ResourceLoader.exists(res_path):
		push_warning("[ValenSeamless] Missing GLB: " + res_path)
		return null
	var packed := load(res_path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate() as Node3D
	inst.name = node_name
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = scl
	parent.add_child(inst)
	if bind_d1_mats:
		_bind_shared_mats(inst, double_sided_shadow)
	return inst


func _disable_shadows_recursive(root_node: Node) -> void:
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			cur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for ch in cur.get_children():
			stack.append(ch)


func _override_all_meshes(root_node: Node, mat: Material, cast_shadows: bool = true) -> void:
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			cur.material_override = mat
			cur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for ch in cur.get_children():
			stack.append(ch)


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


func _spawn_valen_npc(parent: Node3D, nid: StringName, dname: String, role: ValenTownNPC.Role,
		mpath: String, pos: Vector3, yaw_deg: float, tint: Color, scl: float, prompt: String) -> ValenTownNPC:
	var npc := ValenTownNPC.new()
	npc.name = String(nid)
	npc.npc_id = nid
	npc.display_name = dname
	npc.role = role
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


# =========================================================================
# UNIFIED 360 TERRAIN, SCULPTED CLIFFS & HORIZON
# =========================================================================
func _build_unified_terrain_and_horizon(root: Node3D, _refs: Dictionary) -> void:
	var env_root := Node3D.new()
	env_root.name = "UnifiedValenTerrainAndCliffs"
	root.add_child(env_root)

	var terr := _spawn_glb(PATH_UNIFIED_TERRAIN, "UnifiedCanyonTerrain", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, env_root)
	if terr:
		_override_all_meshes(terr, _cliff_mat, true)

	var ring := _spawn_glb(PATH_MOUNTAIN_RING, "MountainRing360", Vector3(0.0, -8.0, -45.0), Vector3(0.0, 14.0, 0.0), Vector3.ONE * 1.08, env_root)
	if ring:
		_override_all_meshes(ring, _ring_mat, false)

	var embed := func(path: String, cname: String, pos: Vector3, rot: Vector3, scl: Vector3, shadows: bool = true) -> void:
		var node := _spawn_glb(path, cname, pos, rot, scl, env_root)
		if node:
			_override_all_meshes(node, _cliff_mat, shadows)

	# Courtyard flanking cliffs (bases buried deep in terrain — East stays wide open for Sky-Pier & The Ashen Reed!)
	embed.call(PATH_CLIFF_WALL,    "Cliff_Court_RearSouth", Vector3(-4.0, -10.0, 112.0), Vector3(0.0, 4.0, 0.0),    Vector3(1.65, 1.35, 1.35), false)
	embed.call(PATH_CLIFF_MESA,    "Cliff_Court_West",      Vector3(-72.0, -8.0, 44.0),  Vector3(0.0, 48.0, 0.0),   Vector3(1.45, 1.30, 1.40), false)
	embed.call(PATH_PH_ROCKFACE,   "Cliff_Court_SW",        Vector3(-60.0, -5.0, 86.0),  Vector3(0.0, 62.0, 0.0),   Vector3(3.2, 3.1, 3.2), false)

	# District 1 canyon walls (bases deeply embedded in canyon terrain — ZERO floating cliff edges!)
	embed.call(PATH_PH_ROCKFACE,   "Cliff_D1_L_ForgeBack",  Vector3(-28.0, -4.5, 8.2),   Vector3(0.0, 76.0, 0.0),   Vector3(2.8, 3.1, 2.8), false)
	embed.call(PATH_CLIFF_WALL,    "Cliff_D1_L_Crown",      Vector3(-48.0, -7.5, -5.5),  Vector3(0.0, 18.0, 0.0),   Vector3(1.15, 1.25, 1.10), false)
	embed.call(PATH_CLIFF_MESA,    "Cliff_D1_L_Mid",        Vector3(-56.0, -8.0, -28.0), Vector3(0.0, 24.0, 0.0),   Vector3(1.35, 1.30, 1.30), false)
	embed.call(PATH_PH_ROCKFACE,   "Cliff_D1_R_ForeBack",   Vector3(38.0, -6.5, 6.5),    Vector3(0.0, -82.0, 0.0),  Vector3(2.8, 3.0, 2.8), false)
	embed.call(PATH_CLIFF_MESA,    "Cliff_D1_R_Mid",        Vector3(56.0, -8.0, -24.0),  Vector3(0.0, -155.0, 0.0), Vector3(1.35, 1.35, 1.30), false)

	# District 2 deep gorge cliffs, waterfall chute crags & distant mountain peaks (offset by D2_Z_OFFSET = -90.5!)
	var dz := D2_Z_OFFSET
	embed.call(PATH_PH_ROCKFACE,   "Cliff_D2_L_PlazaSlope", Vector3(-30.0, -8.5, dz + 16.0),  Vector3(0.0, 74.0, 0.0),   Vector3(3.2, 2.8, 3.2), false)
	embed.call(PATH_PH_MOUNTAIN,   "Cliff_D2_L_Fore",       Vector3(-38.0, -18.5, dz - 8.0),  Vector3(0.0, 68.0, 0.0),   Vector3(3.1, 2.5, 3.1), false)
	embed.call(PATH_PH_ROCKFACE,   "Cliff_D2_L_Shoulder",   Vector3(-24.0, -17.5, dz - 18.0), Vector3(0.0, 56.0, 0.0),   Vector3(3.6, 3.2, 3.6), false)
	embed.call(PATH_PH_ROCKFACE,   "Cliff_D2_L_BarbTie",    Vector3(-25.5, -15.5, dz - 30.0), Vector3(0.0, 42.0, 0.0),   Vector3(3.6, 3.6, 3.6), false)
	embed.call(PATH_CLIFF_OVERHANG,"Cliff_D2_L_ChuteL",     Vector3(-56.0, -20.0, dz - 54.0), Vector3(0.0, -18.0, 0.0),  Vector3(1.25, 1.15, 1.15), false)
	embed.call(PATH_CLIFF_WALL,    "Cliff_D2_L_ChuteR",     Vector3(-51.5, -21.0, dz - 40.0), Vector3(0.0, 26.0, 0.0),   Vector3(0.95, 0.90, 0.88), false)
	embed.call(PATH_CLIFF_MESA,    "Cliff_D2_L_MidStep",    Vector3(-76.0, -14.0, dz - 96.0),  Vector3(0.0, 28.0, 0.0),   Vector3(1.65, 1.25, 1.55), false)
	embed.call(PATH_CLIFF_WALL,    "Cliff_D2_L_FarStep",    Vector3(-96.0, -8.0, dz - 165.0),  Vector3(0.0, 38.0, 0.0),   Vector3(2.2, 1.6, 2.0), false)

	embed.call(PATH_PH_MOUNTAIN,   "Cliff_D2_R_Fore",       Vector3(44.0, -18.0, dz + 0.0),    Vector3(0.0, -78.0, 0.0),  Vector3(2.9, 2.4, 2.9), false)
	embed.call(PATH_PH_ROCKFACE,   "Cliff_D2_R_BarbTie",    Vector3(25.5, -14.0, dz - 30.0),   Vector3(0.0, -48.0, 0.0),  Vector3(3.6, 3.6, 3.6), false)
	embed.call(PATH_CLIFF_MESA,    "Cliff_D2_R_VillShelf",  Vector3(58.0, -20.0, dz - 84.0),   Vector3(0.0, -145.0, 0.0), Vector3(1.65, 1.10, 1.55), false)
	embed.call(PATH_CLIFF_OVERHANG,"Cliff_D2_R_MidCrag",    Vector3(84.0, -10.0, dz - 134.0),  Vector3(0.0, 148.0, 0.0),  Vector3(1.95, 1.45, 1.75), false)
	embed.call(PATH_CLIFF_WALL,    "Cliff_D2_R_FarStep",    Vector3(106.0, -4.0, dz - 195.0),  Vector3(0.0, -135.0, 0.0), Vector3(2.3, 1.7, 2.1), false)

	for idx_p in [
		[Vector3(-155.0, -12.0, dz - 210.0), Vector3(0.0, 22.0, 0.0), Vector3(1.65, 1.15, 1.45)],
		[Vector3(-92.0, -16.0, dz - 255.0), Vector3(0.0, -18.0, 0.0), Vector3(1.80, 1.10, 1.55)],
		[Vector3(96.0, -14.0, dz - 245.0), Vector3(0.0, 152.0, 0.0), Vector3(1.75, 1.18, 1.50)],
		[Vector3(168.0, -12.0, dz - 195.0), Vector3(0.0, -34.0, 0.0), Vector3(1.65, 1.25, 1.45)],
	]:
		embed.call(PATH_CLIFF_PEAK, "FarGorgePeak", idx_p[0], idx_p[1], idx_p[2], false)


# =========================================================================
# ZONE 1 — IRON WARD COURTYARD, OCTAGONAL ARENA & CLIFFSIDE SKY-PIER
# =========================================================================
func _build_zone1_courtyard_and_skypier(root: Node3D, refs: Dictionary) -> void:
	var z1 := Node3D.new()
	z1.name = "Zone1_IronWardCourtyard"
	root.add_child(z1)

	# Handcrafted Blender 5.3 Courtyard & Octagonal Sparring Ring (exact same D1_* PBR library!)
	_spawn_glb(PATH_COURTYARD_ARENA, "ValenCourtyardArena", Vector3(0.0, COURTYARD_Y, COURTYARD_Z), Vector3.ZERO, Vector3.ONE, z1, true)

	# Seamless flush sandstone threshold slab bridging Courtyard North Archway (Z=+21.0) into D1 Grand Steps (Z=+20.86)
	var thresh := MeshInstance3D.new()
	thresh.name = "CourtyardToD1Threshold"
	var tbox := BoxMesh.new()
	tbox.size = Vector3(5.6, 0.24, 2.2)
	thresh.mesh = tbox
	thresh.position = Vector3(0.0, COURTYARD_Y - 0.11, 20.9)
	thresh.material_override = _mats["D1_Steps"]
	z1.add_child(thresh)

	# Iron Ward Banners flanking the Courtyard North Archway & Sparring Arena!
	for bspec in [
		[Vector3(-3.6, COURTYARD_Y, 22.8), Vector3(0.0, 12.0, 0.0), 0.96],
		[Vector3( 3.6, COURTYARD_Y, 22.8), Vector3(0.0, -12.0, 0.0), 0.96],
		[Vector3(-6.8, COURTYARD_Y, 35.5), Vector3(0.0, 86.0, 0.0), 0.92],
		[Vector3( 6.8, COURTYARD_Y, 35.5), Vector3(0.0, -86.0, 0.0), 0.92],
	]:
		_spawn_glb(PATH_BANNER, "IronWardBanner", bspec[0], bspec[1], Vector3.ONE * float(bspec[2]), z1)

	# Moored "The Ashen Reed" floating beside the East Cliffside Sky-Pier!
	var ship_pivot := Node3D.new()
	ship_pivot.name = "TheAshenReedPivot"
	ship_pivot.position = Vector3(31.8, refs["ashen_reed_base_y"], 35.5)
	ship_pivot.rotation_degrees = Vector3(0.0, -8.0, 0.0)
	z1.add_child(ship_pivot)
	var ship_inst := _spawn_glb(PATH_ASHEN_REED, "TheAshenReed", Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 1.15, ship_pivot)
	if ship_inst:
		_boost_ship_emissives(ship_inst)
	refs["ashen_reed"] = ship_pivot

	# Pale Tithe Dreadnought Omen (hidden until Eclipse Cutscene!)
	var dread := Node3D.new()
	dread.name = "PaleTitheDreadnoughtOmen"
	dread.position = Vector3(44.0, 96.0, -120.0)
	dread.rotation_degrees = Vector3(8.0, -32.0, -4.0)
	dread.visible = false
	z1.add_child(dread)
	var dread_inst := _spawn_glb(PATH_DREADNOUGHT, "PaleTitheDreadnought", Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 1.45, dread)
	if dread_inst:
		_boost_ship_emissives(dread_inst)
	refs["dreadnought"] = dread

	# Sky-Pier Capstan, Parapet Watch-Beacon Light & PHYSICAL LAMP OIL FLASKS CRATE (Pickable Quest Prop!)
	_spawn_glb(PATH_VALEN_CAPSTAN, "SkyPierCapstan", Vector3(20.6, COURTYARD_Y, 38.6), Vector3(0.0, 28.0, 0.0), Vector3.ONE * 0.95, z1)

	var watch_light := OmniLight3D.new()
	watch_light.name = "WatchBeaconLight"
	watch_light.position = Vector3(23.8, COURTYARD_Y + 1.85, 35.7)
	watch_light.light_color = Color(1.0, 0.60, 0.22)
	watch_light.light_energy = 0.65
	watch_light.omni_range = 14.0
	watch_light.shadow_enabled = false
	z1.add_child(watch_light)
	refs["watch_light"] = watch_light

	# Physical Lamp Oil Supply Crate for Old Harl (glows subtly until Kael picks up the oil flasks!)
	var oil_root := Node3D.new()
	oil_root.name = "CourtyardOilFlaskPickup"
	oil_root.position = refs["oil_pickup_pos"]
	z1.add_child(oil_root)
	_spawn_glb(PATH_VALEN_OIL_CRATE, "OilSupplyCrate", Vector3.ZERO, Vector3(0.0, -22.0, 0.0), Vector3.ONE * 1.0, oil_root)
	_spawn_glb(PATH_PH_BOTTLES, "AmberOilFlasks_A", Vector3(0.0, 0.56, 0.0), Vector3(0.0, 18.0, 0.0), Vector3.ONE * 1.25, oil_root)
	var oil_glow := OmniLight3D.new()
	oil_glow.name = "OilPickupGlint"
	oil_glow.position = Vector3(0.0, 1.05, 0.0)
	oil_glow.light_color = Color(1.0, 0.78, 0.36)
	oil_glow.light_energy = 1.65
	oil_glow.omni_range = 4.8
	oil_glow.shadow_enabled = false
	oil_root.add_child(oil_glow)
	refs["oil_pickup_node"] = oil_root

	# Courtyard Poly Haven Props & Warm Unshadowed Lanterns (distance-culled in "courtyard" group!)
	var c_clutter := Node3D.new()
	c_clutter.name = "CourtyardDetailClutter"
	z1.add_child(c_clutter)
	refs["cull_groups"]["courtyard"].append(c_clutter)
	_spawn_glb(PATH_PH_BARREL, "CourtBarrel_1", Vector3(-13.8, COURTYARD_Y, 41.2), Vector3(0, 20, 0), Vector3.ONE * 1.08, c_clutter)
	_spawn_glb(PATH_PH_CRATE_02, "CourtCrate_1", Vector3(-13.2, COURTYARD_Y, 42.5), Vector3(0, -14, 0), Vector3.ONE * 1.05, c_clutter)
	_spawn_glb(PATH_PH_CRATE, "CourtCrate_2", Vector3(-13.2, COURTYARD_Y + 0.48, 42.5), Vector3(0, 22, 0), Vector3.ONE * 0.92, c_clutter)
	_spawn_glb(PATH_PH_VASE, "CourtVase_W", Vector3(-4.2, COURTYARD_Y, 22.0), Vector3(0, 35, 0), Vector3.ONE * 1.45, c_clutter)
	_spawn_glb(PATH_PH_VASE, "CourtVase_E", Vector3( 4.2, COURTYARD_Y, 22.0), Vector3(0, -45, 0), Vector3.ONE * 1.45, c_clutter)
	for lpos in [
		Vector3(-4.8, COURTYARD_Y, 23.2), Vector3(4.8, COURTYARD_Y, 23.2),
		Vector3(15.2, COURTYARD_Y, 31.6), Vector3(15.2, COURTYARD_Y, 39.6),
		Vector3(-9.2, COURTYARD_Y, 39.2),
	]:
		_spawn_glb(PATH_PH_LANTERN, "CourtLantern", lpos + Vector3(0.0, 0.05, 0.0), Vector3.ZERO, Vector3.ONE * 1.45, c_clutter)
	# Single warm pooled Courtyard fill lights (3 instead of 5 -> saves clustered light cost!)
	for lpos in [Vector3(0.0, COURTYARD_Y + 2.2, 23.2), Vector3(15.2, COURTYARD_Y + 1.6, 35.6), Vector3(-9.2, COURTYARD_Y + 1.4, 39.2)]:
		var ol := OmniLight3D.new()
		ol.position = lpos
		ol.light_color = Color(1.0, 0.74, 0.36)
		ol.light_energy = 1.65
		ol.omni_range = 11.5
		ol.shadow_enabled = false
		c_clutter.add_child(ol)
		refs["monument_lights"].append(ol)
	_disable_shadows_recursive(c_clutter)

	# Courtyard Iron Ward Trainees (distinct clothed merchant rig with Iron Ward steel-slate tint — zero Orrik clone!)
	var dain := _spawn_valen_npc(
		z1, &"ward_trainee_1", "WARD RECRUIT DAIN", ValenTownNPC.Role.IDLE_WATCH,
		CHAR_MERCHANT, Vector3(-6.8, COURTYARD_Y, 27.2), 148.0,
		Color(0.76, 0.80, 0.88), 0.98, "[E] Speak with Ward Recruit Dain"
	)
	var corin := _spawn_valen_npc(
		z1, &"ward_trainee_2", "WARD WATCHMAN CORIN", ValenTownNPC.Role.IDLE_WATCH,
		CHAR_MERCHANT, Vector3(14.0, COURTYARD_Y, 32.8), -74.0,
		Color(0.84, 0.80, 0.76), 1.01, "[E] Speak with Ward Watchman Corin"
	)
	refs["villager_npcs"].append(dain)
	refs["villager_npcs"].append(corin)
	refs["cull_groups"]["courtyard"].append(dain)
	refs["cull_groups"]["courtyard"].append(corin)


# =========================================================================
# ZONE 2 — DISTRICT 1: POOR QUARTER MARKET PLAZA (Open North & South!)
# =========================================================================
func _build_zone2_district1_market(root: Node3D, refs: Dictionary) -> void:
	var z2 := Node3D.new()
	z2.name = "Zone2_District1Market"
	root.add_child(z2)

	# Open Grand Steps & Plaza (Rear Door stripped -> open straight into Courtyard!) + Open North Bridge Arch!
	_spawn_glb(PATH_D1_PLAZA_OPEN, "GrandStepsAndMarketPlaza_Open", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, z2, true)
	_spawn_glb(PATH_BRIDGE_ARCH, "NorthBridgeArchToD2", Vector3(0.0, 0.0, -51.0), Vector3.ZERO, Vector3.ONE, z2, true)

	# Seamless flush flagstone archway connector floor joining D1 North Bridge Arch (Z=-51) into D2 South Portal (Z=-56.4)
	var conn := MeshInstance3D.new()
	conn.name = "D1ToD2ArchConnector"
	var cbox := BoxMesh.new()
	cbox.size = Vector3(8.0, 0.40, 7.2)
	conn.mesh = cbox
	conn.position = Vector3(0.0, -0.19, -54.0)
	conn.material_override = _mats["D1_Cobble"]
	z2.add_child(conn)

	# Tovin's Open-Air Stone Forge on left upper terrace (Y = +4.20)
	var forge := _spawn_glb(PATH_FORGE, "TovinOpenAirForge", Vector3(-7.45, 4.2, 6.2), Vector3(0.0, -8.0, 0.0), Vector3.ONE, z2, true)
	if forge:
		_spawn_glb(PATH_PH_BARREL, "ForgeQuenchBarrel", Vector3(0.95, 0.08, -2.30), Vector3(0, 22, 0), Vector3.ONE * 1.04, forge)
		_spawn_glb(PATH_PH_CRATE_02, "ForgeToolCrate", Vector3(1.25, 0.08, 2.38), Vector3(0, 14, 0), Vector3.ONE * 0.92, forge)
		_spawn_glb(PATH_PH_LANTERN, "ForgeHangingLantern", Vector3(2.02, 2.15, -1.85), Vector3.ZERO, Vector3.ONE * 1.15, forge)

		var fl := OmniLight3D.new()
		fl.name = "ForgeHearthFireLight"
		fl.position = Vector3(0.35, 1.48, -0.35)
		fl.light_color = Color(1.0, 0.38, 0.08)
		fl.light_energy = 2.65
		fl.omni_range = 10.5
		fl.omni_attenuation = 1.45
		fl.shadow_enabled = false
		forge.add_child(fl)
		refs["forge_light"] = fl

		_add_forge_smoke_and_embers(forge, refs)

	# Multi-Tiered Valen Houses stepping solidly up both rocky sandstone canyon shelves (ZERO floating houses!)
	var h_root := Node3D.new()
	h_root.name = "TieredValenHouses"
	z2.add_child(h_root)

	# Continuous dressed sandstone terrace retaining walls grounding Tier-2 & Tier-3 houses into the canyon walls!
	for rspec in [
		[Vector3(8.2, 1.95, 9.6), Vector3(7.4, 4.6, 8.2)],     # Foundation pier under Right Foreground Tower House
		[Vector3(-19.2, 1.25, -26.0), Vector3(7.5, 4.4, 44.0)], # West Tier-2 Retaining Terrace
		[Vector3( 19.2, 1.25, -26.0), Vector3(7.5, 4.4, 44.0)], # East Tier-2 Retaining Terrace
		[Vector3(-25.4, 5.45, -25.0), Vector3(7.8, 5.2, 34.0)], # West Tier-3 Retaining Terrace
		[Vector3( 25.4, 5.45, -25.0), Vector3(7.8, 5.2, 34.0)], # East Tier-3 Retaining Terrace
	]:
		var rw := MeshInstance3D.new()
		var rbox := BoxMesh.new(); rbox.size = rspec[1]
		rw.mesh = rbox; rw.position = rspec[0]
		rw.material_override = _mats["D1_Sandstone"]
		rw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		h_root.add_child(rw)

	var placements := [
		[PATH_H_TOWER,   Vector3(7.65, 4.2, 9.4),    -86.0, 1.04, true],
		[PATH_H_TERRACE, Vector3(11.8, 4.2, 16.5),   -12.0, 1.00, true],
		[PATH_H_GABLE,   Vector3(-12.8, 4.2, 16.2),   18.0, 0.96, true],
		[PATH_H_GABLE,   Vector3(-12.6, 0.0, -5.8),   84.0, 1.04, true],
		[PATH_H_SHOP,    Vector3(-13.1, 0.0, -14.2),  92.0, 1.02, true],
		[PATH_H_INN,     Vector3(-13.4, 0.0, -23.0),  88.0, 1.00, true],
		[PATH_H_TERRACE, Vector3(-13.2, 0.0, -32.2),  94.0, 1.05, true],
		[PATH_H_SHOP,    Vector3(-13.0, 0.0, -40.8),  86.0, 1.00, true],
		[PATH_H_SHOP,    Vector3(12.8, 0.0, -5.5),   -88.0, 1.04, true],
		[PATH_H_INN,     Vector3(13.2, 0.0, -14.8),  -92.0, 1.05, true],
		[PATH_H_GABLE,   Vector3(13.3, 0.0, -24.2),  -86.0, 1.02, true],
		[PATH_H_TERRACE, Vector3(13.1, 0.0, -33.2),  -94.0, 1.04, true],
		[PATH_H_INN,     Vector3(13.0, 0.0, -42.2),  -88.0, 0.98, true],
		# Tier 2 houses seated solidly on Tier-2 sandstone terraces (Y = 3.25)
		[PATH_H_GABLE,   Vector3(-17.8, 3.20, -7.2),   74.0, 1.08, false],
		[PATH_H_TOWER,   Vector3(-19.4, 3.20, -16.8),  88.0, 1.02, false],
		[PATH_H_TERRACE, Vector3(-19.6, 3.20, -26.5),  94.0, 1.06, false],
		[PATH_H_INN,     Vector3(-19.2, 3.20, -36.5),  85.0, 1.04, false],
		[PATH_H_GABLE,   Vector3(-18.6, 3.20, -45.5),  90.0, 1.00, false],
		[PATH_H_INN,     Vector3(18.6, 3.20, -7.8),   -82.0, 1.06, false],
		[PATH_H_TOWER,   Vector3(19.5, 3.20, -18.2),  -90.0, 1.04, false],
		[PATH_H_GABLE,   Vector3(19.4, 3.20, -28.0),  -86.0, 1.04, false],
		[PATH_H_TERRACE, Vector3(19.2, 3.20, -37.8),  -92.0, 1.04, false],
		[PATH_H_SHOP,    Vector3(18.8, 3.20, -46.2),  -88.0, 1.02, false],
		# Tier 3 crown houses seated solidly on Tier-3 sandstone terraces (Y = 7.75)
		[PATH_H_TERRACE, Vector3(-25.4, 7.75, -13.5),  82.0, 1.06, false],
		[PATH_H_GABLE,   Vector3(-25.8, 7.75, -25.0),  92.0, 1.05, false],
		[PATH_H_TERRACE, Vector3(-25.2, 7.75, -37.0),  86.0, 1.04, false],
		[PATH_H_GABLE,   Vector3(25.4, 7.75, -12.8),  -84.0, 1.06, false],
		[PATH_H_TERRACE, Vector3(25.8, 7.75, -24.5),  -92.0, 1.06, false],
		[PATH_H_TOWER,   Vector3(25.2, 7.75, -36.8),  -86.0, 1.02, false],
	]
	for i in range(placements.size()):
		var p = placements[i]
		var hnode := _spawn_glb(p[0], "ValenHouse_%02d" % i, p[1], Vector3(0.0, float(p[2]), 0.0), Vector3.ONE * float(p[3]), h_root, true)
		if hnode and not bool(p[4]):
			_disable_shadows_recursive(hnode)

	# Centered Aldric Bronze Monument on matching Dark Antique Bronze + Weathered Carved Stone Podium!
	var plinth := _spawn_glb(PATH_ALDRIC_PLINTH, "AldricCarvedPlinth", Vector3(0.0, 0.0, -18.5), Vector3.ZERO, Vector3.ONE * 1.04, z2, true)
	if plinth:
		_restyle_aldric_plinth_monument(plinth)
		var socket := Marker3D.new()
		socket.name = "AldricStatueSocket"
		socket.position = Vector3(0.0, 2.835, 0.0)
		plinth.add_child(socket)
		_spawn_glb(PATH_ALDRIC_STATUE_T2, "AldricBronzeStatue_T2", Vector3(-0.21, 0.0, 0.0), Vector3.ZERO, Vector3.ONE * 0.96, socket, false)
		for lp in [Vector3(1.55, 2.55, 1.35), Vector3(-1.55, 2.55, -1.35)]:
			var ul := OmniLight3D.new()
			ul.position = lp
			ul.light_color = Color(1.0, 0.78, 0.48)
			ul.light_energy = 1.25
			ul.omni_range = 8.5
			ul.shadow_enabled = false
			plinth.add_child(ul)
			refs["monument_lights"].append(ul)

	# Market Stalls, Carts & Canopies (detail prop clutter grouped for clean 60-FPS distance culling!)
	var d1_clutter := Node3D.new()
	d1_clutter.name = "D1MarketDetailClutter"
	z2.add_child(d1_clutter)
	refs["cull_groups"]["d1"].append(d1_clutter)

	var stalls := [
		[PATH_STALL_CLOTH, "cloth_spice", Vector3(-7.6, 0.0, -6.8),   78.0, 1.02],
		[PATH_STALL_APOTH, "apothecary",  Vector3(-8.2, 0.0, -14.6),  92.0, 1.02], # Maren's Spice & Cider Stall
		[PATH_STALL_OIL,   "oil_rigging", Vector3(-8.4, 0.0, -23.2),  86.0, 1.04], # Old Harl's Oil & Rigging Emporium
		[PATH_STALL_CLOTH, "cloth_spice", Vector3(-8.0, 0.0, -32.0),  94.0, 1.00],
		[PATH_STALL_APOTH, "apothecary",  Vector3(-7.8, 0.0, -40.5),  84.0, 1.00],
		[PATH_STALL_OIL,   "oil_rigging", Vector3( 7.4, 0.0, -4.6),  -74.0, 1.02],
		[PATH_STALL_CLOTH, "cloth_spice", Vector3( 8.2, 0.0, -12.8), -92.0, 1.04],
		[PATH_STALL_APOTH, "apothecary",  Vector3( 8.4, 0.0, -22.5), -86.0, 1.02],
		[PATH_STALL_OIL,   "oil_rigging", Vector3( 8.2, 0.0, -31.8), -94.0, 1.02],
		[PATH_STALL_CLOTH, "cloth_spice", Vector3( 7.8, 0.0, -40.8), -84.0, 1.00],
	]
	for i in range(stalls.size()):
		var st = stalls[i]
		var sn := _spawn_glb(st[0], "MarketStall_%02d" % i, st[2], Vector3(0.0, float(st[3]), 0.0), Vector3.ONE * float(st[4]), z2, true, true)
		if sn:
			_populate_stall_props(sn, d1_clutter, st[1], i)
	_disable_shadows_recursive(d1_clutter)

	# Physical Quest Item Props on Harl's & Maren's Counters (Visibly react as Kael completes quests!)
	# 1. Delivered Lamp Oil Flasks on Harl's counter (hidden until Kael delivers the Courtyard Oil Flasks!)
	var deliv_oil := Node3D.new()
	deliv_oil.name = "HarlDeliveredOilFlasks"
	deliv_oil.position = Vector3(-7.45, 0.98, -22.8)
	deliv_oil.visible = false
	z2.add_child(deliv_oil)
	_spawn_glb(PATH_PH_BOTTLES, "DeliveredOilBottles", Vector3.ZERO, Vector3(0, 14, 0), Vector3.ONE * 1.25, deliv_oil)
	var deliv_l := OmniLight3D.new()
	deliv_l.position = Vector3(0.0, 0.75, 0.0)
	deliv_l.light_color = Color(1.0, 0.74, 0.30)
	deliv_l.light_energy = 1.9
	deliv_l.omni_range = 6.5
	deliv_l.shadow_enabled = false
	deliv_oil.add_child(deliv_l)
	refs["harl_delivered_oil_node"] = deliv_oil

	# 2. Shimmering Brass Spyglass Lens resting on Harl's counter (disappears when Kael collects it!)
	var lens_prop := _make_brass_spyglass_mesh("HarlBenchSpyglassLens")
	lens_prop.position = Vector3(-7.52, 1.02, -23.75)
	lens_prop.rotation_degrees = Vector3(0.0, 32.0, 0.0)
	z2.add_child(lens_prop)
	refs["harl_lens_prop"] = lens_prop

	# 3. Two Steaming Stoneware Cider Cups on Maren's counter (disappear when Kael collects them!)
	var cider_prop := _make_steaming_cider_cups_node("MarenCounterCiderCups")
	cider_prop.position = Vector3(-7.35, 0.99, -14.2)
	z2.add_child(cider_prop)
	refs["maren_cider_prop"] = cider_prop

	# Wooden Draft Carts
	for ci in range(3):
		var cdef = [
			["DraftCart_PlazaRight", Vector3(4.55, 0.0, -13.2), Vector3(0.0, -38.0, 0.0), 1.05],
			["DraftCart_PlazaLeft",  Vector3(-4.65, 0.0, -27.5), Vector3(0.0, 24.0, 0.0), 1.02],
			["DraftCart_NorthGate",  Vector3(3.40, 0.0, -43.0), Vector3(0.0, -162.0, 0.0), 1.00],
		][ci]
		var cn := _spawn_glb(PATH_DRAFT_CART, cdef[0], cdef[1], cdef[2], Vector3.ONE * float(cdef[3]), z2, true)
		if cn:
			_populate_cart_props(cn, ci)

	# Heavy Folded Overhead Linen Street Canopies
	for i in range(6):
		var cp = [
			[Vector3(-4.0, 11.6, 5.4),   Vector3(0.0, 14.0, -11.0), Vector3(1.16, 1.0, 1.15)],
			[Vector3(-0.4, 8.2, -9.8),   Vector3(0.0, -6.0, 3.0),   Vector3(1.40, 1.0, 1.06)],
			[Vector3( 0.5, 8.8, -16.2),  Vector3(0.0, 7.0, -2.5),   Vector3(1.44, 1.0, 1.04)],
			[Vector3(-0.2, 8.4, -25.4),  Vector3(0.0, -5.0, 2.0),   Vector3(1.46, 1.0, 1.10)],
			[Vector3( 0.3, 9.0, -34.6),  Vector3(0.0, 6.0, -2.0),   Vector3(1.44, 1.0, 1.04)],
			[Vector3( 0.0, 9.5, -43.5),  Vector3(0.0, -4.0, 1.5),   Vector3(1.40, 1.0, 1.02)],
		][i]
		_spawn_glb(PATH_CANOPY, "StreetCanopy_%02d" % i, cp[0], cp[1], cp[2], z2, true, true)

	# Quarter Memorial Chime Shrine
	var shrine := Node3D.new()
	shrine.name = "QuarterMemorialChimeShrine"
	shrine.position = CHIME_POS
	z2.add_child(shrine)
	var dais := MeshInstance3D.new()
	var dcm := CylinderMesh.new()
	dcm.top_radius = 1.45; dcm.bottom_radius = 1.72; dcm.height = 0.24; dcm.radial_segments = 8
	dais.mesh = dcm; dais.position = Vector3(0.0, 0.12, 0.0); dais.material_override = _mats["D1_SandstoneTrim"]
	shrine.add_child(dais)
	_spawn_glb(PATH_VALEN_CHIME, "ValenMemorialChime", Vector3(0.0, 0.22, 0.0), Vector3(0.0, -28.0, 0.0), Vector3.ONE, shrine)
	var cl := OmniLight3D.new()
	cl.position = Vector3(-0.35, 1.95, 0.65); cl.light_color = Color(1.0, 0.78, 0.42); cl.light_energy = 1.45; cl.omni_range = 7.5; cl.shadow_enabled = false
	shrine.add_child(cl)
	refs["monument_lights"].append(cl)

	# Mini-Quest: 3 Unlit Poor Quarter Oil Braziers ("Lantern-Lighter's Round")!
	for bdef in BRAZIER_SPOTS:
		var bid: String = bdef["id"]
		var bpos: Vector3 = bdef["pos"]
		var bnode := _spawn_glb(PATH_BRAZIER, "OilBrazier_" + bid, bpos, Vector3.ZERO, Vector3.ONE, z2, true)
		if bnode:
			var flame_root := Node3D.new()
			flame_root.name = "BrazierFlameFX"
			flame_root.position = Vector3(0.0, 1.28, 0.0)
			flame_root.visible = false
			bnode.add_child(flame_root)
			var f_core := MeshInstance3D.new()
			var fsm := SphereMesh.new()
			fsm.radius = 0.22; fsm.height = 0.46; fsm.radial_segments = 12; fsm.rings = 8
			f_core.mesh = fsm; f_core.material_override = _mats["D1_Ember"]; f_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			flame_root.add_child(f_core)
			var bl := OmniLight3D.new()
			bl.position = Vector3(0.0, 0.35, 0.0); bl.light_color = Color(1.0, 0.56, 0.18); bl.light_energy = 2.8; bl.omni_range = 10.5; bl.shadow_enabled = false
			flame_root.add_child(bl)
			refs["braziers"][bid] = {"root": bnode, "fx": flame_root, "light": bl, "pos": bpos, "label": bdef["label"]}

	# Upper-House 80% First Marrow Tax Edict Board beside North Bridge Arch
	_spawn_glb(PATH_EDICT_BOARD, "UpperHouseTaxEdictBoard", EDICT_BOARD_POS, Vector3(0.0, 26.0, 0.0), Vector3.ONE, z2, true)

	# District 1 NPCs: 1 Un-tinted Harl + Distinct Clothed Tovin & Maren + 3 Living Voiced Valen Citizens (ZERO Varn/Orrik/Sera clones!)
	var npc_h := _spawn_valen_npc(z2, &"npc_harl", "OLD HARL", ValenTownNPC.Role.STALL_KEEPER, CHAR_HARL, Vector3(-6.15, 0.0, -23.2), 88.0, Color.WHITE, 1.0, "[E] Speak with Old Harl")
	var npc_t := _spawn_valen_npc(z2, &"npc_tovin", "TOVIN — IRONSMITH", ValenTownNPC.Role.STALL_KEEPER, CHAR_MERCHANT, Vector3(-5.85, 4.2, 5.85), 82.0, Color(0.72, 0.68, 0.65), 1.04, "[E] Hone Blade at Tovin's Smithy")
	var npc_m := _spawn_valen_npc(z2, &"npc_maren", "MAREN — PROVISIONER", ValenTownNPC.Role.STALL_KEEPER, CHAR_MERCHANT, Vector3(-6.25, 0.0, -14.6), 92.0, Color(1.06, 0.84, 0.72), 0.92, "[E] Visit Maren's Spice & Cider Stall")
	refs["npc_harl"] = npc_h; refs["npc_tovin"] = npc_t; refs["npc_maren"] = npc_m
	refs["cull_groups"]["d1"].append(npc_h); refs["cull_groups"]["d1"].append(npc_t); refs["cull_groups"]["d1"].append(npc_m)

	# 3 Living Voiced Market Townsfolk (lore barks from existing .wavs — culled when far from D1!)
	for d1v in [
		_spawn_valen_npc(z2, &"villager_walk_1", "CANYON WEAVER", ValenTownNPC.Role.IDLE_WATCH, CHAR_MERCHANT, Vector3(5.4, 0.0, -9.8), -96.0, Color(0.98, 0.88, 0.74), 0.95, "[E] Speak with Canyon Weaver"),
		_spawn_valen_npc(z2, &"villager_chat_a", "QUARTER MASON", ValenTownNPC.Role.IDLE_WATCH, CHAR_MERCHANT, Vector3(5.6, 0.0, -26.4), -110.0, Color(0.84, 0.82, 0.76), 0.99, "[E] Speak with Quarter Mason"),
		_spawn_valen_npc(z2, &"villager_rail_1", "CANYON SPOTTER", ValenTownNPC.Role.IDLE_WATCH, CHAR_MERCHANT, Vector3(-5.2, 0.0, -41.5), 42.0, Color(0.82, 0.88, 0.94), 0.97, "[E] Speak with Canyon Spotter"),
	]:
		refs["villager_npcs"].append(d1v)
		refs["cull_groups"]["d1"].append(d1v)


# =========================================================================
# ZONE 3 — DISTRICT 2: VIADUCT OVERLOOK, HANDCRAFTED SERA STEPS & BARBICAN
# =========================================================================
func _build_zone3_district2_viaduct(root: Node3D, refs: Dictionary) -> void:
	var z3 := Node3D.new()
	z3.name = "Zone3_District2Viaduct"
	z3.position = Vector3(0.0, 0.0, D2_Z_OFFSET)
	root.add_child(z3)

	# 1. Open South Bridgehead Plaza (Iron Gate stripped -> opens straight into D1 North Bridge Arch!)
	_spawn_glb(PATH_D2_SOUTH_OPEN, "SouthApproachPlaza_Open", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, z3)

	# 2. Glitch-Free Non-Overlapping Viaduct Spans (stops cleanly at Barbican front Z=-24 -> ZERO parapet overlap/clipping!)
	for z_off in [15.0, 7.2, -0.6, -8.4, -16.2]:
		_spawn_glb(PATH_SPAN, "ViaductSpan_%d" % int(z_off * 10), Vector3(0.0, 0.0, z_off), Vector3.ZERO, Vector3.ONE, z3)

	# 3. Barbican Gatehouse & Deep Grounded Anchors
	var gate := _spawn_glb(PATH_BARBICAN, "BarbicanGatehouse", Vector3(0.0, 0.0, -24.0), Vector3.ZERO, Vector3.ONE, z3)
	if gate:
		_apply_wind_shader_to_named_meshes(gate, "Tapestr", TEX_TAPESTRY, true)
	_spawn_glb(PATH_BARBICAN_ANCHORS, "BarbicanFoundationAnchors", Vector3(0.0, 0.0, -24.0), Vector3.ZERO, Vector3.ONE, z3)

	var back_mi := MeshInstance3D.new()
	back_mi.name = "InnerTunnelBackdrop"
	var bm := BoxMesh.new(); bm.size = Vector3(11.0, 6.0, 0.6)
	back_mi.mesh = bm; back_mi.position = Vector3(0.0, 3.0, -35.5)
	var bmat := StandardMaterial3D.new(); bmat.albedo_color = Color(0.46, 0.36, 0.26); bmat.roughness = 0.92
	back_mi.material_override = bmat
	z3.add_child(back_mi)

	var tl := OmniLight3D.new()
	tl.name = "GatehouseTunnelTorch"; tl.position = Vector3(0.0, 3.4, -27.2)
	tl.light_color = Color(1.0, 0.60, 0.24); tl.light_energy = 5.0; tl.omni_range = 15.0; tl.omni_attenuation = 1.4; tl.shadow_enabled = false
	z3.add_child(tl)
	refs["torch_light"] = tl

	# 4. HANDCRAFTED OPEN 3-TIER WEATHERED SANDSTONE OVERLOOK STONE STEPS FOR SERA (ZERO boxy desk + Solid Stepped Colliders!)
	var steps_node := _spawn_glb(PATH_SERA_STEPS, "SeraOverlookStoneSteps", Vector3(-5.8, 0.02, 22.8), Vector3(0.0, 32.0, 0.0), Vector3.ONE, z3, true)
	if steps_node:
		refs["sera_steps_node"] = steps_node
		# Solid stepped Jolt collision matching all 3 sandstone tiers & cheek-walls so Kael NEVER clips inside the steps!
		var sc_body := StaticBody3D.new()
		sc_body.name = "SeraStepsCollision"
		sc_body.collision_layer = 1; sc_body.collision_mask = 0
		steps_node.add_child(sc_body)
		for sb in [
			[Vector3(0.0, 0.01, -0.44), Vector3(3.64, 0.08, 0.88)],  # Lower apron tread (top Y=+0.05)
			[Vector3(0.0, 0.22,  0.42), Vector3(3.68, 0.44, 0.88)],  # Middle seating step (top Y=+0.44)
			[Vector3(0.0, 0.43,  1.32), Vector3(3.68, 0.86, 0.92)],  # Upper step + back lip (top Y=+0.86)
			[Vector3(-2.04, 0.25, -0.24), Vector3(0.54, 0.50, 0.94)], # Left cheek low
			[Vector3( 2.04, 0.25, -0.24), Vector3(0.54, 0.50, 0.94)], # Right cheek low
			[Vector3(-2.04, 0.40,  0.58), Vector3(0.56, 0.80, 0.92)], # Left cheek mid
			[Vector3( 2.04, 0.40,  0.58), Vector3(0.56, 0.80, 0.92)], # Right cheek mid
			[Vector3(-2.04, 0.56,  1.38), Vector3(0.62, 1.12, 0.92)], # Left cheek high
			[Vector3( 2.04, 0.56,  1.38), Vector3(0.62, 1.12, 0.92)], # Right cheek high
		]:
			var cs := CollisionShape3D.new()
			var bx := BoxShape3D.new(); bx.size = sb[1]
			cs.shape = bx; cs.position = sb[0]
			sc_body.add_child(cs)
		# Twin warm brass oil lanterns atop the low carved cheek-wall piers!
		_spawn_glb(PATH_PH_LANTERN, "StepsLantern_L", Vector3(-2.04, 1.13, 1.38), Vector3(0, 18, 0), Vector3.ONE * 1.25, steps_node)
		_spawn_glb(PATH_PH_LANTERN, "StepsLantern_R", Vector3( 2.04, 1.13, 1.38), Vector3(0, -24, 0), Vector3.ONE * 1.25, steps_node)
		var sl := OmniLight3D.new()
		sl.position = Vector3(1.85, 1.75, 1.15); sl.light_color = Color(1.0, 0.72, 0.34); sl.light_energy = 1.65; sl.omni_range = 9.0; sl.shadow_enabled = false
		steps_node.add_child(sl)
		refs["monument_lights"].append(sl)

		# Physical Gift Props resting prominently on the Middle Stone Step between Kael & Sera (revealed in Golden Dusk!)
		var g_spy := _make_brass_spyglass_mesh("SeraStepsSpyglassGift")
		g_spy.position = Vector3(-0.02, 0.465, 0.30)
		g_spy.rotation_degrees = Vector3(0.0, -28.0, 0.0)
		g_spy.scale = Vector3.ONE * 1.18
		g_spy.visible = false
		steps_node.add_child(g_spy)
		refs["sera_gift_spyglass"] = g_spy

		var g_cid := _make_steaming_cider_cups_node("SeraStepsCiderGift")
		g_cid.position = Vector3(0.24, 0.465, 0.48)
		g_cid.scale = Vector3.ONE * 1.15
		g_cid.visible = false
		steps_node.add_child(g_cid)
		refs["sera_gift_cider"] = g_cid

		# Spawn Sera standing gracefully on the open lower stone apron facing the plaza & gorge (shifts to seated on middle step in GOLDEN_DUSK!)
		var sera_stand_world := steps_node.to_global(Vector3(-0.85, 0.04, -0.55))
		var sera_npc := _spawn_valen_npc(
			root, &"npc_sera", "SERA", ValenTownNPC.Role.IDLE_WATCH,
			CHAR_SERA, sera_stand_world, 32.0 + 78.0, Color.WHITE, 0.94, "[E] Talk to Sera"
		)
		refs["npc_sera"] = sera_npc

	# 5. Narrow Carved Canyon River + Frothy Cliff-Chute Waterfall + Mist Spray
	_build_d2_water_and_waterfall(z3, refs)

	# 6. First Marrow Plasma Pedestal Lanterns & Upper-House Banners
	_build_d2_lanterns_and_banners(z3, refs)

	# 7. Checkpoint Props (Grounded, Solid Collided) + Grounded Upright Toll Wardens + Interactive Oil Porter!
	_spawn_glb(PATH_BARRIER, "TollBoomBarrier", Vector3(0.15, 0.02, -17.5), Vector3.ZERO, Vector3.ONE, z3)
	_spawn_glb(PATH_OIL_CART_D2, "PoorQuarterOilCart", Vector3(1.65, 0.02, -13.2), Vector3(0.0, -14.0, 0.0), Vector3.ONE, z3)
	_spawn_glb(PATH_OIL_CART_D2, "SouthPlazaOilCart", Vector3(5.6, 0.02, 25.8), Vector3(0.0, -28.0, 0.0), Vector3.ONE, z3)

	# Upright Grounded Toll Wardens (distinct clothed rig + Upper-House ivory-steel armor tint, ZERO crouching hover!)
	var w_l := _spawn_valen_npc(z3, &"toll_warden_l", "UPPER-HOUSE TOLL WARDEN", ValenTownNPC.Role.IDLE_WATCH, CHAR_MERCHANT, Vector3(-2.75, 0.02, -7.8), 72.0, Color(0.92, 0.90, 0.84), 1.04, "[E] Speak with Toll Warden")
	var w_r := _spawn_valen_npc(z3, &"toll_warden_r", "UPPER-HOUSE TOLL WARDEN", ValenTownNPC.Role.IDLE_WATCH, CHAR_MERCHANT, Vector3( 2.75, 0.02, -9.8), -78.0, Color(0.92, 0.90, 0.84), 1.04, "[E] Speak with Toll Warden")
	var porter := _spawn_valen_npc(z3, &"villager_carrier_1", "OIL PORTER", ValenTownNPC.Role.IDLE_WATCH, CHAR_MERCHANT, Vector3(0.45, 0.02, -13.6), 22.0, Color(0.88, 0.80, 0.72), 0.97, "[E] Speak with Oil Porter")
	refs["villager_npcs"].append(w_l)
	refs["villager_npcs"].append(w_r)
	refs["villager_npcs"].append(porter)
	refs["npc_porter"] = porter
	refs["cull_groups"]["d2"].append(w_l)
	refs["cull_groups"]["d2"].append(w_r)
	refs["cull_groups"]["d2"].append(porter)
	if refs.get("npc_sera") != null:
		refs["cull_groups"]["d2"].append(refs["npc_sera"])

	# 8. Distant Ruined Aqueducts, Terraced Rooftops, Windmills & Massive Distant Sky-Caravel!
	var landmarks := Node3D.new()
	landmarks.name = "DistantWorldLandmarks"
	z3.add_child(landmarks)
	_spawn_glb(PATH_AQUEDUCT, "RuinedAqueduct_Left", Vector3(-54.0, unified_terrain_height(-54.0, D2_Z_OFFSET - 94.0) + 1.5, -94.0), Vector3(0, 24, 0), Vector3.ONE * 1.15, landmarks)
	_spawn_glb(PATH_AQUEDUCT, "RuinedAqueduct_Far", Vector3(38.0, unified_terrain_height(38.0, D2_Z_OFFSET - 148.0) + 1.0, -148.0), Vector3(0, -18, 0), Vector3.ONE * 1.30, landmarks)
	for hc in [[56.0, -82.0, 145.0, 1.15], [64.0, -88.0, 162.0, 1.08], [51.0, -90.0, 125.0, 1.02], [69.0, -94.0, 175.0, 1.12]]:
		var hy := unified_terrain_height(float(hc[0]), D2_Z_OFFSET + float(hc[1])) - 0.6
		_spawn_glb(PATH_HOUSE_DISTANT, "DistantTerraceHouse", Vector3(float(hc[0]), hy, float(hc[1])), Vector3(0, float(hc[2]), 0), Vector3.ONE * float(hc[3]), landmarks)
	_spawn_glb(PATH_WINDMILL, "DistantWindmill_R", Vector3(68.0, unified_terrain_height(68.0, D2_Z_OFFSET - 98.0) - 0.5, -98.0), Vector3(0, -135, 0), Vector3.ONE * 1.20, landmarks)
	_spawn_glb(PATH_WINDMILL, "DistantWindmill_L", Vector3(-76.0, unified_terrain_height(-76.0, D2_Z_OFFSET - 106.0) - 0.5, -106.0), Vector3(0, 42, 0), Vector3.ONE * 1.25, landmarks)

	var caravel := _spawn_glb(PATH_ASHEN_REED, "DistantSkyCaravel", refs["caravel_base_pos"], Vector3(2.0, -34.0, 1.5), Vector3.ONE * 2.95, root)
	if caravel: _disable_shadows_recursive(caravel)
	_disable_shadows_recursive(landmarks)
	refs["caravel"] = caravel


# =========================================================================
# PHYSICAL QUEST PROP BUILDERS (Spyglass Lens & Steaming Cider Cups)
# =========================================================================
func _make_brass_spyglass_mesh(nname: String) -> Node3D:
	var root := Node3D.new()
	root.name = nname
	var tube := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.042; cm.bottom_radius = 0.056; cm.height = 0.36; cm.radial_segments = 16
	tube.mesh = cm; tube.rotation_degrees = Vector3(0.0, 0.0, 90.0); tube.position = Vector3(0.0, 0.055, 0.0)
	tube.material_override = _mats["D1_Brass"]
	root.add_child(tube)

	var lens := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = 0.052; lm.bottom_radius = 0.052; lm.height = 0.025; lm.radial_segments = 16
	lens.mesh = lm; lens.rotation_degrees = Vector3(0.0, 0.0, 90.0); lens.position = Vector3(-0.18, 0.055, 0.0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.55, 0.82, 0.96); gmat.roughness = 0.08; gmat.metallic = 0.25
	gmat.emission_enabled = true; gmat.emission = Color(0.45, 0.78, 0.98); gmat.emission_energy_multiplier = 0.55
	lens.material_override = gmat
	root.add_child(lens)
	return root


func _make_steaming_cider_cups_node(nname: String) -> Node3D:
	var root := Node3D.new()
	root.name = nname
	var clay := StandardMaterial3D.new()
	clay.albedo_color = Color(0.54, 0.34, 0.22); clay.roughness = 0.72
	var cider := StandardMaterial3D.new()
	cider.albedo_color = Color(0.76, 0.36, 0.10); cider.roughness = 0.18
	cider.emission_enabled = true; cider.emission = Color(0.65, 0.28, 0.06); cider.emission_energy_multiplier = 0.35

	for off in [Vector3(-0.08, 0.0, 0.0), Vector3(0.09, 0.0, 0.05)]:
		var cup := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.052; cm.bottom_radius = 0.044; cm.height = 0.125; cm.radial_segments = 14
		cup.mesh = cm; cup.position = off + Vector3(0.0, 0.062, 0.0); cup.material_override = clay
		root.add_child(cup)
		var liq := MeshInstance3D.new()
		var lm := CylinderMesh.new()
		lm.top_radius = 0.046; lm.bottom_radius = 0.046; lm.height = 0.01; lm.radial_segments = 12
		liq.mesh = lm; liq.position = off + Vector3(0.0, 0.118, 0.0); liq.material_override = cider
		root.add_child(liq)

	# Delicate rising hot-cider steam wisps!
	var steam := GPUParticles3D.new()
	steam.position = Vector3(0.0, 0.14, 0.02)
	steam.amount = 10; steam.lifetime = 1.6
	steam.visibility_aabb = AABB(Vector3(-0.5, -0.1, -0.5), Vector3(1.0, 1.2, 1.0))
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 1.0, 0.0); pm.spread = 18.0
	pm.initial_velocity_min = 0.18; pm.initial_velocity_max = 0.34
	pm.gravity = Vector3.ZERO; pm.scale_min = 0.4; pm.scale_max = 1.0
	pm.color = Color(0.95, 0.90, 0.82, 0.26)
	steam.process_material = pm
	var qm := QuadMesh.new(); qm.size = Vector2(0.11, 0.11)
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smat.albedo_texture = _make_radial_soft_texture(Color(0.96, 0.92, 0.84, 0.34), 0.05, 0.95)
	qm.material = smat
	steam.draw_pass_1 = qm
	root.add_child(steam)
	return root


# =========================================================================
# FORGE FX, STALLS, D2 WATER, PLASMA LANTERNS, FOLIAGE, ORUN & COLLISION
# =========================================================================
func _add_forge_smoke_and_embers(forge: Node3D, refs: Dictionary) -> void:
	var fx_root := Node3D.new()
	fx_root.name = "ForgeParticles"
	forge.add_child(fx_root)
	refs["cull_groups"]["d1"].append(fx_root)

	var smoke := GPUParticles3D.new()
	smoke.position = Vector3(-1.35, 5.95, -0.35)
	smoke.amount = 54; smoke.lifetime = 5.0; smoke.preprocess = 2.5
	smoke.visibility_aabb = AABB(Vector3(-10, -1, -10), Vector3(20, 20, 20))
	var sp := ParticleProcessMaterial.new()
	sp.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; sp.emission_sphere_radius = 0.34
	sp.direction = Vector3(0.22, 1.0, -0.14); sp.spread = 20.0
	sp.initial_velocity_min = 1.5; sp.initial_velocity_max = 2.4; sp.gravity = Vector3(0.18, 0.14, 0.0)
	sp.scale_min = 0.85; sp.scale_max = 2.65; sp.color = Color(0.08, 0.075, 0.075, 0.80)
	smoke.process_material = sp
	var sq := QuadMesh.new(); sq.size = Vector2(2.25, 2.25)
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smat.albedo_texture = _make_radial_soft_texture(Color(0.09, 0.085, 0.082, 0.84), 0.10, 0.96)
	sq.material = smat; smoke.draw_pass_1 = sq
	fx_root.add_child(smoke)

	var embers := GPUParticles3D.new()
	embers.position = Vector3(-0.18, 1.42, -0.35)
	embers.amount = 24; embers.lifetime = 1.85; embers.preprocess = 1.0
	embers.visibility_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 5, 6))
	var ep := ParticleProcessMaterial.new()
	ep.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; ep.emission_box_extents = Vector3(0.38, 0.18, 0.38)
	ep.direction = Vector3(0.50, 1.0, 0.12); ep.spread = 38.0
	ep.initial_velocity_min = 0.55; ep.initial_velocity_max = 1.35; ep.gravity = Vector3(0.06, -0.22, 0.0)
	embers.process_material = ep
	var eq := QuadMesh.new(); eq.size = Vector2(0.09, 0.09)
	var emat := StandardMaterial3D.new()
	emat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; emat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	emat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; emat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	emat.albedo_texture = _make_radial_soft_texture(Color(1.0, 0.58, 0.14, 1.0), 0.0, 0.90)
	emat.albedo_color = Color(1.85, 0.72, 0.14, 0.92)
	eq.material = emat; embers.draw_pass_1 = eq
	fx_root.add_child(embers)


func _restyle_aldric_plinth_monument(plinth_node: Node) -> void:
	var mon_stone := _make_pbr_mat(TEX_SANDSTONE_DIFF, TEX_SANDSTONE_NOR, TEX_SANDSTONE_ROUGH, Color(0.58, 0.52, 0.44), 0.90, 0.0, 1.35)
	var mon_trim := _make_pbr_mat(TEX_TRIM_DIFF, TEX_TRIM_NOR, TEX_TRIM_ROUGH, Color(0.46, 0.41, 0.35), 0.90, 0.0, 1.30)
	var mon_steps := _make_pbr_mat(TEX_STEPS_DIFF, TEX_STEPS_NOR, TEX_STEPS_ROUGH, Color(0.56, 0.50, 0.42), 0.90, 0.0, 1.30)
	var mon_bronze: Material = _mats["D1_Bronze"]
	var stack: Array[Node] = [plinth_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.mesh:
			for s in range(cur.mesh.get_surface_count()):
				var sm: Material = cur.mesh.surface_get_material(s)
				var raw_name: String = sm.resource_name if (sm and sm.resource_name != "") else cur.mesh.surface_get_name(s)
				var base_name: String = raw_name.split(".")[0]
				match base_name:
					"D1_Sandstone": cur.set_surface_override_material(s, mon_stone)
					"D1_SandstoneTrim": cur.set_surface_override_material(s, mon_trim)
					"D1_Steps": cur.set_surface_override_material(s, mon_steps)
					"D1_Bronze": cur.set_surface_override_material(s, mon_bronze)
		for ch in cur.get_children():
			stack.append(ch)


func _populate_stall_props(stall: Node3D, _clutter_parent: Node3D, kind: String, idx: int) -> void:
	if kind == "apothecary":
		for sy in [0.98, 1.50, 2.02]:
			_spawn_glb(PATH_PH_BOTTLES, "ShelfB_A", Vector3(-1.15, sy, -0.88), Vector3(0, 12, 0), Vector3.ONE * 1.15, stall)
			_spawn_glb(PATH_PH_BOTTLES, "ShelfB_B", Vector3( 0.95, sy, -0.88), Vector3(0, -18, 0), Vector3.ONE * 1.10, stall)
		_spawn_glb(PATH_PH_BRASS_POT, "CounterBrass", Vector3(0.25, 0.965, 0.76), Vector3(0, 45, 0), Vector3.ONE * 1.10, stall)
		_spawn_glb(PATH_PH_JUG, "CounterJug", Vector3(1.18, 0.965, 0.74), Vector3(0, -30, 0), Vector3.ONE * 1.15, stall)
		_spawn_glb(PATH_PH_BASKET, "GroundBasket", Vector3(-1.55, 0.0, 1.42), Vector3(0, 15, 0), Vector3.ONE * 1.35, stall)
	elif kind == "oil_rigging":
		_spawn_glb(PATH_PH_BARREL, "Barrel_L", Vector3(-1.82, 0.0, 1.38), Vector3(0, 18 * idx, 0), Vector3.ONE * 1.02, stall)
		_spawn_glb(PATH_PH_BARREL, "Barrel_R", Vector3( 1.78, 0.0, 1.32), Vector3(0, -24 * idx, 0), Vector3.ONE * 0.96, stall)
		_spawn_glb(PATH_PH_CRATE_02, "Crate_Base", Vector3(0.85, 0.0, -0.62), Vector3(0, 12, 0), Vector3.ONE * 1.05, stall)
		_spawn_glb(PATH_PH_JUG, "OilJug", Vector3(-0.65, 0.965, 0.78), Vector3(0, 35, 0), Vector3.ONE * 1.25, stall)
		_spawn_glb(PATH_PH_LANTERN, "RigLantern", Vector3(1.55, 2.06, 1.08), Vector3.ZERO, Vector3.ONE * 1.12, stall)
	else:
		_spawn_glb(PATH_PH_BASKET, "Basket_L", Vector3(-1.12, 0.965, 0.74), Vector3(0, 10, 0), Vector3.ONE * 1.35, stall)
		_spawn_glb(PATH_PH_BRASS_POT, "BrassSpice", Vector3(0.68, 0.965, 0.76), Vector3(0, 32, 0), Vector3.ONE * 1.15, stall)
		_spawn_glb(PATH_PH_VASE, "SpiceVase", Vector3(1.22, 0.0, 1.42), Vector3(0, -28, 0), Vector3.ONE * 1.30, stall)
		_spawn_glb(PATH_PH_CERAMIC_POT, "SpicePot", Vector3(-1.25, 0.0, 1.45), Vector3(0, 22, 0), Vector3.ONE * 0.95, stall)


func _populate_cart_props(cart: Node3D, idx: int) -> void:
	_spawn_glb(PATH_PH_BARREL, "CartBarrel", Vector3(-0.22, 0.77, -0.42), Vector3(0, 20 * idx, 0), Vector3.ONE * 0.90, cart)
	_spawn_glb(PATH_PH_CRATE_02, "CartCrate", Vector3(0.05, 0.77, 0.45), Vector3(0, 82, 0), Vector3.ONE * 0.88, cart)
	_spawn_glb(PATH_PH_BASKET, "CartBasket", Vector3(0.36, 0.77, -0.35), Vector3(0, -18, 0), Vector3.ONE * 1.25, cart)


func _build_d2_water_and_waterfall(z3: Node3D, refs: Dictionary) -> void:
	var wroot := Node3D.new()
	wroot.name = "CanyonWaterSystems"
	z3.add_child(wroot)

	var river := _spawn_glb(PATH_RIVER, "CanyonRiver", Vector3(0.0, 0.4, 0.0), Vector3.ZERO, Vector3.ONE, wroot)
	if river:
		var wsh := Shader.new()
		wsh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;
float hash21(vec2 p) { p = fract(p * vec2(127.1, 311.7)); p += dot(p, p + 34.5); return fract(p.x * p.y); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float wave_h(vec2 uv, float t) {
	return vnoise(uv * vec2(3.8, 1.4) + vec2(0.0, -t * 0.48)) * 0.58 + vnoise(uv * vec2(7.2, 2.8) + vec2(t * 0.14, -t * 0.72)) * 0.42;
}
void fragment() {
	float h0 = wave_h(UV, TIME);
	float hx = wave_h(UV + vec2(0.016, 0.0), TIME);
	float hy = wave_h(UV + vec2(0.0, 0.016), TIME);
	NORMAL_MAP = normalize(vec3((h0 - hx) * 7.0, (h0 - hy) * 7.0, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.80;
	float bank_dist = min(UV.x, 1.0 - UV.x) * 2.0;
	vec3 water_col = mix(vec3(0.155, 0.220, 0.160), vec3(0.022, 0.105, 0.125), smoothstep(0.06, 0.55, bank_dist));
	float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0);
	water_col = mix(water_col, vec3(0.84, 0.76, 0.62), fres * 0.68);
	float foam = clamp((1.0 - smoothstep(0.02, 0.20 + h0 * 0.09, bank_dist)) * smoothstep(0.30, 0.65, h0) + smoothstep(0.74, 0.90, h0) * 0.48, 0.0, 0.90);
	ALBEDO = mix(water_col, vec3(0.90, 0.91, 0.88), foam);
	ROUGHNESS = mix(0.08, 0.65, foam); SPECULAR = 0.80; ALPHA = clamp(0.88 + foam * 0.12, 0.0, 1.0);
}
"""
		var wmat := ShaderMaterial.new(); wmat.shader = wsh
		_override_all_meshes(river, wmat, false)

	var wf := _spawn_glb(PATH_WATERFALL, "RecessedCliffWaterfall", Vector3(-43.0, -18.4, -46.0), Vector3(0.0, 218.0, 0.0), Vector3(1.15, 1.0, 1.15), wroot)
	if wf:
		var wfsh := Shader.new()
		wfsh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
float hash21(vec2 p) { p = fract(p * vec2(127.1, 311.7)); p += dot(p, p + 34.5); return fract(p.x * p.y); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
void fragment() {
	float s1 = vnoise(vec2(UV.x * 7.5, UV.y * 3.8 - TIME * 1.9));
	float s2 = vnoise(vec2(UV.x * 16.0 + 3.7, UV.y * 8.5 - TIME * 3.1));
	float foam_mix = clamp(smoothstep(0.28, 0.82, s1 * 0.55 + s2 * 0.55) * 0.82 + smoothstep(0.78, 1.0, UV.y) * 0.85, 0.0, 1.0);
	float edge_fade = smoothstep(0.0, 0.28, UV.x) * smoothstep(1.0, 0.72, UV.x) * smoothstep(0.0, 0.08, UV.y);
	ALBEDO = mix(vec3(0.18, 0.34, 0.36), vec3(0.92, 0.90, 0.84), foam_mix);
	ROUGHNESS = 0.25; ALPHA = clamp(edge_fade * (0.24 + foam_mix * 0.66), 0.0, 0.88);
}
"""
		var wfmat := ShaderMaterial.new(); wfmat.shader = wfsh
		_override_all_meshes(wf, wfmat, false)

	var fv_river := FogVolume.new()
	fv_river.name = "RiverGorgeMist"; fv_river.position = Vector3(-16.0, -14.0, -78.0); fv_river.size = Vector3(145.0, 15.0, 210.0)
	var fm := FogMaterial.new()
	fm.density = 0.013; fm.albedo = Color(0.84, 0.77, 0.65); fm.emission = Color(0.22, 0.18, 0.12); fm.edge_fade = 0.92
	fv_river.material = fm
	wroot.add_child(fv_river)
	refs["cull_groups"]["d2"].append(fv_river)


func _build_d2_lanterns_and_banners(z3: Node3D, refs: Dictionary) -> void:
	var lroot := Node3D.new()
	lroot.name = "D2LanternsAndBanners"
	z3.add_child(lroot)

	var core_mat := ShaderMaterial.new()
	var csh := Shader.new()
	csh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_opaque;
void fragment() {
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 col = mix(vec3(0.06, 0.45, 2.2), vec3(1.85, 2.65, 3.45), pow(ndotv, 1.35));
	ALBEDO = col; ALPHA = smoothstep(0.0, 0.35, ndotv);
}
"""
	core_mat.shader = csh

	var light_group := Node3D.new()
	light_group.name = "D2MarrowLightGroup"
	z3.add_child(light_group)
	refs["cull_groups"]["d2"].append(light_group)

	# Only 5 centered pooled bridge Marrow OmniLights (instead of 10 -> half light cost, identical cyan bridge glow!)
	for lz in [15.5, 0.5, -6.5, -14.5, -22.0]:
		for side in [-1.0, 1.0]:
			var lm := _spawn_glb(PATH_LANTERN, "MarrowLantern", Vector3(side * 3.96, 0.0, lz), Vector3.ZERO, Vector3.ONE, lroot)
			if lm: _disable_shadows_recursive(lm)
			var orb := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = 0.22; sm.height = 0.44; sm.radial_segments = 14; sm.rings = 10
			orb.mesh = sm; orb.position = Vector3(side * 3.96, 1.88, lz); orb.material_override = core_mat; orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lroot.add_child(orb)
			refs["plasma_orbs"].append(orb)
		var ml := OmniLight3D.new()
		ml.position = Vector3(0.0, 2.25, lz); ml.light_color = Color(0.28, 0.84, 1.0); ml.light_energy = 2.6; ml.omni_range = 10.5; ml.omni_attenuation = 1.5; ml.shadow_enabled = false
		light_group.add_child(ml)
		refs["marrow_lights"].append(ml)

	for sp in [
		[Vector3(-3.75, 0.0, -9.2), Vector3(0, 5, 0), 1.04],
		[Vector3( 3.75, 0.0, -10.6), Vector3(0, -4, 0), 1.04],
		[Vector3(-3.75, 0.0, -18.2), Vector3(0, 3, 0), 0.92],
		[Vector3( 3.75, 0.0, -18.2), Vector3(0, -3, 0), 0.92],
		[Vector3(-8.4, 0.0, 22.0), Vector3(0, 12, 0), 0.96],
		[Vector3( 8.4, 0.0, 22.0), Vector3(0, -12, 0), 0.96],
	]:
		var ban := _spawn_glb(PATH_BANNER, "UpperHouseBanner", sp[0], sp[1], Vector3.ONE * float(sp[2]), lroot)
		if ban:
			_apply_wind_shader_to_named_meshes(ban, "Cloth", TEX_BANNER, false)


func _apply_wind_shader_to_named_meshes(root_node: Node, name_substr: String, tex_path: String, vertical_hang: bool) -> void:
	var sh := Shader.new()
	if vertical_hang:
		sh.code = """
shader_type spatial; render_mode cull_disabled;
uniform sampler2D albedo_tex : source_color;
void vertex() { float f = clamp(1.0 - UV.y, 0.0, 1.0); VERTEX.z += sin(TIME * 2.4 + VERTEX.y * 1.4 + VERTEX.x * 2.1) * 0.08 * f * f; }
void fragment() { ALBEDO = texture(albedo_tex, UV).rgb; ROUGHNESS = 0.86; }
"""
	else:
		sh.code = """
shader_type spatial; render_mode cull_disabled;
uniform sampler2D albedo_tex : source_color;
void vertex() { float f = clamp(UV.x, 0.0, 1.0); float ph = TIME * 3.8 - UV.x * 5.2 + VERTEX.y * 0.9; VERTEX.z += sin(ph) * 0.16 * f; VERTEX.y += cos(ph * 0.85) * 0.04 * f; }
void fragment() { ALBEDO = texture(albedo_tex, UV).rgb; ROUGHNESS = 0.84; }
"""
	var mat := ShaderMaterial.new(); mat.shader = sh
	if ResourceLoader.exists(tex_path): mat.set_shader_parameter("albedo_tex", load(tex_path))
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.name.find(name_substr) != -1:
			cur.set_surface_override_material(0, mat)
		for ch in cur.get_children():
			stack.append(ch)


func _scatter_unified_foliage_and_grass(root: Node3D, _refs: Dictionary) -> void:
	var froot := Node3D.new()
	froot.name = "UnifiedHighlandFoliage"
	root.add_child(froot)
	var rng := RandomNumberGenerator.new()
	rng.seed = 202699

	var make_leaf_mat := func(tex_path: String, sway_amp: float) -> ShaderMaterial:
		var lsh := Shader.new()
		lsh.code = """
shader_type spatial; render_mode cull_disabled;
uniform sampler2D leaf_tex : source_color, filter_linear_mipmap;
uniform float sway_amount = 0.08;
void vertex() { float h = clamp(VERTEX.y * 0.14, 0.0, 1.0); vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float w = sin(TIME * 1.9 + wp.x * 0.35 + wp.z * 0.35) * sway_amount * h * h; VERTEX.x += w; VERTEX.z += w * 0.4; }
void fragment() { vec4 c = texture(leaf_tex, UV); if (c.a < 0.42) discard; float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114)); ALBEDO = mix(c.rgb, vec3(lum) * vec3(0.95, 1.02, 0.66), 0.62) * 0.92; ROUGHNESS = 0.88; BACKLIGHT = vec3(0.18, 0.19, 0.09); }
"""
		var lm := ShaderMaterial.new(); lm.shader = lsh; lm.set_shader_parameter("sway_amount", sway_amp)
		if ResourceLoader.exists(tex_path): lm.set_shader_parameter("leaf_tex", load(tex_path))
		return lm

	var make_mmi := func(mname: String, mesh: Mesh, xfs: Array[Transform3D], mat_ov: Material, s0: Material, s1: Material, shadows: bool) -> void:
		if mesh == null or xfs.is_empty(): return
		var dm := mesh.duplicate() as Mesh
		if s0 != null and dm.get_surface_count() > 0: dm.surface_set_material(0, s0)
		if s1 != null and dm.get_surface_count() > 1: dm.surface_set_material(1, s1)
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = dm; mm.instance_count = xfs.size()
		for i in range(xfs.size()): mm.set_instance_transform(i, xfs[i])
		var mmi := MultiMeshInstance3D.new(); mmi.name = mname; mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mat_ov: mmi.material_override = mat_ov
		froot.add_child(mmi)

	# Seam grass along Courtyard parapets, D1 steps & curbs, Sera Overlook Steps & D2 viaduct parapets!
	var grass_xfs: Array[Transform3D] = []
	for i in range(70):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var gz := rng.randf_range(22.0, 53.5)
		grass_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * rng.randf_range(0.65, 1.25)), Vector3(side * rng.randf_range(14.8, 15.6), COURTYARD_Y + 0.02, gz)))
	for i in range(84):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var gz := rng.randf_range(0.2, 12.2)
		var sy := 4.2 * clampf(gz / 12.0, 0.0, 1.0)
		grass_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * rng.randf_range(0.65, 1.25)), Vector3(side * rng.randf_range(3.35, 4.05), sy + 0.02, gz)))
	for i in range(110):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var gz := rng.randf_range(-49.0, 1.0)
		grass_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * rng.randf_range(0.65, 1.30)), Vector3(side * rng.randf_range(9.6, 11.4), 0.02, gz)))
	for i in range(95):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var lz := rng.randf_range(-23.5, 33.5)
		var gx := side * (rng.randf_range(2.95, 3.55) if lz < 16.0 else rng.randf_range(7.2, 8.3))
		grass_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * rng.randf_range(0.65, 1.25)), Vector3(gx, 0.03, D2_Z_OFFSET + lz)))

	var gsh := Shader.new()
	gsh.code = """
shader_type spatial; render_mode cull_disabled;
void vertex() { float h = clamp(VERTEX.y * 2.4, 0.0, 1.0); vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float sw = sin(TIME * 2.4 + wp.z * 0.75 + wp.x * 0.5) * 0.055 * h * h; VERTEX.x += sw; VERTEX.z += sw * 0.4; }
void fragment() { ALBEDO = mix(vec3(0.22, 0.22, 0.12), vec3(0.42, 0.37, 0.20), clamp(UV.y, 0.0, 1.0)); ROUGHNESS = 0.90; }
"""
	var gmat := ShaderMaterial.new(); gmat.shader = gsh
	make_mmi.call("UnifiedSeamGrass", _extract_first_mesh(PATH_GRASS), grass_xfs, gmat, null, null, false)

	# Cypresses, Pines & Cliff Scrub grounded analytically across the ENTIRE Courtyard -> D1 -> D2 canyon!
	var cyp_xfs: Array[Transform3D] = []
	var pine_xfs: Array[Transform3D] = []
	var bush_xfs: Array[Transform3D] = []
	for i in range(380):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var gz := rng.randf_range(D2_Z_OFFSET - 130.0, 72.0)
		var gx := side * rng.randf_range(16.0, 84.0)
		# Keep playable corridor, Courtyard Sky-Pier, and river channel completely clear
		if gz > 14.0 and gz < 60.0 and gx > -20.0 and gx < 42.0:
			continue
		if gz >= -55.0 and gz <= 22.0 and absf(gx) < 26.0:
			continue
		if gz < -55.0 and absf(gx - _river_center_x(gz)) < 11.0:
			continue
		var gy := unified_terrain_height(gx, gz)
		if gy < -18.0:
			continue
		var hx := unified_terrain_height(gx + 2.2, gz)
		var hz := unified_terrain_height(gx, gz + 2.2)
		if sqrt((hx - gy) * (hx - gy) + (hz - gy) * (hz - gy)) / 2.2 > 1.2:
			continue
		var sc := rng.randf_range(0.50, 0.92)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * sc), Vector3(gx, gy - 0.55, gz))
		if i % 3 == 0: cyp_xfs.append(xf)
		elif i % 3 == 1: pine_xfs.append(xf)
		else: bush_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * rng.randf_range(1.1, 2.2)), Vector3(gx, gy - 0.25, gz)))

	var bark_mat: Material = _mats["D1_Timber"]
	make_mmi.call("UnifiedCypressGroves", _extract_first_mesh(PATH_CYPRESS), cyp_xfs, null, bark_mat, make_leaf_mat.call(TEX_CYPRESS_FROND, 0.09), false)
	make_mmi.call("UnifiedCliffPines", _extract_first_mesh(PATH_PINE), pine_xfs, null, bark_mat, make_leaf_mat.call(TEX_PINE_BOUGH, 0.10), false)
	make_mmi.call("UnifiedCliffScrub", _extract_first_mesh(PATH_BUSH), bush_xfs, make_leaf_mat.call(TEX_PINE_BOUGH, 0.05), null, null, false)


func _build_planet_orun(root: Node3D, refs: Dictionary) -> void:
	var orun_root := Node3D.new()
	orun_root.name = "PlanetOrun3D"
	orun_root.position = Vector3(18.0, 395.0, -1620.0)
	root.add_child(orun_root)

	var planet := MeshInstance3D.new()
	planet.name = "OrunSphere"
	var sm := SphereMesh.new()
	sm.radius = 245.0; sm.height = 490.0; sm.radial_segments = 48; sm.rings = 24
	planet.mesh = sm; planet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	float band_l = dot(raw_b, vec3(0.299, 0.587, 0.114));
	float b_val = clamp((band_l - 0.55) * 2.65 + 0.55 + sin(UV.y * 54.0) * 0.08 + sin(UV.y * 23.0 + 1.2) * 0.10, 0.0, 1.0);
	vec3 planet_col = mix(vec3(0.44, 0.35, 0.26), vec3(1.04, 0.99, 0.90), b_val);
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float lit = smoothstep(-0.14, 0.68, dot(world_n, normalize(sun_dir)));
	vec3 col = mix(mix(sky_haze * 0.86, planet_col * 0.56, 0.42), planet_col, lit);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.8);
	ALBEDO = mix(col, vec3(0.94, 0.91, 0.85), fres * (0.28 + 0.25 * lit));
}
"""
	var pmat := ShaderMaterial.new(); pmat.shader = sh
	if ResourceLoader.exists(TEX_ORUN_BANDS): pmat.set_shader_parameter("band_tex", load(TEX_ORUN_BANDS))
	planet.material_override = pmat
	orun_root.add_child(planet)
	refs["orun_sphere"] = planet
	refs["orun_mat"] = pmat

	var rings := MeshInstance3D.new()
	rings.name = "OrunRings"
	var rmesh := PlaneMesh.new(); rmesh.size = Vector2(1380.0, 1380.0)
	rings.mesh = rmesh; rings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	if (r < 0.42 || r > 0.99 || rt.a < 0.02) discard;
	float r_bands = 0.55 + 0.45 * sin(r * 68.0) * cos(r * 29.0);
	float gap = smoothstep(0.012, 0.036, abs(r - 0.74)) * smoothstep(0.008, 0.024, abs(r - 0.58));
	float shadow_arc = smoothstep(-0.35, 0.25, d.x * 0.75 + d.y * 0.65);
	ALBEDO = mix(vec3(0.68, 0.65, 0.60), vec3(1.12, 1.08, 1.00), clamp(r_bands * 0.85 + 0.15, 0.0, 1.0)) * mix(0.66, 1.0, shadow_arc);
	ALPHA = clamp(rt.a * 1.45 * gap * (0.62 + 0.38 * r_bands), 0.0, 0.94);
}
"""
	var rmat := ShaderMaterial.new(); rmat.shader = rsh
	if ResourceLoader.exists(TEX_ORUN_RINGS): rmat.set_shader_parameter("ring_tex", load(TEX_ORUN_RINGS))
	rings.material_override = rmat
	orun_root.add_child(rings)


func _boost_ship_emissives(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.get_active_material(s)
				if mat is StandardMaterial3D:
					var sm := mat as StandardMaterial3D
					if sm.resource_name == "FirstMarrowCore":
						var dup := sm.duplicate() as StandardMaterial3D
						dup.emission_energy_multiplier = 2.6
						mi.set_surface_override_material(s, dup)
					elif sm.resource_name == "WarmCabinGlass" or sm.resource_name == "WarmLanternGlass":
						var dup := sm.duplicate() as StandardMaterial3D
						dup.emission_energy_multiplier = 2.1
						mi.set_surface_override_material(s, dup)
	for child in node.get_children():
		_boost_ship_emissives(child)


# =========================================================================
# SEALED UNIFIED JOLT STATIC COLLISION (Zero gaps, zero invisible doors, flush Y!)
# =========================================================================
func _build_unified_jolt_collision(root: Node3D) -> void:
	var col := StaticBody3D.new()
	col.name = "ValenSeamlessCollision"
	col.collision_layer = 1
	col.collision_mask = 0
	root.add_child(col)

	var add_box := func(pos: Vector3, sz: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new(); bx.size = sz
		cs.shape = bx; cs.position = pos; cs.rotation_degrees = rot_deg
		col.add_child(cs)

	# --- ZONE 1: IRON WARD COURTYARD & SKY-PIER (Top Y = 4.20) ---
	add_box.call(Vector3(0.0, COURTYARD_Y - 0.5, 38.0), Vector3(33.4, 1.0, 34.4))     # Main Courtyard deck
	add_box.call(Vector3(21.1, COURTYARD_Y - 0.5, 35.7), Vector3(9.4, 1.0, 8.8))      # East Sky-Pier deck
	# Courtyard perimeter walls (North Wall leaves 5.2m WIDE OPEN ARCHWAY at X=-2.6..+2.6, Z=+21.0!)
	add_box.call(Vector3(-9.8, COURTYARD_Y + 2.0, 21.0), Vector3(14.0, 4.0, 1.6))
	add_box.call(Vector3( 9.8, COURTYARD_Y + 2.0, 21.0), Vector3(14.0, 4.0, 1.6))
	add_box.call(Vector3(0.0, COURTYARD_Y + 2.0, 54.8), Vector3(34.0, 4.0, 1.4))      # South Wall
	add_box.call(Vector3(-16.4, COURTYARD_Y + 2.0, 38.0), Vector3(1.4, 4.0, 34.0))    # West Wall
	# East Wall leaves 8.6m open Sky-Pier entrance (Z=31.4..40.0)
	add_box.call(Vector3(16.4, COURTYARD_Y + 1.6, 26.2), Vector3(1.2, 3.2, 10.4))
	add_box.call(Vector3(16.4, COURTYARD_Y + 1.6, 47.4), Vector3(1.2, 3.2, 14.8))
	# Sky-Pier safety rail colliders (stops player falling off pier!)
	add_box.call(Vector3(21.2, COURTYARD_Y + 1.5, 31.3), Vector3(9.6, 3.0, 0.7))
	add_box.call(Vector3(21.2, COURTYARD_Y + 1.5, 40.1), Vector3(9.6, 3.0, 0.7))
	add_box.call(Vector3(25.9, COURTYARD_Y + 1.5, 35.7), Vector3(0.7, 3.0, 9.2))
	# Watch-Beacon & Bram Rack blockers
	add_box.call(Vector3(23.8, COURTYARD_Y + 0.8, 35.7), Vector3(1.5, 1.6, 1.5))
	add_box.call(Vector3(-10.8, COURTYARD_Y + 0.8, 37.2), Vector3(1.1, 1.6, 2.5))

	# --- ZONE 2: DISTRICT 1 GRAND STEPS, FORGE TERRACE & MARKET PLAZA (100% WATERTIGHT PERIMETER!) ---
	add_box.call(Vector3(0.0, 3.70, 16.4), Vector3(12.0, 1.0, 10.4))                  # Upper landing flush with Courtyard Y=4.20!
	add_box.call(Vector3(-9.5, 3.70, 8.2), Vector3(12.6, 1.0, 14.4))                  # Tovin Forge Terrace (extended cleanly to meet upper landing)
	add_box.call(Vector3(0.0, 1.76, 6.0), Vector3(8.8, 1.0, 13.4), Vector3(-19.29, 0.0, 0.0)) # Flush Grand Steps slope
	add_box.call(Vector3(0.0, -0.50, -28.0), Vector3(28.0, 1.0, 62.0))                # Main D1 Plaza floor (Z=+3..-59)
	# SEALED Upper Landing & Grand Steps Side Walls (ZERO gaps at X=+-4.5..+-6.0!)
	add_box.call(Vector3( 4.65, 6.2, 16.4), Vector3(1.4, 5.4, 11.0))                  # Upper landing East wall (joins Courtyard Wall -> Stair Parapet)
	add_box.call(Vector3(-4.65, 6.2, 18.0), Vector3(1.4, 5.4, 7.6))                   # Upper landing West wall (leaves wide open Forge entrance Z=10.5..14.2!)
	add_box.call(Vector3( 4.45, 3.2, 5.8), Vector3(1.15, 6.4, 14.0))                  # Grand Steps right parapet
	add_box.call(Vector3(-4.45, 2.2, 3.8), Vector3(1.15, 5.4, 9.2))                   # Grand Steps left parapet (below Forge entry)
	# SEALED Tovin Forge Terrace Perimeter Walls (West, South & North retaining parapet -> ZERO void drops!)
	add_box.call(Vector3(-13.8, 6.4, 8.2), Vector3(1.6, 5.6, 15.6))                   # Forge Terrace West cliff wall
	add_box.call(Vector3(-9.4, 6.4, 14.8), Vector3(10.8, 5.6, 1.6))                   # Forge Terrace South back wall
	add_box.call(Vector3(-8.8, 4.6, 1.4), Vector3(12.2, 6.4, 1.6))                    # Forge Terrace North retaining edge (joins stair parapet flush!)
	# SEALED D1 Market Plaza Perimeter Walls (overlap Z=+2.5 down to Z=-54.0 -> IMPOSSIBLE to slip behind stalls or under stairs!)
	add_box.call(Vector3(-10.2, 4.0, -25.8), Vector3(2.2, 8.0, 57.6))                 # West market wall (Z=+3.0..-54.6)
	add_box.call(Vector3( 10.2, 4.0, -25.8), Vector3(2.2, 8.0, 57.6))                 # East market wall (Z=+3.0..-54.6)
	add_box.call(Vector3(-7.6, 3.6, 1.0), Vector3(6.8, 7.2, 1.6))                     # South retaining wall West of stairs
	add_box.call(Vector3( 7.6, 3.6, 1.0), Vector3(6.8, 7.2, 1.6))                     # South retaining wall East of stairs
	# North Bridge Arch flanking piers (leaves 4.6m WIDE OPEN PASSAGE at X=-2.3..+2.3 straight into District 2!)
	add_box.call(Vector3(-8.2, 4.0, -53.8), Vector3(11.6, 8.0, 7.6))
	add_box.call(Vector3( 8.2, 4.0, -53.8), Vector3(11.6, 8.0, 7.6))
	# Hero prop blockers (Centered Aldric Plinth, Chime Dais, Tovin Forge hearth)
	add_box.call(Vector3(0.0, 1.5, -18.5), Vector3(3.1, 3.0, 3.1))
	add_box.call(CHIME_POS + Vector3(0.0, 1.1, 0.0), Vector3(2.4, 2.2, 2.4))
	add_box.call(Vector3(-8.6, 5.6, 5.8), Vector3(2.6, 3.0, 2.6))

	# --- ZONE 3: DISTRICT 2 SOUTH PLAZA, SERA OVERLOOK STEPS, VIADUCT BRIDGE & BARBICAN (100% WATERTIGHT!) ---
	var dz := D2_Z_OFFSET
	# Flush bridge & Barbican floor (top Y=+0.02!) + South Plaza floor (top Y=+0.02!)
	add_box.call(Vector3(0.0, -0.48, dz - 9.0), Vector3(9.4, 1.0, 56.0))
	add_box.call(Vector3(0.0, -0.48, dz + 25.8), Vector3(19.6, 1.0, 22.4))
	for side in [-1.0, 1.0]:
		# Continuous Bridge + Barbican Interior side parapets (local Z = +16.5 .. -35.5 -> ZERO Barbican side gaps!)
		add_box.call(Vector3(side * 3.95, 1.8, dz - 9.5), Vector3(1.15, 3.6, 52.0))
		# Oversized Angled South Plaza parapet wings angled INWARD (-side * 42 deg) overlapping outer wall & bridge parapet -> ZERO corner leaks!
		add_box.call(Vector3(side * 6.45, 1.8, dz + 17.8), Vector3(9.4, 3.6, 1.8), Vector3(0.0, -side * 42.0, 0.0))
		# Outer South Plaza West & East parapets (local Z = +18.5 .. +36.8)
		add_box.call(Vector3(side * 8.65, 1.8, dz + 27.6), Vector3(1.4, 3.6, 18.8))
		# South Plaza back wall flanking the open D1->D2 archway (leaves X=-2.3..+2.3 wide open!)
		add_box.call(Vector3(side * 6.0, 2.8, dz + 35.4), Vector3(7.4, 5.6, 2.0))
		# Barbican tower masonry flanks
		add_box.call(Vector3(side * 9.2, 5.0, dz - 28.5), Vector3(14.0, 10.0, 9.0))
	# Far Barbican interior passage stop at local Z = -33.6
	add_box.call(Vector3(0.0, 3.5, dz - 33.6), Vector3(12.0, 7.0, 2.0))
	# Solid bridge prop colliders (Oil Cart & Toll Barrier left arm — leaves clear right pedestrian gap to walk past!)
	add_box.call(Vector3(1.65, 0.72, dz - 13.2), Vector3(1.55, 1.44, 2.15), Vector3(0.0, -14.0, 0.0))
	add_box.call(Vector3(-1.85, 0.70, dz - 17.5), Vector3(2.2, 1.4, 0.65))
	# Sera Overlook Stone Steps stepped collision (matches middle seat step + rear backrest + cheek walls!)
	add_box.call(Vector3(-5.6, 0.45, dz + 22.8), Vector3(4.2, 0.9, 1.9), Vector3(0.0, 24.0, 0.0))
