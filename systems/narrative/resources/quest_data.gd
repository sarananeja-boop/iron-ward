class_name QuestData
extends Resource

enum QuestCategory {
	PROLOGUE_SLICE_OF_LIFE,
	MAIN_STORY,
	PLANET_MYSTERY,
	MENTOR_MEMORY
}

@export var quest_id: StringName = &""
@export var title: String = ""
@export var category: QuestCategory = QuestCategory.MAIN_STORY
@export var planet_id: StringName = &""
@export_multiline var summary: String = ""

@export_group("Progression")
@export var prerequisite_quest_ids: Array[StringName] = []
@export var objectives: Array[QuestObjectiveData] = []
@export var auto_start_when_unlocked: bool = true

@export_group("Rewards & Triggers")
@export var unlock_lore_ids: Array[StringName] = []
@export var set_story_flags: Array[StringName] = []
@export var next_quest_id: StringName = &""
