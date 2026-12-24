# _process vs _physics_process, Delta, and Freeing Nodes

## Which callback

| Callback | Runs | Use for |
|---|---|---|
| `_process(delta)` | Once per rendered frame, variable rate | Visual updates, UI, timers that follow display |
| `_physics_process(delta)` | Fixed rate (physics ticks per second project setting, 60 by default) | Movement of physics bodies, collision-related logic |

Rules:

- Move `CharacterBody2D` / `CharacterBody3D` and call `move_and_slide()` in `_physics_process()`.
- Read input that triggers physics actions consistently; mixing reads across both callbacks can drop or duplicate one-frame actions.
- Do not do heavy work in either callback. See the mobile performance skill.

## Delta misuse

- `delta` is the time in seconds since the last call of that callback. Multiply speeds by `delta` to make motion frame-rate independent.
- Do not multiply by `delta` twice (for example, a helper already applies it).
- Do not use `delta` from `_process()` inside physics logic; inside `_physics_process()`, `delta` is the fixed physics step.
- Lerping with a constant factor per frame (`lerp(a, b, 0.1)`) is frame-rate dependent. Use a delta-based factor if the result must be consistent.

## queue_free() vs free() vs is_instance_valid()

- `queue_free()` marks the node for deletion at the end of the frame. The node still exists and can still run code until then.
- `free()` deletes immediately. Any later use is an error ("previously freed").
- `is_instance_valid(obj)` returns `false` if the object has been freed.
- `is_queued_for_deletion()` tells you whether `queue_free()` was already called.

Traps:

- Calling `queue_free()` twice is harmless, but logic that assumes the node is gone right away is wrong. Disable processing or collisions if the node must stop acting this frame.
- Iterating over children and freeing them: collect them first or use `queue_free()`.
- Awaiting a signal on a node that gets freed: check validity after `await`.

```gdscript
await get_tree().create_timer(0.5).timeout
if not is_instance_valid(target):
    return
target.hit()
```

## Scene-tree lifecycle traps

- `remove_child()` takes a node out of the tree without freeing it. It keeps its script state and signal connections.
- Re-adding a removed node calls `_enter_tree()` again, but not `_ready()`.
- Nodes outside the tree do not receive `_process()` or `_physics_process()`.
- `get_tree()` returns `null` when the node is not inside the tree.
- Changing the parent (`reparent()`) triggers exit and enter callbacks.

## Debugging steps

1. Decide whether the symptom is visual (frame) or physical (tick).
2. Log `Engine.get_frames_per_second()` if behaviour changes with frame rate.
3. Check for missing or doubled `delta`.
4. For "previously freed" errors, find who frees the node and who still holds it.
