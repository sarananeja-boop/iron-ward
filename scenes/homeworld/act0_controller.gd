extends Node3D


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_M:
		get_tree().change_scene_to_file("res://scenes/hub/star_map_menu.tscn")
