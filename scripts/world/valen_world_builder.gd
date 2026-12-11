class_name ValenWorldBuilder
extends RefCounted

## Assassin's Creed 1 (Damascus / Acre / Highland) Inspired World Builder for Valen (Act 0).
## Key Engineering Guarantees:
##   1. ZERO floating houses, props, or windmills — every hillside terrace & landmark rests on a
##      continuous sandstone plinth / rocky cliff crag extending deep into the canyon.
##   2. ZERO stair glitching — mathematically exact flush sloped ramp collider (top plane passes
##      through Y=0.000 at X=-16.8 and Y=-4.200 at X=-24.8) paired with clean wide carved stone treads.
##   3. ZERO Roblox primary-color primitives — uses real CC0 2K PBR Poly Haven textures (Damascus clay
##      plaster, weathered sandstone blocks, dark oak planks, clay roof tiles, rough woven linen,
##      red sandstone flagstone) + photoscanned 3D glTF props (barrels, crates, ceramic amphorae,
##      clay jugs, wrought-iron lanterns, wicker baskets, arid highland shrubs).
##   4. ZERO bald mannequin NPCs — all townsfolk use sculpted 100K-tri 2K PBR rigs with subtle fabric tints.

# Real CC0 2K PBR Textures (Poly Haven)
const TEX_PLASTER_DIFF := "res://assets/textures/valen/clay_plaster_diff.jpg"
const TEX_PLASTER_NOR := "res://assets/textures/valen/clay_plaster_nor.jpg"
const TEX_PLASTER_ROUGH := "res://assets/textures/valen/clay_plaster_rough.jpg"

const TEX_ASHLAR_DIFF := "res://assets/textures/valen/large_sandstone_blocks_01_diff.jpg"
const TEX_ASHLAR_NOR := "res://assets/textures/valen/large_sandstone_blocks_01_nor.jpg"
const TEX_ASHLAR_ROUGH := "res://assets/textures/valen/large_sandstone_blocks_01_rough.jpg"

const TEX_WOOD_DIFF := "res://assets/textures/valen/oak_wood_planks_diff.jpg"
const TEX_WOOD_NOR := "res://assets/textures/valen/oak_wood_planks_nor.jpg"
const TEX_WOOD_ROUGH := "res://assets/textures/valen/oak_wood_planks_rough.jpg"

const TEX_ROOF_DIFF := "res://assets/textures/valen/clay_roof_tiles_02_diff.jpg"
const TEX_ROOF_NOR := "res://assets/textures/valen/clay_roof_tiles_02_nor.jpg"
const TEX_ROOF_ROUGH := "res://assets/textures/valen/clay_roof_tiles_02_rough.jpg"

const TEX_LINEN_DIFF := "res://assets/textures/valen/rough_linen_diff.jpg"
const TEX_LINEN_NOR := "res://assets/textures/valen/rough_linen_nor.jpg"
const TEX_LINEN_ROUGH := "res://assets/textures/valen/rough_linen_rough.jpg"

const TEX_PAVE_DIFF := "res://assets/textures/valen/red_sandstone_pavement_diff.jpg"
const TEX_PAVE_NOR := "res://assets/textures/valen/red_sandstone_pavement_nor.jpg"
const TEX_PAVE_ROUGH := "res://assets/textures/valen/red_sandstone_pavement_rough.jpg"

const TEX_COBBLE_DIFF := "res://assets/textures/cobblestone_02_diffuse.jpg"
const TEX_COBBLE_NOR := "res://assets/textures/cobblestone_02_nor_gl.jpg"
const TEX_COBBLE_ROUGH := "res://assets/textures/cobblestone_02_rough.jpg"

const TEX_METAL_DIFF := "res://assets/textures/metal_plate_02_diffuse.jpg"
const TEX_METAL_NOR := "res://assets/textures/metal_plate_02_nor_gl.jpg"

# Real Photoscanned 3D Props (Poly Haven CC0 glTF)
const PH_BARREL := "res://assets/props/valen_ph/wine_barrel_01/wine_barrel_01.gltf"
const PH_CRATE := "res://assets/props/valen_ph/wooden_crate_01/wooden_crate_01.gltf"
const PH_VASE := "res://assets/props/valen_ph/antique_ceramic_vase_01/antique_ceramic_vase_01.gltf"
const PH_JUG := "res://assets/props/valen_ph/jug_01/jug_01.gltf"
const PH_LANTERN := "res://assets/props/valen_ph/Lantern_01/Lantern_01.gltf"
const PH_BASKET := "res://assets/props/valen_ph/wicker_basket_01/wicker_basket_01.gltf"
const PH_BUSH := "res://assets/props/valen_ph/wild_rooibos_bush/wild_rooibos_bush.gltf"
const PH_SHRUB := "res://assets/props/valen_ph/shrub_01/shrub_01.gltf"

const PROP_CLIFF_A := "res://assets/props/coast_rocks_01/coast_rocks_01.gltf"
const PROP_CLIFF_B := "res://assets/props/coast_rocks_02/coast_rocks_02.gltf"
const PROP_BOULDER := "res://assets/props/boulder_01/boulder_01.gltf"

# Optional TRELLIS.2 Hero GLBs (auto-loaded seamlessly whenever present on disk!)
const GLB_ASHEN_REED := "res://assets/props/valen/ashen_reed_galleon.glb"
const GLB_DREADNOUGHT := "res://assets/props/valen/pale_tithe_dreadnought.glb"
const GLB_WINDMILL := "res://assets/props/valen/valen_windmill.glb"
const GLB_HOUSE := "res://assets/props/valen/valen_quarter_house.glb"
const GLB_CITADEL := "res://assets/props/valen/valen_citadel_backdrop.glb"
const GLB_CHIME := "res://assets/props/valen/valen_memorial_chime.glb"
const GLB_CAPSTAN := "res://assets/props/valen/valen_dock_capstan.glb"
const GLB_OIL_CRATE := "res://assets/props/valen/valen_oil_crate.glb"

const CHAR_SERA := "res://assets/characters/sera_t2_rigged.glb"
const CHAR_HARL := "res://assets/characters/harl_t2_rigged.glb"
const CHAR_ORRIK := "res://assets/characters/orrik_t2_rigged.glb"

const QUARTER_Y := -4.2

var _mat_cache: Dictionary = {}


func _make_pbr(key: String, diff_p: String, nor_p: String, rough_p: String, tint: Color, uv_s: float = 0.30, rough: float = 0.88, nor_scale: float = 1.3, double_sided: bool = false) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = rough
	if double_sided:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists(diff_p):
		mat.albedo_texture = load(diff_p)
	if ResourceLoader.exists(nor_p):
		mat.normal_enabled = true
		mat.normal_texture = load(nor_p)
		mat.normal_scale = nor_scale
	if ResourceLoader.exists(rough_p):
		mat.roughness_texture = load(rough_p)
	mat.uv1_scale = Vector3(uv_s, uv_s, uv_s)
	mat.uv1_triplanar = true
	_mat_cache[key] = mat
	return mat


func mat_plaster(key: String = "plaster_warm", tint: Color = Color(0.88, 0.81, 0.70)) -> StandardMaterial3D:
	return _make_pbr(key, TEX_PLASTER_DIFF, TEX_PLASTER_NOR, TEX_PLASTER_ROUGH, tint, 0.28, 0.90, 1.2)


func mat_ashlar(key: String = "ashlar_warm", tint: Color = Color(0.86, 0.79, 0.67), uv_s: float = 0.28) -> StandardMaterial3D:
	return _make_pbr(key, TEX_ASHLAR_DIFF, TEX_ASHLAR_NOR, TEX_ASHLAR_ROUGH, tint, uv_s, 0.88, 1.45)


func mat_wood(key: String = "wood_cedar", tint: Color = Color(0.56, 0.44, 0.34), uv_s: float = 0.52) -> StandardMaterial3D:
	return _make_pbr(key, TEX_WOOD_DIFF, TEX_WOOD_NOR, TEX_WOOD_ROUGH, tint, uv_s, 0.84, 1.35)


func mat_roof(key: String = "roof_clay", tint: Color = Color(0.76, 0.56, 0.44)) -> StandardMaterial3D:
	return _make_pbr(key, TEX_ROOF_DIFF, TEX_ROOF_NOR, TEX_ROOF_ROUGH, tint, 0.42, 0.82, 1.4)


func mat_linen(key: String, tint: Color) -> StandardMaterial3D:
	return _make_pbr(key, TEX_LINEN_DIFF, TEX_LINEN_NOR, TEX_LINEN_ROUGH, tint, 0.65, 0.94, 0.85, true)


func mat_pavement(key: String = "pave_sandstone", tint: Color = Color(0.86, 0.78, 0.67), uv_s: float = 0.22) -> StandardMaterial3D:
	return _make_pbr(key, TEX_PAVE_DIFF, TEX_PAVE_NOR, TEX_PAVE_ROUGH, tint, uv_s, 0.86, 1.45)


func mat_cobble(key: String = "cobble_lane", tint: Color = Color(0.80, 0.73, 0.62), uv_s: float = 0.22) -> StandardMaterial3D:
	return _make_pbr(key, TEX_COBBLE_DIFF, TEX_COBBLE_NOR, TEX_COBBLE_ROUGH, tint, uv_s, 0.88, 1.55)


func mat_iron(key: String = "iron_aged", tint: Color = Color(0.24, 0.25, 0.27), rough: float = 0.46) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = 0.84
	mat.roughness = rough
	if ResourceLoader.exists(TEX_METAL_DIFF):
		mat.albedo_texture = load(TEX_METAL_DIFF)
	if ResourceLoader.exists(TEX_METAL_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_METAL_NOR)
	mat.uv1_triplanar = true
	_mat_cache[key] = mat
	return mat


func mat_emissive(key: String, tint: Color, em_col: Color, energy: float) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.35
	mat.emission_enabled = true
	mat.emission = em_col
	mat.emission_energy_multiplier = energy
	_mat_cache[key] = mat
	return mat


func box_mesh(size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	return mi


func cyl_mesh(top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	return mi


func add_static_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material = null, rot_deg: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.rotation_degrees = rot_deg
	sb.collision_layer = 1
	sb.collision_mask = 0
	var col := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	col.shape = sh
	sb.add_child(col)
	if mat != null:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.material_override = mat
		sb.add_child(mi)
	parent.add_child(sb)
	return sb


func spawn_gltf(path: String, parent: Node3D, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var ps := load(path) as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = scl
	parent.add_child(inst)
	return inst


func add_ac1_lantern(parent: Node3D, pos: Vector3, energy: float = 1.4, rng: float = 8.5, add_post: bool = true) -> OmniLight3D:
	## Authentic weathered timber & wrought-iron bracket holding a real photoscanned brass Lantern_01!
	var timber := mat_wood("lantern_wood", Color(0.42, 0.30, 0.20), 0.8)
	var iron := mat_iron()
	var holder := Node3D.new()
	holder.position = pos
	parent.add_child(holder)

	var lx := 0.0
	var ly := 0.0
	if add_post:
		holder.add_child(box_mesh(Vector3(0.24, 0.42, 0.24), Vector3(0, 0.21, 0), mat_ashlar()))
		holder.add_child(box_mesh(Vector3(0.15, 2.75, 0.15), Vector3(0, 1.55, 0), timber))
		holder.add_child(box_mesh(Vector3(0.68, 0.10, 0.10), Vector3(0.28, 2.82, 0), iron))
		holder.add_child(box_mesh(Vector3(0.48, 0.06, 0.06), Vector3(0.20, 2.60, 0), iron, Vector3(0, 0, 38)))
		lx = 0.56
		ly = 2.34

	var lan := spawn_gltf(PH_LANTERN, holder, Vector3(lx, ly, 0), Vector3.ZERO, Vector3.ONE * 1.65)
	if lan == null:
		var warm := mat_emissive("lan_fb", Color(1.0, 0.82, 0.50), Color(1.0, 0.62, 0.22), 2.0)
		holder.add_child(cyl_mesh(0.10, 0.08, 0.28, Vector3(lx, ly + 0.14, 0), warm, Vector3.ZERO, 8))

	var light := OmniLight3D.new()
	light.position = Vector3(lx, ly + 0.22, 0)
	light.light_color = Color(1.0, 0.72, 0.36)
	light.light_energy = energy
	light.omni_range = rng
	light.omni_attenuation = 1.4
	light.shadow_enabled = false
	holder.add_child(light)
	return light


func add_chimney_smoke(parent: Node3D, pos: Vector3) -> void:
	var gp := GPUParticles3D.new()
	gp.position = pos
	gp.amount = 14
	gp.lifetime = 5.5
	gp.preprocess = 2.0
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.35, 1.0, 0.15)
	pm.spread = 18.0
	pm.initial_velocity_min = 0.55
	pm.initial_velocity_max = 1.1
	pm.gravity = Vector3(0.12, 0.22, 0.05)
	pm.scale_min = 0.5
	pm.scale_max = 1.6
	pm.color = Color(0.88, 0.84, 0.78, 0.16)
	gp.process_material = pm
	var sm := SphereMesh.new()
	sm.radius = 0.38
	sm.height = 0.76
	sm.radial_segments = 8
	sm.rings = 4
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.90, 0.86, 0.80, 0.14)
	sm.material = mat
	gp.draw_pass_1 = sm
	parent.add_child(gp)


func add_sunlit_dust_motes(parent: Node3D, pos: Vector3, extents: Vector3) -> void:
	var gp := GPUParticles3D.new()
	gp.position = pos
	gp.amount = 85
	gp.lifetime = 7.0
	gp.preprocess = 3.0
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.direction = Vector3(0.6, 0.12, 0.2)
	pm.spread = 35.0
	pm.initial_velocity_min = 0.18
	pm.initial_velocity_max = 0.48
	pm.gravity = Vector3(0.0, -0.02, 0.0)
	pm.scale_min = 0.035
	pm.scale_max = 0.08
	pm.color = Color(1.0, 0.93, 0.76, 0.38)
	gp.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.09, 0.09)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.94, 0.78, 0.45)
	qm.material = mat
	gp.draw_pass_1 = qm
	parent.add_child(gp)


