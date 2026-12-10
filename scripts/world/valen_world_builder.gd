class_name ValenWorldBuilder
extends RefCounted

## Builds the full 4-Zone living highland canyon town of Valen (Act 0):
##   Zone A: Iron Ward Sparring Terrace (Upper Courtyard, Y = 0.0)
##   Zone B: Cliffside Sky-Dock & Moored "The Ashen Reed" Aether-Galleon (East Overlook)
##   Zone C: Walkable Terraced Poor Quarter, Market Shops, Windmill Ridge, Memorial Chime & Sunset Overlook Steps (Y = -4.2)
##   Zone D: Grand Canyon Vista — Multi-Arch Viaduct, Upper-House Citadel, Distant Sky-Galleons & Ringed Orun
## Uses real TRELLIS.2 2K PBR .glb assets automatically whenever present, paired with rich 2K Poly Haven PBR masonry.

const TEX_COBBLE_DIFF := "res://assets/textures/cobblestone_02_diffuse.jpg"
const TEX_COBBLE_NOR := "res://assets/textures/cobblestone_02_nor_gl.jpg"
const TEX_COBBLE_ROUGH := "res://assets/textures/cobblestone_02_rough.jpg"

const TEX_STONE_DIFF := "res://assets/textures/medieval_blocks_05_diffuse.jpg"
const TEX_STONE_NOR := "res://assets/textures/medieval_blocks_05_nor_gl.jpg"
const TEX_STONE_ROUGH := "res://assets/textures/medieval_blocks_05_rough.jpg"

const TEX_METAL_DIFF := "res://assets/textures/metal_plate_02_diffuse.jpg"
const TEX_METAL_NOR := "res://assets/textures/metal_plate_02_nor_gl.jpg"

const PROP_CLIFF_A := "res://assets/props/coast_rocks_01/coast_rocks_01.gltf"
const PROP_CLIFF_B := "res://assets/props/coast_rocks_02/coast_rocks_02.gltf"
const PROP_BOULDER := "res://assets/props/boulder_01/boulder_01.gltf"

# TRELLIS.2 Hero 3D Assets (Valen)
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
const CHAR_VILLAGER := "res://assets/characters/human_male.glb"

const QUARTER_Y := -4.2

var _mat_cache: Dictionary = {}


func make_stone_mat(key: String, tint: Color, uv_s: float = 0.30, rough: float = 0.88) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = rough
	if ResourceLoader.exists(TEX_STONE_DIFF):
		mat.albedo_texture = load(TEX_STONE_DIFF)
	if ResourceLoader.exists(TEX_STONE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_STONE_NOR)
		mat.normal_scale = 1.45
	if ResourceLoader.exists(TEX_STONE_ROUGH):
		mat.roughness_texture = load(TEX_STONE_ROUGH)
	mat.uv1_scale = Vector3(uv_s, uv_s, uv_s)
	mat.uv1_triplanar = true
	_mat_cache[key] = mat
	return mat


func make_cobble_mat(key: String, tint: Color, uv_s: float = 0.20) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.86
	if ResourceLoader.exists(TEX_COBBLE_DIFF):
		mat.albedo_texture = load(TEX_COBBLE_DIFF)
	if ResourceLoader.exists(TEX_COBBLE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_COBBLE_NOR)
		mat.normal_scale = 1.65
	if ResourceLoader.exists(TEX_COBBLE_ROUGH):
		mat.roughness_texture = load(TEX_COBBLE_ROUGH)
	mat.uv1_scale = Vector3(uv_s, uv_s, uv_s)
	mat.uv1_triplanar = true
	_mat_cache[key] = mat
	return mat


func make_metal_mat(key: String, tint: Color = Color(0.26, 0.27, 0.29), rough: float = 0.44) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = 0.82
	mat.roughness = rough
	if ResourceLoader.exists(TEX_METAL_DIFF):
		mat.albedo_texture = load(TEX_METAL_DIFF)
	if ResourceLoader.exists(TEX_METAL_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_METAL_NOR)
	mat.uv1_triplanar = true
	_mat_cache[key] = mat
	return mat


func make_flat_mat(key: String, tint: Color, rough: float = 0.90, metal: float = 0.04, double_sided: bool = false, emissive: Color = Color(0, 0, 0), em_energy: float = 0.0) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = rough
	mat.metallic = metal
	if double_sided:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if em_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emissive
		mat.emission_energy_multiplier = em_energy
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


func instantiate_glb(path: String, parent: Node3D, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> Node3D:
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


func add_warm_lantern(parent: Node3D, pos: Vector3, energy: float = 1.6, rng: float = 8.5, add_post: bool = true) -> OmniLight3D:
	var iron := make_metal_mat("iron_dark", Color(0.20, 0.21, 0.23))
	var glow := make_flat_mat("lantern_glow", Color(1.0, 0.85, 0.55), 0.3, 0.0, false, Color(1.0, 0.65, 0.24), 2.8)
	var holder := Node3D.new()
	holder.position = pos
	parent.add_child(holder)
	if add_post:
		holder.add_child(box_mesh(Vector3(0.14, 2.75, 0.14), Vector3(0, 1.375, 0), iron))
		holder.add_child(box_mesh(Vector3(0.65, 0.10, 0.10), Vector3(0.28, 2.65, 0), iron))
	var ly := 2.42 if add_post else 0.0
	var lx := 0.52 if add_post else 0.0
	holder.add_child(cyl_mesh(0.11, 0.09, 0.26, Vector3(lx, ly, 0), glow, Vector3.ZERO, 8))
	holder.add_child(cyl_mesh(0.15, 0.15, 0.06, Vector3(lx, ly + 0.15, 0), iron, Vector3.ZERO, 8))
	var light := OmniLight3D.new()
	light.position = Vector3(lx, ly - 0.05, 0)
	light.light_color = Color(1.0, 0.72, 0.36)
	light.light_energy = energy
	light.omni_range = rng
	light.omni_attenuation = 1.35
	light.shadow_enabled = false
	holder.add_child(light)
	return light


func add_chimney_smoke(parent: Node3D, pos: Vector3) -> GPUParticles3D:
	var gp := GPUParticles3D.new()
	gp.position = pos
	gp.amount = 18
	gp.lifetime = 5.5
	gp.preprocess = 2.0
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.35, 1.0, 0.12)
	pm.spread = 16.0
	pm.initial_velocity_min = 0.65
	pm.initial_velocity_max = 1.25
	pm.gravity = Vector3(0.15, 0.25, 0.05)
	pm.scale_min = 0.55
	pm.scale_max = 1.85
	pm.color = Color(0.86, 0.82, 0.76, 0.22)
	gp.process_material = pm

	var sm := SphereMesh.new()
	sm.radius = 0.42
	sm.height = 0.84
	sm.radial_segments = 8
	sm.rings = 4
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.88, 0.84, 0.78, 0.18)
	sm.material = mat
	gp.draw_pass_1 = sm
	parent.add_child(gp)
	return gp


func add_sunlit_dust_motes(parent: Node3D, pos: Vector3, extents: Vector3 = Vector3(26.0, 5.5, 22.0)) -> GPUParticles3D:
	var gp := GPUParticles3D.new()
	gp.position = pos
	gp.amount = 90
	gp.lifetime = 7.0
	gp.preprocess = 3.0
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.direction = Vector3(0.6, 0.15, 0.2)
	pm.spread = 35.0
	pm.initial_velocity_min = 0.18
	pm.initial_velocity_max = 0.55
	pm.gravity = Vector3(0.0, -0.02, 0.0)
	pm.scale_min = 0.04
	pm.scale_max = 0.09
	pm.color = Color(1.0, 0.93, 0.76, 0.45)
	gp.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.10, 0.10)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.94, 0.78, 0.52)
	qm.material = mat
	gp.draw_pass_1 = qm
	parent.add_child(gp)
	return gp


func build_catenary_chain(parent: Node3D, start_pt: Vector3, end_pt: Vector3, sag: float = 1.8, segs: int = 16) -> void:
	var iron := make_metal_mat("chain_iron", Color(0.18, 0.19, 0.21), 0.52)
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
		cm.top_radius = 0.085
		cm.bottom_radius = 0.085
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
			var fwd := side.cross(up_dir).normalized()
			link.basis = Basis(side, up_dir, fwd)
		parent.add_child(link)


