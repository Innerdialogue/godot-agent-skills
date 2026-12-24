---
name: godot-mobile-performance
description: "Use this when a Godot 4 game runs slowly, stutters, heats up or drains battery on phones, or when planning mobile performance work: low FPS, frame spikes when effects appear, too many draw calls, heavy _process or physics cost, or high memory use. Measure first with the profilers, find whether the bottleneck is CPU, GPU or memory, change one thing, and measure again on a real device."
---

# Godot 4 Mobile Performance

**Measure first, change second, measure again.** Optimise the bottleneck you measured, not the one you suspect.

## Profiler-first stop rules

- Stop and measure before changing any code for performance.
- Stop optimising when the frame time meets the target on the **target device**. Do not chase numbers on desktop or emulators.
- Do not trust desktop, editor or emulator frame rates as proof for phones. Confirm on real hardware.
- Stop if a change does not improve the measured bottleneck; revert it.
- Change one thing at a time so the effect is attributable.
- Stop and report when a fix would visibly change art direction or gameplay; ask first.

## Measure-first workflow

1. **Define the target.** For example 60 FPS means about 16.7 ms per frame; 30 FPS means about 33.3 ms.
2. **Pick the worst scene and moment.** Measure where it is slowest, on the lowest-end target phone.
3. **Use the Debugger monitors** to see FPS, frame time, process time, physics time, draw calls, object and memory counts.
4. **Use the profiler** (CPU time per function) and the **visual profiler** (CPU vs GPU time per frame stage) to classify the bottleneck.
5. **Classify:** CPU-bound (scripts, physics), GPU-bound (fill rate, overdraw, shaders), or spikes (shader compilation, loading, garbage allocations).
6. **Fix the largest cost first.**
7. **Measure again** in the same scene and conditions.

Details: [measure-first.md](references/measure-first.md).

## Decision checklist by bottleneck

- **High draw calls / GPU time** -> Check batching breaks, material variety, overdraw, too many separate meshes. See [draw-calls-and-batching.md](references/draw-calls-and-batching.md).
- **Hitch the first time an effect or object appears** -> Suspect shader compilation or loading. See [shader-compilation-stutter.md](references/shader-compilation-stutter.md).
- **High script time / periodic small spikes** -> Check per-frame allocations, unnecessary `_process()`, expensive searches. See [process-and-physics-budgets.md](references/process-and-physics-budgets.md).
- **High physics time** -> Check body counts, collision shapes, layers and masks, tick rate, sleeping bodies. See [process-and-physics-budgets.md](references/process-and-physics-budgets.md).
- **High memory / long loads / crashes on low-end phones** -> Check texture sizes, compression, mipmaps, audio loading. See [mobile-memory-budgets.md](references/mobile-memory-budgets.md).

## General mobile rules

- Prefer the Mobile renderer for 3D mobile games unless measured otherwise; the Compatibility renderer is lighter for simple 2D/3D.
- Keep lights, shadows, post-processing and transparency modest on phones.
- Disable processing on nodes that do not need it (`set_process(false)`, `set_physics_process(false)`).
- Avoid per-frame work that could be event-driven (update UI on a signal, not every frame).

## Anti-patterns

- Optimising without measuring.
- Micro-optimising GDScript while the GPU is the bottleneck.
- Instantiating and freeing many objects every second instead of pooling.
- Giving every instance its own material or shader copy.
- Creating new arrays, dictionaries or strings every frame in hot loops.
- Leaving every collision layer and mask enabled.
- Using huge uncompressed textures for small on-screen sprites.
- Judging mobile performance from desktop results.

## References

- [Measure-first workflow](references/measure-first.md)
- [Draw calls and batching](references/draw-calls-and-batching.md)
- [Shader compilation stutter](references/shader-compilation-stutter.md)
- [Process, allocations and physics budgets](references/process-and-physics-budgets.md)
- [Mobile texture and memory budgets](references/mobile-memory-budgets.md)

## Examples

- Before: [bullet_spawner.gd](../../examples/godot-mobile-performance/before/bullet_spawner.gd), [enemy_group.gd](../../examples/godot-mobile-performance/before/enemy_group.gd), [arena.tscn](../../examples/godot-mobile-performance/before/arena.tscn)
- After: [bullet_pool.gd](../../examples/godot-mobile-performance/after/bullet_pool.gd), [enemy_group.gd](../../examples/godot-mobile-performance/after/enemy_group.gd), [arena.tscn](../../examples/godot-mobile-performance/after/arena.tscn)
- Walkthrough: [README.md](../../examples/godot-mobile-performance/README.md)
