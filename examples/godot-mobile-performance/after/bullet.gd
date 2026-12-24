extends Node2D

## Pooled bullet. The pool sets pool_owner after instancing.
## The bullet's material is shared, not duplicated.

@export var speed: float = 600.0
@export var lifetime: float = 2.0

var pool_owner: Node = null
var _age: float = 0.0

func reset() -> void:
	_age = 0.0

func _process(delta: float) -> void:
	position.x += speed * delta
	_age += delta
	if _age >= lifetime and pool_owner != null:
		pool_owner.release(self)
