class_name CombatHit
extends Resource

@export var damage: float = 15.0
@export var posture_damage: float = 18.0
@export var knockback: float = 4.0
@export var hit_stop: float = 0.05
@export var is_alien_energy: bool = false
var attacker: Node3D = null
var hit_position: Vector3 = Vector3.ZERO
