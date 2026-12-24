# Lifecycle Ordering, Null Nodes and Deferred Calls

## Order of callbacks

For a node added to the scene tree as part of an instantiated scene:

1. `_init()` runs when the object is constructed. **Children are not available yet** and the node is not in the tree. Do not call `get_node()` or use `$Path` here.
2. `_enter_tree()` runs when the node enters the tree. It can run **again** if the node is removed and re-added.
3. `@onready` variables are assigned just before `_ready()`.
4. `_ready()` runs once, after all children are ready (children get `_ready()` before their parent). It does **not** run again on re-entry unless you call `request_ready()`.
5. `_process()` / `_physics_process()` run each frame / physics tick while enabled and inside the tree.
6. `_exit_tree()` runs when the node leaves the tree.

Rules:

- Look up child nodes in `@onready` or `_ready()`, never in `_init()`.
- Put "connect once" setup in `_ready()`. If you connect in `_enter_tree()`, guard with `is_connected()` or disconnect in `_exit_tree()`.
- Code that must run every time the node re-enters the tree goes in `_enter_tree()`.

## Null-node traps

| Trap | Why it happens | Fix |
|---|---|---|
| `_init()` reads `$Sprite2D` | Children do not exist yet | Move to `@onready` / `_ready()` |
| Path typo or renamed node | `$HealthBar` does not match the node name | Use `%UniqueName` or fix the path; check the error's "relative to" node |
| `get_node()` on a node not in the tree | Instantiated but not yet added | Add the node first, or look up in `_ready()` |
| Exported `NodePath` never assigned | Inspector field left empty | Give a default, validate in `_ready()` with `push_error()` |
| Reference to a freed node | Node was `free()`d or `queue_free()`d earlier | Use `is_instance_valid()` before use, or clear the reference |
| Node created in code | `add_child()` not called, so `_ready()` never ran | Add it to the tree before expecting ready state |

Use `get_node_or_null()` only when absence is a legitimate state, and handle that state explicitly.

## Deferred calls

- `call_deferred("method")` or `method.call_deferred()` runs the call when the engine is idle, after the current batch of work.
- `node.set_deferred("property", value)` defers a property set.
- Use deferred calls when the tree is busy: changing collision shapes or monitoring during a physics callback, adding or removing children while the tree is being set up, or changing scenes from inside a signal handler.
- `await get_tree().process_frame` waits until the next idle frame; useful after `add_child()` when you need the new node's `_ready()` to have run.

Do not use deferred calls to paper over an unknown ordering problem. First find which callback runs too early.

## Changing scenes

- `change_scene_to_file()` / `change_scene_to_packed()` replace the current scene. Nodes from the old scene are freed.
- Clear or re-fetch any cached references to nodes in the old scene.
- Autoloads survive scene changes; regular nodes do not.
