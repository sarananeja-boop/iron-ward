class_name Hitbox3D
extends Area3D

signal hit_landed(hurtbox: Hurtbox3D, hit: CombatHit)
signal blade_clashed(other_hitbox: Hitbox3D, clash_point: Vector3)

const BLADE_CLASH_LAYER := 32  # Physics Layer 6 dedicated to active weapon blades

var current_hit: CombatHit = null
var is_active: bool = false
var clash_handled: bool = false
var _hit_targets: Array[Node] = []
var _last_active_time: float = -10.0


func _ready() -> void:
	collision_layer = collision_layer | BLADE_CLASH_LAYER
	collision_mask = collision_mask | BLADE_CLASH_LAYER
	monitoring = false
	monitorable = false
	area_entered.connect(_on_area_entered)


func activate(hit: CombatHit) -> void:
	current_hit = hit
	_hit_targets.clear()
	clash_handled = false
	is_active = true
	_last_active_time = Time.get_ticks_msec() / 1000.0
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)


func deactivate() -> void:
	if is_active:
		_last_active_time = Time.get_ticks_msec() / 1000.0
	is_active = false
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	_hit_targets.clear()


func was_recently_active(grace_sec: float = 0.08) -> bool:
	if is_active:
		return true
	return ((Time.get_ticks_msec() / 1000.0) - _last_active_time) <= grace_sec


func _physics_process(_delta: float) -> void:
	if not is_active or current_hit == null or not monitoring or clash_handled:
		return
	var areas := get_overlapping_areas()
	# Priority pass 1: Check weapon-on-weapon Hitbox3D clashes BEFORE body Hurtbox3D hits!
	for area in areas:
		if area is Hitbox3D:
			_try_hit_area(area)
			if clash_handled:
				return
	# Priority pass 2: Body Hurtbox3D hits
	for area in areas:
		if area is Hurtbox3D:
			_try_hit_area(area)
			if clash_handled:
				return


func _on_area_entered(area: Area3D) -> void:
	_try_hit_area(area)


func _is_perilous_hit(hit: CombatHit) -> bool:
	if hit == null:
		return false
	return hit.is_perilous_thrust or hit.is_perilous_sweep


func _copy_hit(src: CombatHit) -> CombatHit:
	var h := CombatHit.new()
	h.damage = src.damage
	h.posture_damage = src.posture_damage
	h.knockback = src.knockback
	h.hit_stop = src.hit_stop
	h.is_alien_energy = src.is_alien_energy
	h.is_vane_stance = src.is_vane_stance
	h.is_heavy = src.is_heavy
	h.is_weapon_art = src.is_weapon_art
	h.is_dodge_counter = src.is_dodge_counter
	h.combo_step = src.combo_step
	h.is_perilous_thrust = src.is_perilous_thrust
	h.is_perilous_sweep = src.is_perilous_sweep
	h.is_projectile = src.is_projectile
	h.poise_break_mult = src.poise_break_mult
	h.attacker = src.attacker
	h.hit_position = global_position
	h.swing_dir = src.swing_dir
	h.source_projectile = src.source_projectile
	return h


func _try_hit_area(area: Area3D) -> void:
	if not is_active or current_hit == null or clash_handled:
		return

	# 1. Direct physical blade-on-blade overlap (Layer 6)
	if area is Hitbox3D:
		var other := area as Hitbox3D
		if other == self or not other.is_active or other.clash_handled or other.current_hit == null:
			return
		if other.current_hit.attacker == current_hit.attacker:
			return
		if _is_perilous_hit(current_hit) or _is_perilous_hit(other.current_hit):
			return
		_execute_blade_clash(other)
		return

	# 2. Body Hurtbox3D overlap (with synchronous active-swing clash intercept!)
	if area is Hurtbox3D:
		var hurtbox := area as Hurtbox3D
		if hurtbox.owner_node == current_hit.attacker:
			return
		if hurtbox.owner_node in _hit_targets:
			return

		# Synchronous Swing-Arc Clash Guarantee: if defender is also mid-active-swing facing us, clash blades!
		if hurtbox.owner_node != null and not _is_perilous_hit(current_hit):
			var other_hb: Hitbox3D = hurtbox.owner_node.get("hitbox") as Hitbox3D
			if other_hb != null and other_hb != self and not other_hb.clash_handled and other_hb.was_recently_active(0.08):
				if other_hb.current_hit != null and not _is_perilous_hit(other_hb.current_hit):
					if _fighters_facing_each_other(current_hit.attacker, hurtbox.owner_node):
						_execute_blade_clash(other_hb)
						return

		_hit_targets.append(hurtbox.owner_node)
		var hit_copy := _copy_hit(current_hit)
		hurtbox.receive_hit(hit_copy)
		hit_landed.emit(hurtbox, hit_copy)


func _fighters_facing_each_other(a: Node3D, b: Node3D) -> bool:
	if a == null or b == null:
		return false
	var a_vis := a.get_node_or_null("Visuals") as Node3D
	var b_vis := b.get_node_or_null("Visuals") as Node3D
	var fwd_a := -(a_vis.global_transform.basis.z if a_vis else a.global_transform.basis.z)
	var fwd_b := -(b_vis.global_transform.basis.z if b_vis else b.global_transform.basis.z)
	fwd_a.y = 0.0
	fwd_b.y = 0.0
	if fwd_a.length_squared() < 0.001 or fwd_b.length_squared() < 0.001:
		return true
	return fwd_a.normalized().dot(fwd_b.normalized()) < -0.15


func _execute_blade_clash(other: Hitbox3D) -> void:
	var my_hit := current_hit
	var other_hit := other.current_hit
	clash_handled = true
	other.clash_handled = true
	deactivate()
	other.deactivate()

	var midpoint := (global_position + other.global_position) * 0.5
	blade_clashed.emit(other, midpoint)
	other.blade_clashed.emit(self, midpoint)

	var a := my_hit.attacker if my_hit else null
	var b := other_hit.attacker if other_hit else null
	if a != null and a.has_method("on_blade_clash"):
		a.on_blade_clash(b, midpoint, my_hit, other_hit)
	if b != null and b.has_method("on_blade_clash"):
		b.on_blade_clash(a, midpoint, other_hit, my_hit)
