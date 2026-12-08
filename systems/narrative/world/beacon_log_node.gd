extends Node3D

signal interacted(beacon_data: BeaconLogData)

@export var beacon_data: BeaconLogData

@onready var beacon_light: OmniLight3D = $OmniLight3D
@onready var interaction_area: Area3D = $InteractionArea
@onready var prompt_label: Label3D = $PromptLabel

var _player_in_range: bool = false
var _is_read: bool = false
var _vo_player: AudioStreamPlayer = null


func _ready() -> void:
	if prompt_label:
		prompt_label.visible = false
	if beacon_data and beacon_light:
		beacon_light.light_color = beacon_data.light_color_unread
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if not _player_in_range:
		return
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_E:
		_trigger_interact()


func _trigger_interact() -> void:
	if beacon_data == null:
		return
	_is_read = true
	if beacon_light:
		beacon_light.light_color = beacon_data.light_color_read
	if prompt_label:
		prompt_label.text = "[E] Replay: %s" % beacon_data.display_name
	if beacon_data.whisper_sfx != null:
		if _vo_player == null:
			_vo_player = AudioStreamPlayer.new()
			_vo_player.name = "BeaconVOPlayer"
			add_child(_vo_player)
		_vo_player.stream = beacon_data.whisper_sfx
		_vo_player.volume_db = 1.5
		_vo_player.play()
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		if beacon_data.lore_entry:
			nm.unlock_lore(beacon_data.lore_entry)
		nm.report_event(QuestObjectiveData.ObjectiveType.INTERACT_BEACON, beacon_data.beacon_id)
	interacted.emit(beacon_data)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		if prompt_label:
			var label_text := beacon_data.display_name if beacon_data else "Memory Beacon"
			prompt_label.text = ("[E] Replay: " if _is_read else "[E] Inspect: ") + label_text
			prompt_label.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		if prompt_label:
			prompt_label.visible = false
