class_name QuestObjectiveData
extends Resource

enum ObjectiveType {
	REACH_ZONE,
	INTERACT_BEACON,
	DEFEAT_BOSS,
	TALK_NPC,
	COLLECT_ITEM,
	CUSTOM_FLAG
}

@export var objective_id: StringName = &""
@export var description: String = ""
@export var type: ObjectiveType = ObjectiveType.REACH_ZONE
@export var target_id: StringName = &""
@export var required_count: int = 1
@export var is_optional: bool = false
