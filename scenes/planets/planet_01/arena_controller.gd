extends Node3D

@onready var player: Node = $Player
@onready var boss: Node = $VanguardDuelist
@onready var hud: Node = $CombatHUD


func _ready() -> void:
	hud.bind_player(player)
	hud.bind_boss(boss)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ENTER and player.is_dead:
			get_tree().reload_current_scene()
		elif event.keycode == KEY_G:
			boss.respawn()
			hud.show_banner("VANGUARD RESPAWNED", Color(0.9, 0.85, 0.75))
