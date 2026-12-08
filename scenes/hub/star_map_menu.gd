extends Control

@export var planets: Array[PlanetData] = [
	preload("res://data/planets/planet_00_homeworld.tres"),
	preload("res://data/planets/planet_01_wreckage.tres"),
	preload("res://data/planets/planet_02_outpost.tres"),
	preload("res://data/planets/planet_03_origin.tres"),
	preload("res://data/planets/planet_04_threshold.tres"),
]

var _selected_planet: PlanetData = null
var _title_label: Label
var _subtitle_label: Label
var _blurb_label: Label
var _launch_button: Button
var _status_label: Label


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_build_star_map_ui()
	if planets.size() > 0:
		_select_planet(planets[0])


func _build_star_map_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.04, 0.07, 1.0)
	add_child(bg)

	var header := Label.new()
	header.position = Vector2(40, 28)
	header.text = "STAR CHART — SELECT DESTINATION"
	header.add_theme_font_size_override("font_size", 24)
	header.add_theme_color_override("font_color", Color(0.92, 0.9, 0.86))
	add_child(header)

	# Planet Nodes
	for p: PlanetData in planets:
		var unlocked := _is_unlocked(p)
		var btn := Button.new()
		btn.position = p.star_map_position
		btn.custom_minimum_size = Vector2(210, 56)
		btn.text = p.display_name + ("" if unlocked else " [LOCKED]")
		btn.modulate = p.accent_color if unlocked else Color(0.45, 0.45, 0.5)
		btn.pressed.connect(func() -> void: _select_planet(p))
		add_child(btn)

	# Right-Side Details Panel
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -380
	panel.offset_right = -32
	panel.offset_top = 80
	panel.offset_bottom = -60
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 20)
	vbox.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.add_theme_font_size_override("font_size", 14)
	_subtitle_label.add_theme_color_override("font_color", Color(0.7, 0.78, 0.86))
	vbox.add_child(_subtitle_label)

	_blurb_label = Label.new()
	_blurb_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_blurb_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_blurb_label)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", Color(0.95, 0.72, 0.35))
	vbox.add_child(_status_label)

	_launch_button = Button.new()
	_launch_button.custom_minimum_size = Vector2(0, 48)
	_launch_button.text = "TRAVEL TO WORLD"
	_launch_button.pressed.connect(_on_launch_pressed)
	vbox.add_child(_launch_button)


func _is_unlocked(planet: PlanetData) -> bool:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		return PlanetProgressionService.is_planet_unlocked(planet, nm)
	return planet.unlocked_by_default


func _select_planet(planet: PlanetData) -> void:
	_selected_planet = planet
	_title_label.text = planet.display_name
	_subtitle_label.text = planet.subtitle
	_blurb_label.text = planet.star_map_blurb
	var unlocked := _is_unlocked(planet)
	var has_scene := planet.scene_path != "" and ResourceLoader.exists(planet.scene_path)
	_launch_button.disabled = not (unlocked and has_scene)
	if not unlocked:
		_status_label.text = "LOCKED — Defeat the previous world's boss to unlock."
	elif not has_scene:
		_status_label.text = "IN DEVELOPMENT — Scene not yet built."
	else:
		_status_label.text = "READY FOR TRANSIT"


func _on_launch_pressed() -> void:
	if _selected_planet and _selected_planet.scene_path != "":
		get_tree().change_scene_to_file(_selected_planet.scene_path)
