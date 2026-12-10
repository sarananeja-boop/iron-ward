extends CanvasLayer

const ICON_VANGUARD := "res://assets/ui/icons/icon_vanguard.png"
const ICON_CLEAVER := "res://assets/ui/icons/icon_marrow_cleaver.png"
const ICON_PIKE := "res://assets/ui/icons/icon_vein_pike.png"
const EMBLEM_IRON_WARD := "res://assets/ui/icons/emblem_iron_ward.png"

var _hp_bar: ProgressBar
var _ghost_bar: ProgressBar
var _stamina_bar: ProgressBar
var _player_posture_bar: ProgressBar
var _resolve_pips: Array[ProgressBar] = []
var _resolve_label: Label
var _stance_label: Label
var _injector_label: Label
var _lock_label: Label

var _weapon_slots: Array[PanelContainer] = []
var _weapon_name_label: Label
var _weapon_art_label: Label

var _boss_container: VBoxContainer
var _boss_name_label: Label
var _boss_hp_bar: ProgressBar
var _boss_posture_bar: ProgressBar
var _boss_ref: Node3D = null
var _deathblow_ready: bool = false

var _vitals_box: VBoxContainer
var _weapon_box: VBoxContainer
var _controls_label: Label
var _quest_visible_before_cine: bool = false
var _trial_visible_before_cine: bool = false
var _boss_visible_before_cine: bool = false
var _letterbox_active: bool = false
var _letterbox_top: ColorRect
var _letterbox_bot: ColorRect
var _deathblow_label: Label
var _clash_panel: PanelContainer
var _clash_bar: ProgressBar
var _pulse_time: float = 0.0
var _is_vane_cached: bool = false

var _quest_panel: PanelContainer
var _quest_title_label: Label
var _quest_obj_label: Label

var _trial_panel: PanelContainer
var _trial_title_label: Label
var _trial_goal_label: Label
var _trial_controls_label: Label

var _lore_panel: PanelContainer
var _lore_title_label: Label
var _lore_body_label: Label
var _lore_timer: float = 0.0

var _banner_label: Label
var _banner_timer: float = 0.0

var _subtitle_panel: PanelContainer
var _subtitle_speaker: Label
var _subtitle_text: Label
var _subtitle_timer: float = 0.0

var _lock_reticle: Label
var _locked_target: Node3D = null
var _waypoint_entries: Array = []
var _waypoint_labels: Array[Label] = []
var _waypoint_root: Control = null


func _ready() -> void:
	_build_ui()
	_bind_narrative_manager()