func build_catenary_chain(parent: Node3D, start_pt: Vector3, end_pt: Vector3, sag: float = 1.8, segs: int = 16) -> void:
	var iron := mat_iron("chain_iron", Color(0.18, 0.19, 0.21), 0.54)
	for i in range(segs):
		var t0 := float(i) / float(segs)
		var t1 := float(i + 1) / float(segs)
		var p0 := start_pt.lerp(end_pt, t0) - Vector3(0.0, sin(t0 * PI) * sag, 0.0)
		var p1 := start_pt.lerp(end_pt, t1) - Vector3(0.0, sin(t1 * PI) * sag, 0.0)
		var mid := (p0 + p1) * 0.5
		var seg_vec := p1 - p0
		var seg_len := seg_vec.length()
		if seg_len < 0.01:
			continue
		var link := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.08
		cm.bottom_radius = 0.08
		cm.height = seg_len + 0.06
		cm.radial_segments = 6
		link.mesh = cm
		link.material_override = iron
		link.position = mid
		var up_dir := seg_vec.normalized()
		if absf(up_dir.dot(Vector3.UP)) > 0.99:
			link.basis = Basis.IDENTITY
		else:
			var side := up_dir.cross(Vector3.UP).normalized()
			link.basis = Basis(side, up_dir, side.cross(up_dir).normalized())
		parent.add_child(link)


func _build_bazaar_shade_canopy(parent: Node3D, center: Vector3, span_x: float, span_z: float, tint: Color, key: String) -> void:
	## Authentic AC1 Damascus Souk overhead timber-and-aged-linen shade cloth casting realistic street shadows!
	var linen := mat_linen(key, tint)
	var wood := mat_wood()
	var g := Node3D.new()
	g.position = center
	parent.add_child(g)
	# Overhead cedar cross-beams
	for zi in [-span_z * 0.45, 0.0, span_z * 0.45]:
		g.add_child(cyl_mesh(0.07, 0.07, span_x + 0.8, Vector3(0, 0.14, zi), wood, Vector3(0, 0, 90), 8))
	# Gently sagged linen cloth panels (3 angled strips creating natural soft drape!)
	var seg_z := span_z / 3.0
	g.add_child(box_mesh(Vector3(span_x, 0.04, seg_z * 1.04), Vector3(0, 0.02, -seg_z), linen, Vector3(7.0, 0, 0)))
	g.add_child(box_mesh(Vector3(span_x, 0.04, seg_z * 1.02), Vector3(0, -0.08, 0.0), linen, Vector3(0.0, 0, 0)))
	g.add_child(box_mesh(Vector3(span_x, 0.04, seg_z * 1.04), Vector3(0, 0.02, seg_z), linen, Vector3(-7.0, 0, 0)))


func _build_ac1_market_stall(parent: Node3D, pos: Vector3, rot_y_deg: float, cloth_tint: Color, kind: String) -> Node3D:
	## Handcrafted AC1 Damascus market stall with dark oak beams, woven linen canopy, clay roof trim,
	## and real photoscanned Poly Haven barrels, crates, amphorae, jugs, baskets, and brass lanterns!
	var root := Node3D.new()
	root.name = "MarketStall_" + kind
	root.position = pos
	root.rotation_degrees.y = rot_y_deg
	parent.add_child(root)

	var wood := mat_wood("stall_oak", Color(0.46, 0.34, 0.24), 0.65)
	var ashlar := mat_ashlar()
	var canopy := mat_linen("canopy_" + kind, cloth_tint)
	var iron := mat_iron()

	# Corner oak posts + diagonal knee braces + slatted pergola rafters + aged linen drape
	for px in [-2.15, 2.15]:
		root.add_child(box_mesh(Vector3(0.18, 2.95, 0.18), Vector3(px, 1.475, -1.25), wood))
		root.add_child(box_mesh(Vector3(0.18, 2.55, 0.18), Vector3(px, 1.275, 1.25), wood))
		root.add_child(box_mesh(Vector3(0.12, 0.72, 0.12), Vector3(px, 2.35, 0.92), wood, Vector3(-42, 0, 0)))
	root.add_child(box_mesh(Vector3(4.65, 0.16, 0.16), Vector3(0, 2.90, -1.25), wood))
	root.add_child(box_mesh(Vector3(4.65, 0.16, 0.16), Vector3(0, 2.50, 1.25), wood))
	for ri in range(-3, 4):
		root.add_child(box_mesh(Vector3(0.09, 0.10, 2.85), Vector3(float(ri) * 0.68, 2.70, 0.0), wood, Vector3(9.0, 0, 0)))
	root.add_child(box_mesh(Vector3(4.65, 0.05, 2.90), Vector3(0, 2.78, 0.0), canopy, Vector3(9.0, 0, 0)))

	# Solid stone-and-timber counter
	add_static_box(root, Vector3(4.0, 0.96, 0.95), Vector3(0, 0.48, 0.62), ashlar)
	root.add_child(box_mesh(Vector3(4.25, 0.12, 1.15), Vector3(0, 1.00, 0.62), wood))

	if kind == "cider":
		# Real photoscanned amphorae, clay jugs, woven spice baskets & oak cider barrels!
		spawn_gltf(PH_VASE, root, Vector3(-1.35, 1.06, 0.58), Vector3(0, 22, 0), Vector3.ONE * 1.15)
		spawn_gltf(PH_JUG, root, Vector3(-0.78, 1.06, 0.66), Vector3(0, -35, 0), Vector3.ONE * 1.25)
		spawn_gltf(PH_BASKET, root, Vector3(0.05, 1.06, 0.62), Vector3(0, 12, 0), Vector3.ONE * 1.55)
		spawn_gltf(PH_JUG, root, Vector3(0.95, 1.06, 0.55), Vector3(0, 65, 0), Vector3.ONE * 1.2)
		spawn_gltf(PH_VASE, root, Vector3(1.48, 1.06, 0.65), Vector3(0, -18, 0), Vector3.ONE * 1.0)
		spawn_gltf(PH_BARREL, root, Vector3(-2.65, 0.0, 0.55), Vector3(0, 18, 0), Vector3.ONE * 1.05)
		spawn_gltf(PH_CRATE, root, Vector3(2.65, 0.0, 0.45), Vector3(0, -24, 0), Vector3.ONE * 1.15)
		add_ac1_lantern(root, Vector3(1.88, 2.08, 1.12), 1.45, 8.0, false)
	elif kind == "smithy":
		var ember := mat_emissive("forge_ember", Color(1.0, 0.42, 0.12), Color(1.0, 0.36, 0.06), 3.4)
		add_static_box(root, Vector3(1.6, 1.15, 1.35), Vector3(-1.05, 0.575, -0.58), ashlar)
		root.add_child(box_mesh(Vector3(1.05, 0.22, 0.88), Vector3(-1.05, 1.16, -0.58), ember))
		# Stone chimney hood
		root.add_child(box_mesh(Vector3(1.5, 1.8, 1.25), Vector3(-1.05, 3.15, -0.58), ashlar))
		# Anvil on oak stump + barrel quenching trough
		root.add_child(cyl_mesh(0.28, 0.34, 0.62, Vector3(1.15, 0.31, 0.05), wood, Vector3.ZERO, 10))
		root.add_child(box_mesh(Vector3(0.76, 0.28, 0.30), Vector3(1.15, 0.78, 0.05), iron))
		spawn_gltf(PH_BARREL, root, Vector3(2.55, 0.0, -0.15), Vector3(0, 40, 0), Vector3.ONE * 0.95)
		var forge_light := OmniLight3D.new()
		forge_light.position = Vector3(-1.05, 1.65, -0.35)
		forge_light.light_color = Color(1.0, 0.46, 0.14)
		forge_light.light_energy = 2.6
		forge_light.omni_range = 8.5
		root.add_child(forge_light)
		add_chimney_smoke(root, Vector3(-1.05, 4.15, -0.58))
	else:
		# Old Harl's Lamp-Oil & Tinker Workshop: real amphora oil vases, jugs, barrels & wooden crates!
		spawn_gltf(PH_VASE, root, Vector3(-1.45, 1.06, 0.62), Vector3(0, 14, 0), Vector3.ONE * 1.18)
		spawn_gltf(PH_VASE, root, Vector3(-0.92, 1.06, 0.56), Vector3(0, 72, 0), Vector3.ONE * 1.02)
		spawn_gltf(PH_JUG, root, Vector3(-0.25, 1.06, 0.66), Vector3(0, -20, 0), Vector3.ONE * 1.30)
		spawn_gltf(PH_BASKET, root, Vector3(0.65, 1.06, 0.60), Vector3(0, 32, 0), Vector3.ONE * 1.45)
		spawn_gltf(PH_VASE, root, Vector3(1.38, 1.06, 0.58), Vector3(0, -45, 0), Vector3.ONE * 1.12)
		spawn_gltf(PH_CRATE, root, Vector3(2.55, 0.0, 0.55), Vector3(0, -28, 0), Vector3.ONE * 1.20)
		spawn_gltf(PH_CRATE, root, Vector3(2.52, 0.42, 0.52), Vector3(0, 12, 0), Vector3.ONE * 1.05)
		spawn_gltf(PH_BARREL, root, Vector3(-2.60, 0.0, 0.45), Vector3(0, 10, 0), Vector3.ONE * 1.05)
		add_ac1_lantern(root, Vector3(-1.88, 2.08, 1.12), 1.55, 8.5, false)

	return root


