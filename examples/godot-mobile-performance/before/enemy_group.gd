extends Node2D

# PROBLEMS:
# - One MeshInstance3D per enemy: one draw call each.
# - _process stays enabled even though it does nothing.

@export var enemy_mesh: Mesh
@export var count := 500

func _ready():
	for i in count:
		var m = MeshInstance3D.new()
		m.mesh = enemy_mesh
		m.position = Vector3(randf() * 50.0, 0.0, randf() * 50.0)
		add_child(m)

func _process(delta):
	pass
