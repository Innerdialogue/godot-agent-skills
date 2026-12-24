extends Node2D

# BUGS:
# 1. Spawned enemies move by a fixed number of pixels per frame.
# 2. After a delay, the enemy is used even if it was freed in the meantime.
# 3. Enemies are removed with queue_free(), but counted as gone immediately.

@export var enemy_scene: PackedScene
var enemies := []

func spawn():
	var e = enemy_scene.instantiate()
	add_child(e)
	enemies.append(e)
	await get_tree().create_timer(2.0).timeout
	e.flash()  # e may have been freed during the 2 seconds

func _process(delta):
	for e in enemies:
		e.position.x += 2  # 2 px per frame: faster on high-FPS devices

func clear_all():
	for e in enemies:
		e.queue_free()
	print("alive: ", get_child_count())  # still counts enemies until frame end
	enemies.clear()