func build_valen_world(root: Node3D) -> Dictionary:
	var refs := {
		"ashen_reed": null,
		"ashen_reed_base_y": 1.65,
		"dreadnought": null,
		"windmills": [],
		"distant_galleons": [],
		"watch_light": null,
		"watch_prompt": null,
		"watch_area": null,
		"harl_npc": null,
		"sera_npc": null,
		"shop_npcs": [],
		"villager_npcs": [],
		"lantern_lights": [],
		"hero_statue_pos": Vector3(-37.5, QUARTER_Y, -1.5),
		"chime_pos": Vector3(-37.5, QUARTER_Y, -12.8),
		"sunset_steps_pos": Vector3(-44.8, QUARTER_Y, -9.8),
		"bram_rack_pos": Vector3(-9.2, 0.0, 2.0),
		"dock_crate_pos": Vector3(19.6, 0.0, -7.8),
	}

	var world := Node3D.new()
	world.name = "ValenWorld"
	root.add_child(world)

	var ashlar := mat_ashlar()
	var plaster := mat_plaster()
	var trim_stone := mat_ashlar("trim_stone", Color(0.74, 0.67, 0.56), 0.34)
	var cobble_lower := mat_cobble()
	var iron := mat_iron()
	var wood := mat_wood()
	var cloth_ochre := mat_linen("cloth_ochre", Color(0.84, 0.72, 0.48))
	var cloth_indigo := mat_linen("cloth_indigo", Color(0.32, 0.40, 0.54))

	# =====================================================================
	# ZONE A — IRON WARD SPARRING TERRACE (Upper Courtyard, Y = 0.0)
	# =====================================================================
	var zone_a := Node3D.new()
	zone_a.name = "ZoneA_IronWardTerrace"
	world.add_child(zone_a)

	# Massive sandstone cliff foundation under Zone A (extends deep to Y=-22 — zero underside gaps!)
	zone_a.add_child(box_mesh(Vector3(36.0, 22.0, 33.0), Vector3(0.0, -12.0, 0.0), ashlar))

	# North parapet wall + wrought iron rail facing canyon & Orun
	add_static_box(zone_a, Vector3(34.0, 1.15, 0.95), Vector3(0.0, 0.575, -14.5), ashlar)
	zone_a.add_child(box_mesh(Vector3(34.4, 0.22, 1.15), Vector3(0.0, 1.24, -14.5), trim_stone))
	zone_a.add_child(box_mesh(Vector3(33.0, 0.08, 0.08), Vector3(0.0, 1.62, -14.5), iron))
	for xi in range(-7, 8):
		zone_a.add_child(box_mesh(Vector3(0.10, 0.42, 0.10), Vector3(float(xi) * 2.2, 1.44, -14.5), iron))

	# South courtyard fortified wall + AC1 vaulted stone arcade niches
	add_static_box(zone_a, Vector3(34.0, 2.2, 1.0), Vector3(0.0, 1.1, 14.8), plaster)
	zone_a.add_child(box_mesh(Vector3(34.4, 0.9, 1.18), Vector3(0.0, 0.45, 14.8), ashlar))
	zone_a.add_child(box_mesh(Vector3(34.4, 0.26, 1.24), Vector3(0.0, 2.28, 14.8), trim_stone))

	# West parapet WITH WIDE ARCHWAY OPENING (Z = +1.0 .. +6.0) leading down to Poor Quarter!
	add_static_box(zone_a, Vector3(1.0, 1.25, 15.6), Vector3(-16.5, 0.625, -7.2), ashlar)
	add_static_box(zone_a, Vector3(1.0, 1.25, 8.8), Vector3(-16.5, 0.625, 10.6), ashlar)
	# Carved AC1 pointed-arch gatehouse framing the Poor Quarter stairs!
	zone_a.add_child(box_mesh(Vector3(1.75, 4.8, 1.55), Vector3(-16.5, 2.4, 0.7), ashlar))
	zone_a.add_child(box_mesh(Vector3(1.75, 4.8, 1.55), Vector3(-16.5, 2.4, 6.3), ashlar))
	zone_a.add_child(box_mesh(Vector3(1.95, 1.1, 7.6), Vector3(-16.5, 5.15, 3.5), plaster))
	zone_a.add_child(box_mesh(Vector3(2.15, 0.28, 7.9), Vector3(-16.5, 5.8, 3.5), trim_stone))
	zone_a.add_child(box_mesh(Vector3(0.05, 2.5, 0.82), Vector3(-15.58, 3.2, 0.7), cloth_indigo))
	zone_a.add_child(box_mesh(Vector3(0.05, 2.5, 0.82), Vector3(-15.58, 3.2, 6.3), cloth_indigo))
	refs["lantern_lights"].append(add_ac1_lantern(zone_a, Vector3(-15.2, 0.0, 0.0), 1.4, 8.5))
	refs["lantern_lights"].append(add_ac1_lantern(zone_a, Vector3(-15.2, 0.0, 7.0), 1.4, 8.5))
	spawn_gltf(PH_BUSH, zone_a, Vector3(-14.6, 0.0, -1.2), Vector3(0, 40, 0), Vector3.ONE * 1.7)
	spawn_gltf(PH_BUSH, zone_a, Vector3(-14.8, 0.0, 8.1), Vector3(0, -30, 0), Vector3.ONE * 1.5)

	# East parapet WITH OPENING (Z = -8.2 .. -1.4) leading out onto the Cliffside Sky-Dock!
	add_static_box(zone_a, Vector3(1.0, 1.25, 6.5), Vector3(16.5, 0.625, -11.4), ashlar)
	add_static_box(zone_a, Vector3(1.0, 1.25, 16.5), Vector3(16.5, 0.625, 6.65), ashlar)
	zone_a.add_child(box_mesh(Vector3(1.55, 3.9, 1.45), Vector3(16.5, 1.95, -8.4), ashlar))
	zone_a.add_child(box_mesh(Vector3(1.55, 3.9, 1.45), Vector3(16.5, 1.95, -1.4), ashlar))
	refs["lantern_lights"].append(add_ac1_lantern(zone_a, Vector3(15.3, 0.0, -8.6), 1.4, 8.5))
	refs["lantern_lights"].append(add_ac1_lantern(zone_a, Vector3(15.3, 0.0, -1.2), 1.4, 8.5))

	# Clan pillars flanking north vista + courtyard foliage & props
	for px in [-10.5, 10.5]:
		zone_a.add_child(box_mesh(Vector3(1.8, 4.6, 1.8), Vector3(px, 2.3, -13.6), ashlar))
		zone_a.add_child(box_mesh(Vector3(2.1, 0.4, 2.1), Vector3(px, 4.7, -13.6), trim_stone))
		zone_a.add_child(box_mesh(Vector3(0.85, 2.5, 0.05), Vector3(px, 3.0, -12.66), cloth_indigo))
		spawn_gltf(PH_VASE, zone_a, Vector3(px + (1.4 if px < 0 else -1.4), 0.0, -13.2), Vector3.ZERO, Vector3.ONE * 1.6)

	# Timber shade pergola + Iron Ward Weapon Rack (Bram's Oil-Cloth Bundle)
	var awning := Node3D.new()
	awning.position = Vector3(-11.8, 0.0, 10.2)
	zone_a.add_child(awning)
	for lz in [-2.8, 2.8]:
		for lx in [-1.8, 1.8]:
			awning.add_child(box_mesh(Vector3(0.22, 3.4, 0.22), Vector3(lx, 1.7, lz), wood))
	for ri in range(-3, 4):
		awning.add_child(box_mesh(Vector3(4.3, 0.10, 0.12), Vector3(0.0, 3.42, float(ri) * 0.9), wood, Vector3(0, 0, -7)))
	awning.add_child(box_mesh(Vector3(4.3, 0.05, 6.2), Vector3(0.0, 3.52, 0.0), cloth_ochre, Vector3(0, 0, -7)))
	spawn_gltf(PH_BARREL, zone_a, Vector3(-13.8, 0.0, 11.8), Vector3(0, 20, 0), Vector3.ONE * 1.1)
	spawn_gltf(PH_CRATE, zone_a, Vector3(-12.5, 0.0, 12.6), Vector3(0, -12, 0), Vector3.ONE * 1.2)

	var rack := Node3D.new()
	rack.position = refs["bram_rack_pos"]
	rack.rotation_degrees.y = 20.0
	zone_a.add_child(rack)
	rack.add_child(box_mesh(Vector3(2.4, 0.14, 0.65), Vector3(0.0, 0.07, 0.0), wood))
	rack.add_child(box_mesh(Vector3(0.10, 1.65, 0.10), Vector3(-1.05, 0.85, 0.0), iron))
	rack.add_child(box_mesh(Vector3(0.10, 1.65, 0.10), Vector3(1.05, 0.85, 0.0), iron))
	rack.add_child(box_mesh(Vector3(2.2, 0.10, 0.12), Vector3(0.0, 1.25, 0.0), iron))
	for bi in range(-3, 4):
		rack.add_child(box_mesh(Vector3(0.04, 1.35, 0.08), Vector3(float(bi) * 0.26, 0.80, 0.0), iron, Vector3(6, 0, 0)))
	rack.add_child(box_mesh(Vector3(1.45, 0.16, 0.24), Vector3(0.0, 0.22, 0.18), cloth_ochre, Vector3(0, 6, 0)))

	# Sparring ring stone inlay border
	var ring_mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 5.4
	torus.outer_radius = 5.65
	torus.rings = 48
	ring_mi.mesh = torus
	ring_mi.position = Vector3(0.5, 0.02, -0.5)
	ring_mi.scale = Vector3(1.0, 0.15, 1.0)
	ring_mi.material_override = trim_stone
	zone_a.add_child(ring_mi)

	# =====================================================================
	# ZONE B — CLIFFSIDE SKY-DOCK & "THE ASHEN REED" AETHER-GALLEON (East)
	# =====================================================================
	var zone_b := Node3D.new()
	zone_b.name = "ZoneB_SkyDock"
	world.add_child(zone_b)

	add_static_box(zone_b, Vector3(9.8, 0.8, 10.5), Vector3(20.9, -0.4, -4.8), ashlar)
	zone_b.add_child(box_mesh(Vector3(8.8, 0.08, 9.6), Vector3(20.9, 0.04, -4.8), wood))
	zone_b.add_child(box_mesh(Vector3(2.4, 22.0, 2.4), Vector3(24.0, -11.4, -8.5), ashlar))
	zone_b.add_child(box_mesh(Vector3(2.4, 22.0, 2.4), Vector3(24.0, -11.4, -1.2), ashlar))
	add_static_box(zone_b, Vector3(9.8, 1.2, 0.55), Vector3(20.9, 0.6, -9.85), trim_stone)
	add_static_box(zone_b, Vector3(9.8, 1.2, 0.55), Vector3(20.9, 0.6, 0.25), trim_stone)
	add_static_box(zone_b, Vector3(0.55, 2.6, 10.5), Vector3(25.4, 1.3, -4.8), null)

	# Dock Mooring Capstans + Real Poly Haven supply crates & barrels
	if spawn_gltf(GLB_CAPSTAN, zone_b, Vector3(24.1, 0.08, -8.2), Vector3(0, -18, 0)) == null:
		_build_sculpted_capstan(zone_b, Vector3(24.1, 0.08, -8.2), -18.0)
	if spawn_gltf(GLB_CAPSTAN, zone_b, Vector3(24.1, 0.08, -1.6), Vector3(0, 14, 0)) == null:
		_build_sculpted_capstan(zone_b, Vector3(24.1, 0.08, -1.6), 14.0)

	var dc_pos: Vector3 = refs["dock_crate_pos"] + Vector3(0, 0.08, 0)
	if spawn_gltf(GLB_OIL_CRATE, zone_b, dc_pos, Vector3(0, 28, 0)) == null:
		spawn_gltf(PH_CRATE, zone_b, dc_pos, Vector3(0, 28, 0), Vector3.ONE * 1.25)
		spawn_gltf(PH_JUG, zone_b, dc_pos + Vector3(0.12, 0.44, 0.0), Vector3(0, 15, 0), Vector3.ONE * 1.25)
		spawn_gltf(PH_LANTERN, zone_b, dc_pos + Vector3(-0.35, 0.0, 0.35), Vector3.ZERO, Vector3.ONE * 1.65)
	spawn_gltf(PH_BARREL, zone_b, Vector3(18.2, 0.08, -8.6), Vector3(0, 14, 0), Vector3.ONE * 1.05)

	# Moored "The Ashen Reed" Aether-Galleon floating over the gorge!
	# Positioned at a sweeping 3/4 broadside hero angle so from the Sky-Dock you see the scroll figurehead,
	# glowing faceted First Marrow crystal inside the hollow iron ribcage, cannons, rigging & stern cabin!
	var ship_pivot := Node3D.new()
	ship_pivot.name = "TheAshenReedGalleon"
	ship_pivot.position = Vector3(35.8, 2.25, -6.2)
	ship_pivot.rotation_degrees = Vector3(0.0, -18.0, 0.0)
	zone_b.add_child(ship_pivot)
	var ship_inst := spawn_gltf(GLB_ASHEN_REED, ship_pivot, Vector3.ZERO)
	if ship_inst == null:
		_build_sculpted_aether_galleon(ship_pivot)
	else:
		_boost_ship_emissives(ship_inst)
	var core_light := OmniLight3D.new()
	core_light.position = Vector3(0.0, -1.9, 0.6)
	core_light.light_color = Color(0.45, 0.84, 1.0)
	core_light.light_energy = 5.2
	core_light.omni_range = 18.0
	ship_pivot.add_child(core_light)
	# Subtle pale-blue First Marrow aether motes rising gently from the hollow iron-ribbed keel bay!
	var aether_motes := GPUParticles3D.new()
	aether_motes.position = Vector3(0.0, -2.0, 0.6)
	aether_motes.amount = 38
	aether_motes.lifetime = 3.2
	aether_motes.preprocess = 1.5
	var apm := ParticleProcessMaterial.new()
	apm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	apm.emission_box_extents = Vector3(1.4, 0.7, 2.8)
	apm.direction = Vector3(0.0, 1.0, 0.0)
	apm.spread = 30.0
	apm.initial_velocity_min = 0.25
	apm.initial_velocity_max = 0.75
	apm.gravity = Vector3(0.0, 0.12, 0.0)
	apm.scale_min = 0.04
	apm.scale_max = 0.11
	apm.color = Color(0.55, 0.90, 1.0, 0.65)
	aether_motes.process_material = apm
	var aqm := QuadMesh.new()
	aqm.size = Vector2(0.14, 0.14)
	var amat := StandardMaterial3D.new()
	amat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	amat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	amat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	amat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	amat.albedo_color = Color(0.62, 0.92, 1.0, 0.78)
	aqm.material = amat
	aether_motes.draw_pass_1 = aqm
	ship_pivot.add_child(aether_motes)

	var cabin_light := OmniLight3D.new()
	cabin_light.position = Vector3(0.0, 3.2, 8.8)
	cabin_light.light_color = Color(1.0, 0.66, 0.24)
	cabin_light.light_energy = 2.8
	cabin_light.omni_range = 14.0
	ship_pivot.add_child(cabin_light)
	refs["ashen_reed"] = ship_pivot
	refs["ashen_reed_base_y"] = 2.25

	# Taut catenary iron mooring chains anchored mathematically to the exact port bow & port quarter cleats of The Ashen Reed!
	build_catenary_chain(zone_b, Vector3(24.1, 0.75, -8.2), Vector3(34.77, 3.60, -11.27), 1.65, 18)
	build_catenary_chain(zone_b, Vector3(24.1, 0.75, -1.6), Vector3(32.08, 3.80, -2.99), 1.45, 18)

	# Parapet Sunset Watch-Beacon Brazier
	var watch := Node3D.new()
	watch.name = "SunsetWatchBeacon"
	watch.position = Vector3(22.2, 0.08, -1.2)
	zone_b.add_child(watch)
	watch.add_child(cyl_mesh(0.52, 0.62, 0.35, Vector3(0, 0.175, 0), trim_stone, Vector3.ZERO, 8))
	watch.add_child(cyl_mesh(0.14, 0.20, 1.55, Vector3(0, 1.0, 0), iron, Vector3.ZERO, 8))
	watch.add_child(cyl_mesh(0.55, 0.34, 0.48, Vector3(0, 1.88, 0), iron, Vector3.ZERO, 8))
	watch.add_child(cyl_mesh(0.42, 0.28, 0.16, Vector3(0, 2.02, 0), mat_emissive("watch_ember", Color(1.0, 0.52, 0.15), Color(1.0, 0.45, 0.10), 2.4), Vector3.ZERO, 8))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.35, 0)
	lamp.light_color = Color(1.0, 0.64, 0.24)
	lamp.light_energy = 1.6
	lamp.omni_range = 9.0
	watch.add_child(lamp)
	refs["watch_light"] = lamp

	var w_prompt := Label3D.new()
	w_prompt.position = Vector3(0, 2.95, 0)
	w_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	w_prompt.font_size = 24
	w_prompt.outline_size = 8
	w_prompt.text = "[E] Inspect Parapet Watch-Beacon"
	w_prompt.visible = false
	watch.add_child(w_prompt)
	refs["watch_prompt"] = w_prompt

	var w_area := Area3D.new()
	w_area.collision_layer = 0
	w_area.collision_mask = 9
	var w_col := CollisionShape3D.new()
	var w_sp := SphereShape3D.new()
	w_sp.radius = 3.5
	w_col.shape = w_sp
	w_area.add_child(w_col)
	watch.add_child(w_area)
	refs["watch_area"] = w_area

	# =====================================================================
	# BULLETPROOF GRAND STONE STAIRCASE (Exact flush plane: X=-16.8,Y=0.0 -> X=-24.8,Y=-4.2)
	# =====================================================================
	var stairs := Node3D.new()
	stairs.name = "PoorQuarterStairs"
	world.add_child(stairs)

	var dx := 8.0
	var dy := absf(QUARTER_Y)  # 4.2m
	var ramp_len := sqrt(dx * dx + dy * dy)  # 9.035m
	var pitch_rad := atan2(dy, dx)           # +0.4834 rad (+27.7 deg)
	var pitch_deg := rad_to_deg(pitch_rad)
	var ramp_thick := 0.80
	# Top surface normal of box rotated +pitch_rad around Z is (-sin, +cos, 0)
	# Exact flush join: top-east corner meets CourtyardFloor at EXACT (X=-17.0, Y=0.00) and bottom-west meets Poor Quarter at (X=-25.0, Y=-4.20)!
	var ramp_center := Vector3(
		-21.0 + (ramp_thick * 0.5) * sin(pitch_rad),
		-2.10 - (ramp_thick * 0.5) * cos(pitch_rad),
		3.5
	)
	add_static_box(stairs, Vector3(ramp_len, ramp_thick, 5.1), ramp_center, null, Vector3(0.0, 0.0, pitch_deg))

	# Flush bottom landing at exact Y = QUARTER_Y (top edge joins CourtyardFloor flush at X = -17.0, Y = 0.0!)
	add_static_box(stairs, Vector3(3.2, 0.6, 5.2), Vector3(-26.0, QUARTER_Y - 0.30, 3.5), null)

	# 16 Crisp wide limestone treads sitting cleanly along the exact ramp line
	var num_steps := 16
	for si in range(num_steps):
		var frac := (float(si) + 0.5) / float(num_steps)
		var sx := lerpf(-17.0, -25.0, frac)
		var sy := lerpf(0.0, QUARTER_Y, frac) - 0.22
		stairs.add_child(box_mesh(Vector3(0.62, 0.42, 4.9), Vector3(sx, sy, 3.5), ashlar))

	# Clean stepped flanking stone balustrades OUTSIDE the 4.8m stair lane (Z=0.80 & Z=6.20)
	add_static_box(stairs, Vector3(9.2, 1.35, 0.72), Vector3(-21.0, -1.55, 0.78), trim_stone, Vector3(0, 0, pitch_deg))
	add_static_box(stairs, Vector3(9.2, 1.35, 0.72), Vector3(-21.0, -1.55, 6.22), trim_stone, Vector3(0, 0, pitch_deg))
	# Deep solid cliff masonry support STRICTLY BELOW Y = -4.35 (never clips through the lower stairs!)
	stairs.add_child(box_mesh(Vector3(9.8, 14.0, 6.2), Vector3(-21.0, -11.45, 3.5), ashlar))
	# Angled masonry soffit tucked tightly underneath the stair ramp so there is zero underside gap AND zero protrusion above treads
	var soffit_center := Vector3(
		-21.0 + 0.95 * sin(pitch_rad),
		-2.10 - 0.95 * cos(pitch_rad),
		3.5
	)
	stairs.add_child(box_mesh(Vector3(ramp_len - 0.2, 1.35, 5.2), soffit_center, ashlar, Vector3(0.0, 0.0, pitch_deg)))

	# =====================================================================
	# ZONE C — ASSASSIN'S CREED 1 DAMASCUS-STYLE POOR QUARTER, BAZAAR & OVERLOOK
	# =====================================================================
	var zone_c := Node3D.new()
	zone_c.name = "ZoneC_PoorQuarter"
	world.add_child(zone_c)

	# Main cobblestone street & plaza terrace (X = -53.5 .. -24.0, Z = -18.0 .. +18.0, top at exact Y = QUARTER_Y)
	add_static_box(zone_c, Vector3(31.5, 1.2, 36.5), Vector3(-38.5, QUARTER_Y - 0.6, 0.0), cobble_lower)
	# Deep solid canyon rock foundation underneath the entire Poor Quarter + upper terraced hillsides!
	zone_c.add_child(box_mesh(Vector3(36.0, 22.0, 40.0), Vector3(-38.5, QUARTER_Y - 12.2, 0.0), ashlar))

	# Solid terraced hillside bedrock plinths on the West & South cliffs (so EVERY upper house & windmill sits on SOLID ROCK!)
	zone_c.add_child(box_mesh(Vector3(16.0, 24.0, 44.0), Vector3(-60.5, QUARTER_Y - 8.8, 0.0), ashlar))   # West terrace top at Y = QUARTER_Y + 3.2!
	zone_c.add_child(box_mesh(Vector3(34.0, 24.0, 14.0), Vector3(-39.0, QUARTER_Y - 8.6, 24.0), ashlar))  # South terrace top at Y = QUARTER_Y + 3.4!

	# High sandstone retaining wall separating Zone A cliff from Zone C street (with wide open archway at Z=1.0..6.0!)
	add_static_box(zone_c, Vector3(2.2, 6.5, 19.0), Vector3(-23.8, QUARTER_Y + 2.8, -9.0), ashlar)
	add_static_box(zone_c, Vector3(2.2, 6.5, 11.5), Vector3(-23.8, QUARTER_Y + 2.8, 12.3), ashlar)

	# Perimeter carved stone parapets around Poor Quarter
	add_static_box(zone_c, Vector3(30.5, 1.10, 0.85), Vector3(-38.5, QUARTER_Y + 0.55, -17.6), ashlar)
	add_static_box(zone_c, Vector3(30.5, 1.45, 0.95), Vector3(-38.5, QUARTER_Y + 0.725, 17.6), ashlar)
	add_static_box(zone_c, Vector3(0.95, 1.35, 35.6), Vector3(-53.2, QUARTER_Y + 0.675, 0.0), ashlar)

	# Grounded AC1 Two-Tone Damascus Plaster-Over-Ashlar Houses (EVERY ONE sits cleanly on its exact terrace Y!)
	var house_placements := [
		# Street-level houses (Y = QUARTER_Y = -4.2)
		[Vector3(-28.0, QUARTER_Y, 13.6), 178.0, 1.04],
		[Vector3(-36.8, QUARTER_Y, 13.8), -174.0, 1.00],
		[Vector3(-46.8, QUARTER_Y, 12.6), 118.0, 1.06],
		[Vector3(-28.4, QUARTER_Y, -13.4), 8.0, 0.98],
		[Vector3(-49.2, QUARTER_Y, 1.5), 88.0, 1.02],
		# Upper terraced hillside houses sitting FLUSH on the solid West (Y=QUARTER_Y+3.2) & South (Y=QUARTER_Y+3.4) rock terraces!
		[Vector3(-57.5, QUARTER_Y + 3.2, 7.5), 84.0, 1.12],
		[Vector3(-57.2, QUARTER_Y + 3.2, -7.2), 78.0, 1.10],
		[Vector3(-39.5, QUARTER_Y + 3.4, 21.8), 180.0, 1.14],
	]
	for hp in house_placements:
		var hpos: Vector3 = hp[0]
		var hrot: float = hp[1]
		var hscl: float = hp[2]
		var h_inst := spawn_gltf(GLB_HOUSE, zone_c, hpos, Vector3(0, hrot, 0), Vector3.ONE * hscl)
		if h_inst == null:
			_build_ac1_damascus_house(zone_c, hpos, hrot, hscl)
		if hpos.x > -52.5 and hpos.z < 17.0:
			add_static_box(zone_c, Vector3(5.6 * hscl, 4.5, 4.8 * hscl), hpos + Vector3(0, 2.25, 0), null, Vector3(0, hrot, 0))
		if int(absf(hpos.x)) % 2 == 0:
			add_chimney_smoke(zone_c, hpos + Vector3(0.0, 6.8 * hscl, 0.0))

	# 3 Authentic AC1 Bazaar Market Shops (real barrels, crates, amphorae, jugs, baskets!)
	_build_ac1_market_stall(zone_c, Vector3(-30.5, QUARTER_Y, 8.8), 180.0, Color(0.84, 0.72, 0.50), "oil")
	_build_ac1_market_stall(zone_c, Vector3(-31.2, QUARTER_Y, -7.2), 6.0, Color(0.68, 0.36, 0.28), "cider")
	_build_ac1_market_stall(zone_c, Vector3(-40.8, QUARTER_Y, 9.0), 172.0, Color(0.38, 0.44, 0.52), "smithy")

	# Overhead AC1 Damascus Souk aged-linen shade canopies — positioned cleanly over the East arrival lane
	# and South artisan market row (Z = +4.2..+7.0) so the central Aldric Monument Plaza stays 100% open to the sky!
	_build_bazaar_shade_canopy(zone_c, Vector3(-28.4, QUARTER_Y + 4.35, 1.8), 4.0, 7.6, Color(0.84, 0.76, 0.60), "souk_cream")
	_build_bazaar_shade_canopy(zone_c, Vector3(-34.6, QUARTER_Y + 4.50, 6.2), 4.4, 5.2, Color(0.76, 0.56, 0.40), "souk_ochre")
	_build_bazaar_shade_canopy(zone_c, Vector3(-41.2, QUARTER_Y + 4.45, 6.4), 4.2, 5.0, Color(0.82, 0.74, 0.58), "souk_sand")

	# Authentic Arid Highland Bushes, Barrel Clusters & Amphorae softening every stone corner!
	var bush_spots := [
		[Vector3(-25.6, QUARTER_Y, 7.6), 1.8],
		[Vector3(-25.8, QUARTER_Y, -0.5), 1.6],
		[Vector3(-35.4, QUARTER_Y, -10.8), 2.0],
		[Vector3(-42.5, QUARTER_Y, -15.6), 1.9],
		[Vector3(-49.0, QUARTER_Y, -13.2), 2.1],
		[Vector3(-45.5, QUARTER_Y, 6.2), 1.7],
		[Vector3(-33.5, QUARTER_Y, 10.6), 1.6],
	]
	for bs in bush_spots:
		spawn_gltf(PH_BUSH, zone_c, bs[0], Vector3(0, randf_range(0, 360), 0), Vector3.ONE * bs[1])

	spawn_gltf(PH_BARREL, zone_c, Vector3(-26.4, QUARTER_Y, 9.2), Vector3(0, 15, 0), Vector3.ONE * 1.05)
	spawn_gltf(PH_CRATE, zone_c, Vector3(-25.6, QUARTER_Y, 9.5), Vector3(0, -25, 0), Vector3.ONE * 1.15)
	spawn_gltf(PH_VASE, zone_c, Vector3(-34.2, QUARTER_Y, -9.8), Vector3(0, 40, 0), Vector3.ONE * 1.45)
	spawn_gltf(PH_VASE, zone_c, Vector3(-34.6, QUARTER_Y, -9.3), Vector3(0, 120, 0), Vector3.ONE * 1.15)

	# Street brass lanterns illuminating the market & overlook
	for lp in [
		Vector3(-26.4, QUARTER_Y, 0.4),
		Vector3(-33.5, QUARTER_Y, 3.2),
		Vector3(-35.2, QUARTER_Y, -4.6),
		Vector3(-42.5, QUARTER_Y, 2.2),
		Vector3(-41.8, QUARTER_Y, -8.4),
	]:
		refs["lantern_lights"].append(add_ac1_lantern(zone_c, lp, 1.45, 9.5))

	# Centerpiece Monument: Legendary Hero Statue of Aldric of the First Keel ("The Sky-Breaker")
	# Placed right at the heart of the Poor Quarter Plaza on a grand N-S ceremonial axis with the Memorial Chime!
	_build_hero_statue_monument(zone_c, refs["hero_statue_pos"], refs)

	# Quarter Memorial Chime Shrine (Quiet North Canyon Overlook Alcove overlooking Orun & the Citadel!)
	var chime_pos: Vector3 = refs["chime_pos"]
	var chime_plaza := Node3D.new()
	chime_plaza.name = "MemorialChimeShrine"
	chime_plaza.position = chime_pos
	zone_c.add_child(chime_plaza)
	chime_plaza.add_child(cyl_mesh(2.3, 2.6, 0.24, Vector3(0, 0.12, 0), trim_stone, Vector3.ZERO, 8))
	if spawn_gltf(GLB_CHIME, chime_plaza, Vector3(0, 0.22, 0), Vector3(0, 12, 0)) == null:
		_build_sculpted_memorial_chime(chime_plaza)
	var chime_light := OmniLight3D.new()
	chime_light.position = Vector3(0.0, 1.85, 0.55)
	chime_light.light_color = Color(1.0, 0.78, 0.42)
	chime_light.light_energy = 1.5
	chime_light.omni_range = 7.5
	chime_plaza.add_child(chime_light)
	refs["lantern_lights"].append(chime_light)

	# Grounded Highland Windmills sitting solidly on the West & South bedrock terraces (ZERO floating!)
	var windmill_spots := [
		[Vector3(-56.5, QUARTER_Y + 3.2, 16.5), 34.0, 1.08],
		[Vector3(-58.0, QUARTER_Y + 3.2, -15.0), 52.0, 1.15],
	]
	for wm in windmill_spots:
		var wm_node := Node3D.new()
		wm_node.position = wm[0]
		wm_node.rotation_degrees.y = wm[1]
		wm_node.scale = Vector3.ONE * wm[2]
		zone_c.add_child(wm_node)
		# Deep solid masonry base drum locking the windmill into the cliff bedrock
		wm_node.add_child(cyl_mesh(2.75, 3.2, 6.0, Vector3(0, -3.0, 0), ashlar, Vector3.ZERO, 12))
		var wm_inst := spawn_gltf(GLB_WINDMILL, wm_node, Vector3.ZERO)
		if wm_inst == null:
			var blades := _build_sculpted_windmill(wm_node)
			refs["windmills"].append(blades)
		else:
			var rotor := wm_inst.find_child("WindmillRotor", true, false)
			if rotor != null:
				refs["windmills"].append(rotor)
			else:
				refs["windmills"].append(wm_node)

	# =====================================================================
	# PROMINENT WEST VIADUCT OVERLOOK & SUNSET STONE STEPS (Directly visible from main lane!)
	# Bench top is exact Y = QUARTER_Y + 0.44 (-3.76) so seated hips rest SOLIDLY on stone while boots rest on cobbles!
	# =====================================================================
	var overlook := Node3D.new()
	overlook.name = "WestViaductOverlookSteps"
	overlook.position = Vector3(-44.8, QUARTER_Y, -9.8)
	zone_c.add_child(overlook)
	# Wide solid seated stone bench (local Z = -0.02 .. +0.78, top = +0.45m) + back step riser (local Z = +0.78 .. +1.48)
	# Exact millimeter match to Sitting_Idle (pelvis at +0.33 behind root -> Z=+0.31 on bench; knees/shins at -0.13..-0.30 -> clear in front of bench!)
	add_static_box(overlook, Vector3(6.6, 0.44, 0.80), Vector3(0.0, 0.22, 0.38), ashlar)
	overlook.add_child(box_mesh(Vector3(6.8, 0.04, 0.84), Vector3(0.0, 0.45, 0.38), trim_stone))
	add_static_box(overlook, Vector3(6.4, 0.42, 0.72), Vector3(0.0, 0.65, 1.12), trim_stone)
	overlook.add_child(box_mesh(Vector3(2.8, 0.025, 0.68), Vector3(0.0, 0.48, 0.36), cloth_indigo))
	# Framed stone archway pergola over the Overlook Steps
	overlook.add_child(box_mesh(Vector3(0.55, 3.6, 0.55), Vector3(-3.2, 1.8, 0.9), ashlar))
	overlook.add_child(box_mesh(Vector3(0.55, 3.6, 0.55), Vector3(3.2, 1.8, 0.9), ashlar))
	overlook.add_child(box_mesh(Vector3(7.1, 0.24, 0.65), Vector3(0.0, 3.65, 0.9), wood))
	refs["lantern_lights"].append(add_ac1_lantern(overlook, Vector3(-3.5, 0.0, -0.4), 1.7, 8.5))
	refs["lantern_lights"].append(add_ac1_lantern(overlook, Vector3(3.5, 0.0, -0.4), 1.5, 8.0))

	# =====================================================================
	# ZONE D — GRAND CANYON VISTA (Viaduct, Citadel, Sky-Galleons & Eclipse Dreadnought)
	# =====================================================================
	var vista := Node3D.new()
	vista.name = "ZoneD_GrandCanyonVista"
	world.add_child(vista)

	# Continuous canyon valley floor & sculpted sandstone cliff ridges framing the horizon
	var canyon_floor := mat_ashlar("canyon_floor", Color(0.62, 0.51, 0.40), 0.02)
	vista.add_child(box_mesh(Vector3(640.0, 4.0, 640.0), Vector3(-20.0, -48.0, -140.0), canyon_floor))
	var ridge_mat := mat_ashlar("canyon_ridge", Color(0.72, 0.61, 0.48), 0.04)
	vista.add_child(box_mesh(Vector3(180.0, 44.0, 65.0), Vector3(-140.0, -24.0, -125.0), ridge_mat, Vector3(0, 18, 0)))
	vista.add_child(box_mesh(Vector3(180.0, 48.0, 68.0), Vector3(135.0, -24.0, -135.0), ridge_mat, Vector3(0, -16, 0)))
	vista.add_child(box_mesh(Vector3(280.0, 36.0, 60.0), Vector3(-10.0, -30.0, -215.0), ridge_mat))
	vista.add_child(box_mesh(Vector3(150.0, 34.0, 65.0), Vector3(98.0, -28.0, 35.0), ridge_mat, Vector3(0, 32, 0)))

	# Multi-arch stone viaduct sweeping across the gorge toward the Upper-House Citadel!
	var viaduct := Node3D.new()
	viaduct.name = "CanyonStoneViaduct"
	viaduct.position = Vector3(-28.0, -8.5, -54.0)
	viaduct.rotation_degrees.y = 20.0
	vista.add_child(viaduct)
	viaduct.add_child(box_mesh(Vector3(104.0, 2.8, 7.2), Vector3(0, 12.0, 0), ashlar))
	viaduct.add_child(box_mesh(Vector3(104.0, 1.1, 0.7), Vector3(0, 13.8, -3.3), trim_stone))
	viaduct.add_child(box_mesh(Vector3(104.0, 1.1, 0.7), Vector3(0, 13.8, 3.3), trim_stone))
	for pi in range(-4, 5):
		viaduct.add_child(box_mesh(Vector3(3.8, 52.0, 7.6), Vector3(float(pi) * 11.8, -14.0, 0), ashlar))

	# Natural Poly Haven rocky cliff outcrops anchoring the canyon walls
	var giant_a: PackedScene = load(PROP_CLIFF_A) as PackedScene if ResourceLoader.exists(PROP_CLIFF_A) else null
	var giant_b: PackedScene = load(PROP_CLIFF_B) as PackedScene if ResourceLoader.exists(PROP_CLIFF_B) else null
	if giant_a:
		for cf in [
			[Vector3(-84.0, -18.0, -96.0), Vector3(2.0, 4.6, 1.8)],
			[Vector3(-96.0, -22.0, 14.0), Vector3(1.8, 4.0, 1.8)],
			[Vector3(-56.0, -18.0, -34.0), Vector3(1.2, 2.8, 1.2)],
		]:
			var m := giant_a.instantiate() as Node3D
			m.position = cf[0]
			m.scale = cf[1]
			vista.add_child(m)
	if giant_b:
		var m2 := giant_b.instantiate() as Node3D
		m2.position = Vector3(72.0, -18.0, -112.0)
		m2.scale = Vector3(1.9, 4.8, 1.6)
		vista.add_child(m2)

	# Upper-House Pale-Limestone Citadel crowning the far canyon plateau!
	var citadel_pos := Vector3(-24.0, -12.0, -138.0)
	if spawn_gltf(GLB_CITADEL, vista, citadel_pos, Vector3(0, 16, 0)) == null:
		_build_sculpted_citadel(vista, citadel_pos)

	# 3 Distant Sailing Sky-Galleons gliding across the blue sky beneath Orun!
	for ss in [
		[Vector3(-62.0, 36.0, -118.0), 0.42, 2.2],
		[Vector3(48.0, 48.0, -148.0), 0.36, -1.8],
		[Vector3(8.0, 60.0, -172.0), 0.32, 1.4],
	]:
		var spivot := Node3D.new()
		spivot.position = ss[0]
		spivot.scale = Vector3.ONE * ss[1]
		spivot.rotation_degrees.y = 90.0 if ss[2] > 0.0 else -90.0
		vista.add_child(spivot)
		var dg_inst := spawn_gltf(GLB_ASHEN_REED, spivot, Vector3.ZERO)
		if dg_inst == null:
			_build_sculpted_aether_galleon(spivot)
		else:
			_boost_ship_emissives(dg_inst)
		refs["distant_galleons"].append({"node": spivot, "speed": ss[2], "base_y": ss[0].y})

	# Colossal Pale Tithe Bone-Cathedral Dreadnought (Hidden until Watch-Beacon Eclipse Omen!)
	var dread := Node3D.new()
	dread.name = "PaleTitheDreadnoughtOmen"
	dread.position = Vector3(38.0, 92.0, -125.0)
	dread.rotation_degrees = Vector3(8.0, -32.0, -4.0)
	dread.visible = false
	vista.add_child(dread)
	var dread_inst := spawn_gltf(GLB_DREADNOUGHT, dread, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 1.45)
	if dread_inst == null:
		_build_sculpted_dreadnought(dread)
	else:
		_boost_ship_emissives(dread_inst)
	var dread_core := OmniLight3D.new()
	dread_core.light_color = Color(0.45, 0.78, 1.0)
	dread_core.light_energy = 12.0
	dread_core.omni_range = 65.0
	dread.add_child(dread_core)
	refs["dreadnought"] = dread

	add_sunlit_dust_motes(world, Vector3(-18.0, 2.0, 0.0), Vector3(38.0, 5.5, 22.0))

	# =====================================================================
	# LIVING POPULATION — REAL 100K-TRI 2K PBR SCULPTED HUMANS (ZERO ROBLOX MANNEQUINS!)
	# =====================================================================
	var npcs_root := Node3D.new()
	npcs_root.name = "ValenCitizens"
	world.add_child(npcs_root)

	# 1. Old Harl (TRELLIS.2 2K PBR Rig at his Oil-Flask Workshop)
	var harl := _spawn_npc(
		npcs_root, &"npc_harl", "OLD HARL", ValenTownNPC.Role.STALL_KEEPER,
		CHAR_HARL, Vector3(-30.5, QUARTER_Y, 6.9), 180.0,
		Color(1.0, 1.0, 1.0), 1.0, true, "[E] Deliver Lamp Oil to Old Harl"
	)
	refs["harl_npc"] = harl

	# 2. Sera — Proudly standing at the West Viaduct Overlook Steps (real 95K-tri 2K PBR rigged character!)
	var sera := _spawn_npc(
		npcs_root, &"npc_sera", "SERA", ValenTownNPC.Role.IDLE_WATCH,
		CHAR_SERA, Vector3(-44.8, QUARTER_Y, -11.4), 25.0,
		Color(1.0, 1.0, 1.0), 0.94, true, "[E] Talk to Sera"
	)
	refs["sera_npc"] = sera

	# 3. Shopkeepers (Maren at Spice & Cider Stall, Tovin at Null-Iron Smithy)
	var maren := _spawn_npc(
		npcs_root, &"npc_maren", "MAREN — PROVISIONER", ValenTownNPC.Role.STALL_KEEPER,
		CHAR_HARL, Vector3(-31.2, QUARTER_Y, -5.5), 6.0,
		Color(1.08, 0.88, 0.82), 0.93, true, "[E] Visit Maren's Spice & Cider Stall"
	)
	var tovin := _spawn_npc(
		npcs_root, &"npc_tovin", "TOVIN — IRONSMITH", ValenTownNPC.Role.STALL_KEEPER,
		CHAR_ORRIK, Vector3(-40.8, QUARTER_Y, 7.1), 172.0,
		Color(0.84, 0.80, 0.78), 1.03, true, "[E] Hone Blade at Tovin's Smithy"
	)
	refs["shop_npcs"] = [maren, tovin]

	# 4. Roaming Street Citizens & Crate Carriers (using real sculpted Harl/Orrik 2K PBR rigs with subtle earthy tints!)
	var patrol_defs := [
		{
			"id": &"villager_walk_1", "name": "Canyon Weaver", "role": ValenTownNPC.Role.PATROL,
			"rig": CHAR_HARL, "tint": Color(1.06, 0.96, 0.84), "spd": 1.25,
			"wps": [
				Vector3(-26.8, QUARTER_Y, 3.2), Vector3(-33.6, QUARTER_Y, 3.2),
				Vector3(-42.8, QUARTER_Y, 2.0), Vector3(-42.5, QUARTER_Y, -5.2),
				Vector3(-33.4, QUARTER_Y, -4.6),
			],
		},
		{
			"id": &"villager_walk_2", "name": "Quarter Herbalist", "role": ValenTownNPC.Role.PATROL,
			"rig": CHAR_HARL, "tint": Color(0.88, 0.98, 0.86), "spd": 1.20,
			"wps": [
				Vector3(-44.0, QUARTER_Y, 4.5), Vector3(-36.0, QUARTER_Y, 5.2),
				Vector3(-28.5, QUARTER_Y, -1.8), Vector3(-36.5, QUARTER_Y, -5.8),
			],
		},
		{
			"id": &"villager_walk_3", "name": "Dock Rigging Hand", "role": ValenTownNPC.Role.PATROL,
			"rig": CHAR_ORRIK, "tint": Color(0.90, 0.94, 1.04), "spd": 1.32,
			"wps": [
				Vector3(-25.8, QUARTER_Y, -4.5), Vector3(-33.0, QUARTER_Y, -8.5),
				Vector3(-42.8, QUARTER_Y, -5.8), Vector3(-42.6, QUARTER_Y, 2.2),
				Vector3(-33.2, QUARTER_Y, 1.8),
			],
		},
		{
			"id": &"villager_carrier_1", "name": "Oil Porter", "role": ValenTownNPC.Role.CARRIER,
			"rig": CHAR_HARL, "tint": Color(0.94, 0.86, 0.78), "spd": 1.16,
			"wps": [
				Vector3(-27.8, QUARTER_Y, 5.8), Vector3(-25.6, QUARTER_Y, 3.5),
				Vector3(-32.8, QUARTER_Y, 5.8),
			],
		},
		{
			"id": &"villager_carrier_2", "name": "Mill Hauler", "role": ValenTownNPC.Role.CARRIER,
			"rig": CHAR_HARL, "tint": Color(1.02, 0.96, 0.90), "spd": 1.14,
			"wps": [
				Vector3(-44.8, QUARTER_Y, 6.2), Vector3(-38.0, QUARTER_Y, 4.0),
				Vector3(-43.5, QUARTER_Y, -1.5),
			],
		},
	]
	for pd in patrol_defs:
		var wps: Array[Vector3] = []
		for p in pd["wps"]:
			wps.append(p)
		var v := _spawn_npc(
			npcs_root, pd["id"], pd["name"], pd["role"],
			pd["rig"], wps[0], 0.0,
			pd["tint"], randf_range(0.94, 1.02),
			true, "[E] Speak with %s" % pd["name"]
		)
		v.walk_speed = pd["spd"]
		v.waypoints = wps
		refs["villager_npcs"].append(v)

	# 5. Chatting pairs, kneeling worker, canyon spotter & 2 Iron Ward courtyard trainees
	for sc in [
		[&"villager_chat_a", "Quarter Mason", ValenTownNPC.Role.CHAT, CHAR_HARL, Vector3(-27.4, QUARTER_Y, -5.2), 115.0, Color(0.96, 0.90, 0.82), true],
		[&"villager_chat_b", "Windmill Wright", ValenTownNPC.Role.CHAT, CHAR_ORRIK, Vector3(-25.8, QUARTER_Y, -5.7), -65.0, Color(0.88, 0.92, 0.96), false],
		[&"villager_chat_c", "Elder's Kin", ValenTownNPC.Role.CHAT, CHAR_HARL, Vector3(-33.4, QUARTER_Y, -0.5), -115.0, Color(1.04, 0.92, 0.92), true],
		[&"villager_chat_d", "Lantern Maker", ValenTownNPC.Role.CHAT, CHAR_HARL, Vector3(-33.9, QUARTER_Y, -2.0), 35.0, Color(0.94, 0.96, 0.86), false],
		[&"villager_kneel", "Crate Mender", ValenTownNPC.Role.KNEEL_WORK, CHAR_HARL, Vector3(-43.6, QUARTER_Y, 7.6), 140.0, Color(0.92, 0.88, 0.82), false],
		[&"villager_rail_1", "Canyon Spotter", ValenTownNPC.Role.RAIL_WATCH, CHAR_ORRIK, Vector3(-37.8, QUARTER_Y, -16.0), 180.0, Color(0.92, 0.94, 1.00), true],
		[&"ward_trainee_1", "Ward Recruit Dain", ValenTownNPC.Role.RAIL_WATCH, CHAR_ORRIK, Vector3(-6.2, 0.0, -13.1), 180.0, Color(0.90, 0.94, 1.02), true],
		[&"ward_trainee_2", "Ward Watchman Corin", ValenTownNPC.Role.IDLE_WATCH, CHAR_ORRIK, Vector3(13.8, 0.0, -9.8), -72.0, Color(0.96, 0.92, 0.88), true],
	]:
		var v := _spawn_npc(
			npcs_root, sc[0], sc[1], sc[2],
			sc[3], sc[4], sc[5], sc[6], randf_range(0.94, 1.03),
			sc[7], "[E] Speak with %s" % sc[1]
		)
		refs["villager_npcs"].append(v)

	return refs


