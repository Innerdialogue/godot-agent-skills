extends Control

# BUGS:
# 1. Looks up children in _init(), before they exist.
# 2. Connects to an Autoload-style signal in _enter_tree(), so re-entering the
#    tree connects again (duplicate connection error, or handler runs twice).
# 3. Godot 3 signal syntax.

var label
var bar

func _init():
	label = $Label
	bar = $ProgressBar

func _enter_tree():
	Player.connect("health_changed", self, "_on_health_changed")

func _on_health_changed(current, maximum):
	bar.max_value = maximum
	bar.value = current
	label.text = str(current) + " / " + str(maximum)
