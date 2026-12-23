extends Node

signal quest_started(quest_id: StringName)
signal quest_objective_updated(quest_id: StringName, objective_id: StringName, current: int, required: int)
signal quest_completed(quest_id: StringName)
signal tracked_quest_changed(quest_id: StringName)
signal lore_unlocked(lore_entry: LoreEntry)
signal planet_unlocked(planet_id: StringName)
signal story_flag_changed(flag_id: StringName, value: bool)

enum Act0Phase {
	MORNING_DUTIES,
	READY_FOR_TRIALS,
	COMBAT_TRIALS,
	GOLDEN_DUSK,
	ECLIPSE_CINEMATIC,
}

const QUEST_ACT0_PATH := "res://data/quests/mq_00_homeworld_vigil.tres"
const QUEST_ACT0_ID := &"mq_00_homeworld_vigil"
const AUDIO_ACT0_AMBIENT := "res://assets/audio/music/act0_valen_sunlit_ambient.wav"

var registered_quests: Dictionary = {}
var registered_planets: Dictionary = {}
var registered_lore: Dictionary = {}

var active_quests: Dictionary = {}
var completed_quests: Array[StringName] = []
var unlocked_lore: Array[StringName] = []
var unlocked_planets: Array[StringName] = []
var story_flags: Dictionary = {}
var tracked_quest_id: StringName = &""

# Persistent Act 0 Prologue State (Survives Courtyard <-> District 1 <-> District 2 transitions!)
var act0_phase: Act0Phase = Act0Phase.MORNING_DUTIES
var act0_opening_shown: bool = false
var act0_time_of_day: String = "morning"
var act0_next_spawn_id: String = "default"
var act0_weapon_sheathed: bool = true

var act0_has_oil_flasks: bool = false
var act0_done_harl_oil: bool = false
var act0_done_chime: bool = false
var act0_done_sera_morning: bool = false
var act0_sera_sidequest_active: bool = false
var act0_has_spyglass_lens: bool = false
var act0_has_spiced_cider: bool = false
var act0_done_sera_sunset_steps: bool = false
var act0_smithy_honed: bool = false
var act0_spar_done: bool = false
var act0_braziers_lit: int = 0
var act0_lit_brazier_ids: Array[String] = []
var act0_lore_read_ids: Array[String] = []

var _act0_ambient_player: AudioStreamPlayer = null
var _act0_vo_player: AudioStreamPlayer = null
var _act0_duck_timer: float = 0.0
var _act0_music_eclipse_fade: bool = false
var _transition_layer: CanvasLayer = null
var _transition_rect: ColorRect = null
var _is_transitioning: bool = false


func _process(delta: float) -> void:
	if _act0_ambient_player != null and is_instance_valid(_act0_ambient_player):
		if _act0_duck_timer > 0.0:
			_act0_duck_timer = maxf(0.0, _act0_duck_timer - delta)
		var target_db := -17.5
		if _act0_music_eclipse_fade:
			target_db = -52.0
		elif _act0_duck_timer > 0.0:
			target_db = -26.0
		_act0_ambient_player.volume_db = lerpf(_act0_ambient_player.volume_db, target_db, 4.0 * delta)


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


func ensure_act0_quest_started() -> void:
	if not registered_quests.has(QUEST_ACT0_ID) and ResourceLoader.exists(QUEST_ACT0_PATH):
		var q := load(QUEST_ACT0_PATH) as QuestData
		if q != null:
			register_quest(q)
	if registered_quests.has(QUEST_ACT0_ID):
		if not active_quests.has(QUEST_ACT0_ID) and not is_quest_completed(QUEST_ACT0_ID):
			start_quest(QUEST_ACT0_ID)
		tracked_quest_id = QUEST_ACT0_ID
		tracked_quest_changed.emit(QUEST_ACT0_ID)
	sync_act0_story_flags()


func sync_act0_story_flags() -> void:
	# Bi-directional sync between convenience Act 0 booleans and canonical story_flags
	if act0_done_harl_oil or has_flag(&"flag_act0_harl_oil"):
		act0_done_harl_oil = true
		story_flags[&"flag_act0_harl_oil"] = true
	if act0_done_chime or has_flag(&"flag_act0_chime_rung"):
		act0_done_chime = true
		story_flags[&"flag_act0_chime_rung"] = true
	if act0_done_sera_morning or has_flag(&"flag_act0_sera_met"):
		act0_done_sera_morning = true
		story_flags[&"flag_act0_sera_met"] = true
	if act0_spar_done or has_flag(&"flag_act0_spar_complete"):
		act0_spar_done = true
		story_flags[&"flag_act0_spar_complete"] = true
	if act0_done_sera_sunset_steps or has_flag(&"flag_act0_sera_sunset_pact"):
		act0_done_sera_sunset_steps = true
		story_flags[&"flag_act0_sera_sunset_pact"] = true

	# Sync quest progress dictionary so CombatHUD always renders exact [✓] state across scenes
	if active_quests.has(QUEST_ACT0_ID):
		var progress: Dictionary = active_quests[QUEST_ACT0_ID]
		if act0_done_harl_oil and int(progress.get(&"obj_act0_harl_oil", 0)) < 1:
			progress[&"obj_act0_harl_oil"] = 1
		if act0_done_chime and int(progress.get(&"obj_act0_chime", 0)) < 1:
			progress[&"obj_act0_chime"] = 1
		if act0_done_sera_morning and int(progress.get(&"obj_act0_sera_talk", 0)) < 1:
			progress[&"obj_act0_sera_talk"] = 1
		if act0_spar_done and int(progress.get(&"obj_act0_spar", 0)) < 1:
			progress[&"obj_act0_spar"] = 1


