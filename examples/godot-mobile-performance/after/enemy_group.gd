extends MultiMeshInstance3D

## Many identical meshes drawn with one MultiMeshInstance3D.

@export var enemy_mesh: Mesh
@export var count: int = 500

func _ready() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = enemy_mesh
	mm.instance_count = count
	for i: int in count:
		var t := Transform3D(Basis(), Vector3(randf() * 50.0, 0.0, randf() * 50.0))
		mm.set_instance_transform(i, t)
	multimesh = mm