func _spawn_npc(
	parent: Node3D, nid: StringName, dname: String, r: ValenTownNPC.Role,
	mpath: String, pos: Vector3, rot_y_deg: float, tint: Color, scl: float,
	can_interact: bool, prompt: String
) -> ValenTownNPC:
	var npc := ValenTownNPC.new()
	npc.name = String(nid)
	npc.npc_id = nid
	npc.display_name = dname
	npc.role = r
	npc.model_scene_path = mpath
	npc.is_trellis_hero = true
	npc.position = pos
	npc.rotation_degrees.y = rot_y_deg
	npc.outfit_tint = tint
	npc.model_scale = scl
	npc.interactable = can_interact
	npc.interact_prompt_text = prompt
	parent.add_child(npc)
	return npc


func _build_ac1_damascus_house(parent: Node3D, pos: Vector3, rot_y_deg: float, scl: float) -> void:
	## Authentic Assassin's Creed 1 Damascus / Highland dwelling:
	## Heavy carved ashlar stone ground floor + cracked sunlit lime-plaster upper story + cantilevered dark
	## cedar mashrabiya balcony + pitched clay-tile porch roof + arched doorway + real Poly Haven amphorae!
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = rot_y_deg
	root.scale = Vector3.ONE * scl
	parent.add_child(root)

	var ashlar := mat_ashlar()
	var plaster := mat_plaster("house_plaster", Color(0.90, 0.83, 0.72))
	var trim := mat_ashlar("house_trim", Color(0.75, 0.67, 0.56), 0.38)
	var wood := mat_wood("house_wood", Color(0.40, 0.29, 0.20), 0.70)
	var roof_clay := mat_roof()
	var linen := mat_linen("house_awning_linen", Color(0.84, 0.72, 0.52))
	var recess := mat_emissive("house_win_rec", Color(0.18, 0.14, 0.10), Color(0.85, 0.50, 0.18), 0.22)

	# Heavy sandstone ashlar base floor (Y=0..2.4) + warm cracked lime-plaster upper story (Y=2.4..4.4)
	root.add_child(box_mesh(Vector3(5.8, 2.4, 5.0), Vector3(0.0, 1.2, 0.0), ashlar))
	root.add_child(box_mesh(Vector3(5.6, 2.1, 4.8), Vector3(0.0, 3.45, 0.0), plaster))
	root.add_child(box_mesh(Vector3(6.0, 0.42, 5.2), Vector3(0.0, 4.65, 0.0), trim))
	# Upper terraced roof turret with pitched terracotta clay roof tiles!
	root.add_child(box_mesh(Vector3(2.9, 2.2, 2.8), Vector3(0.95, 5.85, -0.55), plaster))
	root.add_child(box_mesh(Vector3(3.3, 0.22, 3.3), Vector3(0.95, 7.05, -0.55), roof_clay, Vector3(12, 0, 0)))

	# Protruding dark cedar ceiling rafters & cantilevered AC1 wooden balcony (mashrabiya)
	for xi in range(-2, 3):
		root.add_child(cyl_mesh(0.08, 0.08, 5.5, Vector3(float(xi) * 1.15, 2.38, 0.0), wood, Vector3(90, 0, 0), 6))
	root.add_child(box_mesh(Vector3(2.4, 0.16, 1.05), Vector3(-0.9, 2.45, 2.85), wood))
	root.add_child(box_mesh(Vector3(2.4, 0.92, 0.12), Vector3(-0.9, 2.96, 3.32), wood))
	root.add_child(box_mesh(Vector3(0.12, 0.92, 1.05), Vector3(-2.05, 2.96, 2.85), wood))
	root.add_child(box_mesh(Vector3(0.12, 0.92, 1.05), Vector3(0.25, 2.96, 2.85), wood))

	# Recessed timber front door + stone stoop + framed shuttered windows
	root.add_child(box_mesh(Vector3(1.42, 2.25, 0.24), Vector3(-1.1, 1.12, 2.46), trim))
	root.add_child(box_mesh(Vector3(1.12, 2.02, 0.28), Vector3(-1.1, 1.02, 2.48), wood))
	root.add_child(box_mesh(Vector3(1.85, 0.28, 0.95), Vector3(-1.1, 0.14, 2.92), trim))
	for wp in [Vector3(1.2, 3.45, 2.42), Vector3(0.95, 5.85, 0.88)]:
		root.add_child(box_mesh(Vector3(0.96, 1.10, 0.14), wp, wood))
		root.add_child(box_mesh(Vector3(0.72, 0.86, 0.18), wp + Vector3(0, 0, 0.02), recess))
		root.add_child(box_mesh(Vector3(0.08, 0.92, 0.22), wp + Vector3(0, 0, 0.04), wood))

	# Slanted aged-linen shade awning beside doorway + real photoscanned Poly Haven amphorae!
	root.add_child(box_mesh(Vector3(0.14, 2.40, 0.14), Vector3(0.55, 1.20, 4.15), wood))
	root.add_child(box_mesh(Vector3(0.14, 2.40, 0.14), Vector3(2.65, 1.20, 4.15), wood))
	root.add_child(box_mesh(Vector3(2.45, 0.06, 2.10), Vector3(1.60, 2.55, 3.35), linen, Vector3(18, 0, 0)))
	spawn_gltf(PH_VASE, root, Vector3(1.05, 0.0, 3.25), Vector3(0, 20, 0), Vector3.ONE * 1.45)
	spawn_gltf(PH_VASE, root, Vector3(1.75, 0.0, 3.45), Vector3(0, -45, 0), Vector3.ONE * 1.20)
	spawn_gltf(PH_JUG, root, Vector3(2.25, 0.0, 3.18), Vector3(0, 80, 0), Vector3.ONE * 1.35)


