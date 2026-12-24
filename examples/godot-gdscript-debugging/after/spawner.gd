extends Node2D

@export var enemy_scene: PackedScene
@export var speed: float = 120.0  # pixels per second

var enemies: Array[Node2D] = []

func spawn() -> void:
	var e: Node2D = enemy_scene.instantiate() as Node2D
	add_child(e)
	enemies.append(e)
	await get_tree().create_timer(2.0).timeout
	# The enemy may have been freed while waiting.
	if not is_instance_valid(e) or e.is_queued_for_deletion():
		return
	e.flash()

func _process(delta: float) -> void:
	# Frame-rate independent movement.
	for e: Node2D in enemies:
		if is_instance_valid(e) and not e.is_queued_for_deletion():
			e.position.x += speed * delta

func clear_all() -> void:
	for e: Node2D in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	# queue_free() deletes at the end of the frame, so count the list, not children.
	print("alive: ", enemies.size())
