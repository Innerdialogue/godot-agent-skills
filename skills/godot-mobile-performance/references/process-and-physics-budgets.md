# _process / _physics_process Allocations and Physics Budgets

## Script cost

- `_process()` and `_physics_process()` run every frame or tick for every enabled node. Cost multiplies by node count.
- Turn processing off when idle: `set_process(false)`, `set_physics_process(false)`.
- Prefer signals, timers (`Timer` nodes) or `await` over polling every frame.
- Avoid searching the tree every frame (`get_nodes_in_group()`, `find_child()`). Cache results and update them on events.

## Allocations in hot loops

Creating new objects every frame (arrays, dictionaries, strings, lambdas, new nodes) costs time and can cause periodic spikes.

```gdscript
# Avoid: new array every frame
func _process(_delta: float) -> void:
    var nearby: Array[Node] = []
    ...
```

```gdscript
# Better: reuse a member array
var _nearby: Array[Node] = []

func _process(_delta: float) -> void:
    _nearby.clear()
    ...
```

String building in hot paths (for example updating labels every frame) should happen only when the value changes.

## Object pooling

**Pooling** reuses instances instead of creating and freeing them repeatedly. It helps for bullets, particles, damage numbers and enemies that spawn often.

- Create a fixed number of instances up front or grow on demand.
- "Despawn" by hiding the node and disabling its processing and collisions.
- "Spawn" by taking an inactive instance, resetting it, and enabling it.
- Return to the pool instead of `queue_free()`.

## Physics budgets

- Use simple collision shapes (circles, capsules, rectangles) instead of detailed polygons or concave meshes where possible.
- Set **collision layers** (what a body is on) and **collision masks** (what it scans for) precisely so unrelated objects never check each other.
- Let inactive rigid bodies **sleep**.
- Consider the physics tick rate (project setting). Lower rates reduce CPU cost but change game feel; measure and test.
- Use `Area` nodes for detection only when needed, and disable monitoring when not in use.
- Avoid moving static bodies; use `StaticBody` for non-moving geometry.

## Checklist

- [ ] Script time measured in the profiler.
- [ ] Idle nodes have processing disabled.
- [ ] No per-frame allocations in hot loops.
- [ ] Frequently spawned objects are pooled if instantiation shows up in measurements.
- [ ] Collision layers/masks are specific.
- [ ] Physics time measured before and after.