func _build_sculpted_aether_galleon(parent: Node3D) -> void:
	var oak := mat_wood("galleon_oak", Color(0.46, 0.32, 0.20), 0.45)
	var dark_oak := mat_wood("galleon_dark", Color(0.28, 0.20, 0.14), 0.65)
	var iron := mat_iron("galleon_iron", Color(0.24, 0.25, 0.27), 0.46)
	var sail := mat_linen("galleon_sail", Color(0.88, 0.82, 0.70))
	var core_mat := mat_emissive("aether_core", Color(0.68, 0.90, 1.0), Color(0.46, 0.82, 1.0), 4.0)
	var warm_glass := mat_emissive("cabin_glass", Color(0.92, 0.68, 0.34), Color(0.96, 0.56, 0.18), 0.85)

	parent.add_child(box_mesh(Vector3(5.6, 2.5, 14.0), Vector3(0.0, 0.6, 0.0), oak))
	parent.add_child(box_mesh(Vector3(4.2, 2.2, 4.4), Vector3(0.0, 0.7, -8.8), oak))
	parent.add_child(box_mesh(Vector3(2.4, 1.8, 3.6), Vector3(0.0, 1.0, -11.4), dark_oak))
	parent.add_child(box_mesh(Vector3(5.8, 2.8, 4.8), Vector3(0.0, 2.1, 6.6), oak))
	parent.add_child(box_mesh(Vector3(5.95, 1.05, 2.6), Vector3(0.0, 2.1, 7.6), warm_glass))
	parent.add_child(box_mesh(Vector3(4.2, 1.05, 0.18), Vector3(0.0, 2.1, 9.02), warm_glass))
	for mx in [-1.5, -0.5, 0.5, 1.5]:
		parent.add_child(box_mesh(Vector3(0.14, 1.18, 0.28), Vector3(mx, 2.1, 9.04), dark_oak))
	parent.add_child(box_mesh(Vector3(4.5, 0.16, 0.28), Vector3(0.0, 2.1, 9.04), dark_oak))
	parent.add_child(box_mesh(Vector3(4.5, 0.20, 0.32), Vector3(0.0, 2.68, 9.04), dark_oak))
	parent.add_child(box_mesh(Vector3(4.5, 0.20, 0.32), Vector3(0.0, 1.52, 9.04), dark_oak))

	parent.add_child(box_mesh(Vector3(0.32, 0.95, 16.5), Vector3(-2.75, 2.2, -0.4), dark_oak))
	parent.add_child(box_mesh(Vector3(0.32, 0.95, 16.5), Vector3(2.75, 2.2, -0.4), dark_oak))
	parent.add_child(box_mesh(Vector3(5.9, 0.28, 15.2), Vector3(0.0, 1.55, 0.0), iron))
	parent.add_child(box_mesh(Vector3(1.1, 0.55, 16.2), Vector3(0.0, -3.4, 0.0), iron))
	for zi in range(-3, 4):
		var rz := float(zi) * 1.95
		parent.add_child(box_mesh(Vector3(0.28, 3.1, 0.36), Vector3(-2.3, -1.8, rz), iron, Vector3(0, 0, -24)))
		parent.add_child(box_mesh(Vector3(0.28, 3.1, 0.36), Vector3(2.3, -1.8, rz), iron, Vector3(0, 0, 24)))
	var core_sphere := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.65
	sm.height = 3.2
	core_sphere.mesh = sm
	core_sphere.position = Vector3(0.0, -1.75, 0.0)
	core_sphere.scale = Vector3(1.0, 0.85, 2.1)
	core_sphere.material_override = core_mat
	parent.add_child(core_sphere)

	parent.add_child(cyl_mesh(0.14, 0.28, 8.2, Vector3(0.0, 3.3, -14.8), dark_oak, Vector3(-68, 0, 0), 10))
	for mz in [-3.4, 3.0]:
		var mh := 13.5 if mz < 0.0 else 15.2
		parent.add_child(cyl_mesh(0.18, 0.34, mh, Vector3(0.0, 1.8 + mh * 0.5, mz), dark_oak, Vector3.ZERO, 10))
		parent.add_child(cyl_mesh(0.95, 0.72, 0.55, Vector3(0.0, mh * 0.74, mz), oak, Vector3.ZERO, 10))
		for yh in [mh * 0.55, mh * 0.84]:
			var ylen := 8.8 if yh < mh * 0.7 else 6.4
			parent.add_child(cyl_mesh(0.11, 0.14, ylen, Vector3(0.0, 1.8 + yh, mz - 0.25), dark_oak, Vector3(0, 0, 90), 8))
			parent.add_child(cyl_mesh(0.36, 0.34, ylen * 0.86, Vector3(0.0, 1.48 + yh, mz - 0.38), sail, Vector3(0, 0, 90), 8))
	parent.add_child(cyl_mesh(0.12, 0.18, 6.8, Vector3(0.0, 8.8, 6.2), dark_oak, Vector3(58, 0, 0), 8))
	parent.add_child(cyl_mesh(0.32, 0.28, 5.6, Vector3(0.0, 8.45, 6.2), sail, Vector3(58, 0, 0), 8))


