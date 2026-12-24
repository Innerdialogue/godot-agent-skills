---
name: godot-scene-architecture
description: "Use this when designing, reviewing or refactoring a Godot 4 scene tree: brittle get_node(\"../..\") paths that break when nodes move, too many Autoloads, shared Resource data that leaks state between instances, scenes that cannot run on their own with F6, or deciding how scenes should communicate. Apply signal-up / call-down, explicit dependencies and decoupled data."
---

# Godot 4 Scene Architecture

Design scenes that are **self-contained, loosely coupled and easy to test**. A scene should work when instanced anywhere, and ideally when run alone with F6.

## Core principles

1. **Signal up, call down.** Parents call methods on their children and set their properties. Children announce events with signals and do not reach up to parents.
2. **Explicit dependencies.** A scene receives what it needs through `@export` properties or setup methods, instead of searching the tree for it.
3. **Data separate from nodes.** Put configuration and shared definitions in `Resource` files. Keep runtime state explicit.
4. **Few Autoloads.** Use an Autoload only for something that must exist exactly once and outlive scene changes.
5. **Testable boundaries.** Each scene has a clear input (exports, method calls) and output (signals).

## Decision checklist: how should A talk to B?

- [ ] Is B a child of A? **A calls B's methods directly.**
- [ ] Is B a parent or ancestor of A? **A emits a signal; B (or a coordinator) connects to it.**
- [ ] Are A and B siblings? **Their common parent connects A's signal to B's method.**
- [ ] Is B far away and long-lived (audio, save system)? Consider an event bus, but keep it small. See [autoloads.md](references/autoloads.md).
- [ ] Does A need data, not behaviour? **Pass a `Resource`.** See [resources-vs-nodes.md](references/resources-vs-nodes.md).

## Decision checklist: reviewing a scene

- [ ] Any `get_node("../...")` or `$../..` that climbs out of the scene? Replace it. See [signal-up-call-down.md](references/signal-up-call-down.md).
- [ ] Any hard-coded paths into another scene's internals (`get_node("Enemy/Sprite/AnimationPlayer")`)? Call a method on the scene root instead.
- [ ] Are node references typed (`@onready var bar: ProgressBar = %Bar`)?
- [ ] Does the scene assume a specific parent or Autoload exists? Make it optional or injected.
- [ ] Can the scene run alone with F6 without errors? See [testable-scenes.md](references/testable-scenes.md).
- [ ] Does modifying one instance change another? Check shared `Resource`s and missing `duplicate()`.

## Anti-patterns

- `get_parent().get_parent().update_score()` or `$"../../HUD"`.
- Children that know the type and layout of their parents.
- An Autoload for every system, each reading the others.
- One global "GameManager" that holds all state and UI references.
- Editing a shared `.tres` at runtime and accidentally changing it for every instance.
- Scenes that crash when run alone because they expect the main scene.

## Stop rules

- Stop restructuring when the change would alter gameplay behaviour; architecture changes should keep behaviour identical unless asked.
- Stop before introducing a new Autoload if a scene-local coordinator or passed reference works.
- Stop and report when a refactor requires changing the save format.
- Keep each refactor small enough to verify by running the affected scenes.

## References

- [Signal up, call down and safe node references](references/signal-up-call-down.md)
- [Autoload restraint](references/autoloads.md)
- [Resource data vs Node trees](references/resources-vs-nodes.md)
- [Testable scene boundaries](references/testable-scenes.md)

## Examples

- Before: [enemy.gd](../../examples/godot-scene-architecture/before/enemy.gd), [hud.gd](../../examples/godot-scene-architecture/before/hud.gd), [main.tscn](../../examples/godot-scene-architecture/before/main.tscn)
- After: [enemy.gd](../../examples/godot-scene-architecture/after/enemy.gd), [hud.gd](../../examples/godot-scene-architecture/after/hud.gd), [enemy.gd (stats resource)](../../examples/godot-scene-architecture/after/enemy_stats.gd), [main.tscn](../../examples/godot-scene-architecture/after/main.tscn)
- Walkthrough: [README.md](../../examples/godot-scene-architecture/README.md)
