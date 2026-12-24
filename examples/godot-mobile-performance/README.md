# Mobile performance example: bullet pooling and MultiMesh

Measure first. These changes are only worth making if the profiler shows instantiation, draw calls or per-frame script work as a real cost on the target phone.

## Before

- `bullet_spawner.gd` instantiates a new bullet per shot and duplicates a material for each one. It also searches the "enemies" group and rebuilds a label string every frame.
- `enemy_group.gd` creates 500 separate `MeshInstance3D` nodes and leaves an empty `_process()` running.

## After

- `bullet_pool.gd` creates a fixed pool once, reuses hidden bullets, disables inactive bullets with `process_mode = PROCESS_MODE_DISABLED`, fires from input events, and updates the label only when the enemy count changes.
- `bullet.gd` is the pooled bullet: it moves with `delta`, resets its age when reused, and returns itself to the pool when its lifetime ends.
- `enemy_group.gd` draws all instances with one `MultiMeshInstance3D`.
- `arena.tscn` uses `MultiMeshInstance3D` for the enemy group and marks the label as a unique name.

## What to measure

| Metric | Before | After |
|---|---|---|
| Draw calls | record | record |
| Process time | record | record |
| Frame spikes when shooting | record | record |

Fill in real numbers from the target device. Do not assume an improvement.