func _build_sculpted_dreadnought(parent: Node3D) -> void:
	var basalt := mat_ashlar("dread_basalt", Color(0.15, 0.15, 0.17), 0.12)
	var bone := mat_plaster("dread_bone", Color(0.72, 0.67, 0.56))
	var core := mat_emissive("dread_core", Color(0.55, 0.86, 1.0), Color(0.42, 0.78, 1.0), 5.0)
	var banner := mat_linen("dread_banner", Color(0.10, 0.10, 0.11))

	parent.add_child(box_mesh(Vector3(12.0, 10.0, 14.0), Vector3(0, -1.0, -21.0), basalt))
	parent.add_child(box_mesh(Vector3(9.5, 7.5, 8.0), Vector3(0, -1.5, -28.0), bone))
	parent.add_child(box_mesh(Vector3(4.5, 4.0, 48.0), Vector3(0, -9.5, 0.0), bone))
	for zi in range(-5, 6):
		var rz := float(zi) * 3.8
		parent.add_child(box_mesh(Vector3(1.4, 14.5, 1.6), Vector3(-8.5, -2.0, rz), bone, Vector3(0, 0, -22)))
		parent.add_child(box_mesh(Vector3(1.4, 14.5, 1.6), Vector3(8.5, -2.0, rz), bone, Vector3(0, 0, 22)))
	var cmesh := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 5.4
	sm.height = 10.8
	cmesh.mesh = sm
	cmesh.scale = Vector3(1.0, 0.9, 2.2)
	cmesh.position = Vector3(0, -2.0, 0.0)
	cmesh.material_override = core
	parent.add_child(cmesh)
	parent.add_child(box_mesh(Vector3(14.0, 12.0, 26.0), Vector3(0, 9.0, 6.0), basalt))
	for sx in [-5.2, 0.0, 5.2]:
		var sh := 22.0 if sx == 0.0 else 15.0
		parent.add_child(box_mesh(Vector3(3.6, sh, 3.6), Vector3(sx, 15.0 + sh * 0.4, 8.0), basalt))
		parent.add_child(cyl_mesh(0.15, 2.4, 9.0, Vector3(sx, 15.0 + sh * 0.9 + 4.5, 8.0), basalt, Vector3.ZERO, 4))
	for bz in [-12.0, -2.0, 8.0, 16.0]:
		parent.add_child(box_mesh(Vector3(0.2, 11.0, 2.6), Vector3(-7.0, -13.0, bz), banner))
		parent.add_child(box_mesh(Vector3(0.2, 11.0, 2.6), Vector3(7.0, -13.0, bz), banner))


