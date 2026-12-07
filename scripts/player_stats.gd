class_name PlayerStats
extends Resource

@export_group("Movement")
@export var move_speed: float = 7.5
@export var sprint_speed: float = 11.0
@export var acceleration: float = 14.0
@export var rotation_speed: float = 12.0

@export_group("Quickstep Dodge")
@export var dodge_speed: float = 18.0
@export var dodge_duration: float = 0.28
@export var dodge_cooldown: float = 0.35
@export var dodge_stamina_cost: float = 15.0

@export_group("Vitals")
@export var max_health: float = 100.0
@export var max_stamina: float = 100.0
@export var stamina_regen_rate: float = 28.0
@export var stamina_regen_delay: float = 0.8
