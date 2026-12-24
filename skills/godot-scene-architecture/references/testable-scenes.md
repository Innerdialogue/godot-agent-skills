# Testable Scene Boundaries

A scene is **self-contained** when it can be instanced anywhere, and ideally run alone with F6 (Run Current Scene), without errors.

## Rules

- Define inputs: `@export` properties and setup methods.
- Define outputs: signals.
- Do not require a specific parent.
- Do not require Autoloads for core behaviour; if one is used, guard it or inject an alternative.
- Provide sensible defaults so the scene runs with no configuration.

## Fallback defaults

```gdscript
@export var stats: EnemyStats

func _ready() -> void:
    if stats == null:
        stats = EnemyStats.new()  # defaults so the scene runs standalone
    health = stats.max_health
```

## Injected dependencies

```gdscript
func setup(target: Node2D) -> void:
    _target = target
```

When run alone, the scene can create a simple stand-in target if none was provided.

## Checking boundaries

- [ ] Run the scene alone with F6. No errors in the Debugger.
- [ ] Instance it in a different parent. It still works.
- [ ] Its outputs are signals that a test script can connect to.
- [ ] Its behaviour can be driven by calling methods, without simulating user input through the whole game.

## Lightweight verification

A small test scene can instance the scene, call its methods, and assert on signals:

```gdscript
extends Node

func _ready() -> void:
    var enemy: Enemy = preload("res://enemy.tscn").instantiate()
    add_child(enemy)
    enemy.died.connect(func(points: int) -> void: assert(points == 5))
    enemy.take_damage(999)
```

If the project uses a testing framework, put the same checks there.
