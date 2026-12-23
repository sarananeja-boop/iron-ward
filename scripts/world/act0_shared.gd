class_name Act0Shared
extends RefCounted

## Shared Act 0 Prologue constants, zone gate builders, MonumentLoreOverlay,
## spawn alignment, HUD tracker sync, and time-of-day presets used across:
##   1. Iron Ward Courtyard (act0_courtyard.tscn)
##   2. District 1 — Poor Quarter Market (d1_poor_quarter_showcase.tscn)
##   3. District 2 — Viaduct Overlook (d2_viaduct_showcase.tscn)

const SCENE_COURTYARD := "res://scenes/homeworld/act0_courtyard.tscn"
const SCENE_D1_MARKET := "res://scenes/homeworld/d1_poor_quarter_showcase.tscn"
const SCENE_D2_VIADUCT := "res://scenes/homeworld/d2_viaduct_showcase.tscn"

# Shared Act 0 SFX
const SFX_CHIME_RING := "res://assets/audio/weapons/light_steel_deflect_01.wav"
const SFX_SMITHY_CLANG := "res://assets/audio/combat/blade_clash_ring.wav"

# Shared Act 0 Voiced Dialogue Lines (preserved 100% intact)
const VO_HARL_PROLOGUE_01 := "res://assets/audio/dialogue/harl_prologue_01_oil.wav"
const VO_HARL_PROLOGUE_02 := "res://assets/audio/dialogue/harl_prologue_02_chime.wav"
const VO_HARL_LENS := "res://assets/audio/dialogue/harl_act0_lens.wav"
const VO_HARL_IDLE := "res://assets/audio/dialogue/harl_act0_idle.wav"

const VO_KAEL_PROLOGUE_01 := "res://assets/audio/dialogue/kael_prologue_01_chime.wav"
const VO_KAEL_SERA_REPLY := "res://assets/audio/dialogue/kael_act0_sera_reply.wav"
const VO_KAEL_SUNSET_VOW := "res://assets/audio/dialogue/kael_act0_sunset_vow.wav"
const VO_KAEL_SUNSET_TOMORROW := "res://assets/audio/dialogue/kael_act0_sunset_tomorrow.wav"

const VO_MAREN_CIDER := "res://assets/audio/dialogue/maren_act0_cider.wav"
const VO_MAREN_IDLE := "res://assets/audio/dialogue/maren_act0_idle.wav"

const VO_TOVIN_HONE := "res://assets/audio/dialogue/tovin_act0_hone.wav"
const VO_TOVIN_IDLE := "res://assets/audio/dialogue/tovin_act0_idle.wav"

const VO_SERA_PROLOGUE_01 := "res://assets/audio/dialogue/sera_prologue_01_errands.wav"
const VO_SERA_PROLOGUE_02 := "res://assets/audio/dialogue/sera_prologue_02_stance.wav"
const VO_SERA_PROLOGUE_03 := "res://assets/audio/dialogue/sera_prologue_03_sunset.wav"
const VO_SERA_SIDEQUEST_ASK := "res://assets/audio/dialogue/sera_act0_sidequest_ask.wav"
const VO_SERA_ITEMS_READY := "res://assets/audio/dialogue/sera_act0_items_ready.wav"
const VO_SERA_IDLE_HINT := "res://assets/audio/dialogue/sera_act0_idle_hint.wav"
const VO_SERA_SUNSET_GIFTS := "res://assets/audio/dialogue/sera_act0_sunset_gifts.wav"
const VO_SERA_SUNSET_SIT := "res://assets/audio/dialogue/sera_act0_sunset_sit.wav"
const VO_SERA_SUNSET_SPIRES := "res://assets/audio/dialogue/sera_act0_sunset_spires.wav"
const VO_SERA_SUNSET_PROMISE := "res://assets/audio/dialogue/sera_act0_sunset_promise.wav"


