class_name CombatHit
extends Resource

@export var damage: float = 15.0
@export var posture_damage: float = 18.0
@export var knockback: float = 4.0
@export var hit_stop: float = 0.05
@export var is_alien_energy: bool = false
@export var is_vane_stance: bool = false
@export var is_heavy: bool = false
@export var is_weapon_art: bool = false
@export var is_dodge_counter: bool = false
@export var combo_step: int = 0
@export var is_perilous_thrust: bool = false
@export var is_perilous_sweep: bool = false
@export var is_projectile: bool = false
@export var poise_break_mult: float = 1.0
var attacker: Node3D = null
var hit_position: Vector3 = Vector3.ZERO
var swing_dir: Vector3 = Vector3.RIGHT
var source_projectile: Node3D = null
