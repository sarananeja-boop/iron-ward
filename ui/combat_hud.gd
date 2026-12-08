extends CanvasLayer

const ICON_VANGUARD := "res://assets/ui/icons/icon_vanguard.png"
const ICON_CLEAVER := "res://assets/ui/icons/icon_marrow_cleaver.png"
const ICON_PIKE := "res://assets/ui/icons/icon_vein_pike.png"
const EMBLEM_IRON_WARD := "res://assets/ui/icons/emblem_iron_ward.png"

var _hp_bar: ProgressBar
var _ghost_bar: ProgressBar
var _stamina_bar: ProgressBar
var _player_posture_bar: ProgressBar
var _awakening_bar: ProgressBar
var _stance_label: Label
var _injector_label: Label
var _lock_label: Label

var _weapon_slots: Array[PanelContainer] = []
var _weapon_name_label: Label

var _boss_container: VBoxContainer
var _boss_name_label: Label
var _boss_hp_bar: ProgressBar
var _boss_posture_bar: ProgressBar

var _quest_panel: PanelContainer
var _quest_title_label: Label
var _quest_obj_label: Label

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

	# Project 3D diegetic lock-on reticle onto the locked target's chest
	if _lock_reticle:
		if _locked_target != null and is_instance_valid(_locked_target):
			var cam := get_viewport().get_camera_3d()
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


func bind_player(player: Node) -> void:
	var hc: HealthComponent = player.get_node("HealthComponent")
	hc.health_changed.connect(_on_player_health_changed)
	hc.posture_changed.connect(_on_player_posture_changed)
	hc.injectors_changed.connect(_on_injectors_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.awakening_changed.connect(_on_awakening_changed)
	player.stance_changed.connect(_on_stance_changed)
	if player.has_signal("weapon_changed"):
		player.weapon_changed.connect(_on_weapon_changed)
	player.combat_banner.connect(show_banner)
	player.lock_on_changed.connect(_on_lock_on_changed)

	_on_player_health_changed(hc.health, hc.ghost_health, hc.max_health)
	_on_player_posture_changed(hc.posture, hc.max_posture)
	_on_injectors_changed(hc.injectors, hc.max_injectors)
	if player.stats:
		_on_stamina_changed(player.stamina, player.stats.max_stamina)
	_on_awakening_changed(player.awakening, 100.0, player.is_awakened)
	_on_stance_changed(player.is_alien_stance)
	if player.get("current_weapon") != null:
		_on_weapon_changed(player.get("current_weapon"), int(player.get("current_weapon_index")))


func bind_boss(boss: Node) -> void:
	_boss_container.visible = true
	_boss_name_label.text = boss.display_name
	boss.boss_health_changed.connect(_on_boss_health_changed)
	boss.boss_posture_changed.connect(_on_boss_posture_changed)
	boss.boss_banner.connect(show_banner)
	_on_boss_health_changed(boss.max_health, boss.max_health)
	_on_boss_posture_changed(0.0, boss.max_posture)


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


func _on_awakening_changed(current: float, max_val: float, is_active: bool) -> void:
	_awakening_bar.max_value = max_val
	_awakening_bar.value = current
	if is_active:
		_awakening_bar.modulate = Color(0.5, 1.0, 1.0)
	elif current >= max_val:
		_awakening_bar.modulate = Color(0.35, 0.95, 1.0)
	else:
		_awakening_bar.modulate = Color(0.6, 0.8, 0.95)


func _on_stance_changed(is_alien: bool) -> void:
	_stance_label.text = "STANCE: ALIEN BIO-ENERGY [Q]" if is_alien else "STANCE: HUMAN KINETIC [Q]"
	_stance_label.add_theme_color_override(
		"font_color",
		Color(0.38, 0.88, 1.0) if is_alien else Color(0.88, 0.86, 0.82)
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


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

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

	_awakening_bar = _make_bar(248, 9, Color(0.32, 0.82, 0.98, 1.0), Color(0.08, 0.08, 0.1, 0.88))
	vitals.add_child(_awakening_bar)

	_stance_label = Label.new()
	_stance_label.text = "STANCE: HUMAN KINETIC [Q]"
	_stance_label.add_theme_font_size_override("font_size", 13)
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
	weapon_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	weapon_box.offset_left = 24
	weapon_box.offset_bottom = -48
	weapon_box.offset_top = -132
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

	# Top-Right: Active Quest Tracker (NarrativeManager)
	_quest_panel = _make_dark_panel()
	_quest_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_quest_panel.offset_left = -330
	_quest_panel.offset_right = -20
	_quest_panel.offset_top = 20
	_quest_panel.offset_bottom = 126
	_quest_panel.visible = false
	root.add_child(_quest_panel)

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
	controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	controls.offset_left = 24
	controls.offset_bottom = -14
	controls.offset_top = -38
	controls.text = "[1/2/3]: Weapons | LMB: Combo (Hold/V: Heavy) | RMB: Deflect | Space: Jump (+LMB Plunge) | Shift/C: Roll/Quickstep | Q: Stance | R: Awakening | F: Heal | E: Beacon | Tab: Lock | M: Map"
	controls.add_theme_font_size_override("font_size", 11)
	controls.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, 0.88))
	root.add_child(controls)
