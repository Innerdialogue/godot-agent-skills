class_name HUD
extends CanvasLayer

@onready var score_label: Label = %ScoreLabel

var score: int = 0

func add_score(points: int) -> void:
	score += points
	score_label.text = str(score)
