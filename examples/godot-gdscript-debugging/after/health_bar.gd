extends Control

# Root cause 1: children were read in _init(), before they exist.
# Fix: use @onready, which is assigned just before _ready().
@onready var label: Label = %Label
@onready var bar: ProgressBar = %ProgressBar

# Root cause 2: connecting in _enter_tree() reconnected on every re-entry.
# Fix: connect once in _ready(); _ready() runs only once per node.
func _ready() -> void:
	Player.health_changed.connect(_on_health_changed)
	_on_health_changed(Player.health, Player.max_health)

func _on_health_changed(current: int, maximum: int) -> void:
	bar.max_value = maximum
	bar.value = current
	label.text = "%d / %d" % [current, maximum]
