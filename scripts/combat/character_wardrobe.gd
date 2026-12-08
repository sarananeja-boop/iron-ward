class_name CharacterWardrobe
extends RefCounted

## Builds layered dark-frontier armor, Bloodborne travel coats, fractured bone helms,
## tattered clan banners, and sculpted multi-part forged-alloy blades directly on
## Skeleton3D BoneAttachment3D nodes using real 2K Poly Haven PBR metal/stone maps.

const TEX_METAL_DIFF := "res://assets/textures/metal_plate_02_diffuse.jpg"
const TEX_METAL_NOR := "res://assets/textures/metal_plate_02_nor_gl.jpg"
const TEX_METAL_ROUGH := "res://assets/textures/metal_plate_02_rough.jpg"
const TEX_STONE_NOR := "res://assets/textures/medieval_blocks_05_nor_gl.jpg"


static func _make_pbr_metal(tint: Color, metallic: float = 0.84, roughness: float = 0.42, uv_scale: float = 2.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = metallic
	mat.roughness = roughness
	if ResourceLoader.exists(TEX_METAL_DIFF):
		mat.albedo_texture = load(TEX_METAL_DIFF)
	if ResourceLoader.exists(TEX_METAL_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_METAL_NOR)
		mat.normal_scale = 1.15
	if ResourceLoader.exists(TEX_METAL_ROUGH):
		mat.roughness_texture = load(TEX_METAL_ROUGH)
	mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	mat.uv1_triplanar = true
	return mat


static func _make_cloth(col: Color, roughness: float = 0.92) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = roughness
	mat.metallic = 0.04
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if ResourceLoader.exists(TEX_STONE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_STONE_NOR)
		mat.normal_scale = 0.25
		mat.uv1_scale = Vector3(5.0, 5.0, 5.0)
		mat.uv1_triplanar = true
	return mat


static func _make_bone_plate() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.68, 0.63, 0.54)
	mat.roughness = 0.72
	mat.metallic = 0.08
	if ResourceLoader.exists(TEX_STONE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_STONE_NOR)
		mat.normal_scale = 1.3
		mat.uv1_scale = Vector3(3.0, 3.0, 3.0)
		mat.uv1_triplanar = true
	return mat


