class_name PlayerStats
extends Resource

@export_group("Movement & Jump")
@export var move_speed: float = 4.6
@export var sprint_speed: float = 6.9
@export var guard_move_speed: float = 1.45
@export var acceleration: float = 16.0
@export var rotation_speed: float = 14.0
@export var jump_velocity: float = 8.4
@export var jump_gravity: float = 22.0
@export var jump_stamina_cost: float = 10.0

@export_group("Quickstep & Combat Roll")
@export var dodge_speed: float = 10.8
@export var dodge_duration: float = 0.26
@export var dodge_iframe_duration: float = 0.24
@export var dodge_cooldown: float = 0.24
@export var dodge_stamina_cost: float = 15.0
@export var roll_speed: float = 8.4
@export var roll_duration: float = 0.46
@export var roll_iframe_duration: float = 0.30
@export var roll_stamina_cost: float = 18.0

@export_group("Melee & Deflect")
@export var human_damage: float = 18.0
@export var human_posture_damage: float = 20.0
@export var human_stamina_cost: float = 11.0
@export var alien_damage: float = 30.0
@export var alien_posture_damage: float = 34.0
@export var alien_stamina_cost: float = 21.0
@export var heavy_stamina_cost: float = 26.0
@export var deflect_window: float = 0.24
@export var deflect_posture_reflect: float = 34.0
@export var siphon_per_hit: float = 13.0

@export_group("Cadence Resolve (3 Charges)")
@export var max_resolve: float = 300.0
@export var resolve_per_charge: float = 100.0
@export var resolve_per_hit: float = 10.0
@export var resolve_per_deflect: float = 36.0
@export var resolve_per_clash: float = 40.0
@export var resolve_per_mikiri: float = 55.0
@export var art_resolve_cost: float = 100.0
@export var vane_wave_resolve_cost: float = 35.0
@export var awakening_per_hit: float = 10.0
@export var awakening_per_deflect: float = 36.0
@export var awakening_duration: float = 10.0

@export_group("Vitals")
@export var max_health: float = 140.0
@export var max_posture: float = 100.0
@export var max_stamina: float = 100.0
@export var stamina_regen_rate: float = 33.0
@export var stamina_regen_delay: float = 0.55