static func spawn_player_at_marker(player: Node, marker: Marker3D, nm: Node, pitch_deg: float = 4.0) -> void:
	if player == null or marker == null:
		return
	var p3d := player as CharacterBody3D
	if p3d != null:
		p3d.global_position = marker.global_position
		p3d.velocity = Vector3.ZERO
	var visuals := player.get_node_or_null("Visuals") as Node3D
	if visuals != null:
		visuals.rotation.y = marker.global_rotation.y
	if nm != null:
		if player.get("vane_stance_unlocked") != null:
			player.set("vane_stance_unlocked", nm.has_flag(&"flag_vane_stance_learned"))
		if player.has_method("set_weapon_sheathed"):
			player.call("set_weapon_sheathed", bool(nm.act0_weapon_sheathed), false)
		nm.act0_next_spawn_id = "default"
	elif player.has_method("set_weapon_sheathed"):
		player.call("set_weapon_sheathed", true, false)

	# player.gd sets CameraPivot.top_level = true in _ready(), so update its global transform explicitly!
	var pivot := player.get_node_or_null("CameraPivot") as Node3D
	if pivot != null and p3d != null:
		pivot.global_position = p3d.global_position + Vector3(0.0, 1.72, 0.0)
		pivot.rotation = Vector3(deg_to_rad(pitch_deg), marker.global_rotation.y, 0.0)


static func create_zone_gate(
	parent: Node3D,
	gate_name: String,
	pos: Vector3,
	prompt_text: String,
	radius: float,
	on_enter: Callable,
	on_exit: Callable
) -> Dictionary:
	var holder := Node3D.new()
	holder.name = gate_name
	holder.position = pos
	parent.add_child(holder)

	# Subtle warm golden sandstone threshold ring on the floor so zone transitions are clearly readable
	var ring_mi := MeshInstance3D.new()
	ring_mi.name = "GateThresholdRing"
	var torus := TorusMesh.new()
	torus.inner_radius = 1.05
	torus.outer_radius = 1.22
	torus.rings = 32
	ring_mi.mesh = torus
	ring_mi.position = Vector3(0.0, 0.05, 0.0)
	ring_mi.scale = Vector3(1.0, 0.14, 1.0)
	ring_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.albedo_color = Color(0.96, 0.80, 0.44, 0.42)
	ring_mi.material_override = rmat
	holder.add_child(ring_mi)

	var lbl := Label3D.new()
	lbl.name = "GatePrompt"
	lbl.position = Vector3(0.0, 2.35, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 24
	lbl.outline_size = 7
	lbl.modulate = Color(0.98, 0.90, 0.68)
	lbl.text = prompt_text
	lbl.visible = false
	holder.add_child(lbl)

	var area := Area3D.new()
	area.name = "GateArea"
	area.collision_layer = 0
	area.collision_mask = 9
	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = radius
	col.shape = sp
	area.add_child(col)
	holder.add_child(area)

	area.body_entered.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			if on_enter.is_valid():
				on_enter.call()
	)
	area.body_exited.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			if on_exit.is_valid():
				on_exit.call()
	)
	return {"root": holder, "label": lbl, "area": area}


static func create_inspect_point(
	parent: Node3D,
	key: String,
	pos: Vector3,
	prompt_text: String,
	radius: float,
	label_y: float,
	on_enter: Callable,
	on_exit: Callable
) -> Label3D:
	var holder := Node3D.new()
	holder.name = "Inspect_" + key
	holder.position = pos
	parent.add_child(holder)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, label_y, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 23
	lbl.outline_size = 7
	lbl.modulate = Color(0.96, 0.90, 0.74)
	lbl.text = prompt_text
	lbl.visible = false
	holder.add_child(lbl)

	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 9
	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = radius
	col.shape = sp
	area.add_child(col)
	holder.add_child(area)

	area.body_entered.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			if on_enter.is_valid():
				on_enter.call()
	)
	area.body_exited.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			if on_exit.is_valid():
				on_exit.call()
	)
	return lbl


