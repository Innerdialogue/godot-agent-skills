# Scene architecture example: enemy, HUD and level

## Before

- `enemy.gd` calls `get_node("../../HUD")`. Moving the enemy to another depth breaks it.
- It calls `get_parent().get_parent().enemy_killed(self)`, so it depends on its grandparent's type and layout.
- Stats are hard-coded.

## After

- `enemy_stats.gd`: an `EnemyStats` Resource holds shared configuration, treated as read-only at runtime.
- `enemy.gd`: the enemy takes `stats` via `@export`, falls back to defaults so it runs alone with F6, and emits `died(points)` and `health_changed`.
- `hud.gd`: the HUD exposes `add_score()` and uses `%ScoreLabel` inside its own scene.
- `main.gd`: the level coordinator connects each enemy's `died` signal to the HUD. Signal up, call down.
- `main.tscn`: coordinator nodes are marked as unique names.

## What changed in coupling

| Before | After |
|---|---|
| Enemy knows HUD path | Enemy emits `died` |
| Enemy knows grandparent | Coordinator listens |
| Hard-coded stats | `EnemyStats` Resource |
| Depends on tree layout | Runs alone with defaults |