func _process(delta: float) -> void:
	if _banner_timer > 0.0:
		_banner_timer -= delta
		if _banner_timer <= 0.0 and _banner_label:
			_banner_label.modulate.a = 0.0

	if _lore_timer > 0.0:
		_lore_timer -= delta
		if _lore_timer <= 0.0 and _lore_panel:
			_lore_panel.visible = false

	if _subtitle_timer > 0.0:
		_subtitle_timer -= delta
		if _subtitle_timer <= 0.0 and _subtitle_panel:
			_subtitle_panel.visible = false

	_pulse_time += delta

	# Project 3D diegetic lock-on reticle onto the locked target's chest
	var cam := get_viewport().get_camera_3d()
	if _lock_reticle:
		if _locked_target != null and is_instance_valid(_locked_target) and not _deathblow_ready:
			if cam:
				var world_pos := _locked_target.global_position + Vector3(0.0, 1.85, 0.0)
				if not cam.is_position_behind(world_pos):
					var screen_pos := cam.unproject_position(world_pos)
					_lock_reticle.visible = true
					_lock_reticle.position = screen_pos - Vector2(16, 16)
				else:
					_lock_reticle.visible = false
		else:
			_lock_reticle.visible = false

	# Project subtle AC1-style diegetic world waypoints (◆ SERA 22m) so players never lose NPCs in town
	if _waypoint_root != null:
		_waypoint_root.visible = not _letterbox_active
		if not _letterbox_active and cam != null:
			var vp_size := get_viewport().get_visible_rect().size
			var cam_pos := cam.global_position
			for i in range(_waypoint_labels.size()):
				var lbl: Label = _waypoint_labels[i]
				if i >= _waypoint_entries.size():
					lbl.visible = false
					continue
				var entry: Dictionary = _waypoint_entries[i]
				var wpos: Vector3 = entry.get("pos", Vector3.ZERO)
				var dist := cam_pos.distance_to(wpos)
				if dist < 3.6 or dist > 95.0:
					lbl.visible = false
					continue
				var behind := cam.is_position_behind(wpos)
				var sp := cam.unproject_position(wpos)
				if behind:
					sp.x = vp_size.x - sp.x
					sp.y = vp_size.y - 84.0
				sp.x = clampf(sp.x, 76.0, vp_size.x - 160.0)
				sp.y = clampf(sp.y, 44.0, vp_size.y - 84.0)
				lbl.text = "◆ %s  %dm" % [String(entry.get("label", "")), int(round(dist))]
				lbl.add_theme_color_override("font_color", entry.get("color", Color(0.96, 0.84, 0.50)))
				lbl.position = sp - Vector2(68.0, 12.0)
				lbl.visible = true

	# Silent Sekiro-style crimson-gold deathblow diamond dot on boss chest when posture breaks (ZERO words!)
	if _deathblow_label:
		if _deathblow_ready and _boss_ref != null and is_instance_valid(_boss_ref) and cam:
			var d_pos := _boss_ref.global_position + Vector3(0.0, 1.75, 0.0)
			if not cam.is_position_behind(d_pos):
				var sp := cam.unproject_position(d_pos)
				_deathblow_label.visible = true
				_deathblow_label.position = sp - Vector2(18, 18)
				var s := 1.0 + 0.16 * sin(_pulse_time * 12.0)
				_deathblow_label.scale = Vector2(s, s)
			else:
				_deathblow_label.visible = false
		else:
			_deathblow_label.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _lore_panel and _lore_panel.visible and event is InputEventKey and event.pressed and event.keycode == KEY_X:
		_lore_panel.visible = false
		_lore_timer = 0.0


func _bind_narrative_manager() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null:
		return
	nm.quest_started.connect(func(_qid: StringName) -> void: _refresh_quest_tracker())
	nm.quest_objective_updated.connect(func(_qid: StringName, _oid: StringName, _c: int, _r: int) -> void: _refresh_quest_tracker())
	nm.quest_completed.connect(func(_qid: StringName) -> void:
		_refresh_quest_tracker()
		show_banner("QUEST COMPLETED", Color(0.95, 0.82, 0.36))
	)
	_refresh_quest_tracker()


func _refresh_quest_tracker() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null or _quest_panel == null:
		return
	var qid: StringName = nm.tracked_quest_id
	if qid == &"" or not nm.registered_quests.has(qid):
		_quest_panel.visible = false
		return
	var quest: QuestData = nm.registered_quests[qid]
	_quest_panel.visible = true
	_quest_title_label.text = quest.title.to_upper()
	var progress: Dictionary = nm.active_quests.get(qid, {})
	var lines: Array[String] = []
	for obj: QuestObjectiveData in quest.objectives:
		var cur: int = progress.get(obj.objective_id, obj.required_count if nm.is_quest_completed(qid) else 0)
		var mark := "[✓]" if cur >= obj.required_count else "[ ]"
		var opt := " (Optional)" if obj.is_optional else ""
		lines.append("%s %s%s" % [mark, obj.description, opt])
	_quest_obj_label.text = "\n".join(lines)


func show_lore_panel(entry: LoreEntry) -> void:
	if _lore_panel == null or entry == null:
		return
	_lore_title_label.text = entry.title.to_upper()
	_lore_body_label.text = entry.full_body
	_lore_panel.visible = true
	_lore_timer = 16.0


func show_subtitle(speaker: String, text: String, duration: float = 4.5) -> void:
	if _subtitle_panel == null:
		return
	_subtitle_speaker.text = speaker.to_upper()
	_subtitle_text.text = "\"%s\"" % text
	_subtitle_panel.visible = true
	_subtitle_timer = duration