static func open_monument_lore_panel(host: Node, player: Node) -> CanvasLayer:
	var nm := host.get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.set_flag(&"flag_lore_aldric_statue", true)
	CombatVFX.play_sfx_2d(host, SFX_CHIME_RING, -7.5, 0.72, 0.78)
	if player != null and player.has_method("set_input_locked"):
		player.call("set_input_locked", true)

	var layer := CanvasLayer.new()
	layer.name = "MonumentLoreOverlay"
	layer.layer = 85
	host.add_child(layer)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.02, 0.03, 0.62)
	layer.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -390
	panel.offset_right = 390
	panel.offset_top = -185
	panel.offset_bottom = 185
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.055, 0.048, 0.94)
	sb.border_color = Color(0.76, 0.64, 0.38, 0.90)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 32
	sb.content_margin_right = 32
	sb.content_margin_top = 24
	sb.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var k := Label.new()
	k.text = "MONUMENT OF VALEN  ·  POOR QUARTER PLAZA"
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_theme_font_size_override("font_size", 12)
	k.add_theme_color_override("font_color", Color(0.84, 0.72, 0.44))
	vb.add_child(k)

	var t := Label.new()
	t.text = "ALDRIC OF THE FIRST KEEL — \"THE SKY-BREAKER\""
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 21)
	t.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84))
	vb.add_child(t)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0, 1)
	rule.color = Color(0.76, 0.64, 0.38, 0.50)
	vb.add_child(rule)

	var b := Label.new()
	b.text = (
		"\"Three centuries past, when Valen's canyon froze beneath Orun's shadow, Aldric forged the First Keel from raw Null-Iron and sailed alone beyond the ice rings.\n\n"
		+ "He returned dragging a single living crystal of the First Marrow—enough to raise the Upper Plateau, turn the canyon windmills, and found the Iron Ward so no sky-lord could chain the common folk.\n\n"
		+ "When Aldric weighed anchor a second time for the outer dead-star reefs, neither ship nor captain returned. Within a generation, the Upper Houses walled off the Citadel plateau, taxed every Marrow shard, and left Aldric's bronze statue down here with the lamp-oil cutters who still remember his oath.\""
	)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color(0.90, 0.86, 0.78))
	vb.add_child(b)

	var foot := Label.new()
	foot.text = "[E / Space / Esc] Close Inscription"
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_font_size_override("font_size", 12)
	foot.add_theme_color_override("font_color", Color(0.72, 0.68, 0.58))
	vb.add_child(foot)

	return layer


static func apply_time_of_day_environment(
	host: Node,
	sun_light: DirectionalLight3D,
	world_env: WorldEnvironment,
	preset: String,
	is_d1: bool,
	instant: bool = true
) -> void:
	if sun_light == null or world_env == null or world_env.environment == null:
		return
	var env := world_env.environment
	var sky_mat := env.sky.sky_material as ProceduralSkyMaterial if env.sky else null

	# Tuned Forward+ AgX presets preserving crisp shadow contrast & low ambient (<= 0.30)
	var sun_col := Color(1.0, 0.87, 0.65) if is_d1 else Color(1.0, 0.86, 0.62)
	var sun_energy := 3.20 if is_d1 else 3.15
	var sun_rot := Vector3(-42.0, -138.0, 0.0) if is_d1 else Vector3(-38.0, 62.0, 0.0)
	var sky_top := Color(0.36, 0.54, 0.74) if is_d1 else Color(0.28, 0.46, 0.70)
	var sky_hor := Color(0.89, 0.82, 0.70) if is_d1 else Color(0.86, 0.79, 0.67)
	var fog_col := Color(0.855, 0.785, 0.665) if is_d1 else Color(0.839, 0.769, 0.647)
	var fog_den := 0.0017 if is_d1 else 0.0020
	var vfog_alb := fog_col
	var amb_energy := 0.28 if is_d1 else 0.26

	match preset:
		"afternoon":
			sun_col = Color(1.0, 0.80, 0.54)
			sun_energy = 3.05
			sun_rot = Vector3(-29.0, -126.0, 0.0) if is_d1 else Vector3(-28.0, 52.0, 0.0)
			sky_top = Color(0.22, 0.38, 0.64)
			sky_hor = Color(0.91, 0.78, 0.62)
			fog_col = Color(0.86, 0.75, 0.60)
			fog_den = 0.0019 if is_d1 else 0.0021
			vfog_alb = Color(0.86, 0.75, 0.60)
			amb_energy = 0.26
		"sunset":
			sun_col = Color(1.0, 0.56, 0.25)
			sun_energy = 2.65
			sun_rot = Vector3(-16.0, -114.0, 0.0) if is_d1 else Vector3(-16.0, 44.0, 0.0)
			sky_top = Color(0.14, 0.16, 0.32)
			sky_hor = Color(0.95, 0.54, 0.26)
			fog_col = Color(0.84, 0.54, 0.33)
			fog_den = 0.0022 if is_d1 else 0.0024
			vfog_alb = Color(0.84, 0.56, 0.36)
			amb_energy = 0.22
		_:
			# Keep D1's exact look_at morning sun vector when preset == "morning"
			if is_d1 and instant:
				sun_light.look_at_from_position(Vector3(0.0, 42.0, 0.0), Vector3(-5.2, 34.4, 4.0), Vector3.UP)
				sun_rot = sun_light.rotation_degrees

	if instant or host == null:
		sun_light.light_color = sun_col
		sun_light.light_energy = sun_energy
		sun_light.rotation_degrees = sun_rot
		env.ambient_light_energy = amb_energy
		env.fog_light_color = fog_col
		env.fog_density = fog_den
		env.volumetric_fog_albedo = vfog_alb
		if sky_mat != null:
			sky_mat.sky_top_color = sky_top
			sky_mat.sky_horizon_color = sky_hor
			sky_mat.ground_horizon_color = fog_col
	else:
		var tw := host.create_tween().set_parallel(true)
		var dur := 2.2
		tw.tween_property(sun_light, "light_color", sun_col, dur)
		tw.tween_property(sun_light, "light_energy", sun_energy, dur)
		tw.tween_property(sun_light, "rotation_degrees", sun_rot, dur)
		tw.tween_property(env, "ambient_light_energy", amb_energy, dur)
		tw.tween_property(env, "fog_light_color", fog_col, dur)
		tw.tween_property(env, "fog_density", fog_den, dur)
		tw.tween_property(env, "volumetric_fog_albedo", vfog_alb, dur)
		if sky_mat != null:
			tw.tween_property(sky_mat, "sky_top_color", sky_top, dur)
			tw.tween_property(sky_mat, "sky_horizon_color", sky_hor, dur)
			tw.tween_property(sky_mat, "ground_horizon_color", fog_col, dur)


