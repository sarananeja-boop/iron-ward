class_name PlanetData
extends Resource

@export var planet_id: StringName = &""
@export var display_name: String = ""
@export var subtitle: String = ""
@export_multiline var star_map_blurb: String = ""
@export var scene_path: String = ""
@export var star_map_position: Vector2 = Vector2.ZERO
@export var accent_color: Color = Color(0.32, 0.82, 1.0)

@export_group("Unlock Requirements")
@export var unlocked_by_default: bool = false
@export var required_completed_quests: Array[StringName] = []
@export var required_story_flags: Array[StringName] = []

@export_group("Content Manifest")
@export var primary_quest_id: StringName = &""
@export var boss_flag_id: StringName = &""