func build_hanging_pennant_line(parent: Node3D, p0: Vector3, p1: Vector3, sag: float = 0.75, count: int = 9) -> void:
	var rope_mat := make_flat_mat("rope", Color(0.42, 0.34, 0.24), 0.95)
	var colors := [
		Color(0.76, 0.52, 0.20),
		Color(0.58, 0.22, 0.18),
		Color(0.22, 0.32, 0.44),
		Color(0.80, 0.70, 0.46),
	]
	for i in range(count):
		var t := (float(i) + 0.5) / float(count)
		var pt := p0.lerp(p1, t) - Vector3(0.0, sin(t * PI) * sag, 0.0)
		var mat := make_flat_mat("pennant_%d" % (i % colors.size()), colors[i % colors.size()], 0.92, 0.02, true)
		var flag := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(0.46, 0.62, 0.03)
		flag.mesh = pm
		flag.position = pt - Vector3(0.0, 0.34, 0.0)
		var dir := (p1 - p0).normalized()
		flag.rotation.y = atan2(dir.x, dir.z) + PI * 0.5
		flag.rotation_degrees.z = 180.0
		flag.material_override = mat
		parent.add_child(flag)
	# Rope segments
	for i in range(count):
		var t0 := float(i) / float(count)
		var t1 := float(i + 1) / float(count)
		var a := p0.lerp(p1, t0) - Vector3(0.0, sin(t0 * PI) * sag, 0.0)
		var b := p0.lerp(p1, t1) - Vector3(0.0, sin(t1 * PI) * sag, 0.0)
		var seg := b - a
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.025
		cm.bottom_radius = 0.025
		cm.height = seg.length()
		cm.radial_segments = 5
		mi.mesh = cm
		mi.material_override = rope_mat
		mi.position = (a + b) * 0.5
		var up_d := seg.normalized()
		var side := up_d.cross(Vector3.UP).normalized() if absf(up_d.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
		mi.basis = Basis(side, up_d, side.cross(up_d).normalized())
		parent.add_child(mi)


func build_market_stall(parent: Node3D, pos: Vector3, rot_y_deg: float, canopy_col: Color, kind: String) -> Node3D:
	## Handcrafted sunlit Highland market stall (Provisioner, Smithy, or Oil-Chandler) with timber frame, cloth canopy, jars/crates/glow!
	var root := Node3D.new()
	root.name = "MarketStall_" + kind
	root.position = pos
	root.rotation_degrees.y = rot_y_deg
	parent.add_child(root)

	var timber := make_flat_mat("timber_warm", Color(0.30, 0.20, 0.12), 0.90)
	var plank := make_flat_mat("timber_plank", Color(0.40, 0.28, 0.17), 0.88)
	var canopy := make_flat_mat("canopy_" + kind, canopy_col, 0.94, 0.02, true)
	var clay := make_flat_mat("terracotta", Color(0.68, 0.36, 0.22), 0.82)
	var iron := make_metal_mat("iron_dark", Color(0.22, 0.23, 0.25))
	var sack := make_flat_mat("burlap", Color(0.66, 0.58, 0.42), 0.94)

	# 4 corner timber posts + pitched roof beams + draped canopy
	for px in [-2.1, 2.1]:
		root.add_child(box_mesh(Vector3(0.16, 2.85, 0.16), Vector3(px, 1.425, -1.2), timber))
		root.add_child(box_mesh(Vector3(0.16, 2.45, 0.16), Vector3(px, 1.225, 1.2), timber))
	root.add_child(box_mesh(Vector3(4.5, 0.14, 0.14), Vector3(0, 2.82, -1.2), timber))
	root.add_child(box_mesh(Vector3(4.5, 0.14, 0.14), Vector3(0, 2.42, 1.2), timber))
	root.add_child(box_mesh(Vector3(4.7, 0.08, 2.95), Vector3(0, 2.66, 0.0), canopy, Vector3(9.5, 0, 0)))

	# Textured timber counter + collision body
	var counter_mat := make_stone_mat("stall_wood", Color(0.42, 0.30, 0.19), 0.72, 0.88)
	add_static_box(root, Vector3(4.0, 1.0, 0.95), Vector3(0, 0.5, 0.65), counter_mat)
	root.add_child(box_mesh(Vector3(4.2, 0.10, 1.12), Vector3(0, 1.04, 0.65), timber))

	# Kind-specific dressed props
	if kind == "cider":
		# Spice sacks, cider jugs, bread basket, hanging lantern
		for xi in [-1.4, -0.8, 0.9, 1.45]:
			root.add_child(cyl_mesh(0.14, 0.19, 0.44, Vector3(xi, 1.30, 0.58), clay, Vector3.ZERO, 10))
		root.add_child(box_mesh(Vector3(0.85, 0.24, 0.55), Vector3(0.05, 1.20, 0.65), sack))
		root.add_child(cyl_mesh(0.32, 0.36, 0.72, Vector3(-2.65, 0.36, 0.55), timber, Vector3.ZERO, 10))
		root.add_child(cyl_mesh(0.30, 0.34, 0.64, Vector3(2.65, 0.32, 0.40), sack, Vector3.ZERO, 10))
		add_warm_lantern(root, Vector3(1.85, 2.28, 1.05), 1.45, 7.5, false)
	elif kind == "smithy":
		# Glowing forge hearth, anvil, coal ember glow, weapon rack
		var stone := make_stone_mat("forge_stone", Color(0.56, 0.50, 0.44), 0.5)
		var ember := make_flat_mat("forge_ember", Color(1.0, 0.42, 0.12), 0.4, 0.0, false, Color(1.0, 0.38, 0.08), 3.6)
		add_static_box(root, Vector3(1.5, 1.15, 1.3), Vector3(-1.1, 0.575, -0.65), stone)
		root.add_child(box_mesh(Vector3(1.05, 0.22, 0.90), Vector3(-1.1, 1.16, -0.65), ember))
		# Anvil on timber stump
		root.add_child(cyl_mesh(0.30, 0.34, 0.62, Vector3(1.15, 0.31, 0.05), timber, Vector3.ZERO, 10))
		root.add_child(box_mesh(Vector3(0.76, 0.28, 0.30), Vector3(1.15, 0.78, 0.05), iron))
		var forge_light := OmniLight3D.new()
		forge_light.position = Vector3(-1.1, 1.65, -0.45)
		forge_light.light_color = Color(1.0, 0.48, 0.16)
		forge_light.light_energy = 2.6
		forge_light.omni_range = 8.5
		root.add_child(forge_light)
		add_chimney_smoke(root, Vector3(-1.1, 3.1, -0.65))
	else:
		# Oil-chandler workshop (Harl): stacked terracotta oil jars & oil-flask crates
		for xi in [-1.35, -0.85, -0.35, 0.75, 1.30]:
			root.add_child(cyl_mesh(0.13, 0.21, 0.48, Vector3(xi, 1.32, 0.60), clay, Vector3.ZERO, 10))
		var crate := instantiate_glb(GLB_OIL_CRATE, root, Vector3(2.45, 0.0, 0.75), Vector3(0, -25, 0))
		if crate == null:
			root.add_child(box_mesh(Vector3(0.75, 0.55, 0.55), Vector3(2.45, 0.275, 0.75), plank))
		add_warm_lantern(root, Vector3(-1.85, 2.28, 1.05), 1.55, 8.0, false)

	return root


func build_valen_world(root: Node3D) -> Dictionary:
	## Constructs the entire 4-zone living Valen world and returns references for act0_controller.gd
	## (ashen_reed, dreadnought, windmills, distant_galleons, watch_light, watch_prompt, watch_area,
	##  harl_npc, sera_npc, shop_npcs, villager_npcs, interactables, lanterns, dynamic_lights).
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
		"chime_pos": Vector3(-37.5, QUARTER_Y, -1.5),
		"sunset_steps_pos": Vector3(-46.0, QUARTER_Y + 0.55, -13.2),
		"bram_rack_pos": Vector3(-9.2, 0.0, 2.0),
		"dock_crate_pos": Vector3(19.6, 0.0, -7.8),
	}

	var world := Node3D.new()
	world.name = "ValenWorld"
	root.add_child(world)

	var limestone := make_stone_mat("limestone", Color(0.84, 0.77, 0.65), 0.28)
	var warm_sand := make_stone_mat("warm_sand", Color(0.80, 0.69, 0.54), 0.22)
	var trim_stone := make_stone_mat("trim_stone", Color(0.69, 0.63, 0.53), 0.34)
	var cobble_lower := make_cobble_mat("cobble_lower", Color(0.76, 0.68, 0.56), 0.22)
	var iron := make_metal_mat("iron_dark", Color(0.24, 0.25, 0.27))
	var timber := make_flat_mat("timber_warm", Color(0.32, 0.22, 0.14), 0.88)
	var ochre_cloth := make_flat_mat("ochre_cloth", Color(0.76, 0.56, 0.22), 0.92, 0.02, true)
	var indigo_banner := make_flat_mat("indigo_banner", Color(0.18, 0.28, 0.44), 0.90, 0.02, true)

	# =====================================================================
	# ZONE A — IRON WARD SPARRING TERRACE (Upper Courtyard, Y = 0.0)
	# =====================================================================
	var zone_a := Node3D.new()
	zone_a.name = "ZoneA_IronWardTerrace"
	world.add_child(zone_a)

	# North parapet wall (full span with iron rail facing canyon & Orun)
	add_static_box(zone_a, Vector3(34.0, 1.15, 0.95), Vector3(0.0, 0.575, -14.5), limestone)
	zone_a.add_child(box_mesh(Vector3(34.4, 0.22, 1.15), Vector3(0.0, 1.24, -14.5), trim_stone))
	zone_a.add_child(box_mesh(Vector3(33.0, 0.08, 0.08), Vector3(0.0, 1.62, -14.5), iron))
	for xi in range(-7, 8):
		zone_a.add_child(box_mesh(Vector3(0.10, 0.42, 0.10), Vector3(float(xi) * 2.2, 1.44, -14.5), iron))

	# South parapet wall (closed courtyard back)
	add_static_box(zone_a, Vector3(34.0, 1.35, 1.0), Vector3(0.0, 0.675, 14.8), limestone)
	zone_a.add_child(box_mesh(Vector3(34.4, 0.24, 1.2), Vector3(0.0, 1.44, 14.8), trim_stone))

	# West parapet WITH WIDE ARCHWAY OPENING (Z = +1.0 .. +6.2) leading down to Poor Quarter!
	add_static_box(zone_a, Vector3(0.95, 1.25, 15.5), Vector3(-16.5, 0.625, -7.25), limestone)
	add_static_box(zone_a, Vector3(0.95, 1.25, 8.6), Vector3(-16.5, 0.625, 10.6), limestone)
	# Grand carved limestone archway framing the Poor Quarter stairs!
	zone_a.add_child(box_mesh(Vector3(1.6, 4.6, 1.5), Vector3(-16.5, 2.3, 0.8), limestone))
	zone_a.add_child(box_mesh(Vector3(1.6, 4.6, 1.5), Vector3(-16.5, 2.3, 6.2), limestone))
	zone_a.add_child(box_mesh(Vector3(1.9, 0.95, 7.2), Vector3(-16.5, 4.85, 3.5), trim_stone))
	# Hanging Iron Ward banners on the archway
	zone_a.add_child(box_mesh(Vector3(0.06, 2.4, 0.85), Vector3(-15.65, 3.1, 0.8), indigo_banner))
	zone_a.add_child(box_mesh(Vector3(0.06, 2.4, 0.85), Vector3(-15.65, 3.1, 6.2), indigo_banner))
	refs["lantern_lights"].append(add_warm_lantern(zone_a, Vector3(-15.4, 0.0, 0.2), 1.5, 8.5))
	refs["lantern_lights"].append(add_warm_lantern(zone_a, Vector3(-15.4, 0.0, 6.8), 1.5, 8.5))

	# East parapet WITH OPENING (Z = -8.2 .. -1.6) leading out onto the Cliffside Sky-Dock!
	add_static_box(zone_a, Vector3(0.95, 1.25, 6.5), Vector3(16.5, 0.625, -11.4), limestone)
	add_static_box(zone_a, Vector3(0.95, 1.25, 16.5), Vector3(16.5, 0.625, 6.65), limestone)
	zone_a.add_child(box_mesh(Vector3(1.5, 3.8, 1.4), Vector3(16.5, 1.9, -8.4), limestone))
	zone_a.add_child(box_mesh(Vector3(1.5, 3.8, 1.4), Vector3(16.5, 1.9, -1.4), limestone))
	refs["lantern_lights"].append(add_warm_lantern(zone_a, Vector3(15.6, 0.0, -8.4), 1.5, 8.5))
	refs["lantern_lights"].append(add_warm_lantern(zone_a, Vector3(15.6, 0.0, -1.4), 1.5, 8.5))

	# Clan pillars flanking north vista + courtyard lanterns
	for px in [-10.5, 10.5]:
		zone_a.add_child(box_mesh(Vector3(1.8, 4.6, 1.8), Vector3(px, 2.3, -13.6), limestone))
		zone_a.add_child(box_mesh(Vector3(2.1, 0.4, 2.1), Vector3(px, 4.7, -13.6), trim_stone))
		zone_a.add_child(box_mesh(Vector3(0.85, 2.5, 0.06), Vector3(px, 3.0, -12.66), indigo_banner))

	# Timber shade pergola + Iron Ward Weapon Rack (Bram's Oil-Cloth Bundle sits here!)
	var awning := Node3D.new()
	awning.position = Vector3(-11.8, 0.0, 9.8)
	zone_a.add_child(awning)
	for lz in [-2.8, 2.8]:
		for lx in [-1.8, 1.8]:
			awning.add_child(box_mesh(Vector3(0.22, 3.4, 0.22), Vector3(lx, 1.7, lz), timber))
	awning.add_child(box_mesh(Vector3(4.3, 0.08, 6.4), Vector3(0.0, 3.48, 0.0), ochre_cloth, Vector3(0, 0, -7)))

	var rack := Node3D.new()
	rack.position = refs["bram_rack_pos"]
	rack.rotation_degrees.y = 20.0
	zone_a.add_child(rack)
	rack.add_child(box_mesh(Vector3(2.4, 0.14, 0.65), Vector3(0.0, 0.07, 0.0), iron))
	rack.add_child(box_mesh(Vector3(0.10, 1.65, 0.10), Vector3(-1.05, 0.85, 0.0), iron))
	rack.add_child(box_mesh(Vector3(0.10, 1.65, 0.10), Vector3(1.05, 0.85, 0.0), iron))
	rack.add_child(box_mesh(Vector3(2.2, 0.10, 0.12), Vector3(0.0, 1.25, 0.0), iron))
	for bi in range(-3, 4):
		rack.add_child(box_mesh(Vector3(0.04, 1.35, 0.08), Vector3(float(bi) * 0.26, 0.80, 0.0), iron, Vector3(6, 0, 0)))
	# Bram's oil-cloth wrapped sword bundle resting at the front of the rack
	rack.add_child(box_mesh(Vector3(1.45, 0.16, 0.24), Vector3(0.0, 0.22, 0.18), ochre_cloth, Vector3(0, 6, 0)))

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
	zone_a.add_child(ring_mi)

	# =====================================================================
	# ZONE B — CLIFFSIDE SKY-DOCK & "THE ASHEN REED" AETHER-GALLEON (East)
	# =====================================================================
	var zone_b := Node3D.new()
	zone_b.name = "ZoneB_SkyDock"
	world.add_child(zone_b)

	# Cantilevered stone-and-timber Sky-Dock Pier extending east over the gorge
	add_static_box(zone_b, Vector3(9.5, 0.8, 10.5), Vector3(20.8, -0.4, -4.8), limestone)
	zone_b.add_child(box_mesh(Vector3(8.8, 0.12, 9.6), Vector3(20.9, 0.04, -4.8), timber))
	# Support stone arches underneath the pier
	zone_b.add_child(box_mesh(Vector3(2.2, 16.0, 2.2), Vector3(24.0, -8.4, -8.5), warm_sand))
	zone_b.add_child(box_mesh(Vector3(2.2, 16.0, 2.2), Vector3(24.0, -8.4, -1.2), warm_sand))
	# Pier edge safety curbs & invisible rails so player cannot fall into the abyss
	add_static_box(zone_b, Vector3(9.5, 1.2, 0.55), Vector3(20.8, 0.6, -9.85), trim_stone)
	add_static_box(zone_b, Vector3(9.5, 1.2, 0.55), Vector3(20.8, 0.6, 0.25), trim_stone)
	add_static_box(zone_b, Vector3(0.55, 2.4, 10.5), Vector3(25.3, 1.2, -4.8), null)

	# 3D Mooring Capstans on the pier edge
	var cap1 := instantiate_glb(GLB_CAPSTAN, zone_b, Vector3(24.1, 0.08, -8.2), Vector3(0, -18, 0))
	if cap1 == null:
		_build_sculpted_capstan(zone_b, Vector3(24.1, 0.08, -8.2), -18.0)
	var cap2 := instantiate_glb(GLB_CAPSTAN, zone_b, Vector3(24.1, 0.08, -1.6), Vector3(0, 14, 0))
	if cap2 == null:
		_build_sculpted_capstan(zone_b, Vector3(24.1, 0.08, -1.6), 14.0)

	# Dockside Oil-Flask Supply Crate & Brass Lantern (Inspectable!)
	var dock_crate := instantiate_glb(GLB_OIL_CRATE, zone_b, refs["dock_crate_pos"] + Vector3(0, 0.08, 0), Vector3(0, 28, 0))
	if dock_crate == null:
		_build_sculpted_oil_crate(zone_b, refs["dock_crate_pos"] + Vector3(0, 0.08, 0), 28.0)

	# Moored 3D "The Ashen Reed" Aether-Galleon floating over the canyon abyss!
	var ship_pivot := Node3D.new()
	ship_pivot.name = "TheAshenReedGalleon"
	ship_pivot.position = Vector3(34.5, 1.65, -5.8)
	ship_pivot.rotation_degrees = Vector3(0.0, -52.0, 0.0)
	zone_b.add_child(ship_pivot)
	var galleon_mesh := instantiate_glb(GLB_ASHEN_REED, ship_pivot, Vector3.ZERO, Vector3.ZERO, Vector3.ONE)
	if galleon_mesh == null:
		_build_sculpted_aether_galleon(ship_pivot)
	# Soft pale-blue First Marrow Aether-Core glow inside the open lower keel!
	var core_light := OmniLight3D.new()
	core_light.position = Vector3(0.0, -2.6, 0.0)
	core_light.light_color = Color(0.55, 0.84, 1.0)
	core_light.light_energy = 3.8
	core_light.omni_range = 16.0
	ship_pivot.add_child(core_light)
	# Warm stern cabin lantern light
	var cabin_light := OmniLight3D.new()
	cabin_light.position = Vector3(0.0, 1.4, 7.5)
	cabin_light.light_color = Color(1.0, 0.68, 0.28)
	cabin_light.light_energy = 2.4
	cabin_light.omni_range = 12.0
	ship_pivot.add_child(cabin_light)
	refs["ashen_reed"] = ship_pivot

	# Thick catenary iron anchor chains tying The Ashen Reed to the two pier capstans!
	build_catenary_chain(zone_b, Vector3(24.1, 0.65, -8.2), Vector3(31.2, 0.5, -10.8), 2.1, 16)
	build_catenary_chain(zone_b, Vector3(24.1, 0.65, -1.6), Vector3(31.8, 0.4, -1.2), 2.0, 16)

	# Parapet Sunset Watch-Beacon Brazier at the Sky-Dock overlook!
	var watch := Node3D.new()
	watch.name = "SunsetWatchBeacon"
	watch.position = Vector3(22.2, 0.08, -1.2)
	zone_b.add_child(watch)
	watch.add_child(cyl_mesh(0.52, 0.62, 0.35, Vector3(0, 0.175, 0), trim_stone, Vector3.ZERO, 8))
	watch.add_child(cyl_mesh(0.14, 0.20, 1.55, Vector3(0, 1.0, 0), iron, Vector3.ZERO, 8))
	watch.add_child(cyl_mesh(0.55, 0.34, 0.48, Vector3(0, 1.88, 0), iron, Vector3.ZERO, 8))
	var w_ember := make_flat_mat("watch_ember", Color(1.0, 0.52, 0.15), 0.4, 0.0, false, Color(1.0, 0.45, 0.10), 2.4)
	watch.add_child(cyl_mesh(0.42, 0.28, 0.16, Vector3(0, 2.02, 0), w_ember, Vector3.ZERO, 8))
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
	w_prompt.font_size = 25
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
	# GRAND DESCENDING STONE STAIRCASE (Connects Zone A Y=0.0 -> Zone C Y=-4.2)
	# =====================================================================
	var stairs := Node3D.new()
	stairs.name = "PoorQuarterStairs"
	world.add_child(stairs)

	# Smooth walkable invisible ramp collider covering X = -16.2 -> -24.6, Y = 0.0 -> -4.2
	var stair_span_x := 8.6
	var stair_drop_y := absf(QUARTER_Y)
	var stair_len := sqrt(stair_span_x * stair_span_x + stair_drop_y * stair_drop_y)
	var stair_pitch := rad_to_deg(atan2(stair_drop_y, stair_span_x))
	add_static_box(
		stairs,
		Vector3(stair_len + 0.6, 0.45, 5.2),
		Vector3(-20.4, -2.1 - 0.22, 3.5),
		null,
		Vector3(0.0, 0.0, stair_pitch)
	)
	# Visual carved limestone treads (16 crisp wide steps) + flanking stone balustrades
	var num_steps := 16
	for si in range(num_steps):
		var frac := float(si) / float(num_steps)
		var sx := lerpf(-16.2, -24.4, frac)
		var sy := lerpf(-0.14, QUARTER_Y + 0.12, frac)
		stairs.add_child(box_mesh(Vector3(0.72, 0.42, 4.9), Vector3(sx, sy, 3.5), limestone))
	# Stone side walls along the stairs
	add_static_box(stairs, Vector3(9.4, 1.35, 0.75), Vector3(-20.4, -1.55, 0.85), trim_stone, Vector3(0, 0, stair_pitch))
	add_static_box(stairs, Vector3(9.4, 1.35, 0.75), Vector3(-20.4, -1.55, 6.15), trim_stone, Vector3(0, 0, stair_pitch))
	# Solid masonry base beneath the stair terrace
	stairs.add_child(box_mesh(Vector3(9.2, 6.0, 6.0), Vector3(-20.4, -5.2, 3.5), warm_sand))

	# =====================================================================
	# ZONE C — WALKABLE TERRACED POOR QUARTER, SHOPS, WINDMILLS & OVERLOOK STEPS
	# =====================================================================
	var zone_c := Node3D.new()
	zone_c.name = "ZoneC_PoorQuarter"
	world.add_child(zone_c)

	# Main cobblestone street & plaza terrace (X = -52 .. -23, Z = -18 .. +18, top at Y = QUARTER_Y)
	add_static_box(zone_c, Vector3(31.0, 1.2, 36.0), Vector3(-38.0, QUARTER_Y - 0.6, 0.0), cobble_lower)
	# Solid canyon cliff foundation underneath the Poor Quarter
	zone_c.add_child(box_mesh(Vector3(34.0, 18.0, 38.0), Vector3(-38.5, QUARTER_Y - 10.2, 0.0), warm_sand))
	# High sandstone retaining wall separating Zone A cliff from Zone C street
	add_static_box(zone_c, Vector3(2.4, 6.5, 19.5), Vector3(-23.0, QUARTER_Y + 2.8, -8.8), warm_sand)
	add_static_box(zone_c, Vector3(2.4, 6.5, 11.5), Vector3(-23.0, QUARTER_Y + 2.8, 12.2), warm_sand)

	# Perimeter low stone walls & canyon boundaries around Poor Quarter
	add_static_box(zone_c, Vector3(30.5, 1.15, 0.85), Vector3(-38.0, QUARTER_Y + 0.575, -17.4), limestone)
	add_static_box(zone_c, Vector3(30.5, 1.45, 0.95), Vector3(-38.0, QUARTER_Y + 0.725, 17.4), limestone)
	add_static_box(zone_c, Vector3(0.95, 1.35, 35.6), Vector3(-52.8, QUARTER_Y + 0.675, 0.0), limestone)

	# Sculpted 3D Valen Terraced Houses framing the market street (with warm window glow & chimney smoke!)
	var house_placements := [
		[Vector3(-27.2, QUARTER_Y, 13.4), 178.0, 1.05],
		[Vector3(-36.2, QUARTER_Y, 13.8), -172.0, 1.00],
		[Vector3(-46.5, QUARTER_Y, 11.5), 112.0, 1.08],
		[Vector3(-28.0, QUARTER_Y, -13.2), 10.0, 0.96],
		[Vector3(-48.5, QUARTER_Y + 0.4, -2.5), 88.0, 1.04],
		# Upper hillside backdrop houses (terraced vertically on the far slope for real village density!)
		[Vector3(-56.5, QUARTER_Y + 3.2, 6.0), 82.0, 1.15],
		[Vector3(-56.0, QUARTER_Y + 4.0, -9.5), 74.0, 1.12],
		[Vector3(-39.5, QUARTER_Y + 3.4, 21.8), 180.0, 1.18],
	]
	for hp in house_placements:
		var hpos: Vector3 = hp[0]
		var hrot: float = hp[1]
		var hscl: float = hp[2]
		var h_inst := instantiate_glb(GLB_HOUSE, zone_c, hpos, Vector3(0, hrot, 0), Vector3.ONE * hscl)
		if h_inst == null:
			_build_sculpted_quarter_house(zone_c, hpos, hrot, hscl)
		# Collision box for walkable street houses
		if hpos.x > -52.5 and hpos.z < 17.0:
			add_static_box(zone_c, Vector3(5.8 * hscl, 4.5, 5.0 * hscl), hpos + Vector3(0, 2.25, 0), null, Vector3(0, hrot, 0))
		# Rising chimney smoke wisps on selected houses
		if int(absf(hpos.x)) % 2 == 0:
			add_chimney_smoke(zone_c, hpos + Vector3(0.0, 6.4 * hscl, 0.0))

	# 3 Handcrafted Market Shops along the Poor Quarter cobblestone lane!
	# 1. Old Harl's Oil-Flask & Tinker Workshop (South-East side near stair landing)
	build_market_stall(zone_c, Vector3(-30.5, QUARTER_Y, 8.8), 180.0, Color(0.76, 0.54, 0.22), "oil")
	# 2. Maren's Highland Spice & Warm Cider Provisioner (North side of the lane)
	build_market_stall(zone_c, Vector3(-31.2, QUARTER_Y, -7.2), 6.0, Color(0.66, 0.24, 0.20), "cider")
	# 3. Tovin's Null-Iron Smithy & Whetstone Forge (South-West side)
	build_market_stall(zone_c, Vector3(-40.8, QUARTER_Y, 9.0), 172.0, Color(0.24, 0.30, 0.38), "smithy")

	# Festive highland cloth pennant lines strung overhead across the market lane!
	build_hanging_pennant_line(zone_c, Vector3(-26.5, QUARTER_Y + 4.4, 7.2), Vector3(-29.0, QUARTER_Y + 4.4, -6.4), 0.9, 10)
	build_hanging_pennant_line(zone_c, Vector3(-34.5, QUARTER_Y + 4.6, 8.2), Vector3(-36.5, QUARTER_Y + 4.5, -7.2), 1.0, 11)
	build_hanging_pennant_line(zone_c, Vector3(-41.5, QUARTER_Y + 4.5, 7.6), Vector3(-44.5, QUARTER_Y + 4.4, -5.8), 0.9, 10)

	# Street lanterns illuminating the cobblestone lane & plaza (glows warmly at Golden Dusk!)
	var street_lanterns := [
		Vector3(-26.4, QUARTER_Y, 0.4),
		Vector3(-33.5, QUARTER_Y, 3.2),
		Vector3(-35.2, QUARTER_Y, -4.6),
		Vector3(-42.5, QUARTER_Y, 2.2),
		Vector3(-44.2, QUARTER_Y, -10.8),
	]
	for lp in street_lanterns:
		refs["lantern_lights"].append(add_warm_lantern(zone_c, lp, 1.55, 9.5))

	# Quarter Memorial Chime Shrine (Center of the Poor Quarter Plaza!)
	var chime_pos: Vector3 = refs["chime_pos"]
	var chime_plaza := Node3D.new()
	chime_plaza.name = "MemorialChimeShrine"
	chime_plaza.position = chime_pos
	zone_c.add_child(chime_plaza)
	# Octagonal raised stone dais
	chime_plaza.add_child(cyl_mesh(2.6, 2.9, 0.24, Vector3(0, 0.12, 0), trim_stone, Vector3.ZERO, 8))
	var chime_glb := instantiate_glb(GLB_CHIME, chime_plaza, Vector3(0, 0.22, 0), Vector3(0, 18, 0))
	if chime_glb == null:
		_build_sculpted_memorial_chime(chime_plaza)
	# Warm memorial candle light
	var chime_light := OmniLight3D.new()
	chime_light.position = Vector3(0.0, 1.85, 0.55)
	chime_light.light_color = Color(1.0, 0.78, 0.42)
	chime_light.light_energy = 1.6
	chime_light.omni_range = 7.5
	chime_plaza.add_child(chime_light)
	refs["lantern_lights"].append(chime_light)

	# Sculpted 3D Highland Windmills on the terraced cliff ridges!
	var windmill_spots := [
		[Vector3(-54.5, QUARTER_Y + 0.8, 15.5), 32.0, 1.15],
		[Vector3(-58.0, QUARTER_Y + 3.2, -16.5), 55.0, 1.25],
		[Vector3(-34.0, QUARTER_Y - 3.5, -28.0), 18.0, 1.10],
	]
	for wm in windmill_spots:
		var wm_node := Node3D.new()
		wm_node.position = wm[0]
		wm_node.rotation_degrees.y = wm[1]
		wm_node.scale = Vector3.ONE * wm[2]
		zone_c.add_child(wm_node)
		var wm_inst := instantiate_glb(GLB_WINDMILL, wm_node, Vector3.ZERO)
		if wm_inst == null:
			var blades := _build_sculpted_windmill(wm_node)
			refs["windmills"].append(blades)
		else:
			refs["windmills"].append(wm_node)

	# =====================================================================
	# WEST VIADUCT OVERLOOK & SUNSET STONE STEPS (Sera's Emotional Heart-to-Heart Spot!)
	# =====================================================================
	var overlook := Node3D.new()
	overlook.name = "WestViaductOverlookSteps"
	overlook.position = Vector3(-46.0, QUARTER_Y, -13.2)
	zone_c.add_child(overlook)
	# Wide scenic carved stone sitting steps facing North-East toward the Viaduct, Citadel & ringed Orun!
	overlook.add_child(box_mesh(Vector3(6.8, 0.42, 1.6), Vector3(0.0, 0.21, 0.55), limestone))
	overlook.add_child(box_mesh(Vector3(6.2, 0.42, 1.1), Vector3(0.0, 0.62, 0.95), trim_stone))
	# Stone bench cushions / blanket folded on the steps
	overlook.add_child(box_mesh(Vector3(2.4, 0.08, 0.72), Vector3(0.0, 0.46, 0.12), indigo_banner))
	# Warm overlook lantern casting golden dusk rim-light on Kael & Sera sitting side-by-side!
	refs["lantern_lights"].append(add_warm_lantern(overlook, Vector3(-3.2, 0.0, -0.4), 1.75, 8.0))
	refs["lantern_lights"].append(add_warm_lantern(overlook, Vector3(3.2, 0.0, -0.4), 1.45, 7.5))

	# =====================================================================
	# ZONE D — GRAND CANYON VISTA (Multi-Arch Viaduct, Citadel, Sky-Galleons & Eclipse Dreadnought)
	# =====================================================================
	var vista := Node3D.new()
	vista.name = "ZoneD_GrandCanyonVista"
	world.add_child(vista)

	# Multi-arch stone viaduct sweeping across the gorge toward the Upper-House Citadel!
	var viaduct := Node3D.new()
	viaduct.name = "CanyonStoneViaduct"
	viaduct.position = Vector3(-28.0, -8.5, -52.0)
	viaduct.rotation_degrees.y = 22.0
	vista.add_child(viaduct)
	viaduct.add_child(box_mesh(Vector3(96.0, 2.8, 7.2), Vector3(0, 12.0, 0), limestone))
	viaduct.add_child(box_mesh(Vector3(96.0, 1.1, 0.7), Vector3(0, 13.8, -3.3), trim_stone))
	viaduct.add_child(box_mesh(Vector3(96.0, 1.1, 0.7), Vector3(0, 13.8, 3.3), trim_stone))
	for pi in range(-4, 5):
		viaduct.add_child(box_mesh(Vector3(3.8, 34.0, 7.6), Vector3(float(pi) * 11.2, -5.5, 0), warm_sand))

	# Continuous canyon valley floor & distant sandstone canyon ridges so there is ZERO flat horizon void!
	var canyon_floor := make_stone_mat("canyon_floor", Color(0.56, 0.45, 0.34), 0.02, 0.96)
	vista.add_child(box_mesh(Vector3(560.0, 4.0, 560.0), Vector3(-20.0, -48.0, -140.0), canyon_floor))
	# Surrounding sandstone plateau walls & stepped ridges framing the horizon
	var ridge_mat := make_stone_mat("canyon_ridge", Color(0.66, 0.55, 0.43), 0.04, 0.94)
	vista.add_child(box_mesh(Vector3(160.0, 42.0, 60.0), Vector3(-135.0, -24.0, -125.0), ridge_mat, Vector3(0, 18, 0)))
	vista.add_child(box_mesh(Vector3(170.0, 46.0, 65.0), Vector3(130.0, -24.0, -135.0), ridge_mat, Vector3(0, -16, 0)))
	vista.add_child(box_mesh(Vector3(240.0, 34.0, 55.0), Vector3(-10.0, -30.0, -210.0), ridge_mat))
	vista.add_child(box_mesh(Vector3(140.0, 32.0, 60.0), Vector3(95.0, -28.0, 35.0), ridge_mat, Vector3(0, 32, 0)))

	# Distant sunlit canyon rock mesas framing the gorge
	var giant_a: PackedScene = load(PROP_CLIFF_A) as PackedScene if ResourceLoader.exists(PROP_CLIFF_A) else null
	var giant_b: PackedScene = load(PROP_CLIFF_B) as PackedScene if ResourceLoader.exists(PROP_CLIFF_B) else null
	if giant_a:
		var m1 := giant_a.instantiate() as Node3D
		m1.position = Vector3(-86.0, -18.0, -98.0)
		m1.scale = Vector3(1.9, 4.6, 1.7)
		vista.add_child(m1)
		var m3 := giant_a.instantiate() as Node3D
		m3.position = Vector3(-102.0, -24.0, 14.0)
		m3.scale = Vector3(1.6, 3.8, 1.8)
		vista.add_child(m3)
	if giant_b:
		var m2 := giant_b.instantiate() as Node3D
		m2.position = Vector3(72.0, -18.0, -112.0)
		m2.scale = Vector3(1.9, 4.8, 1.6)
		vista.add_child(m2)

	# Sculpted 3D Upper-House Limestone Citadel crowning the far canyon plateau!
	var citadel_pos := Vector3(-24.0, -6.0, -138.0)
	var citadel := instantiate_glb(GLB_CITADEL, vista, citadel_pos, Vector3(0, 16, 0), Vector3.ONE)
	if citadel == null:
		_build_sculpted_citadel(vista, citadel_pos)

	# 3 Distant Sailing Sky-Galleons gliding slowly across the blue sunlit sky beneath Orun!
	var sky_ships := [
		[Vector3(-62.0, 36.0, -118.0), 0.42, 2.2],
		[Vector3(48.0, 48.0, -148.0), 0.36, -1.8],
		[Vector3(8.0, 60.0, -172.0), 0.32, 1.4],
	]
	for ss in sky_ships:
		var spivot := Node3D.new()
		spivot.position = ss[0]
		spivot.scale = Vector3.ONE * ss[1]
		spivot.rotation_degrees.y = 90.0 if ss[2] > 0.0 else -90.0
		vista.add_child(spivot)
		var g_inst := instantiate_glb(GLB_ASHEN_REED, spivot, Vector3.ZERO)
		if g_inst == null:
			_build_sculpted_aether_galleon(spivot)
		refs["distant_galleons"].append({"node": spivot, "speed": ss[2], "base_y": ss[0].y})

	# Colossal 3D Pale Tithe Bone-Cathedral Dreadnought (Hidden until Watch-Beacon triggers Eclipse Omen!)
	var dread := Node3D.new()
	dread.name = "PaleTitheDreadnoughtOmen"
	dread.position = Vector3(38.0, 92.0, -125.0)
	dread.rotation_degrees = Vector3(8.0, -32.0, -4.0)
	dread.visible = false
	vista.add_child(dread)
	var dread_inst := instantiate_glb(GLB_DREADNOUGHT, dread, Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 1.45)
	if dread_inst == null:
		_build_sculpted_dreadnought(dread)
	var dread_core := OmniLight3D.new()
	dread_core.light_color = Color(0.45, 0.78, 1.0)
	dread_core.light_energy = 12.0
	dread_core.omni_range = 65.0
	dread.add_child(dread_core)
	refs["dreadnought"] = dread

	# Sunlit canyon atmospheric dust motes floating through both Zone A and Zone C!
	add_sunlit_dust_motes(world, Vector3(-16.0, 2.2, 0.0), Vector3(36.0, 5.5, 22.0))

	# =====================================================================
	# LIVING POPULATION — HERO NPCs (Sera, Old Harl) + SHOPS + 14 AMBIENT VILLAGERS
	# =====================================================================
	var npcs_root := Node3D.new()
	npcs_root.name = "ValenCitizens"
	world.add_child(npcs_root)

	# 1. Old Harl (TRELLIS.2 Hero Rig at his Oil-Flask Workshop)
	var harl := _spawn_npc(
		npcs_root, &"npc_harl", "OLD HARL", ValenTownNPC.Role.STALL_KEEPER,
		CHAR_HARL, true, Vector3(-30.5, QUARTER_Y, 6.9), 180.0,
		Color(0.68, 0.56, 0.36), Color(0.32, 0.22, 0.14), 1.0,
		true, "[E] Deliver Lamp Oil to Old Harl"
	)
	refs["harl_npc"] = harl

	# 2. Sera (TRELLIS.2 Hero Rig at the West Viaduct Overlook)
	var sera := _spawn_npc(
		npcs_root, &"npc_sera", "SERA", ValenTownNPC.Role.RAIL_WATCH,
		CHAR_SERA, true, Vector3(-45.8, QUARTER_Y, -15.6), 195.0,
		Color(0.24, 0.28, 0.38), Color(0.56, 0.42, 0.22), 0.96,
		true, "[E] Talk to Sera"
	)
	refs["sera_npc"] = sera

	# 3. Shopkeepers (Maren at Spice & Cider Stall, Tovin at Smithy Forge)
	var maren := _spawn_npc(
		npcs_root, &"npc_maren", "MAREN — PROVISIONER", ValenTownNPC.Role.STALL_KEEPER,
		CHAR_VILLAGER, false, Vector3(-31.2, QUARTER_Y, -5.5), 6.0,
		Color(0.64, 0.28, 0.22), Color(0.78, 0.64, 0.36), 0.94,
		true, "[E] Visit Maren's Spice & Cider Stall"
	)
	var tovin := _spawn_npc(
		npcs_root, &"npc_tovin", "TOVIN — IRONSMITH", ValenTownNPC.Role.STALL_KEEPER,
		CHAR_VILLAGER, false, Vector3(-40.8, QUARTER_Y, 7.1), 172.0,
		Color(0.26, 0.24, 0.22), Color(0.44, 0.28, 0.18), 1.04,
		true, "[E] Hone Blade at Tovin's Smithy"
	)
	refs["shop_npcs"] = [maren, tovin]

	# 4. Roaming Street Villagers (4 cobblestone walkers + 2 oil-crate carriers)
	var patrol_defs := [
		{
			"id": &"villager_walk_1", "name": "Canyon Weaver", "role": ValenTownNPC.Role.PATROL,
			"tint": Color(0.68, 0.56, 0.38), "accent": Color(0.54, 0.26, 0.20), "spd": 1.28,
			"wps": [
				Vector3(-26.5, QUARTER_Y, 3.2), Vector3(-34.2, QUARTER_Y, 2.4),
				Vector3(-42.5, QUARTER_Y, -3.5), Vector3(-34.0, QUARTER_Y, -3.8),
			],
		},
		{
			"id": &"villager_walk_2", "name": "Quarter Herbalist", "role": ValenTownNPC.Role.PATROL,
			"tint": Color(0.36, 0.44, 0.32), "accent": Color(0.72, 0.60, 0.36), "spd": 1.22,
			"wps": [
				Vector3(-44.0, QUARTER_Y, 4.5), Vector3(-36.0, QUARTER_Y, 5.2),
				Vector3(-28.5, QUARTER_Y, -1.8), Vector3(-36.5, QUARTER_Y, -5.8),
			],
		},
		{
			"id": &"villager_walk_3", "name": "Dock Rigging Hand", "role": ValenTownNPC.Role.PATROL,
			"tint": Color(0.28, 0.34, 0.44), "accent": Color(0.64, 0.50, 0.28), "spd": 1.38,
			"wps": [
				Vector3(-25.5, QUARTER_Y, -4.5), Vector3(-33.0, QUARTER_Y, -8.5),
				Vector3(-43.0, QUARTER_Y, -8.0), Vector3(-38.5, QUARTER_Y, 1.5),
			],
		},
		{
			"id": &"villager_carrier_1", "name": "Oil Porter", "role": ValenTownNPC.Role.CARRIER,
			"tint": Color(0.54, 0.42, 0.28), "accent": Color(0.34, 0.24, 0.16), "spd": 1.18,
			"wps": [
				Vector3(-27.8, QUARTER_Y, 5.8), Vector3(-25.2, QUARTER_Y, 3.5),
				Vector3(-32.8, QUARTER_Y, 5.8),
			],
		},
		{
			"id": &"villager_carrier_2", "name": "Mill Hauler", "role": ValenTownNPC.Role.CARRIER,
			"tint": Color(0.58, 0.50, 0.38), "accent": Color(0.26, 0.32, 0.38), "spd": 1.15,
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
			CHAR_VILLAGER, false, wps[0], 0.0,
			pd["tint"], pd["accent"], randf_range(0.94, 1.03),
			true, "[E] Speak with %s" % pd["name"]
		)
		v.walk_speed = pd["spd"]
		v.waypoints = wps
		refs["villager_npcs"].append(v)

	# 5. Chatting pairs, kneeling worker, resting elders & Iron Ward courtyard trainees
	var static_citizens := [
		# Chatting pair near Maren's Spice & Cider Stall
		[&"villager_chat_a", "Quarter Mason", ValenTownNPC.Role.CHAT, Vector3(-27.4, QUARTER_Y, -5.2), 115.0, Color(0.58, 0.46, 0.32), Color(0.66, 0.48, 0.22), true],
		[&"villager_chat_b", "Windmill Wright", ValenTownNPC.Role.CHAT, Vector3(-25.8, QUARTER_Y, -5.7), -65.0, Color(0.42, 0.38, 0.34), Color(0.28, 0.38, 0.48), false],
		# Chatting pair near the Memorial Chime Plaza
		[&"villager_chat_c", "Elder's Kin", ValenTownNPC.Role.CHAT, Vector3(-35.2, QUARTER_Y, -0.4), -125.0, Color(0.48, 0.36, 0.42), Color(0.72, 0.58, 0.34), true],
		[&"villager_chat_d", "Lantern Maker", ValenTownNPC.Role.CHAT, Vector3(-36.4, QUARTER_Y, -1.2), 55.0, Color(0.62, 0.50, 0.34), Color(0.52, 0.26, 0.20), false],
		# Kneeling carpenter fixing a crate near Tovin's Smithy
		[&"villager_kneel", "Crate Mender", ValenTownNPC.Role.KNEEL_WORK, Vector3(-43.6, QUARTER_Y, 7.6), 140.0, Color(0.52, 0.40, 0.28), Color(0.30, 0.22, 0.14), false],
		# Resting townsfolk watching the canyon from the north parapet of Poor Quarter
		[&"villager_rail_1", "Canyon Spotter", ValenTownNPC.Role.RAIL_WATCH, Vector3(-38.8, QUARTER_Y, -15.8), 180.0, Color(0.32, 0.38, 0.46), Color(0.74, 0.56, 0.26), true],
		# 2 Iron Ward Clan Trainees up in Zone A Courtyard watching the sky-dock & Orun
		[&"ward_trainee_1", "Ward Recruit Dain", ValenTownNPC.Role.RAIL_WATCH, Vector3(-6.2, 0.0, -13.1), 180.0, Color(0.22, 0.28, 0.38), Color(0.68, 0.52, 0.24), true],
		[&"ward_trainee_2", "Ward Watchman Corin", ValenTownNPC.Role.IDLE_WATCH, Vector3(13.8, 0.0, -9.8), -72.0, Color(0.24, 0.26, 0.30), Color(0.58, 0.44, 0.22), true],
	]
	for sc in static_citizens:
		var v := _spawn_npc(
			npcs_root, sc[0], sc[1], sc[2],
			CHAR_VILLAGER, false, sc[3], sc[4],
			sc[5], sc[6], randf_range(0.95, 1.04),
			sc[7], "[E] Speak with %s" % sc[1]
		)
		refs["villager_npcs"].append(v)

	return refs


func _spawn_npc(
	parent: Node3D,
	nid: StringName,
	dname: String,
	r: ValenTownNPC.Role,
	mpath: String,
	is_hero: bool,
	pos: Vector3,
	rot_y_deg: float,
	tint: Color,
	accent: Color,
	scl: float,
	can_interact: bool,
	prompt: String
) -> ValenTownNPC:
	var npc := ValenTownNPC.new()
	npc.name = String(nid)
	npc.npc_id = nid
	npc.display_name = dname
	npc.role = r
	npc.model_scene_path = mpath
	npc.is_trellis_hero = is_hero and ResourceLoader.exists(mpath)
	npc.position = pos
	npc.rotation_degrees.y = rot_y_deg
	npc.outfit_tint = tint
	npc.accent_tint = accent
	npc.model_scale = scl
	npc.interactable = can_interact
	npc.interact_prompt_text = prompt
	parent.add_child(npc)
	return npc


func _build_sculpted_aether_galleon(parent: Node3D) -> void:
	## Sculpted wooden/iron Age-of-Sail Aether-Galleon ("The Ashen Reed") matching 11_ashen_reed_galleon_3q.png:
	## curved oak hull, iron ribcage keel framing a pale-blue crystalline Aether Core, 2 tall rigged masts with furled canvas sails,
	## bowsprit, and lantern-lit stern captain's cabin.
	var oak := make_stone_mat("galleon_oak", Color(0.42, 0.28, 0.17), 0.65, 0.84)
	var dark_oak := make_flat_mat("galleon_dark_oak", Color(0.24, 0.16, 0.10), 0.88)
	var iron := make_metal_mat("galleon_iron", Color(0.24, 0.25, 0.27), 0.46)
	var sail := make_flat_mat("galleon_sail", Color(0.84, 0.78, 0.66), 0.94, 0.02, true)
	var core_mat := make_flat_mat("aether_core", Color(0.68, 0.90, 1.0), 0.18, 0.05, false, Color(0.46, 0.82, 1.0), 4.2)
	var window_glow := make_flat_mat("cabin_win", Color(1.0, 0.80, 0.42), 0.25, 0.0, false, Color(1.0, 0.68, 0.24), 2.8)

	# Upper hull & tapered prow + stern quarterdeck
	parent.add_child(box_mesh(Vector3(5.6, 2.5, 14.0), Vector3(0.0, 0.6, 0.0), oak))
	parent.add_child(box_mesh(Vector3(4.2, 2.2, 4.4), Vector3(0.0, 0.7, -8.8), oak, Vector3(0, 0, 0)))
	parent.add_child(box_mesh(Vector3(2.4, 1.8, 3.6), Vector3(0.0, 1.0, -11.4), dark_oak))
	# Stern captain's cabin with framed timber mullions & subtle leaded-glass panes (no flat neon block!)
	var mullion_dark := make_flat_mat("cabin_mullion", Color(0.16, 0.11, 0.08), 0.85)
	var warm_glass := make_flat_mat("cabin_glass_warm", Color(0.92, 0.68, 0.34), 0.28, 0.08, false, Color(0.96, 0.56, 0.18), 0.95)
	parent.add_child(box_mesh(Vector3(5.8, 2.8, 4.8), Vector3(0.0, 2.1, 6.6), oak))
	parent.add_child(box_mesh(Vector3(5.95, 1.05, 2.6), Vector3(0.0, 2.1, 7.6), warm_glass))
	parent.add_child(box_mesh(Vector3(4.2, 1.05, 0.18), Vector3(0.0, 2.1, 9.02), warm_glass))
	for mx in [-1.5, -0.5, 0.5, 1.5]:
		parent.add_child(box_mesh(Vector3(0.14, 1.18, 0.28), Vector3(mx, 2.1, 9.04), mullion_dark))
	parent.add_child(box_mesh(Vector3(4.5, 0.16, 0.28), Vector3(0.0, 2.1, 9.04), mullion_dark))
	parent.add_child(box_mesh(Vector3(4.5, 0.20, 0.32), Vector3(0.0, 2.68, 9.04), mullion_dark))
	parent.add_child(box_mesh(Vector3(4.5, 0.20, 0.32), Vector3(0.0, 1.52, 9.04), mullion_dark))
	# Gunwales & iron strakes
	parent.add_child(box_mesh(Vector3(0.32, 0.95, 16.5), Vector3(-2.75, 2.2, -0.4), dark_oak))
	parent.add_child(box_mesh(Vector3(0.32, 0.95, 16.5), Vector3(2.75, 2.2, -0.4), dark_oak))
	parent.add_child(box_mesh(Vector3(5.9, 0.28, 15.2), Vector3(0.0, 1.55, 0.0), iron))

	# Open iron-ribbed lower keel cage enclosing the glowing pale-blue First Marrow Aether Core!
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

	# Bowsprit + Foremast + Mainmast + Cross-yards + Furled Cream Canvas Sails + Crow's Nests
	parent.add_child(cyl_mesh(0.14, 0.28, 8.2, Vector3(0.0, 3.3, -14.8), dark_oak, Vector3(-68, 0, 0), 10))
	for mz in [-3.4, 3.0]:
		var mh := 13.5 if mz < 0.0 else 15.2
		parent.add_child(cyl_mesh(0.18, 0.34, mh, Vector3(0.0, 1.8 + mh * 0.5, mz), dark_oak, Vector3.ZERO, 10))
		# Crow's nest
		parent.add_child(cyl_mesh(0.95, 0.72, 0.55, Vector3(0.0, mh * 0.74, mz), oak, Vector3.ZERO, 10))
		# Upper & lower yardarms + furled canvas rolls
		for yh in [mh * 0.55, mh * 0.84]:
			var ylen := 8.8 if yh < mh * 0.7 else 6.4
			parent.add_child(cyl_mesh(0.11, 0.14, ylen, Vector3(0.0, 1.8 + yh, mz - 0.25), dark_oak, Vector3(0, 0, 90), 8))
			parent.add_child(cyl_mesh(0.36, 0.34, ylen * 0.86, Vector3(0.0, 1.48 + yh, mz - 0.38), sail, Vector3(0, 0, 90), 8))
	# Aft gaff boom & furled spanker sail
	parent.add_child(cyl_mesh(0.12, 0.18, 6.8, Vector3(0.0, 8.8, 6.2), dark_oak, Vector3(58, 0, 0), 8))
	parent.add_child(cyl_mesh(0.32, 0.28, 5.6, Vector3(0.0, 8.45, 6.2), sail, Vector3(58, 0, 0), 8))


func _build_sculpted_dreadnought(parent: Node3D) -> void:
	## Colossal Pale Tithe Gothic Bone-Cathedral Dreadnought matching 12_pale_tithe_dreadnought_3q.png
	var basalt := make_stone_mat("dread_basalt", Color(0.14, 0.145, 0.16), 0.12, 0.78)
	var bone := make_stone_mat("dread_bone", Color(0.70, 0.65, 0.54), 0.25, 0.72)
	var core := make_flat_mat("dread_core", Color(0.55, 0.86, 1.0), 0.2, 0.0, false, Color(0.42, 0.78, 1.0), 5.0)
	var banner := make_flat_mat("dread_banner", Color(0.08, 0.08, 0.09), 0.95, 0.0, true)

	# Armored skull-jaw basalt prow + colossal spine keel
	parent.add_child(box_mesh(Vector3(12.0, 10.0, 14.0), Vector3(0, -1.0, -21.0), basalt))
	parent.add_child(box_mesh(Vector3(9.5, 7.5, 8.0), Vector3(0, -1.5, -28.0), bone))
	parent.add_child(box_mesh(Vector3(4.5, 4.0, 48.0), Vector3(0, -9.5, 0.0), bone))
	# Giant curved calcified ribcage framing the pale-blue First Marrow core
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
	# Upper Gothic Cathedral spires rising from the spinal deck!
	parent.add_child(box_mesh(Vector3(14.0, 12.0, 26.0), Vector3(0, 9.0, 6.0), basalt))
	for sx in [-5.2, 0.0, 5.2]:
		var sh := 22.0 if sx == 0.0 else 15.0
		parent.add_child(box_mesh(Vector3(3.6, sh, 3.6), Vector3(sx, 15.0 + sh * 0.4, 8.0), basalt))
		parent.add_child(cyl_mesh(0.15, 2.4, 9.0, Vector3(sx, 15.0 + sh * 0.9 + 4.5, 8.0), basalt, Vector3.ZERO, 4))
	# Hanging tattered black war-banners
	for bz in [-12.0, -2.0, 8.0, 16.0]:
		parent.add_child(box_mesh(Vector3(0.2, 11.0, 2.6), Vector3(-7.0, -13.0, bz), banner))
		parent.add_child(box_mesh(Vector3(0.2, 11.0, 2.6), Vector3(7.0, -13.0, bz), banner))


func _build_sculpted_windmill(parent: Node3D) -> Node3D:
	## Tapered sunlit ochre limestone highland windmill with conical timber shingle roof & rotating 4-blade canvas sails!
	var stone := make_stone_mat("wm_stone", Color(0.82, 0.73, 0.58), 0.36)
	var roof := make_flat_mat("wm_roof", Color(0.28, 0.21, 0.15), 0.88)
	var timber := make_flat_mat("timber_warm", Color(0.32, 0.22, 0.14), 0.88)
	var sail := make_flat_mat("wm_sail", Color(0.86, 0.80, 0.68), 0.94, 0.02, true)

	parent.add_child(cyl_mesh(1.85, 2.65, 8.4, Vector3(0, 4.2, 0), stone, Vector3.ZERO, 14))
	parent.add_child(cyl_mesh(0.15, 2.45, 3.4, Vector3(0, 10.1, 0), roof, Vector3.ZERO, 14))
	# Wooden door & balcony hoist
	parent.add_child(box_mesh(Vector3(1.15, 2.1, 0.35), Vector3(0, 1.05, 2.52), timber))
	parent.add_child(box_mesh(Vector3(1.5, 0.18, 1.2), Vector3(-2.4, 4.4, 1.0), timber))

	# Rotating 4-sail wooden rotor hub!
	var rotor := Node3D.new()
	rotor.name = "WindmillRotor"
	rotor.position = Vector3(0.0, 8.15, 2.15)
	parent.add_child(rotor)
	rotor.add_child(cyl_mesh(0.42, 0.42, 0.85, Vector3.ZERO, timber, Vector3(90, 0, 0), 10))
	for bi in range(4):
		var arm := Node3D.new()
		arm.rotation_degrees.z = float(bi) * 90.0 + 35.0
		arm.add_child(box_mesh(Vector3(0.22, 5.2, 0.14), Vector3(0.0, 2.6, 0.15), timber))
		arm.add_child(box_mesh(Vector3(1.35, 3.8, 0.05), Vector3(0.68, 3.15, 0.22), sail))
		rotor.add_child(arm)
	return rotor


func _build_sculpted_quarter_house(parent: Node3D, pos: Vector3, rot_y_deg: float, scl: float) -> void:
	## Two-tier sunlit Valen sandstone/stucco house matching 14_valen_quarter_house.png:
	## protruding cedar roof-beams, wooden door, steps, upper turret room, draped ochre awning & terracotta jars!
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = rot_y_deg
	root.scale = Vector3.ONE * scl
	parent.add_child(root)

	var stucco := make_stone_mat("house_stucco", Color(0.84, 0.75, 0.60), 0.34)
	var trim := make_stone_mat("house_trim", Color(0.72, 0.62, 0.48), 0.40)
	var timber := make_flat_mat("timber_warm", Color(0.32, 0.22, 0.14), 0.88)
	var awning_mat := make_flat_mat("house_awning", Color(0.78, 0.54, 0.24), 0.94, 0.02, true)
	var clay := make_flat_mat("terracotta", Color(0.68, 0.36, 0.22), 0.82)
	var win_glow := make_flat_mat("house_win", Color(1.0, 0.80, 0.45), 0.3, 0.0, false, Color(1.0, 0.64, 0.22), 1.8)

	# Main ground floor masonry + parapet wall
	root.add_child(box_mesh(Vector3(5.6, 3.4, 4.8), Vector3(0.0, 1.7, 0.0), stucco))
	root.add_child(box_mesh(Vector3(5.8, 0.55, 5.0), Vector3(0.0, 3.65, 0.0), trim))
	# Upper terraced turret room
	root.add_child(box_mesh(Vector3(2.8, 2.3, 2.7), Vector3(0.95, 4.95, -0.65), stucco))
	root.add_child(box_mesh(Vector3(3.0, 0.32, 2.9), Vector3(0.95, 6.22, -0.65), trim))
	# Protruding cedar roof-rafter beams (iconic Mediterranean/highland silhouette!)
	for xi in range(-2, 3):
		root.add_child(cyl_mesh(0.09, 0.09, 5.6, Vector3(float(xi) * 1.15, 3.32, 0.0), timber, Vector3(90, 0, 0), 6))
	# Front wooden door, framed recessed wooden shuttered window, and carved entry steps
	var dark_win := make_flat_mat("house_win_recess", Color(0.24, 0.18, 0.12), 0.72, 0.04, false, Color(0.85, 0.52, 0.20), 0.32)
	root.add_child(box_mesh(Vector3(1.18, 2.05, 0.22), Vector3(-1.1, 1.05, 2.42), timber))
	root.add_child(box_mesh(Vector3(0.95, 1.08, 0.14), Vector3(0.95, 4.95, 0.70), timber))
	root.add_child(box_mesh(Vector3(0.72, 0.84, 0.18), Vector3(0.95, 4.95, 0.72), dark_win))
	root.add_child(box_mesh(Vector3(0.08, 0.90, 0.22), Vector3(0.95, 4.95, 0.74), timber))
	root.add_child(box_mesh(Vector3(0.80, 0.08, 0.22), Vector3(0.95, 4.95, 0.74), timber))
	root.add_child(box_mesh(Vector3(1.75, 0.32, 0.95), Vector3(-1.1, 0.16, 2.85), trim))
	# Draped ochre shade awning & terracotta oil-jar cluster beside the door!
	root.add_child(box_mesh(Vector3(0.14, 2.45, 0.14), Vector3(0.55, 1.22, 4.15), timber))
	root.add_child(box_mesh(Vector3(0.14, 2.45, 0.14), Vector3(2.65, 1.22, 4.15), timber))
	root.add_child(box_mesh(Vector3(2.45, 0.07, 2.15), Vector3(1.60, 2.62, 3.35), awning_mat, Vector3(18, 0, 0)))
	for jp in [Vector3(0.85, 0.36, 3.25), Vector3(1.38, 0.44, 3.45), Vector3(1.92, 0.34, 3.15), Vector3(2.32, 0.40, 3.55)]:
		root.add_child(cyl_mesh(0.16, 0.26, jp.y * 2.0, jp, clay, Vector3.ZERO, 10))


func _build_sculpted_citadel(parent: Node3D, pos: Vector3) -> void:
	## Sculpted multi-tiered pale-limestone Upper-House Citadel matching 16_valen_citadel_backdrop.png
	var root := Node3D.new()
	root.name = "UpperHouseCitadel"
	root.position = pos
	root.rotation_degrees.y = 16.0
	parent.add_child(root)

	var pale := make_stone_mat("citadel_pale", Color(0.88, 0.85, 0.79), 0.08, 0.82)
	var rock := make_stone_mat("citadel_rock", Color(0.68, 0.62, 0.54), 0.06, 0.92)
	var gold := make_flat_mat("citadel_gold", Color(0.80, 0.64, 0.28), 0.75, 0.25, true)

	# Craggy plateau base & outer fortified curtain walls
	root.add_child(box_mesh(Vector3(64.0, 14.0, 38.0), Vector3(0, 7.0, 0), rock))
	root.add_child(box_mesh(Vector3(58.0, 12.0, 30.0), Vector3(0, 16.0, 0), pale))
	# Central soaring royal keep + flanking towers + arched stone sky-bridges
	root.add_child(box_mesh(Vector3(16.0, 38.0, 15.0), Vector3(4.0, 34.0, -2.0), pale))
	root.add_child(box_mesh(Vector3(18.0, 2.4, 17.0), Vector3(4.0, 53.5, -2.0), pale))
	root.add_child(box_mesh(Vector3(9.0, 28.0, 9.0), Vector3(-14.0, 29.0, 3.0), pale))
	root.add_child(box_mesh(Vector3(8.5, 26.0, 8.5), Vector3(21.0, 27.0, 2.0), pale))
	root.add_child(box_mesh(Vector3(7.0, 21.0, 7.0), Vector3(-25.0, 22.0, 8.0), pale))
	# Arched sky-bridges linking towers
	root.add_child(box_mesh(Vector3(14.0, 3.2, 4.2), Vector3(-5.0, 34.0, 0.5), pale))
	root.add_child(box_mesh(Vector3(13.0, 2.8, 4.0), Vector3(13.5, 31.0, 0.0), pale))
	# Hanging golden Upper-House banners
	for bx in [-14.0, 4.0, 21.0]:
		root.add_child(box_mesh(Vector3(2.2, 11.0, 0.3), Vector3(bx, 38.0, 6.8), gold))


func _build_sculpted_memorial_chime(parent: Node3D) -> void:
	## Carved highland stone cairn + iron cross-arm + tarnished bronze wind-chimes & ochre ribbons matching 17_valen_memorial_chime.png
	var stone := make_stone_mat("chime_stone", Color(0.80, 0.72, 0.58), 0.45)
	var iron := make_metal_mat("iron_dark", Color(0.22, 0.23, 0.25))
	var bronze := make_metal_mat("patina_bronze", Color(0.46, 0.60, 0.52), 0.42)
	var ribbon := make_flat_mat("chime_ribbon", Color(0.78, 0.62, 0.30), 0.92, 0.02, true)

	# Stacked stone cairn base + carved stele pillar
	parent.add_child(cyl_mesh(0.95, 1.35, 0.65, Vector3(0, 0.48, 0), stone, Vector3.ZERO, 9))
	parent.add_child(box_mesh(Vector3(0.68, 2.85, 0.54), Vector3(0, 1.85, 0), stone))
	# Iron collar & horizontal cross-arm
	parent.add_child(box_mesh(Vector3(0.82, 0.34, 0.66), Vector3(0, 2.68, 0), iron))
	parent.add_child(box_mesh(Vector3(2.55, 0.16, 0.16), Vector3(0, 2.68, 0), iron))
	# 4 Hanging bronze wind-chime clusters + fluttering ochre cloth ribbons!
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
	var iron := make_metal_mat("iron_dark", Color(0.22, 0.23, 0.25))
	var timber := make_flat_mat("timber_warm", Color(0.32, 0.22, 0.14), 0.88)
	root.add_child(box_mesh(Vector3(1.6, 0.14, 0.85), Vector3(0, 0.07, 0), timber))
	root.add_child(cyl_mesh(0.24, 0.28, 0.78, Vector3(-0.42, 0.48, 0), iron, Vector3.ZERO, 12))
	root.add_child(cyl_mesh(0.26, 0.34, 1.05, Vector3(0.36, 0.62, 0), timber, Vector3.ZERO, 12))
	root.add_child(box_mesh(Vector3(1.15, 0.08, 0.08), Vector3(0.36, 1.02, 0), timber))
	root.add_child(box_mesh(Vector3(0.08, 0.08, 1.15), Vector3(0.36, 1.02, 0), timber))


func _build_sculpted_oil_crate(parent: Node3D, pos: Vector3, rot_y_deg: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = rot_y_deg
	parent.add_child(root)
	var timber := make_flat_mat("timber_warm", Color(0.36, 0.24, 0.14), 0.88)
	var amber := make_flat_mat("amber_glass", Color(0.68, 0.34, 0.08), 0.22, 0.1, false, Color(0.55, 0.26, 0.04), 0.5)
	var brass := make_metal_mat("brass", Color(0.72, 0.58, 0.28), 0.36)
	root.add_child(box_mesh(Vector3(0.78, 0.48, 0.52), Vector3(0, 0.24, 0), timber))
	for fx in [-0.22, 0.0, 0.22]:
		root.add_child(cyl_mesh(0.07, 0.10, 0.36, Vector3(fx, 0.52, 0.0), amber, Vector3.ZERO, 8))
	root.add_child(cyl_mesh(0.11, 0.13, 0.38, Vector3(0.56, 0.19, 0.12), brass, Vector3.ZERO, 8))
