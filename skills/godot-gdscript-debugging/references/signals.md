# Signal Lifecycle Bugs

## Godot 4 syntax

```gdscript
button.pressed.connect(_on_button_pressed)
health_changed.connect(_on_health_changed)
timer.timeout.connect(_on_timeout.bind(spawn_id))
```

The Godot 3 form `connect("pressed", self, "_on_button_pressed")` is legacy. Use the callable form in Godot 4.

## Checklist

- [ ] Is the signal connected exactly once? Print or check with `is_connected()`.
- [ ] Is the connection made in a callback that can run more than once (`_enter_tree()`, a setup function called repeatedly)?
- [ ] Does the handler still make sense if the emitter or receiver has been freed or left the tree?
- [ ] Is a lambda used? Lambdas capture variables; a captured node may be freed later.
- [ ] Are signals connected in the editor (Node dock) **and** again in code?

## Common bugs

### Duplicate connections

Connecting in `_enter_tree()` adds a new connection every time the node re-enters the tree unless it is disconnected. Godot reports an error if the same callable is connected twice to the same signal.

```gdscript
func _enter_tree() -> void:
    if not GameState.level_loaded.is_connected(_on_level_loaded):
        GameState.level_loaded.connect(_on_level_loaded)

func _exit_tree() -> void:
    if GameState.level_loaded.is_connected(_on_level_loaded):
        GameState.level_loaded.disconnect(_on_level_loaded)
```

Or connect once in `_ready()`.

### Connections to Autoloads

Autoloads live for the whole game. A node that connects to an Autoload signal and is later freed is disconnected automatically when freed, but a node removed from the tree **without** being freed keeps its connection and can still receive calls. Disconnect in `_exit_tree()` if a removed node must not react.

### CONNECT_ONE_SHOT

```gdscript
area.body_entered.connect(_on_first_body, CONNECT_ONE_SHOT)
```

The connection is removed after it fires once. Use it for "first time only" events instead of manual flags. Do not expect it to fire again after a restart unless you reconnect.

### CONNECT_DEFERRED

`CONNECT_DEFERRED` runs the handler on idle time. Use it when the handler changes the tree or physics state in a way that is unsafe during emission.

### Freed targets

Signals from freed objects cannot fire, and connections are cleaned up when objects are freed. The danger is the opposite: a handler that runs and then uses **another** stored reference that has been freed. Guard stored references with `is_instance_valid()`.

### Lambdas

```gdscript
button.pressed.connect(func() -> void: open_panel(panel_id))
```

Lambdas are convenient but harder to disconnect by name. Prefer named methods when you need to disconnect.

## Debugging steps

1. Find every place the signal is connected (code and editor).
2. Add a counter or print in the handler to see how many times it runs.
3. Check the lifetime of emitter and receiver: created, removed, freed, re-added.
4. Fix the connection site or lifetime, then re-test scene reload and restart.
