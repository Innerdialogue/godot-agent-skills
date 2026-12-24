# Autoload / Singleton Restraint

An **Autoload** is a node or script Godot loads once at startup and keeps alive across scene changes (Project Settings > Globals > Autoload).

## When an Autoload is justified

- It must exist exactly once for the whole game.
- It must survive scene changes.
- Many unrelated scenes need it.
- Examples: save/load service, audio manager, scene transition manager, settings.

## When it is not

| Need | Better choice |
|---|---|
| State used only inside one level | A node in that level scene |
| Shared configuration | A `Resource` (`.tres`) loaded where needed |
| Communication between siblings | Parent coordinator wiring signals |
| Occasional global events | A small event bus `Resource` or a single small Autoload, not many |
| Helper functions | A `class_name` class with static functions |

## Problems with too many Autoloads

- Hidden dependencies: any script can reach any Autoload, so coupling is invisible.
- Order dependence: Autoloads load in list order; one reading another too early can fail.
- Hard to test: scenes run alone may still depend on global state.
- Stale state: Autoload state persists across scene reloads unless reset explicitly.

## Rules

- Keep the Autoload list short and each Autoload focused.
- Reset Autoload state explicitly when starting a new game.
- Do not store references to nodes in the current scene inside an Autoload; they are freed on scene change.
- Prefer signals from Autoloads over Autoloads calling into scenes.
- Scenes should still work if an optional Autoload is missing, or declare the dependency clearly.

## Event bus option

A small event bus exposes signals only:

```gdscript
# events.gd (Autoload named Events)
extends Node

signal score_changed(new_score: int)
signal level_completed(level_id: StringName)
```

Keep it for genuinely cross-cutting events. If only two scenes talk, wire them through their parent instead.
