class_name LoreEntry
extends Resource

enum LoreCategory {
	HOMEWORLD_ARCHIVE,
	CLAN_HISTORY,
	RIVAL_CLAN_INTEL,
	CREATOR_ENTITY,
	BESTIARY
}

@export var lore_id: StringName = &""
@export var title: String = ""
@export var category: LoreCategory = LoreCategory.HOMEWORLD_ARCHIVE
@export var planet_id: StringName = &""
@export var sort_order: int = 0
@export_multiline var short_excerpt: String = ""
@export_multiline var full_body: String = ""
@export var voice_or_sfx: AudioStream = null
@export var grants_story_flag: StringName = &""
