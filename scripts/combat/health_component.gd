class_name HealthComponent
extends Node

signal health_changed(current: float, ghost: float, max_val: float)
signal posture_changed(current: float, max_val: float)
signal posture_broken()
signal injectors_changed(current: int, max_val: int)
signal died()

@export var max_health: float = 100.0
@export var max_posture: float = 100.0
@export var posture_decay_rate: float = 16.0
@export var posture_decay_delay: float = 2.2
@export var siphon_window_duration: float = 3.0
@export var ghost_decay_rate: float = 25.0
@export var max_injectors: int = 4

var health: float = 100.0
var ghost_health: float = 100.0
var posture: float = 0.0
var injectors: int = 4

var _siphon_timer: float = 0.0
var _posture_timer: float = 0.0
var _is_dead: bool = false


func _ready() -> void:
	reset()


func reset() -> void:
	_is_dead = false
	health = max_health
	ghost_health = max_health
	posture = 0.0
	injectors = max_injectors
	_siphon_timer = 0.0
	_posture_timer = 0.0
	health_changed.emit(health, ghost_health, max_health)
	posture_changed.emit(posture, max_posture)
	injectors_changed.emit(injectors, max_injectors)


func _process(delta: float) -> void:
	if _is_dead:
		return

	# Bloodborne Siphon Ghost-HP decay
	if ghost_health > health:
		if _siphon_timer > 0.0:
			_siphon_timer -= delta
		else:
			ghost_health = maxf(health, ghost_health - ghost_decay_rate * delta)
			health_changed.emit(health, ghost_health, max_health)

	# Sekiro Posture recovery
	if posture > 0.0:
		if _posture_timer > 0.0:
			_posture_timer -= delta
		else:
			posture = maxf(0.0, posture - posture_decay_rate * delta)
			posture_changed.emit(posture, max_posture)


func apply_damage(amount: float, posture_amount: float = 0.0) -> void:
	if _is_dead:
		return
	var prev_health := health
	health = maxf(0.0, health - amount)
	if amount > 0.0:
		ghost_health = maxf(ghost_health, prev_health)
		_siphon_timer = siphon_window_duration
	health_changed.emit(health, ghost_health, max_health)

	if posture_amount > 0.0:
		add_posture(posture_amount)

	if health <= 0.0:
		_is_dead = true
		ghost_health = 0.0
		health_changed.emit(0.0, 0.0, max_health)
		died.emit()


func add_posture(amount: float) -> void:
	if _is_dead:
		return
	posture = minf(max_posture, posture + amount)
	_posture_timer = posture_decay_delay
	posture_changed.emit(posture, max_posture)
	if posture >= max_posture:
		posture = 0.0
		posture_changed.emit(posture, max_posture)
		posture_broken.emit()


func siphon_heal(amount: float) -> float:
	if _is_dead or ghost_health <= health:
		return 0.0
	var recoverable := ghost_health - health
	var healed := minf(amount, recoverable)
	health = minf(max_health, health + healed)
	health_changed.emit(health, ghost_health, max_health)
	return healed


func use_injector() -> bool:
	if _is_dead or injectors <= 0 or health >= max_health:
		return false
	injectors -= 1
	var heal_amount := max_health * 0.46
	health = minf(max_health, health + heal_amount)
	ghost_health = maxf(ghost_health, health)
	health_changed.emit(health, ghost_health, max_health)
	injectors_changed.emit(injectors, max_injectors)
	return true