func check_act0_morning_duties_complete() -> bool:
	sync_act0_story_flags()
	if act0_phase == Act0Phase.MORNING_DUTIES and act0_done_harl_oil and act0_done_chime and act0_done_sera_morning:
		act0_phase = Act0Phase.READY_FOR_TRIALS
		act0_time_of_day = "afternoon"
		return true
	return false


func ensure_act0_ambient_music() -> void:
	_act0_music_eclipse_fade = false
	if _act0_ambient_player == null or not is_instance_valid(_act0_ambient_player):
		_act0_ambient_player = AudioStreamPlayer.new()
		_act0_ambient_player.name = "Act0PersistentAmbientMusic"
		_act0_ambient_player.volume_db = -17.5
		add_child(_act0_ambient_player)
		if ResourceLoader.exists(AUDIO_ACT0_AMBIENT):
			var st := load(AUDIO_ACT0_AMBIENT) as AudioStream
			if st is AudioStreamWAV:
				var wav := st as AudioStreamWAV
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav.loop_begin = 0
				wav.loop_end = int(wav.get_length() * float(wav.mix_rate))
			_act0_ambient_player.stream = st
	if _act0_ambient_player.stream != null and not _act0_ambient_player.playing:
		_act0_ambient_player.volume_db = -17.5
		_act0_ambient_player.play()


func stop_act0_ambient_music() -> void:
	_act0_music_eclipse_fade = false
	if _act0_ambient_player != null and is_instance_valid(_act0_ambient_player) and _act0_ambient_player.playing:
		_act0_ambient_player.stop()


func duck_act0_music(dur: float) -> void:
	_act0_duck_timer = maxf(_act0_duck_timer, dur)


func set_act0_music_eclipse_fade(active: bool) -> void:
	_act0_music_eclipse_fade = active


func _ensure_act0_vo_player() -> void:
	if _act0_vo_player == null or not is_instance_valid(_act0_vo_player):
		_act0_vo_player = AudioStreamPlayer.new()
		_act0_vo_player.name = "Act0ExclusiveVO"
		_act0_vo_player.volume_db = 4.5
		add_child(_act0_vo_player)


func stop_act0_vo() -> void:
	if _act0_vo_player != null and is_instance_valid(_act0_vo_player) and _act0_vo_player.playing:
		_act0_vo_player.stop()


func play_act0_vo_exclusive(wav_path: String, fallback_dur: float = 4.5) -> float:
	_ensure_act0_vo_player()
	stop_act0_vo()
	var dur := fallback_dur
	if wav_path != "" and ResourceLoader.exists(wav_path):
		var st := load(wav_path) as AudioStream
		if st != null:
			dur = maxf(2.0, st.get_length() + 0.35)
			_act0_vo_player.stream = st
			_act0_vo_player.play()
	duck_act0_music(dur)
	return dur


func is_scene_transitioning() -> bool:
	return _is_transitioning


func _ensure_transition_overlay() -> void:
	if _transition_layer == null or not is_instance_valid(_transition_layer):
		_transition_layer = CanvasLayer.new()
		_transition_layer.name = "Act0TransitionFadeLayer"
		_transition_layer.layer = 95
		add_child(_transition_layer)
		_transition_rect = ColorRect.new()
		_transition_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_transition_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_transition_rect.color = Color(0.0, 0.0, 0.0, 0.0)
		_transition_layer.add_child(_transition_rect)


func transition_to_scene(scene_path: String, spawn_id: String = "default", player_node: Node = null) -> void:
	if _is_transitioning or scene_path == "" or not ResourceLoader.exists(scene_path):
		return
	_is_transitioning = true
	if player_node != null and is_instance_valid(player_node):
		if player_node.get("is_weapon_sheathed") != null:
			act0_weapon_sheathed = bool(player_node.get("is_weapon_sheathed"))
		if player_node.has_method("set_input_locked"):
			player_node.call("set_input_locked", true)
	stop_act0_vo()
	act0_next_spawn_id = spawn_id
	_ensure_transition_overlay()

	var tw_out := create_tween()
	tw_out.tween_property(_transition_rect, "color:a", 1.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw_out.finished

	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_warning("[NarrativeManager] Failed to transition to %s (err=%d)" % [scene_path, err])
		_transition_rect.color.a = 0.0
		_is_transitioning = false
		return

	await get_tree().process_frame
	await get_tree().process_frame

	var tw_in := create_tween()
	tw_in.tween_property(_transition_rect, "color:a", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw_in.finished
	_is_transitioning = false


func serialize() -> Dictionary:
	return {
		"completed_quests": completed_quests.map(func(s: StringName) -> String: return String(s)),
		"unlocked_lore": unlocked_lore.map(func(s: StringName) -> String: return String(s)),
		"unlocked_planets": unlocked_planets.map(func(s: StringName) -> String: return String(s)),
		"story_flags": story_flags.duplicate(),
		"tracked_quest_id": String(tracked_quest_id),
		"act0_phase": int(act0_phase),
		"act0_opening_shown": act0_opening_shown,
		"act0_time_of_day": act0_time_of_day,
		"act0_weapon_sheathed": act0_weapon_sheathed,
		"act0_done_harl_oil": act0_done_harl_oil,
		"act0_done_chime": act0_done_chime,
		"act0_done_sera_morning": act0_done_sera_morning,
		"act0_sera_sidequest_active": act0_sera_sidequest_active,
		"act0_has_spyglass_lens": act0_has_spyglass_lens,
		"act0_has_spiced_cider": act0_has_spiced_cider,
		"act0_done_sera_sunset_steps": act0_done_sera_sunset_steps,
		"act0_smithy_honed": act0_smithy_honed,
		"act0_spar_done": act0_spar_done,
	}