func set_trial_status(title: String, goal: String, controls_hint: String, active: bool) -> void:
	if _trial_panel == null:
		return
	_trial_visible_before_cine = active
	if not active:
		_trial_panel.visible = false
		return
	_trial_title_label.text = title.to_upper()
	_trial_goal_label.text = goal
	_trial_controls_label.text = controls_hint
	_trial_panel.visible = not _letterbox_active


func bind_player(player: Node) -> void:
	var hc: HealthComponent = player.get_node("HealthComponent")
	hc.health_changed.connect(_on_player_health_changed)
	hc.posture_changed.connect(_on_player_posture_changed)
	hc.injectors_changed.connect(_on_injectors_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	if player.has_signal("resolve_changed"):
		player.resolve_changed.connect(_on_resolve_changed)
	player.stance_changed.connect(_on_stance_changed)
	if player.has_signal("weapon_changed"):
		player.weapon_changed.connect(_on_weapon_changed)
	if player.has_signal("clash_struggle_updated"):
		player.clash_struggle_updated.connect(_on_clash_struggle_updated)
	player.combat_banner.connect(show_banner)
	player.lock_on_changed.connect(_on_lock_on_changed)

	_on_player_health_changed(hc.health, hc.ghost_health, hc.max_health)
	_on_player_posture_changed(hc.posture, hc.max_posture)
	_on_injectors_changed(hc.injectors, hc.max_injectors)
	if player.stats:
		_on_stamina_changed(player.stamina, player.stats.max_stamina)
		_on_resolve_changed(player.get("resolve") if player.get("resolve") != null else 0.0, player.stats.max_resolve)
	_on_stance_changed(bool(player.get("is_vane_stance")))
	if player.get("current_weapon") != null:
		_on_weapon_changed(player.get("current_weapon"), int(player.get("current_weapon_index")))


func bind_boss(boss: Node) -> void:
	_boss_ref = boss as Node3D
	_boss_container.visible = true
	_boss_name_label.text = boss.display_name
	boss.boss_health_changed.connect(_on_boss_health_changed)
	boss.boss_posture_changed.connect(_on_boss_posture_changed)
	boss.boss_banner.connect(show_banner)
	if boss.has_signal("deathblow_available_changed"):
		boss.deathblow_available_changed.connect(_on_deathblow_available_changed)
	_on_boss_health_changed(boss.max_health, boss.max_health)
	_on_boss_posture_changed(0.0, boss.max_posture)


func set_letterbox(active: bool) -> void:
	if _letterbox_top == null or _letterbox_bot == null:
		return
	if active and not _letterbox_active:
		_letterbox_active = true
		_quest_visible_before_cine = _quest_panel.visible if _quest_panel else false
		_trial_visible_before_cine = _trial_panel.visible if _trial_panel else _trial_visible_before_cine
		_boss_visible_before_cine = _boss_container.visible if _boss_container else false
		if _vitals_box: _vitals_box.visible = false
		if _weapon_box: _weapon_box.visible = false
		if _controls_label: _controls_label.visible = false
		if _quest_panel: _quest_panel.visible = false
		if _trial_panel: _trial_panel.visible = false
		if _boss_container: _boss_container.visible = false
	elif not active and _letterbox_active:
		_letterbox_active = false
		if _vitals_box: _vitals_box.visible = true
		if _weapon_box: _weapon_box.visible = true
		if _controls_label: _controls_label.visible = true
		if _quest_panel: _quest_panel.visible = _quest_visible_before_cine
		if _trial_panel: _trial_panel.visible = _trial_visible_before_cine
		if _boss_container: _boss_container.visible = _boss_visible_before_cine
	var target_h := 48.0 if active else 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_letterbox_top, "offset_bottom", target_h, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_letterbox_bot, "offset_top", -target_h, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_deathblow_available_changed(available: bool) -> void:
	_deathblow_ready = available
	if _deathblow_label and not available:
		_deathblow_label.visible = false


func _on_clash_struggle_updated(active: bool, progress: float) -> void:
	if _clash_panel == null:
		return
	_clash_panel.visible = active
	if _clash_bar:
		_clash_bar.value = progress * 100.0


func show_banner(text: String, color: Color = Color.WHITE) -> void:
	if _banner_label == null:
		return
	_banner_label.text = text
	_banner_label.add_theme_color_override("font_color", color)
	_banner_label.modulate.a = 1.0
	_banner_timer = 2.4


func _on_weapon_changed(weapon: WeaponData, index: int) -> void:
	if weapon and _weapon_name_label:
		_weapon_name_label.text = "%s  —  %s" % [weapon.display_name.to_upper(), weapon.subtitle]
	if weapon and _weapon_art_label:
		_weapon_art_label.text = "Art: %s  [RMB+LMB / Z — 1 Resolve]" % weapon.art_name
	for i in range(_weapon_slots.size()):
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.11, 0.11, 0.13, 0.92) if i == index else Color(0.05, 0.05, 0.07, 0.72)
		sb.border_width_left = 2 if i == index else 1
		sb.border_width_right = 2 if i == index else 1
		sb.border_width_top = 2 if i == index else 1
		sb.border_width_bottom = 2 if i == index else 1
		sb.border_color = Color(0.92, 0.76, 0.42, 0.95) if i == index else Color(0.32, 0.30, 0.28, 0.55)
		sb.corner_radius_top_left = 3
		sb.corner_radius_top_right = 3
		sb.corner_radius_bottom_left = 3
		sb.corner_radius_bottom_right = 3
		_weapon_slots[i].add_theme_stylebox_override("panel", sb)
		_weapon_slots[i].modulate = Color(1, 1, 1, 1.0) if i == index else Color(0.65, 0.65, 0.68, 0.85)


