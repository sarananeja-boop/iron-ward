extends Node3D

## Drives natural flickering firelight on a courtyard iron brazier.

@export var base_energy: float = 4.6
@export var flicker_amplitude: float = 1.15
@export var flicker_speed: float = 9.5

var fire_light: OmniLight3D = null
var _phase: float = 0.0


func _ready() -> void:
	_phase = randf_range(0.0, TAU)
	fire_light = get_node_or_null("FireLight") as OmniLight3D


func _process(delta: float) -> void:
	if fire_light == null:
		fire_light = get_node_or_null("FireLight") as OmniLight3D
		if fire_light == null:
			return
	_phase += delta * flicker_speed
	var wave := sin(_phase) * 0.55 + sin(_phase * 2.37 + 1.1) * 0.3 + sin(_phase * 4.91) * 0.15
	fire_light.light_energy = maxf(1.5, base_energy + wave * flicker_amplitude)