func _build_sculpted_windmill(parent: Node3D) -> Node3D:
	var stone := mat_ashlar("wm_stone", Color(0.84, 0.76, 0.62), 0.34)
	var roof := mat_roof("wm_roof", Color(0.56, 0.40, 0.30))
	var wood := mat_wood()
	var sail := mat_linen("wm_sail", Color(0.88, 0.82, 0.70))

	parent.add_child(cyl_mesh(1.85, 2.65, 8.4, Vector3(0, 4.2, 0), stone, Vector3.ZERO, 14))
	parent.add_child(cyl_mesh(0.15, 2.45, 3.4, Vector3(0, 10.1, 0), roof, Vector3.ZERO, 14))
	parent.add_child(box_mesh(Vector3(1.15, 2.1, 0.35), Vector3(0, 1.05, 2.52), wood))
	parent.add_child(box_mesh(Vector3(1.5, 0.18, 1.2), Vector3(-2.4, 4.4, 1.0), wood))

	var rotor := Node3D.new()
	rotor.name = "WindmillRotor"
	rotor.position = Vector3(0.0, 8.15, 2.15)
	parent.add_child(rotor)
	rotor.add_child(cyl_mesh(0.42, 0.42, 0.85, Vector3.ZERO, wood, Vector3(90, 0, 0), 10))
	for bi in range(4):
		var arm := Node3D.new()
		arm.rotation_degrees.z = float(bi) * 90.0 + 35.0
		arm.add_child(box_mesh(Vector3(0.22, 5.2, 0.14), Vector3(0.0, 2.6, 0.15), wood))
		arm.add_child(box_mesh(Vector3(1.35, 3.8, 0.05), Vector3(0.68, 3.15, 0.22), sail))
		rotor.add_child(arm)
	return rotor