func _on_player_health_changed(current: float, ghost: float, max_val: float) -> void:
	_hp_bar.max_value = max_val
	_hp_bar.value = current
	_ghost_bar.max_value = max_val
	_ghost_bar.value = ghost


func _on_player_posture_changed(current: float, max_val: float) -> void:
	_player_posture_bar.max_value = max_val
	_player_posture_bar.value = current


func _on_stamina_changed(current: float, max_val: float) -> void:
	_stamina_bar.max_value = max_val
	_stamina_bar.value = current


func _on_resolve_changed(current: float, max_val: float) -> void:
	var per_pip := maxf(1.0, max_val / 3.0)
	var charges := int(floor(current / per_pip))
	for i in range(_resolve_pips.size()):
		var pip := _resolve_pips[i]
		pip.max_value = per_pip
		pip.value = clampf(current - float(i) * per_pip, 0.0, per_pip)
		pip.modulate = Color(1.0, 0.90, 0.62) if pip.value >= per_pip else Color(0.72, 0.68, 0.60)
	if _resolve_label:
		if charges >= 3:
			_resolve_label.text = "RESOLVE: 3 / 3  [R] Vane Reckoning Ready"
			_resolve_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.46))
		else:
			_resolve_label.text = "RESOLVE: %d / 3" % charges
			_resolve_label.add_theme_color_override("font_color", Color(0.78, 0.75, 0.68))


func _on_stance_changed(is_vane: bool) -> void:
	_is_vane_cached = is_vane
	_stance_label.text = "STANCE: THE VANE FORM [Q]" if is_vane else "STANCE: IRON WARD [Q]"
	_stance_label.add_theme_color_override(
		"font_color",
		Color(0.94, 0.86, 0.62) if is_vane else Color(0.84, 0.82, 0.78)
	)


func _on_injectors_changed(current: int, max_val: int) -> void:
	_injector_label.text = "INJECTORS [F]: %d / %d" % [current, max_val]


func _on_lock_on_changed(target: Node3D) -> void:
	_locked_target = target
	_lock_label.text = "LOCKED ON: %s [Tab]" % target.display_name if target else "LOCK-ON [Tab]: OFF"


func _on_boss_health_changed(current: float, max_val: float) -> void:
	_boss_hp_bar.max_value = max_val
	_boss_hp_bar.value = current


func _on_boss_posture_changed(current: float, max_val: float) -> void:
	_boss_posture_bar.max_value = max_val
	_boss_posture_bar.value = current


