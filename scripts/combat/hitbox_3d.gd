class_name Hitbox3D
extends Area3D

signal hit_landed(hurtbox: Hurtbox3D, hit: CombatHit)

var current_hit: CombatHit = null
var is_active: bool = false
var _hit_targets: Array[Node] = []


func _ready() -> void:
	monitoring = false
	monitorable = false
	area_entered.connect(_on_area_entered)


func activate(hit: CombatHit) -> void:
	current_hit = hit
	_hit_targets.clear()
	is_active = true
	set_deferred("monitoring", true)


func deactivate() -> void:
	is_active = false
	set_deferred("monitoring", false)
	_hit_targets.clear()


func _physics_process(_delta: float) -> void:
	if not is_active or current_hit == null or not monitoring:
		return
	# Catch hurtboxes already overlapping when the swing becomes active
	for area in get_overlapping_areas():
		_try_hit_area(area)


func _on_area_entered(area: Area3D) -> void:
	_try_hit_area(area)


func _try_hit_area(area: Area3D) -> void:
	if not is_active or current_hit == null:
		return
	if area is Hurtbox3D:
		var hurtbox := area as Hurtbox3D
		if hurtbox.owner_node == current_hit.attacker:
			return
		if hurtbox.owner_node in _hit_targets:
			return
		_hit_targets.append(hurtbox.owner_node)
		var hit_copy := CombatHit.new()
		hit_copy.damage = current_hit.damage
		hit_copy.posture_damage = current_hit.posture_damage
		hit_copy.knockback = current_hit.knockback
		hit_copy.hit_stop = current_hit.hit_stop
		hit_copy.is_alien_energy = current_hit.is_alien_energy
		hit_copy.attacker = current_hit.attacker
		hit_copy.hit_position = global_position
		hurtbox.receive_hit(hit_copy)
		hit_landed.emit(hurtbox, hit_copy)
