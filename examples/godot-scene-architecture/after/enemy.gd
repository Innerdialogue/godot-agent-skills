class_name Enemy
extends CharacterBody2D

## Self-contained enemy: receives stats through an export, reports events
## through signals, and never looks outside its own scene.

signal died(points: int)
signal health_changed(current: int, maximum: int)

@export var stats: EnemyStats

var health: int = 0

func _ready() -> void:
	if stats == null:
		stats = EnemyStats.new()  # defaults so the scene runs alone with F6
	health = stats.max_health

func take_damage(amount: int) -> void:
	health = maxi(health - amount, 0)
	health_changed.emit(health, stats.max_health)
	if health == 0:
		died.emit(stats.points)
		queue_free()