func _make_bar(width: float, height: float, fill_color: Color, bg_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(width, height)
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = bg_color
	bg.border_width_left = 1
	bg.border_width_right = 1
	bg.border_width_top = 1
	bg.border_width_bottom = 1
	bg.border_color = Color(0.36, 0.34, 0.30, 0.55)
	bg.corner_radius_top_left = 2
	bg.corner_radius_top_right = 2
	bg.corner_radius_bottom_left = 2
	bg.corner_radius_bottom_right = 2
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.corner_radius_top_left = 2
	fill.corner_radius_top_right = 2
	fill.corner_radius_bottom_left = 2
	fill.corner_radius_bottom_right = 2
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


func _make_dark_panel() -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.055, 0.07, 0.84)
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 1
	sb.border_color = Color(0.55, 0.48, 0.36, 0.65)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	return p


func set_objective_waypoints(entries: Array) -> void:
	_waypoint_entries = entries
	if _waypoint_root == null:
		return
	while _waypoint_labels.size() < entries.size():
		var lbl := Label.new()
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03, 0.92))
		lbl.visible = false
		_waypoint_root.add_child(lbl)
		_waypoint_labels.append(lbl)


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_waypoint_root = Control.new()
	_waypoint_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_waypoint_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_waypoint_root)

	# Cinematic Letterbox Bars (smoothly animated during Boss Cold-Open & Phase II scenes)
	_letterbox_top = ColorRect.new()
	_letterbox_top.color = Color(0.02, 0.02, 0.03, 0.96)
	_letterbox_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_letterbox_top.offset_bottom = 0.0
	_letterbox_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_letterbox_top)

	_letterbox_bot = ColorRect.new()
	_letterbox_bot.color = Color(0.02, 0.02, 0.03, 0.96)
	_letterbox_bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_letterbox_bot.offset_top = 0.0
	_letterbox_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_letterbox_bot)

	# Silent Sekiro-style Deathblow Dot (◆) on Boss Chest when Posture Breaks (NO arcade text!)
	_deathblow_label = Label.new()
	_deathblow_label.text = "◆"
	_deathblow_label.custom_minimum_size = Vector2(36, 36)
	_deathblow_label.pivot_offset = Vector2(18, 18)
	_deathblow_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_deathblow_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_deathblow_label.add_theme_font_size_override("font_size", 28)
	_deathblow_label.add_theme_color_override("font_color", Color(0.92, 0.24, 0.18, 0.96))
	_deathblow_label.visible = false
	root.add_child(_deathblow_label)

	# Minimal Blade-Lock Tension Bar (no arcade caption)
	_clash_panel = _make_dark_panel()
	_clash_panel.set_anchors_preset(Control.PRESET_CENTER)
	_clash_panel.offset_left = -140
	_clash_panel.offset_right = 140
	_clash_panel.offset_top = 64
	_clash_panel.offset_bottom = 96
	_clash_panel.visible = false
	root.add_child(_clash_panel)

	_clash_bar = _make_bar(256, 10, Color(0.88, 0.78, 0.48, 1.0), Color(0.14, 0.12, 0.11, 0.90))
	_clash_panel.add_child(_clash_bar)

	# 3D Diegetic Lock-On Reticle
	_lock_reticle = Label.new()
	_lock_reticle.text = "◈"
	_lock_reticle.custom_minimum_size = Vector2(32, 32)
	_lock_reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lock_reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lock_reticle.add_theme_font_size_override("font_size", 24)
	_lock_reticle.add_theme_color_override("font_color", Color(0.96, 0.88, 0.56, 0.92))
	_lock_reticle.visible = false
	root.add_child(_lock_reticle)

	# Top-Left: Player Vitals
	var vitals := VBoxContainer.new()
	_vitals_box = vitals
	vitals.position = Vector2(24, 20)
	vitals.add_theme_constant_override("separation", 5)
	root.add_child(vitals)

	var hp_stack := Control.new()
	hp_stack.custom_minimum_size = Vector2(310, 18)
	vitals.add_child(hp_stack)

	_ghost_bar = _make_bar(310, 18, Color(0.95, 0.55, 0.25, 0.85), Color(0.08, 0.08, 0.1, 0.88))
	hp_stack.add_child(_ghost_bar)

	_hp_bar = _make_bar(310, 18, Color(0.76, 0.14, 0.16, 1.0), Color(0, 0, 0, 0))
	hp_stack.add_child(_hp_bar)

	_stamina_bar = _make_bar(248, 11, Color(0.24, 0.72, 0.38, 1.0), Color(0.08, 0.08, 0.1, 0.88))
	vitals.add_child(_stamina_bar)

	_player_posture_bar = _make_bar(210, 7, Color(0.94, 0.72, 0.22, 1.0), Color(0.09, 0.08, 0.07, 0.85))
	vitals.add_child(_player_posture_bar)

	# 3-Segment Cadence Resolve Charges (earned via combat & deflects — zero special spam!)
	var resolve_row := HBoxContainer.new()
	resolve_row.add_theme_constant_override("separation", 4)
	vitals.add_child(resolve_row)
	_resolve_pips.clear()
	for _pi in range(3):
		var pip := _make_bar(80, 8, Color(0.84, 0.72, 0.40, 1.0), Color(0.08, 0.08, 0.09, 0.88))
		resolve_row.add_child(pip)
		_resolve_pips.append(pip)

	_resolve_label = Label.new()
	_resolve_label.text = "RESOLVE: 0 / 3"
	_resolve_label.add_theme_font_size_override("font_size", 11)
	_resolve_label.add_theme_color_override("font_color", Color(0.78, 0.75, 0.68))
	vitals.add_child(_resolve_label)

	_stance_label = Label.new()
	_stance_label.text = "STANCE: IRON WARD [Q]"
	_stance_label.add_theme_font_size_override("font_size", 12)
	vitals.add_child(_stance_label)

	_injector_label = Label.new()
	_injector_label.text = "INJECTORS [F]: 4 / 4"
	_injector_label.add_theme_font_size_override("font_size", 13)
	_injector_label.add_theme_color_override("font_color", Color(0.75, 0.92, 0.78))
	vitals.add_child(_injector_label)

	_lock_label = Label.new()
	_lock_label.text = "LOCK-ON [Tab]: OFF"
	_lock_label.add_theme_font_size_override("font_size", 12)
	_lock_label.add_theme_color_override("font_color", Color(0.7, 0.72, 0.78))
	vitals.add_child(_lock_label)

	# Bottom-Left (above controls strip): Bloodborne 3-Slot Weapon Bar with Hand-Painted Icons!
	var weapon_box := VBoxContainer.new()
	_weapon_box = weapon_box
	weapon_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	weapon_box.offset_left = 24
	weapon_box.offset_bottom = -48
	weapon_box.offset_top = -150
	weapon_box.add_theme_constant_override("separation", 4)
	root.add_child(weapon_box)

	var slots_row := HBoxContainer.new()
	slots_row.add_theme_constant_override("separation", 8)
	weapon_box.add_child(slots_row)

	var icon_paths := [ICON_VANGUARD, ICON_CLEAVER, ICON_PIKE]
	_weapon_slots.clear()
	for i in range(3):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(56, 56)
		slots_row.add_child(slot)
		_weapon_slots.append(slot)

		var inner := Control.new()
		inner.custom_minimum_size = Vector2(52, 52)
		slot.add_child(inner)

		if ResourceLoader.exists(icon_paths[i]):
			var tex := TextureRect.new()
			tex.texture = load(icon_paths[i])
			tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tex.set_anchors_preset(Control.PRESET_FULL_RECT)
			inner.add_child(tex)

		var key_lbl := Label.new()
		key_lbl.text = str(i + 1)
		key_lbl.position = Vector2(4, 1)
		key_lbl.add_theme_font_size_override("font_size", 11)
		key_lbl.add_theme_color_override("font_color", Color(0.95, 0.88, 0.68))
		inner.add_child(key_lbl)

	_weapon_name_label = Label.new()
	_weapon_name_label.text = "VANGUARD  —  Bram's Null-Iron Longsword"
	_weapon_name_label.add_theme_font_size_override("font_size", 11)
	_weapon_name_label.add_theme_color_override("font_color", Color(0.88, 0.84, 0.74))
	weapon_box.add_child(_weapon_name_label)

	_weapon_art_label = Label.new()
	_weapon_art_label.text = "Art: Ashen Cross  [RMB+LMB / Z — 1 Resolve]"
	_weapon_art_label.add_theme_font_size_override("font_size", 11)
	_weapon_art_label.add_theme_color_override("font_color", Color(0.78, 0.74, 0.66))
	weapon_box.add_child(_weapon_art_label)

	# Top-Right Stack: Active Quest Tracker + Act 0 Trial Tracker (VBoxContainer prevents any overlap!)
	var top_right_stack := VBoxContainer.new()
	top_right_stack.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right_stack.offset_left = -336
	top_right_stack.offset_right = -20
	top_right_stack.offset_top = 20
	top_right_stack.offset_bottom = 340
	top_right_stack.add_theme_constant_override("separation", 10)
	top_right_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_right_stack)

	# Top-Right: Active Quest Tracker (NarrativeManager)
	_quest_panel = _make_dark_panel()
	_quest_panel.visible = false
	top_right_stack.add_child(_quest_panel)

	var q_vbox := VBoxContainer.new()
	q_vbox.add_theme_constant_override("separation", 4)
	_quest_panel.add_child(q_vbox)

	_quest_title_label = Label.new()
	_quest_title_label.add_theme_font_size_override("font_size", 13)
	_quest_title_label.add_theme_color_override("font_color", Color(0.92, 0.78, 0.44))
	q_vbox.add_child(_quest_title_label)

	_quest_obj_label = Label.new()
	_quest_obj_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_obj_label.add_theme_font_size_override("font_size", 11)
	_quest_obj_label.add_theme_color_override("font_color", Color(0.84, 0.85, 0.88))
	q_vbox.add_child(_quest_obj_label)

	# Top-Right (Below Quest): Act 0 Sparring Trial Tracker (clean dark-stone card, auto-hides in cutscenes)
	_trial_panel = _make_dark_panel()
	_trial_panel.visible = false
	top_right_stack.add_child(_trial_panel)

	var t_vbox := VBoxContainer.new()
	t_vbox.add_theme_constant_override("separation", 5)
	_trial_panel.add_child(t_vbox)

	_trial_title_label = Label.new()
	_trial_title_label.add_theme_font_size_override("font_size", 12)
	_trial_title_label.add_theme_color_override("font_color", Color(0.94, 0.82, 0.48))
	t_vbox.add_child(_trial_title_label)

	_trial_goal_label = Label.new()
	_trial_goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trial_goal_label.add_theme_font_size_override("font_size", 12)
	_trial_goal_label.add_theme_color_override("font_color", Color(0.92, 0.90, 0.86))
	t_vbox.add_child(_trial_goal_label)

	_trial_controls_label = Label.new()
	_trial_controls_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trial_controls_label.add_theme_font_size_override("font_size", 11)
	_trial_controls_label.add_theme_color_override("font_color", Color(0.70, 0.74, 0.78))
	t_vbox.add_child(_trial_controls_label)

	# Bottom-Right: Non-Blocking Lore & Voiced Beacon Transcript Panel
	_lore_panel = _make_dark_panel()
	_lore_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_lore_panel.offset_left = -380
	_lore_panel.offset_right = -20
	_lore_panel.offset_top = -235
	_lore_panel.offset_bottom = -52
	_lore_panel.visible = false
	root.add_child(_lore_panel)

	var l_vbox := VBoxContainer.new()
	l_vbox.add_theme_constant_override("separation", 6)
	_lore_panel.add_child(l_vbox)

	var l_hdr := HBoxContainer.new()
	l_hdr.add_theme_constant_override("separation", 8)
	l_vbox.add_child(l_hdr)

	if ResourceLoader.exists(EMBLEM_IRON_WARD):
		var emb := TextureRect.new()
		emb.texture = load(EMBLEM_IRON_WARD)
		emb.custom_minimum_size = Vector2(28, 28)
		emb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		emb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		l_hdr.add_child(emb)

	_lore_title_label = Label.new()
	_lore_title_label.add_theme_font_size_override("font_size", 13)
	_lore_title_label.add_theme_color_override("font_color", Color(0.55, 0.86, 0.98))
	l_hdr.add_child(_lore_title_label)

	_lore_body_label = Label.new()
	_lore_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lore_body_label.add_theme_font_size_override("font_size", 12)
	_lore_body_label.add_theme_color_override("font_color", Color(0.90, 0.88, 0.84))
	l_vbox.add_child(_lore_body_label)

	var l_hint := Label.new()
	l_hint.text = "[X] Dismiss"
	l_hint.add_theme_font_size_override("font_size", 10)
	l_hint.add_theme_color_override("font_color", Color(0.60, 0.62, 0.68))
	l_vbox.add_child(l_hint)

	# Bottom-Center: Bloodborne / Elden Ring Boss Bar + Sekiro Posture Bar
	_boss_container = VBoxContainer.new()
	_boss_container.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_boss_container.offset_left = -260
	_boss_container.offset_right = 260
	_boss_container.offset_top = -110
	_boss_container.offset_bottom = -50
	_boss_container.add_theme_constant_override("separation", 5)
	_boss_container.visible = false
	root.add_child(_boss_container)

	_boss_name_label = Label.new()
	_boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name_label.add_theme_font_size_override("font_size", 15)
	_boss_name_label.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82))
	_boss_container.add_child(_boss_name_label)

	_boss_hp_bar = _make_bar(520, 15, Color(0.66, 0.12, 0.15, 1.0), Color(0.08, 0.08, 0.1, 0.9))
	_boss_container.add_child(_boss_hp_bar)

	_boss_posture_bar = _make_bar(520, 8, Color(0.96, 0.72, 0.18, 1.0), Color(0.1, 0.09, 0.08, 0.9))
	_boss_container.add_child(_boss_posture_bar)

	# Center Callout Banner
	_banner_label = Label.new()
	_banner_label.set_anchors_preset(Control.PRESET_CENTER)
	_banner_label.offset_left = -360
	_banner_label.offset_right = 360
	_banner_label.offset_top = -125
	_banner_label.offset_bottom = -70
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_font_size_override("font_size", 26)
	_banner_label.modulate.a = 0.0
	root.add_child(_banner_label)

	# Non-Blocking Subtitle Bar (Act 0 Orrik barks & Boss Intro lines)
	_subtitle_panel = _make_dark_panel()
	_subtitle_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_subtitle_panel.offset_left = -360
	_subtitle_panel.offset_right = 360
	_subtitle_panel.offset_top = -196
	_subtitle_panel.offset_bottom = -124
	_subtitle_panel.visible = false
	root.add_child(_subtitle_panel)

	var s_vbox := VBoxContainer.new()
	s_vbox.add_theme_constant_override("separation", 3)
	_subtitle_panel.add_child(s_vbox)

	_subtitle_speaker = Label.new()
	_subtitle_speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_speaker.add_theme_font_size_override("font_size", 11)
	_subtitle_speaker.add_theme_color_override("font_color", Color(0.92, 0.78, 0.44))
	s_vbox.add_child(_subtitle_speaker)

	_subtitle_text = Label.new()
	_subtitle_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_text.add_theme_font_size_override("font_size", 14)
	_subtitle_text.add_theme_color_override("font_color", Color(0.94, 0.92, 0.88))
	s_vbox.add_child(_subtitle_text)

	# Bottom-Left Controls Strip
	var controls := Label.new()
	_controls_label = controls
	controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	controls.offset_left = 24
	controls.offset_bottom = -14
	controls.offset_top = -38
	controls.text = "[1/2/3] Weapons | X: Sheath | LMB: Attack | RMB: Deflect | RMB+LMB / Z: Art | V: Heavy | Q: Vane Stance | R: Reckoning | Space: Jump | Shift/C: Dodge | F: Heal | Tab: Lock"
	controls.add_theme_font_size_override("font_size", 11)
	controls.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, 0.88))
	root.add_child(controls)