static func _box(size: Vector3, pos: Vector3, rot_deg: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi


static func _cyl(top_r: float, bot_r: float, h: float, pos: Vector3, rot_deg: Vector3, mat: Material, segs: int = 12) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = h
	m.radial_segments = segs
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi


static func _prism(size: Vector3, pos: Vector3, rot_deg: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := PrismMesh.new()
	m.size = size
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi


static func dress_protagonist(rig: HumanoidRigController) -> void:
	## Dresses the real sculpted human male rig to match 01_protagonist_post_fall_apose.png:
	## Bloodborne charcoal coat, high upturned collar, asymmetric shoulder mantle,
	## indigo-and-ochre clan under-tunic, leather harness + steel injectors, iron pauldron,
	## iron forearm bracer, split coat tails, and knee-high laced leather boots.
	var coat_mat := _make_cloth(Color(0.11, 0.115, 0.125), 0.92)
	var mantle_mat := _make_cloth(Color(0.18, 0.18, 0.175), 0.95)
	var indigo_mat := _make_cloth(Color(0.12, 0.19, 0.30), 0.88)
	var ochre_mat := _make_cloth(Color(0.56, 0.42, 0.20), 0.86)
	var leather_mat := _make_cloth(Color(0.22, 0.14, 0.10), 0.72)
	var iron_mat := _make_pbr_metal(Color(0.42, 0.43, 0.45), 0.85, 0.42)
	var canister_mat := _make_pbr_metal(Color(0.55, 0.56, 0.58), 0.90, 0.32)

	# Keep real human head/face/eyes & add subtle tousled dark hunter hair silhouette matching 01_protagonist_post_fall_apose.png
	rig.set_skin_body_tunic_tint(Color(0.74, 0.62, 0.54))
	var hair_mat := _make_cloth(Color(0.08, 0.065, 0.055), 0.85)
	var hair := Node3D.new()
	hair.name = "HunterHair"
	hair.add_child(_cyl(0.105, 0.115, 0.12, Vector3(0.0, 0.145, -0.015), Vector3(-8, 0, 0), hair_mat))
	hair.add_child(_box(Vector3(0.19, 0.08, 0.18), Vector3(0.0, 0.18, -0.01), Vector3(-6, 0, 0), hair_mat))
	hair.add_child(_box(Vector3(0.18, 0.10, 0.06), Vector3(0.0, 0.10, -0.095), Vector3(12, 0, 0), hair_mat))
	rig.attach_to_bone("Head", hair)

	# TORSO (spine_03): Indigo clan tunic + tailored Bloodborne charcoal coat + high upturned collar + harness + injectors + asymmetric left mantle
	var torso := Node3D.new()
	torso.name = "ProtagTorsoGear"
	# Clan indigo inner vest
	torso.add_child(_cyl(0.185, 0.17, 0.42, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, indigo_mat))
	# Ochre trim diagonal collar V
	torso.add_child(_box(Vector3(0.035, 0.26, 0.03), Vector3(-0.055, 0.11, 0.145), Vector3(0, 0, -24), ochre_mat))
	torso.add_child(_box(Vector3(0.035, 0.26, 0.03), Vector3(0.055, 0.11, 0.145), Vector3(0, 0, 24), ochre_mat))
	# Tailored charcoal coat shoulders & tapered back panel
	torso.add_child(_box(Vector3(0.42, 0.11, 0.24), Vector3(0.0, 0.15, -0.01), Vector3.ZERO, coat_mat))
	torso.add_child(_box(Vector3(0.12, 0.44, 0.21), Vector3(-0.13, -0.01, -0.01), Vector3.ZERO, coat_mat))
	torso.add_child(_box(Vector3(0.12, 0.44, 0.21), Vector3(0.13, -0.01, -0.01), Vector3.ZERO, coat_mat))
	torso.add_child(_box(Vector3(0.32, 0.46, 0.08), Vector3(0.0, -0.02, -0.105), Vector3(4, 0, 0), coat_mat))
	# Bloodborne high upturned collar wrapping neck
	torso.add_child(_cyl(0.135, 0.13, 0.12, Vector3(0.0, 0.24, -0.025), Vector3(10, 0, 0), coat_mat))
	# Asymmetric weathered layered capelet/mantle draped smoothly over left shoulder
	torso.add_child(_box(Vector3(0.24, 0.28, 0.24), Vector3(0.12, 0.10, -0.02), Vector3(8, 0, -16), mantle_mat))
	torso.add_child(_cyl(0.04, 0.04, 0.02, Vector3(0.11, 0.16, 0.125), Vector3(90, 0, 0), iron_mat))
	# Cross-chest leather harness + 2 matte steel field injector canisters
	torso.add_child(_box(Vector3(0.055, 0.46, 0.028), Vector3(0.0, 0.04, 0.148), Vector3(0, 0, 36), leather_mat))
	torso.add_child(_box(Vector3(0.055, 0.44, 0.028), Vector3(0.0, 0.04, 0.143), Vector3(0, 0, -34), leather_mat))
	torso.add_child(_cyl(0.022, 0.022, 0.10, Vector3(-0.04, 0.08, 0.168), Vector3(0, 0, 34), canister_mat))
	torso.add_child(_cyl(0.022, 0.022, 0.10, Vector3(0.01, 0.05, 0.168), Vector3(0, 0, 34), canister_mat))
	rig.attach_to_bone("spine_03", torso)

	# RIGHT SHOULDER PAULDRON + COAT SLEEVE (upperarm_r) & WRAPPED FOREARM (lowerarm_r)
	var r_pauldron := Node3D.new()
	r_pauldron.name = "IronPauldronR"
	r_pauldron.add_child(_cyl(0.082, 0.072, 0.27, Vector3(0.0, 0.12, 0.0), Vector3.ZERO, coat_mat))
	r_pauldron.add_child(_cyl(0.105, 0.13, 0.18, Vector3(0.0, 0.04, 0.0), Vector3(0, 0, 12), iron_mat))
	r_pauldron.add_child(_box(Vector3(0.15, 0.035, 0.15), Vector3(0.0, -0.04, 0.0), Vector3.ZERO, leather_mat))
	rig.attach_to_bone("upperarm_r", r_pauldron)

	var r_wrap := Node3D.new()
	r_wrap.add_child(_cyl(0.064, 0.056, 0.14, Vector3(0.0, 0.06, 0.0), Vector3.ZERO, mantle_mat))
	rig.attach_to_bone("lowerarm_r", r_wrap)

	# SLEEVES & IRON BRACER (lowerarm_l / upperarm_l / lowerarm_r)
	var l_bracer := Node3D.new()
	l_bracer.add_child(_cyl(0.068, 0.058, 0.22, Vector3(0.0, 0.12, 0.0), Vector3.ZERO, iron_mat))
	l_bracer.add_child(_cyl(0.072, 0.072, 0.03, Vector3(0.0, 0.06, 0.0), Vector3.ZERO, leather_mat))
	rig.attach_to_bone("lowerarm_l", l_bracer)

	var l_sleeve := Node3D.new()
	l_sleeve.add_child(_cyl(0.085, 0.075, 0.28, Vector3(0.0, 0.12, 0.0), Vector3.ZERO, coat_mat))
	rig.attach_to_bone("upperarm_l", l_sleeve)

	# WAIST SASH, BELT, SCABBARD & SPLIT COAT TAILS (pelvis)
	var waist := Node3D.new()
	waist.name = "ProtagWaistCoat"
	waist.add_child(_cyl(0.195, 0.195, 0.14, Vector3(0.0, 0.04, 0.0), Vector3.ZERO, ochre_mat))
	waist.add_child(_cyl(0.205, 0.205, 0.06, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, leather_mat))
	waist.add_child(_box(Vector3(0.06, 0.07, 0.04), Vector3(0.0, 0.02, 0.20), Vector3.ZERO, iron_mat))
	# Back & side split Bloodborne coat tails
	waist.add_child(_box(Vector3(0.36, 0.68, 0.04), Vector3(0.0, -0.34, -0.17), Vector3(8, 0, 0), coat_mat))
	waist.add_child(_box(Vector3(0.05, 0.64, 0.26), Vector3(-0.20, -0.32, -0.02), Vector3(0, 0, -7), coat_mat))
	waist.add_child(_box(Vector3(0.05, 0.64, 0.26), Vector3(0.20, -0.32, -0.02), Vector3(0, 0, 7), coat_mat))
	# Hip scabbard on left
	waist.add_child(_box(Vector3(0.05, 0.62, 0.08), Vector3(0.22, -0.22, -0.05), Vector3(-28, 0, 12), leather_mat))
	rig.attach_to_bone("pelvis", waist)

	# TROUSERS & LACED BOOTS (thigh_l/r + calf_l/r)
	for side_bone: String in ["thigh_l", "thigh_r"]:
		var leg := Node3D.new()
		leg.add_child(_cyl(0.105, 0.088, 0.42, Vector3(0.0, 0.20, 0.0), Vector3.ZERO, mantle_mat))
		rig.attach_to_bone(side_bone, leg)

	for boot_bone: String in ["calf_l", "calf_r"]:
		var boot := Node3D.new()
		boot.add_child(_cyl(0.082, 0.068, 0.40, Vector3(0.0, 0.20, 0.0), Vector3.ZERO, leather_mat))
		boot.add_child(_cyl(0.086, 0.086, 0.04, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, iron_mat))
		rig.attach_to_bone(boot_bone, boot)


static func dress_warlord_boss(rig: HumanoidRigController) -> void:
	## Dresses the 1.62x Warlord Boss to match 02_rival_warlord_boss.png:
	## Fractured ancient fossilized bone war-helm with cranial ridges & hollow dark visor,
	## cracked bone rib-cuirass riveted over matte black obsidian-steel plate,
	## massive layered pauldrons, tattered dark-indigo war banners, and bone-and-obsidian greaves.
	var obsidian_mat := _make_pbr_metal(Color(0.11, 0.115, 0.13), 0.78, 0.44)
	var bone_mat := _make_bone_plate()
	var banner_mat := _make_cloth(Color(0.11, 0.16, 0.25), 0.93)
	var banner_trim := _make_cloth(Color(0.48, 0.39, 0.23), 0.90)
	var leather_mat := _make_cloth(Color(0.16, 0.11, 0.09), 0.78)
	var visor_void := StandardMaterial3D.new()
	visor_void.albedo_color = Color(0.01, 0.01, 0.015)
	visor_void.roughness = 1.0

	rig.set_body_material(obsidian_mat)

	# FRACTURED ANCIENT BONE WAR-HELM (Head)
	var helm := Node3D.new()
	helm.name = "WarlordBoneHelm"
	# Obsidian inner skull cap
	helm.add_child(_cyl(0.13, 0.145, 0.24, Vector3(0.0, 0.11, 0.0), Vector3.ZERO, obsidian_mat))
	# Fractured bone faceplate + jaw ridge + nasal bridge
	helm.add_child(_box(Vector3(0.19, 0.21, 0.09), Vector3(0.0, 0.10, 0.10), Vector3(8, 0, 0), bone_mat))
	helm.add_child(_prism(Vector3(0.18, 0.15, 0.12), Vector3(0.0, 0.23, 0.05), Vector3(12, 0, 0), bone_mat))
	# Hollow shadowed visor recess (zero glowing eyes!)
	helm.add_child(_box(Vector3(0.15, 0.042, 0.03), Vector3(0.0, 0.12, 0.145), Vector3.ZERO, visor_void))
	# Jagged bone brow/cranial horns sweeping back
	helm.add_child(_prism(Vector3(0.07, 0.22, 0.07), Vector3(-0.11, 0.21, 0.01), Vector3(-28, 0, 38), bone_mat))
	helm.add_child(_prism(Vector3(0.07, 0.22, 0.07), Vector3(0.11, 0.21, 0.01), Vector3(-28, 0, -38), bone_mat))
	helm.add_child(_prism(Vector3(0.06, 0.16, 0.08), Vector3(0.0, 0.27, -0.02), Vector3(-20, 0, 0), bone_mat))
	rig.attach_to_bone("Head", helm)

	# BONE-AND-OBSIDIAN CUIRASS + MASSIVE PAULDRONS + TATTERED INDIGO BANNERS (spine_03)
	var cuirass := Node3D.new()
	cuirass.name = "WarlordCuirass"
	cuirass.add_child(_box(Vector3(0.46, 0.44, 0.30), Vector3(0.0, 0.04, 0.0), Vector3.ZERO, obsidian_mat))
	# Cracked bone chest relief plate
	cuirass.add_child(_box(Vector3(0.32, 0.24, 0.07), Vector3(0.0, 0.08, 0.15), Vector3.ZERO, bone_mat))
	cuirass.add_child(_box(Vector3(0.18, 0.12, 0.09), Vector3(0.0, 0.11, 0.16), Vector3.ZERO, bone_mat))
	# Heavy bone-gorget collar
	cuirass.add_child(_cyl(0.19, 0.22, 0.10, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, bone_mat))
	# Tattered dark-indigo war cloak & shoulder banners draping down his back
	cuirass.add_child(_box(Vector3(0.54, 1.05, 0.035), Vector3(0.0, -0.34, -0.19), Vector3(12, 0, 0), banner_mat))
	cuirass.add_child(_box(Vector3(0.18, 0.92, 0.035), Vector3(-0.28, -0.28, -0.15), Vector3(10, 0, -10), banner_mat))
	cuirass.add_child(_box(Vector3(0.18, 0.92, 0.035), Vector3(0.28, -0.28, -0.15), Vector3(10, 0, 10), banner_mat))
	cuirass.add_child(_box(Vector3(0.05, 0.85, 0.04), Vector3(0.0, -0.32, -0.195), Vector3(12, 0, 0), banner_trim))
	rig.attach_to_bone("spine_03", cuirass)

	# MASSIVE LAYERED PAULDRONS (upperarm_l / upperarm_r)
	for side in [-1.0, 1.0]:
		var bname := "upperarm_l" if side > 0 else "upperarm_r"
		var p := Node3D.new()
		p.add_child(_cyl(0.15, 0.18, 0.24, Vector3(0.0, 0.05, 0.0), Vector3(0, 0, -14 * side), obsidian_mat))
		p.add_child(_box(Vector3(0.22, 0.08, 0.22), Vector3(0.0, 0.11, 0.0), Vector3(0, 0, -18 * side), bone_mat))
		rig.attach_to_bone(bname, p)

	# HEAVY GAUNTLETS (lowerarm_l / lowerarm_r)
	for arm_b: String in ["lowerarm_l", "lowerarm_r"]:
		var g := Node3D.new()
		g.add_child(_cyl(0.085, 0.075, 0.26, Vector3(0.0, 0.13, 0.0), Vector3.ZERO, obsidian_mat))
		g.add_child(_box(Vector3(0.06, 0.18, 0.09), Vector3(0.0, 0.13, 0.05), Vector3.ZERO, bone_mat))
		rig.attach_to_bone(arm_b, g)

	# WAR BELT & TATTERED BATTLE TABARD (pelvis)
	var belt := Node3D.new()
	belt.add_child(_cyl(0.23, 0.23, 0.11, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, leather_mat))
	belt.add_child(_box(Vector3(0.10, 0.10, 0.06), Vector3(0.0, 0.03, 0.22), Vector3.ZERO, bone_mat))
	# Tattered front & side indigo war-tabards
	belt.add_child(_box(Vector3(0.24, 0.68, 0.035), Vector3(0.0, -0.35, 0.19), Vector3(-6, 0, 0), banner_mat))
	belt.add_child(_box(Vector3(0.04, 0.64, 0.04), Vector3(0.0, -0.35, 0.195), Vector3(-6, 0, 0), banner_trim))
	belt.add_child(_box(Vector3(0.04, 0.62, 0.28), Vector3(-0.24, -0.32, 0.0), Vector3(0, 0, -8), banner_mat))
	belt.add_child(_box(Vector3(0.04, 0.62, 0.28), Vector3(0.24, -0.32, 0.0), Vector3(0, 0, 8), banner_mat))
	rig.attach_to_bone("pelvis", belt)

	# BONE & OBSIDIAN SHIN GREAVES (calf_l / calf_r)
	for leg_b: String in ["calf_l", "calf_r"]:
		var gr := Node3D.new()
		gr.add_child(_cyl(0.105, 0.088, 0.42, Vector3(0.0, 0.20, 0.0), Vector3.ZERO, obsidian_mat))
		gr.add_child(_prism(Vector3(0.12, 0.14, 0.08), Vector3(0.0, 0.04, 0.09), Vector3(15, 0, 0), bone_mat))
		gr.add_child(_box(Vector3(0.09, 0.28, 0.05), Vector3(0.0, 0.22, 0.08), Vector3.ZERO, bone_mat))
		rig.attach_to_bone(leg_b, gr)


static func build_sculpted_sword(parent: Node3D, is_greatsword: bool) -> MeshInstance3D:
	## Builds a sleek, grounded, multi-part forged-alloy blade with real 2K Poly Haven PBR metal maps.
	## Oriented for right-hand grip (`local_rot = Vector3(90, 0, 0)`):
	##   +Y = blade tip (out thumb/index), -Z/+Z = razor cutting edges (out knuckles), X = thin blade spine.
	##   Grip is centered at y = 0.0 right inside the palm.
	## Note: Warlord rig is scaled 1.62x, so greatsword local dimensions are calibrated for 1.62x world scale!
	var length := 1.36 if is_greatsword else 1.06
	var width := 0.092 if is_greatsword else 0.056
	var thick := 0.023 if is_greatsword else 0.017

	var blade_mat := _make_pbr_metal(
		Color(0.28, 0.29, 0.32) if is_greatsword else Color(0.62, 0.65, 0.70),
		0.90,
		0.34 if is_greatsword else 0.24,
		2.8
	)
	var guard_mat := _make_bone_plate() if is_greatsword else _make_pbr_metal(Color(0.20, 0.20, 0.21), 0.86, 0.42, 3.0)
	var grip_mat := _make_cloth(Color(0.14, 0.09, 0.07), 0.90)
	var fuller_mat := _make_pbr_metal(Color(0.12, 0.13, 0.15), 0.82, 0.50, 3.0)

	# Build sleek tapered diamond-section blade via SurfaceTool (cutting edges on +-Z, flat bevels on +-X)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y0 := 0.09 if is_greatsword else 0.075
	var y_mid := y0 + length * 0.48
	var y_tip_base := y0 + length * 0.84
	var y_tip := y0 + length

	var hw0 := width * 0.50
	var hw_m := width * 0.44
	var hw1 := width * 0.34
	var ht0 := thick * 0.50
	var ht_m := thick * 0.42
	var ht1 := thick * 0.30

	var ring0 := [Vector3(0.0, y0, -hw0), Vector3(ht0, y0, 0.0), Vector3(0.0, y0, hw0), Vector3(-ht0, y0, 0.0)]
	var ring1 := [Vector3(0.0, y_mid, -hw_m), Vector3(ht_m, y_mid, 0.0), Vector3(0.0, y_mid, hw_m), Vector3(-ht_m, y_mid, 0.0)]
	var ring2 := [Vector3(0.0, y_tip_base, -hw1), Vector3(ht1, y_tip_base, 0.0), Vector3(0.0, y_tip_base, hw1), Vector3(-ht1, y_tip_base, 0.0)]
	var tip := Vector3(0.0, y_tip, 0.0)

	for pair in [[ring0, ring1], [ring1, ring2]]:
		var r_a: Array = pair[0]
		var r_b: Array = pair[1]
		for i in range(4):
			var j := (i + 1) % 4
			st.add_vertex(r_a[i]); st.add_vertex(r_a[j]); st.add_vertex(r_b[j])
			st.add_vertex(r_a[i]); st.add_vertex(r_b[j]); st.add_vertex(r_b[i])

	for i in range(4):
		var j := (i + 1) % 4
		st.add_vertex(ring2[i]); st.add_vertex(ring2[j]); st.add_vertex(tip)

	st.generate_normals()
	var blade_mi := MeshInstance3D.new()
	blade_mi.name = "SculptedBlade"
	blade_mi.mesh = st.commit()
	blade_mi.material_override = blade_mat
	parent.add_child(blade_mi)

	# Sleek central forged fuller ridge
	parent.add_child(_box(Vector3(thick * 0.85, length * 0.56, width * 0.24), Vector3(0.0, y0 + length * 0.30, 0.0), Vector3.ZERO, fuller_mat))

	# Sleek tapered crossguard (along Z cutting-edge plane, angled subtly forward toward tip)
	var gw := 0.27 if is_greatsword else 0.19
	var gh := 0.032 if is_greatsword else 0.022
	var gt := 0.036 if is_greatsword else 0.024
	parent.add_child(_box(Vector3(gt, gh, gw * 0.55), Vector3(0.0, y0, 0.0), Vector3.ZERO, guard_mat))
	parent.add_child(_box(Vector3(gt * 0.82, gh * 0.85, gw * 0.34), Vector3(0.0, y0 + 0.012, -gw * 0.36), Vector3(-16, 0, 0), guard_mat))
	parent.add_child(_box(Vector3(gt * 0.82, gh * 0.85, gw * 0.34), Vector3(0.0, y0 + 0.012, gw * 0.36), Vector3(16, 0, 0), guard_mat))

	# Wrapped leather grip centered cleanly in palm (y = 0.0) & tapered weighted pommel
	var grip_h := 0.30 if is_greatsword else 0.21
	var grip_r := 0.020 if is_greatsword else 0.015
	parent.add_child(_cyl(grip_r, grip_r * 1.12, grip_h, Vector3(0.0, y0 - grip_h * 0.5, 0.0), Vector3.ZERO, grip_mat, 10))
	parent.add_child(_cyl(grip_r * 1.65, grip_r * 1.15, 0.045, Vector3(0.0, y0 - grip_h - 0.02, 0.0), Vector3.ZERO, guard_mat, 8))

	return blade_mi


static func build_weapon_mesh(parent: Node3D, style: int) -> MeshInstance3D:
	## Immediately removes and frees ALL previous weapon visual children (preventing Godot
	## same-frame queue_free name collisions that cause overlapping weapons) without touching Hitbox3D.
	for child in parent.get_children():
		if not (child is Area3D) and not (child is CollisionShape3D):
			parent.remove_child(child)
			child.queue_free()

	var grp := Node3D.new()
	grp.name = "WeaponVisualGroup"
	parent.add_child(grp)

	if style == WeaponData.WeaponStyle.LONGSWORD:
		return build_sculpted_sword(grp, false)

	var metal_mat := _make_pbr_metal(Color(0.46, 0.48, 0.52), 0.90, 0.32, 2.8)
	var dark_iron := _make_pbr_metal(Color(0.20, 0.21, 0.23), 0.86, 0.44, 3.0)
	var bolt_mat := _make_pbr_metal(Color(0.32, 0.30, 0.28), 0.88, 0.38, 4.0)
	var grip_mat := _make_cloth(Color(0.16, 0.11, 0.08), 0.88)
	var wood_mat := _make_cloth(Color(0.20, 0.14, 0.10), 0.82)

	if style == WeaponData.WeaponStyle.CLEAVER:
		# MARROW-CLEAVER: Heavy notched executioner slab with angled tip & riveted spine bar
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var y0 := 0.12
		var y_top_front := 1.04
		var y_top_back := 1.18
		var z_edge := 0.125
		var z_spine := -0.075
		var ht := 0.015
		# Wedge cross-section: sharp cutting edge at +Z, thick spine at -Z
		var b_ring := [
			Vector3(0.0, y0, z_edge),
			Vector3(ht, y0, z_spine),
			Vector3(-ht, y0, z_spine),
		]
		var t_ring := [
			Vector3(0.0, y_top_front, z_edge * 0.92),
			Vector3(ht * 0.9, y_top_back, z_spine),
			Vector3(-ht * 0.9, y_top_back, z_spine),
		]
		for i in range(3):
			var j := (i + 1) % 3
			st.add_vertex(b_ring[i]); st.add_vertex(b_ring[j]); st.add_vertex(t_ring[j])
			st.add_vertex(b_ring[i]); st.add_vertex(t_ring[j]); st.add_vertex(t_ring[i])
		# Top bevel cap
		st.add_vertex(t_ring[0]); st.add_vertex(t_ring[1]); st.add_vertex(t_ring[2])
		st.generate_normals()

		var blade_mi := MeshInstance3D.new()
		blade_mi.name = "MarrowCleaverBlade"
		blade_mi.mesh = st.commit()
		blade_mi.material_override = metal_mat
		grp.add_child(blade_mi)

		# Heavy riveted reinforcement spine bar along -Z back
		grp.add_child(_box(Vector3(0.036, 0.92, 0.055), Vector3(0.0, y0 + 0.46, z_spine + 0.015), Vector3.ZERO, dark_iron))
		for bi in range(6):
			var by := y0 + 0.08 + float(bi) * 0.155
			grp.add_child(_cyl(0.014, 0.014, 0.048, Vector3(0.0, by, z_spine + 0.018), Vector3(0, 0, 90), bolt_mat, 6))

		# Bolted square block crossguard + thick wrapped grip + heavy block pommel
		grp.add_child(_box(Vector3(0.044, 0.052, 0.24), Vector3(0.0, y0, 0.02), Vector3.ZERO, dark_iron))
		grp.add_child(_cyl(0.022, 0.024, 0.28, Vector3(0.0, -0.02, 0.0), Vector3.ZERO, grip_mat, 10))
		grp.add_child(_box(Vector3(0.042, 0.055, 0.052), Vector3(0.0, -0.18, 0.0), Vector3.ZERO, dark_iron))
		return blade_mi

	# VEIN-PIKE: Long riveted boarding war-pike with twin asymmetrical hooked cross-lugs
	var shaft_len := 1.48
	grp.add_child(_cyl(0.017, 0.019, shaft_len, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, wood_mat, 10))
	# Riveted iron shaft bands & iron butt-cap
	for ring_y in [-0.36, 0.18, 0.62, 1.06]:
		grp.add_child(_cyl(0.023, 0.023, 0.055, Vector3(0.0, ring_y, 0.0), Vector3.ZERO, dark_iron, 10))
	grp.add_child(_box(Vector3(0.036, 0.34, 0.024), Vector3(0.0, 0.94, 0.0), Vector3.ZERO, dark_iron))

	# Twin asymmetrical hooked cross-lugs at spearhead socket (y = 1.12)
	grp.add_child(_prism(Vector3(0.022, 0.16, 0.055), Vector3(0.0, 1.13, 0.085), Vector3(72, 0, 0), dark_iron))
	grp.add_child(_box(Vector3(0.022, 0.035, 0.13), Vector3(0.0, 1.14, -0.065), Vector3(12, 0, 0), dark_iron))

	# Tapered diamond boarding spearhead (y = 1.12 .. 1.74)
	var pst := SurfaceTool.new()
	pst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var py0 := 1.12
	var py_w := 1.28
	var py_tip := 1.74
	var pr0 := [Vector3(0, py0, -0.032), Vector3(0.015, py0, 0), Vector3(0, py0, 0.032), Vector3(-0.015, py0, 0)]
	var pr1 := [Vector3(0, py_w, -0.072), Vector3(0.018, py_w, 0), Vector3(0, py_w, 0.072), Vector3(-0.018, py_w, 0)]
	var ptip := Vector3(0, py_tip, 0)
	for i in range(4):
		var j := (i + 1) % 4
		pst.add_vertex(pr0[i]); pst.add_vertex(pr0[j]); pst.add_vertex(pr1[j])
		pst.add_vertex(pr0[i]); pst.add_vertex(pr1[j]); pst.add_vertex(pr1[i])
		pst.add_vertex(pr1[i]); pst.add_vertex(pr1[j]); pst.add_vertex(ptip)
	pst.generate_normals()

	var pike_mi := MeshInstance3D.new()
	pike_mi.name = "VeinPikeHead"
	pike_mi.mesh = pst.commit()
	pike_mi.material_override = metal_mat
	grp.add_child(pike_mi)
	return pike_mi
