extends Node2D

## Coordinator: wires child signals to other children (signal up, call down).

@onready var hud: HUD = %HUD
@onready var enemies: Node2D = %Enemies

func _ready() -> void:
	for child: Node in enemies.get_children():
		var enemy := child as Enemy
		if enemy != null:
			enemy.died.connect(_on_enemy_died)

func _on_enemy_died(points: int) -> void:
	hud.add_score(points)