static func refresh_hud_quest_tracker(hud: Node, nm: Node) -> void:
	if nm != null:
		nm.sync_act0_story_flags()
	if hud != null and hud.has_method("_refresh_quest_tracker"):
		hud.call("_refresh_quest_tracker")


static func refresh_sidequest_tracker(hud: Node, nm: Node) -> void:
	if hud == null or nm == null or not hud.has_method("set_trial_status"):
		return
	var phase: int = int(nm.act0_phase)
	if phase == int(nm.Act0Phase.COMBAT_TRIALS):
		return

	if phase == int(nm.Act0Phase.MORNING_DUTIES):
		if nm.act0_sera_sidequest_active:
			var sq_lines: Array[String] = []
			sq_lines.append(("[✓] " if nm.act0_has_spyglass_lens else "[ ] ") + "Get Brass Spyglass Lens from Old Harl")
			sq_lines.append(("[✓] " if nm.act0_has_spiced_cider else "[ ] ") + "Grab Warm Spiced Cider from Maren's Stall")
			hud.call("set_trial_status", "SIDE QUEST — SERA'S SUNSET", "\n".join(sq_lines), "Bring both to Sera on the Viaduct Overlook at Dusk", true)
		else:
			hud.call("set_trial_status", "", "", "", false)
	elif phase == int(nm.Act0Phase.READY_FOR_TRIALS):
		if nm.act0_sera_sidequest_active and (not nm.act0_has_spyglass_lens or not nm.act0_has_spiced_cider):
			hud.call("set_trial_status", "SIDE QUEST — SERA'S SUNSET", "Optional: Pick up Harl's lens & Maren's cider before dusk.", "Or ascend to the Iron Ward Courtyard for Mentor Orrik", true)
		else:
			hud.call("set_trial_status", "", "", "", false)
	elif phase == int(nm.Act0Phase.GOLDEN_DUSK):
		if not nm.act0_done_sera_sunset_steps:
			hud.call("set_trial_status", "GOLDEN DUSK — SERA", "[★] Meet Sera on the District 2 Viaduct Overlook\n[ ] Light the Parapet Watch-Beacon at the Courtyard Sky-Dock", "Press [E] on the Overlook Stone Steps to sit with Sera", true)
		else:
			hud.call("set_trial_status", "", "", "", false)
	else:
		hud.call("set_trial_status", "", "", "", false)
