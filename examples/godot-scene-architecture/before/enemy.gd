extends CharacterBody2D

# PROBLEMS:
# - Climbs the tree to find the HUD, assuming a fixed layout.
# - Reaches into HUD internals.
# - Calls a method on its grandparent, assuming its type.
# - Stats are hard-coded.

var health = 10
var points = 5

func take_damage(amount):
	health -= amount
	if health <= 0:
		var hud = get_node("../../HUD")
		hud.add_score(points)
		get_parent().get_parent().enemy_killed(self)
		queue_free()
