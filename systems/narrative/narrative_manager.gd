extends Node

signal quest_started(quest_id: StringName)
signal quest_objective_updated(quest_id: StringName, objective_id: StringName, current: int, required: int)
signal quest_completed(quest_id: StringName)
signal tracked_quest_changed(quest_id: StringName)
signal lore_unlocked(lore_entry: LoreEntry)
signal planet_unlocked(planet_id: StringName)
signal story_flag_changed(flag_id: StringName, value: bool)

var registered_quests: Dictionary = {}
var registered_planets: Dictionary = {}
var registered_lore: Dictionary = {}

var active_quests: Dictionary = {}
var completed_quests: Array[StringName] = []
var unlocked_lore: Array[StringName] = []
var unlocked_planets: Array[StringName] = []
var story_flags: Dictionary = {}
var tracked_quest_id: StringName = &""


func register_quest(quest: QuestData) -> void:
	if quest == null or quest.quest_id == &"":
		return
	registered_quests[quest.quest_id] = quest
	if quest.auto_start_when_unlocked and _prerequisites_met(quest):
		start_quest(quest.quest_id)


func register_planet(planet: PlanetData) -> void:
	if planet == null or planet.planet_id == &"":
		return
	registered_planets[planet.planet_id] = planet
	evaluate_planet_unlocks()


func start_quest(quest_id: StringName) -> void:
	if active_quests.has(quest_id) or quest_id in completed_quests:
		return
	if not registered_quests.has(quest_id):
		return
	var quest: QuestData = registered_quests[quest_id]
	var progress: Dictionary = {}
	for obj: QuestObjectiveData in quest.objectives:
		progress[obj.objective_id] = 0
	active_quests[quest_id] = progress
	if tracked_quest_id == &"":
		tracked_quest_id = quest_id
		tracked_quest_changed.emit(tracked_quest_id)
	quest_started.emit(quest_id)


func report_event(type: QuestObjectiveData.ObjectiveType, target_id: StringName, amount: int = 1) -> void:
	var to_complete: Array[StringName] = []
	for quest_id: StringName in active_quests.keys():
		var quest: QuestData = registered_quests[quest_id]
		var progress: Dictionary = active_quests[quest_id]
		var changed := false
		for obj: QuestObjectiveData in quest.objectives:
			if obj.type == type and obj.target_id == target_id:
				var cur: int = progress.get(obj.objective_id, 0)
				if cur < obj.required_count:
					cur = mini(obj.required_count, cur + amount)
					progress[obj.objective_id] = cur
					changed = true
					quest_objective_updated.emit(quest_id, obj.objective_id, cur, obj.required_count)
		if changed and _all_required_objectives_done(quest, progress):
			to_complete.append(quest_id)

	for q_id: StringName in to_complete:
		_complete_quest(q_id)


func unlock_lore(entry: LoreEntry) -> void:
	if entry == null or entry.lore_id == &"":
		return
	registered_lore[entry.lore_id] = entry
	if entry.lore_id in unlocked_lore:
		return
	unlocked_lore.append(entry.lore_id)
	if entry.grants_story_flag != &"":
		set_flag(entry.grants_story_flag, true)
	lore_unlocked.emit(entry)


func set_flag(flag_id: StringName, value: bool = true) -> void:
	story_flags[flag_id] = value
	story_flag_changed.emit(flag_id, value)
	evaluate_planet_unlocks()


func has_flag(flag_id: StringName) -> bool:
	return story_flags.get(flag_id, false)


func is_quest_completed(quest_id: StringName) -> bool:
	return quest_id in completed_quests


func evaluate_planet_unlocks() -> void:
	for p_id: StringName in registered_planets.keys():
		if p_id in unlocked_planets:
			continue
		var planet: PlanetData = registered_planets[p_id]
		if PlanetProgressionService.is_planet_unlocked(planet, self):
			unlocked_planets.append(p_id)
			planet_unlocked.emit(p_id)


func _prerequisites_met(quest: QuestData) -> bool:
	for req_id: StringName in quest.prerequisite_quest_ids:
		if not is_quest_completed(req_id):
			return false
	return true


func _all_required_objectives_done(quest: QuestData, progress: Dictionary) -> bool:
	for obj: QuestObjectiveData in quest.objectives:
		if obj.is_optional:
			continue
		if progress.get(obj.objective_id, 0) < obj.required_count:
			return false
	return true


func _complete_quest(quest_id: StringName) -> void:
	if not active_quests.has(quest_id):
		return
	active_quests.erase(quest_id)
	if not (quest_id in completed_quests):
		completed_quests.append(quest_id)
	var quest: QuestData = registered_quests[quest_id]
	for flag_id: StringName in quest.set_story_flags:
		set_flag(flag_id, true)
	quest_completed.emit(quest_id)
	if quest.next_quest_id != &"":
		start_quest(quest.next_quest_id)
	evaluate_planet_unlocks()


func serialize() -> Dictionary:
	return {
		"completed_quests": completed_quests.map(func(s: StringName) -> String: return String(s)),
		"unlocked_lore": unlocked_lore.map(func(s: StringName) -> String: return String(s)),
		"unlocked_planets": unlocked_planets.map(func(s: StringName) -> String: return String(s)),
		"story_flags": story_flags.duplicate(),
		"tracked_quest_id": String(tracked_quest_id),
	}
