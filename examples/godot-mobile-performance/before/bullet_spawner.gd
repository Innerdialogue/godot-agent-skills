extends Node2D

# PROBLEMS:
# - Instantiates and frees a bullet for every shot.
# - Every bullet gets its own duplicated material.
# - Searches a group and rebuilds a label string every frame.

@export var bullet_scene: PackedScene
@export var bullet_material: ShaderMaterial

func _process(delta):
	if Input.is_action_pressed("shoot"):
		var b = bullet_scene.instantiate()
		b.material = bullet_material.duplicate()
		get_tree().current_scene.add_child(b)
		b.global_position = global_position

	var enemies = get_tree().get_nodes_in_group("enemies")
	$Label.text = "Enemies: " + str(enemies.size())
