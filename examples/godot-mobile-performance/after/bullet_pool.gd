extends Node2D

## Pooled bullets: instances are created once and reused.
## Measure before and after on the target device.

@export var bullet_scene: PackedScene
@export var pool_size: int = 64

@onready var label: Label = %Label

var _pool: Array[Node2D] = []
var _enemy_count: int = -1

func _ready() -> void:
	for i: int in pool_size:
		var b: Node2D = bullet_scene.instantiate() as Node2D
		b.set("pool_owner", self)
		add_child(b)
		release(b)
		_pool.append(b)
	# Event-driven UI: recount only when nodes enter or leave the tree.
	get_tree().node_added.connect(_on_tree_changed)
	get_tree().node_removed.connect(_on_tree_changed)
	_refresh_enemy_count()
	# No per-frame work needed in the pool itself.
	set_process(false)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		fire()

func fire() -> void:
	for b: Node2D in _pool:
		if not b.visible:
			b.global_position = global_position
			b.call("reset")
			b.visible = true
			b.process_mode = Node.PROCESS_MODE_INHERIT
			return
	# Pool exhausted: skip the shot or grow the pool, depending on design.

func release(b: Node2D) -> void:
	b.visible = false
	b.process_mode = Node.PROCESS_MODE_DISABLED

func _on_tree_changed(_node: Node) -> void:
	_refresh_enemy_count()

func _refresh_enemy_count() -> void:
	var count: int = get_tree().get_nodes_in_group("enemies").size()
	if count != _enemy_count:
		_enemy_count = count
		label.text = "Enemies: %d" % count
