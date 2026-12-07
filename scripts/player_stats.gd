class_name PlayerStats
extends Resource

@export_group("Movement")
@export var move_speed: float = 7.5
@export var sprint_speed: float = 11.0
@export var acceleration: float = 14.0
@export var rotation_speed: float = 14.0

@export_group("Quickstep Dodge")
@export var dodge_speed: float = 18.5
@export var dodge_duration: float = 0.26
@export var dodge_cooldown: float = 0.28
@export var dodge_stamina_cost: float = 14.0

@export_group("Melee & Deflect")
@export var human_damage: float = 16.0
@export var human_posture_damage: float = 20.0
@export var human_stamina_cost: float = 10.0
@export var alien_damage: float = 28.0
@export var alien_posture_damage: float = 34.0
@export var alien_stamina_cost: float = 20.0
@export var deflect_window: float = 0.24
@export var deflect_posture_reflect: float = 38.0
@export var siphon_per_hit: float = 12.0

@export_group("Awakening Surge")
@export var awakening_per_hit: float = 12.0
@export var awakening_per_deflect: float = 18.0
@export var awakening_duration: float = 10.0

@export_group("Vitals")
@export var max_health: float = 120.0
@export var max_posture: float = 100.0
@export var max_stamina: float = 100.0
@export var stamina_regen_rate: float = 32.0
@export var stamina_regen_delay: float = 0.65
