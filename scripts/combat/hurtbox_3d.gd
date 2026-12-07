class_name Hurtbox3D
extends Area3D

signal hit_received(hit: CombatHit)

@export var owner_node: Node3D


func _ready() -> void:
	if owner_node == null:
		owner_node = get_parent() as Node3D
	monitoring = false
	monitorable = true


func receive_hit(hit: CombatHit) -> void:
	hit_received.emit(hit)
