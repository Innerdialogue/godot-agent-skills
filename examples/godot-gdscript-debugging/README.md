# Debugging example: health bar and spawner

These snippets assume a `Player` Autoload that exposes `health`, `max_health` and `health_changed`.

## Before

- `health_bar.gd` reads `$Label` and `$ProgressBar` in `_init()`, before children exist, so both stay null.
- It connects `Player.health_changed` in `_enter_tree()` using Godot 3 syntax. Re-adding the node connects again.
- `spawner.gd` moves enemies by a fixed number of pixels per frame, uses an enemy after an `await` without checking it still exists, and counts children right after `queue_free()`.

## After

- `@onready` with `%UniqueName` for child lookups.
- Godot 4 callable connection made once in `_ready()`.
- Movement multiplied by `delta`, using a pixels-per-second speed.
- `is_instance_valid()` and `is_queued_for_deletion()` checks after `await`.
- Alive count taken from the tracked list.

## Root-cause notes

| Symptom | Cause | Fix |
|---|---|---|
| Null access on `bar` | Lookup in `_init()` | `@onready` |
| Handler fires twice after re-entry | Connect in `_enter_tree()` | Connect in `_ready()` |
| Speed depends on FPS | No `delta` | Multiply by `delta` |
| "Previously freed" after delay | Enemy freed during `await` | Validity check |
| Wrong alive count | `queue_free()` is deferred | Count the list |
