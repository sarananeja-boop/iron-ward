class_name PlanetProgressionService
extends RefCounted


static func is_planet_unlocked(planet: PlanetData, manager: Node) -> bool:
	if planet == null:
		return false
	if planet.unlocked_by_default:
		return true
	for q_id: StringName in planet.required_completed_quests:
		if not manager.is_quest_completed(q_id):
			return false
	for flag_id: StringName in planet.required_story_flags:
		if not manager.has_flag(flag_id):
			return false
	return true
