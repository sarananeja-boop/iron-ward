extends CanvasLayer

var _hp_bar: ProgressBar
var _ghost_bar: ProgressBar
var _stamina_bar: ProgressBar
var _awakening_bar: ProgressBar
var _stance_label: Label
var _injector_label: Label
var _lock_label: Label

var _boss_container: VBoxContainer
var _boss_name_label: Label
var _boss_hp_bar: ProgressBar
var _boss_posture_bar: ProgressBar

var _banner_label: Label
var _banner_timer: float = 0.0


func _ready() -> void:
	_build_ui()


func _process(delta: float) -> void:
	if _banner_timer > 0.0:
		_banner_timer -= delta
		if _banner_timer <= 0.0 and _banner_label:
			_banner_label.modulate.a = 0.0


func bind_player(player: Node) -> void:
	var hc: HealthComponent = player.get_node("HealthComponent")
	hc.health_changed.connect(_on_player_health_changed)
	hc.injectors_changed.connect(_on_injectors_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.awakening_changed.connect(_on_awakening_changed)
	player.stance_changed.connect(_on_stance_changed)
	player.combat_banner.connect(show_banner)
	player.lock_on_changed.connect(_on_lock_on_changed)

	_on_player_health_changed(hc.health, hc.ghost_health, hc.max_health)
	_on_injectors_changed(hc.injectors, hc.max_injectors)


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
	_banner_timer = 2.2


func _on_player_health_changed(current: float, ghost: float, max_val: float) -> void:
	_hp_bar.max_value = max_val
	_hp_bar.value = current
	_ghost_bar.max_value = max_val
	_ghost_bar.value = ghost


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


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Top-Left: Player Vitals
	var vitals := VBoxContainer.new()
	vitals.position = Vector2(24, 20)
	vitals.add_theme_constant_override("separation", 6)
	root.add_child(vitals)

	var hp_stack := Control.new()
	hp_stack.custom_minimum_size = Vector2(300, 18)
	vitals.add_child(hp_stack)

	_ghost_bar = _make_bar(300, 18, Color(0.95, 0.55, 0.25, 0.85), Color(0.08, 0.08, 0.1, 0.85))
	hp_stack.add_child(_ghost_bar)

	_hp_bar = _make_bar(300, 18, Color(0.76, 0.15, 0.18, 1.0), Color(0, 0, 0, 0))
	hp_stack.add_child(_hp_bar)

	_stamina_bar = _make_bar(240, 11, Color(0.22, 0.72, 0.38, 1.0), Color(0.08, 0.08, 0.1, 0.85))
	vitals.add_child(_stamina_bar)

	_awakening_bar = _make_bar(240, 10, Color(0.32, 0.82, 0.98, 1.0), Color(0.08, 0.08, 0.1, 0.85))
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

	# Top-Center: Boss Bar + Sekiro Posture Bar
	_boss_container = VBoxContainer.new()
	_boss_container.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_container.offset_left = -240
	_boss_container.offset_right = 240
	_boss_container.offset_top = 22
	_boss_container.add_theme_constant_override("separation", 5)
	_boss_container.visible = false
	root.add_child(_boss_container)

	_boss_name_label = Label.new()
	_boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name_label.add_theme_font_size_override("font_size", 16)
	_boss_name_label.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82))
	_boss_container.add_child(_boss_name_label)

	_boss_hp_bar = _make_bar(480, 16, Color(0.68, 0.12, 0.16, 1.0), Color(0.08, 0.08, 0.1, 0.88))
	_boss_container.add_child(_boss_hp_bar)

	_boss_posture_bar = _make_bar(480, 9, Color(0.96, 0.72, 0.18, 1.0), Color(0.1, 0.09, 0.08, 0.88))
	_boss_container.add_child(_boss_posture_bar)

	# Center Callout Banner
	_banner_label = Label.new()
	_banner_label.set_anchors_preset(Control.PRESET_CENTER)
	_banner_label.offset_left = -300
	_banner_label.offset_right = 300
	_banner_label.offset_top = -120
	_banner_label.offset_bottom = -70
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_font_size_override("font_size", 28)
	_banner_label.modulate.a = 0.0
	root.add_child(_banner_label)

	# Bottom-Left Controls Strip
	var controls := Label.new()
	controls.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	controls.offset_left = 24
	controls.offset_bottom = -18
	controls.offset_top = -44
	controls.text = "LMB: 3-Hit Combo | RMB: Deflect/Guard | Space: Quickstep | Q: Stance | R: Awakening | F: Heal | Tab: Lock-On | G: Respawn Boss"
	controls.add_theme_font_size_override("font_size", 12)
	controls.add_theme_color_override("font_color", Color(0.72, 0.74, 0.8, 0.85))
	root.add_child(controls)
