# Measure-First Workflow

## Tools in the Godot editor (while the game runs)

| Tool | Where | Shows |
|---|---|---|
| Monitors | Debugger > Monitors | FPS, process time, physics time, draw calls, objects, nodes, memory |
| Profiler | Debugger > Profiler | Time spent per script function |
| Visual Profiler | Debugger > Visual Profiler | CPU and GPU time per frame stage |
| Video RAM profiler | Debugger | Texture and buffer memory use |

Availability and exact names can vary by Godot version and renderer; check the Debugger tabs in your version.

## Steps

1. **Set a frame budget.** 60 FPS is about 16.7 ms per frame; 30 FPS is about 33.3 ms.
2. **Reproduce the slow moment** on the target phone, in the scene where it happens.
3. **Record baseline numbers:** FPS, frame time, process time, physics time, draw calls, memory.
4. **Classify the bottleneck:**
   - Process time high: scripts or engine CPU work.
   - Physics time high: too many bodies, complex shapes, or too many collision checks.
   - GPU time high while CPU is low: fill rate, overdraw, expensive shaders, shadows.
   - Draw calls high: batching breaks or many separate objects/materials.
   - Short spikes when something appears: shader compilation, resource loading, instantiation.
   - Periodic small spikes: allocations or loading.
5. **Change one thing** aimed at that bottleneck.
6. **Measure again** under the same conditions.
7. **Record before/after numbers.**

## On-device checks

- Export a build for the phone; editor runs on desktop do not represent phone GPUs, thermal limits or memory.
- Watch for thermal throttling: performance can drop after several minutes of play.
- Test on the lowest-end device you intend to support.

## Report template

```
Scene / moment:
Device:
Target frame time:
Before: FPS, frame time, process, physics, draw calls, memory
Bottleneck class:
Change:
After: same metrics
```
