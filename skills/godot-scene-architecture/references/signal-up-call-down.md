# Signal Up, Call Down, and Safe Node References

## The rule

- **Call down:** a parent knows its children. It calls their methods and sets their exported properties.
- **Signal up:** a child does not know who its parent is. It emits a signal when something happens.
- **Siblings:** the parent wires one sibling's signal to the other's method.

```gdscript
# child: enemy.gd
signal died(points: int)

func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        died.emit(points_value)
```

```gdscript
# parent: level.gd
func _ready() -> void:
    for enemy: Enemy in enemies:
        enemy.died.connect(_on_enemy_died)

func _on_enemy_died(points: int) -> void:
    hud.add_score(points)
```

## Why climbing paths are brittle

`get_node("../../HUD/ScoreLabel")` encodes the exact tree layout. Renaming, moving or re-instancing the scene breaks it, often only at runtime.

## Safer alternatives

### 1. Exported dependencies

```gdscript
@export var hud: HUD
```

Assign it in the Inspector. The dependency is visible and can point anywhere.

### 2. Unique names

```gdscript
@onready var score_label: Label = %ScoreLabel
```

`%ScoreLabel` finds a node marked "Access as Unique Name" within the same scene owner. It survives moving the node inside that scene. Use it for nodes inside your own scene, not to reach into other scenes.

### 3. Typed references

Type every node reference (`var hud: HUD`). Typos and wrong node types are caught earlier, and autocomplete works.

### 4. Setup methods (injection)

```gdscript
func setup(stats: EnemyStats, target: Node2D) -> void:
    _stats = stats
    _target = target
```

The spawner passes dependencies right after `instantiate()`.

## Encapsulation

Expose methods, not internals. Instead of `enemy.get_node("Sprite").modulate = Color.RED`, give the enemy `func flash() -> void`. The enemy can then change its internal layout freely.

## Checklist

- [ ] No relative paths that start with `..`.
- [ ] No paths into another scene's children.
- [ ] Children communicate upward only through signals.
- [ ] External dependencies are `@export`ed or passed in.
- [ ] References are typed.