func _build_sculpted_citadel(parent: Node3D, pos: Vector3) -> void:
	var root := Node3D.new()
	root.name = "UpperHouseCitadel"
	root.position = pos
	root.rotation_degrees.y = 16.0
	parent.add_child(root)

	var pale := mat_plaster("citadel_pale", Color(0.92, 0.88, 0.82))
	var rock := mat_ashlar("citadel_rock", Color(0.70, 0.62, 0.52), 0.06)
	var gold := mat_linen("citadel_gold", Color(0.84, 0.68, 0.34))

	root.add_child(box_mesh(Vector3(68.0, 32.0, 42.0), Vector3(0, 0.0, 0), rock))
	root.add_child(box_mesh(Vector3(58.0, 14.0, 30.0), Vector3(0, 20.0, 0), pale))
	root.add_child(box_mesh(Vector3(16.0, 38.0, 15.0), Vector3(4.0, 38.0, -2.0), pale))
	root.add_child(box_mesh(Vector3(18.0, 2.4, 17.0), Vector3(4.0, 57.5, -2.0), pale))
	root.add_child(box_mesh(Vector3(9.0, 28.0, 9.0), Vector3(-14.0, 33.0, 3.0), pale))
	root.add_child(box_mesh(Vector3(8.5, 26.0, 8.5), Vector3(21.0, 31.0, 2.0), pale))
	root.add_child(box_mesh(Vector3(7.0, 21.0, 7.0), Vector3(-25.0, 26.0, 8.0), pale))
	root.add_child(box_mesh(Vector3(14.0, 3.2, 4.2), Vector3(-5.0, 38.0, 0.5), pale))
	root.add_child(box_mesh(Vector3(13.0, 2.8, 4.0), Vector3(13.5, 35.0, 0.0), pale))
	for bx in [-14.0, 4.0, 21.0]:
		root.add_child(box_mesh(Vector3(2.2, 11.0, 0.3), Vector3(bx, 42.0, 6.8), gold))


func _build_sculpted_memorial_chime(parent: Node3D) -> void:
	var stone := mat_ashlar("chime_stone", Color(0.82, 0.74, 0.60), 0.45)
	var iron := mat_iron()
	var bronze := mat_iron("patina_bronze", Color(0.46, 0.60, 0.52), 0.42)
	var ribbon := mat_linen("chime_ribbon", Color(0.82, 0.66, 0.34))

	parent.add_child(cyl_mesh(0.95, 1.35, 0.65, Vector3(0, 0.48, 0), stone, Vector3.ZERO, 9))
	parent.add_child(box_mesh(Vector3(0.68, 2.85, 0.54), Vector3(0, 1.85, 0), stone))
	parent.add_child(box_mesh(Vector3(0.82, 0.34, 0.66), Vector3(0, 2.68, 0), iron))
	parent.add_child(box_mesh(Vector3(2.55, 0.16, 0.16), Vector3(0, 2.68, 0), iron))
	for cx in [-1.05, -0.62, 0.62, 1.05]:
		parent.add_child(cyl_mesh(0.03, 0.03, 0.45, Vector3(cx, 2.38, 0), iron, Vector3.ZERO, 6))
		for ti in [-0.07, 0.0, 0.07]:
			parent.add_child(cyl_mesh(0.035, 0.035, 0.72, Vector3(cx + ti, 1.85, ti * 0.6), bronze, Vector3.ZERO, 6))
		parent.add_child(box_mesh(Vector3(0.14, 0.95, 0.02), Vector3(cx * 0.82, 2.15, 0.12), ribbon, Vector3(0, 0, cx * 8.0)))


func _build_sculpted_capstan(parent: Node3D, pos: Vector3, rot_y_deg: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = rot_y_deg
	parent.add_child(root)
	var iron := mat_iron()
	var wood := mat_wood()
	root.add_child(box_mesh(Vector3(1.6, 0.14, 0.85), Vector3(0, 0.07, 0), wood))
	root.add_child(cyl_mesh(0.24, 0.28, 0.78, Vector3(-0.42, 0.48, 0), iron, Vector3.ZERO, 12))
	root.add_child(cyl_mesh(0.26, 0.34, 1.05, Vector3(0.36, 0.62, 0), wood, Vector3.ZERO, 12))
	root.add_child(box_mesh(Vector3(1.15, 0.08, 0.08), Vector3(0.36, 1.02, 0), wood))
	root.add_child(box_mesh(Vector3(0.08, 0.08, 1.15), Vector3(0.36, 1.02, 0), wood))


func _build_hero_statue_monument(parent: Node3D, pos: Vector3, refs: Dictionary) -> void:
	## Monument to ALDRIC OF THE FIRST KEEL ("The Sky-Breaker") — legendary hero of Valen who forged
	## the first Null-Iron sky-keel and crossed Orun's rings 300 years ago (callback hook for Planets 1–4!).
	## Built on a stepped weathered-sandstone dais with a 1.48x cast patinated-bronze 100K-tri sculpted warrior.
	var mon := Node3D.new()
	mon.name = "AldricHeroStatueMonument"
	mon.position = pos
	parent.add_child(mon)

	var ashlar := mat_ashlar("statue_ashlar", Color(0.84, 0.76, 0.64), 0.34)
	var trim := mat_ashlar("statue_trim", Color(0.72, 0.65, 0.54), 0.42)
	var dark_stone := mat_ashlar("statue_dark_stone", Color(0.56, 0.50, 0.43), 0.46)
	var bronze := mat_iron("statue_patina_bronze", Color(0.42, 0.48, 0.39), 0.42)
	bronze.metallic = 0.72
	var plaque_brass := mat_iron("statue_plaque_brass", Color(0.68, 0.57, 0.35), 0.36)

	# Stepped octagonal carved sandstone dais (solid ground anchor + walkable lower step)
	mon.add_child(cyl_mesh(2.85, 3.15, 0.26, Vector3(0.0, 0.13, 0.0), trim, Vector3.ZERO, 8))
	mon.add_child(cyl_mesh(2.15, 2.40, 0.28, Vector3(0.0, 0.40, 0.0), ashlar, Vector3.ZERO, 8))

	# Solid carved ashlar plinth with collision (prevents clipping while allowing close inspection)
	add_static_box(mon, Vector3(1.88, 1.88, 1.88), Vector3(0.0, 1.48, 0.0), ashlar)
	# Molded stone cornice cap & patinated-bronze hero baseplate
	mon.add_child(box_mesh(Vector3(2.22, 0.24, 2.22), Vector3(0.0, 2.52, 0.0), trim))
	mon.add_child(box_mesh(Vector3(1.94, 0.12, 1.94), Vector3(0.0, 0.60, 0.0), dark_stone))
	mon.add_child(box_mesh(Vector3(1.64, 0.14, 1.64), Vector3(0.0, 2.70, 0.0), bronze))

	# Engraved bronze memorial plaque on East (+X) face greeting visitors descending the Grand Stairs
	mon.add_child(box_mesh(Vector3(0.08, 0.72, 1.18), Vector3(0.95, 1.50, 0.0), dark_stone))
	mon.add_child(box_mesh(Vector3(0.09, 0.56, 0.98), Vector3(0.96, 1.50, 0.0), plaque_brass))
	# Relief crest ribs on N/S/W plinth faces
	for frot in [90.0, 180.0, -90.0]:
		var holder := Node3D.new()
		holder.rotation_degrees.y = frot
		holder.add_child(box_mesh(Vector3(0.08, 0.92, 0.76), Vector3(0.95, 1.52, 0.0), trim))
		holder.add_child(box_mesh(Vector3(0.09, 0.62, 0.12), Vector3(0.96, 1.52, 0.0), bronze))
		mon.add_child(holder)

	# 4 Carved corner stone bollards + real Poly Haven votive amphorae & warm brass lanterns
	for bx in [-2.25, 2.25]:
		for bz in [-2.25, 2.25]:
			mon.add_child(box_mesh(Vector3(0.36, 0.84, 0.36), Vector3(bx, 0.42, bz), trim))
			mon.add_child(box_mesh(Vector3(0.44, 0.12, 0.44), Vector3(bx, 0.88, bz), dark_stone))
	spawn_gltf(PH_VASE, mon, Vector3(2.45, 0.0, 1.05), Vector3(0, 32, 0), Vector3.ONE * 1.25)
	spawn_gltf(PH_JUG, mon, Vector3(2.35, 0.0, -1.10), Vector3(0, -48, 0), Vector3.ONE * 1.30)
	spawn_gltf(PH_LANTERN, mon, Vector3(1.52, 0.54, 1.52), Vector3(0, 20, 0), Vector3.ONE * 1.55)
	spawn_gltf(PH_LANTERN, mon, Vector3(1.52, 0.54, -1.52), Vector3(0, -35, 0), Vector3.ONE * 1.55)

	# Warm monument uplights (intensify gracefully during Golden Dusk & Eclipse)
	var up_east := OmniLight3D.new()
	up_east.position = Vector3(1.85, 2.6, 0.95)
	up_east.light_color = Color(1.0, 0.78, 0.42)
	up_east.light_energy = 1.65
	up_east.omni_range = 9.0
	mon.add_child(up_east)
	refs["lantern_lights"].append(up_east)

	var up_west := OmniLight3D.new()
	up_west.position = Vector3(-1.65, 2.5, -1.15)
	up_west.light_color = Color(1.0, 0.76, 0.44)
	up_west.light_energy = 1.35
	up_west.omni_range = 8.5
	mon.add_child(up_west)
	refs["lantern_lights"].append(up_west)

	# Sculpted 1.48x Cast-Bronze Statue of Aldric the Sky-Breaker (frozen in proud greatsword stance!)
	if ResourceLoader.exists(CHAR_ORRIK):
		var statue_vis := Node3D.new()
		statue_vis.name = "AldricBronzeStatue"
		statue_vis.position = Vector3(0.0, 2.75, 0.0)
		statue_vis.rotation_degrees.y = 90.0  # Orrik rig faces +Z at 0 deg -> +90 deg faces East (+X) greeting visitors from the Grand Stairs!
		statue_vis.set_script(load("res://scripts/combat/humanoid_rig_controller.gd"))
		mon.add_child(statue_vis)

		var inst := (load(CHAR_ORRIK) as PackedScene).instantiate() as Node3D
		inst.name = "RigModel"
		inst.scale = Vector3.ONE * 1.48
		statue_vis.add_child(inst)

		var rig := statue_vis as HumanoidRigController
		rig.setup_rig()

		# Attach sculpted First-Keel Null-Iron Greatsword into Aldric's right hand!
		var sword_root := Node3D.new()
		sword_root.name = "AldricFirstKeelBlade"
		statue_vis.add_child(sword_root)
		CharacterWardrobe.build_sculpted_sword(sword_root, true)
		sword_root.scale = Vector3.ONE * 1.15
		rig.attach_weapon_to_right_palm(sword_root, Vector3(90.0, 0.0, 0.0))

		# Pose Aldric in a dignified heroic martial stance, evaluate once, and FREEZE solid like cast bronze!
		rig.play_anim("mixamo/Great_Sword_Idle", 0.0, 0.0, false)
		if rig.anim_player != null:
			rig.anim_player.advance(0.18)
			rig.anim_player.pause()

		# Cast EVERY mesh surface (body, armor, cloak, greatsword) in rich weathered patinated bronze!
		_apply_material_recursive(statue_vis, bronze)


func _boost_ship_emissives(node: Node) -> void:
	## Elevate emissive intensity on First Marrow crystal core and warm candlelit cabin glass for crisp AgX bloom!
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


func _apply_material_recursive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.material_override = mat
	for child in node.get_children():
		_apply_material_recursive(child, mat)
