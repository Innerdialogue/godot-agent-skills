# Resource Data vs Node Trees

A **Resource** is a data container that can be saved as a `.tres` file, shared between nodes, and edited in the Inspector.

## Use Resources for

- Configuration: enemy stats, item definitions, level settings, tuning values.
- Data passed between systems without node dependencies.
- Save data structures (with care for versioning).

```gdscript
class_name EnemyStats
extends Resource

@export var max_health: int = 10
@export var speed: float = 80.0
@export var points: int = 5
```

```gdscript
@export var stats: EnemyStats
```

## Use Nodes for

- Behaviour in the scene tree: rendering, physics, input, signals tied to lifetime.

## Shared vs per-instance data

By default, nodes that reference the same `.tres` share one Resource instance. That is good for read-only configuration. It is a bug if one instance writes to it: every other instance sees the change.

Rules:

- Treat shared configuration Resources as read-only at runtime.
- If each instance needs its own mutable copy, call `duplicate()`:

```gdscript
@export var stats: EnemyStats
var runtime_stats: EnemyStats

func _ready() -> void:
    runtime_stats = stats.duplicate() as EnemyStats
```

- Or keep runtime state in plain script variables copied from the Resource:

```gdscript
var health: int

func _ready() -> void:
    health = stats.max_health
```

## duplicate() pitfalls

- `duplicate()` is shallow by default. Nested Resources and arrays may still be shared. Use `duplicate(true)` for a deep copy when nested data must be independent.
- Duplicating does not copy the file path; the copy is not linked to the `.tres`.
- `resource_local_to_scene` makes a Resource local to each scene instance, which can be an alternative to manual duplication.

## Checklist

- [ ] Config lives in Resources, not scattered constants in node scripts.
- [ ] Shared Resources are not mutated at runtime, or each instance has its own copy.
- [ ] Runtime state (health, cooldowns) is clearly separate from config.
- [ ] Nested Resources considered when duplicating.
