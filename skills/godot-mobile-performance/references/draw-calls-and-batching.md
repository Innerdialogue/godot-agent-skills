# Draw Calls and Batching

A **draw call** is a command from the CPU to the GPU to draw something. Many small draw calls cost CPU time and can limit mobile performance.

## 2D batching

Godot batches consecutive 2D draw commands that share the same state (texture, material, blend mode and similar). Batching breaks when consecutive items differ.

Common batch breaks:

- Alternating different textures, for example sprite A, sprite B, sprite A, sprite B in draw order.
- Per-item materials or shader parameters that differ.
- Mixing `CanvasItem` types or clip/visibility changes between items.

Reductions:

- Put sprites that share a texture close together in draw order (same parent, adjacent siblings) where the design allows.
- Use texture atlases or sprite sheets so many sprites share one texture.
- Share one `Material` across items instead of duplicating it.
- Avoid unnecessary `CanvasLayer`s and overlapping full-screen elements.

## 3D

- Use `MultiMeshInstance3D` to draw many copies of the same mesh with one draw call (grass, rocks, bullets, particles of repeated geometry).
- Share meshes and materials across instances.
- Enable LOD or use simpler meshes for distant objects where appropriate.
- Reduce shadow-casting lights; shadows multiply rendering work.

## Transparency and overdraw

**Overdraw** is drawing the same pixel many times. Transparent layers (particles, glows, UI panels) are expensive on mobile GPUs because each layer costs fill rate.

- Limit large transparent particles and full-screen overlays.
- Prefer opaque materials where possible.
- Keep particle counts and sizes modest on phones.

## Checklist

- [ ] Draw call count recorded before and after.
- [ ] Repeated objects share textures, meshes and materials.
- [ ] Many identical 3D objects use `MultiMeshInstance3D`.
- [ ] Large transparent areas reduced.
