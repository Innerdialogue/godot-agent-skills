# Shader Compilation Stutter

When a material or shader is first drawn, the engine and GPU driver may need to compile a pipeline for it. That can cause a visible hitch the first time an effect, enemy or particle appears.

## Symptoms

- A short freeze the first time an object or effect shows up.
- The hitch does not repeat for the same object afterwards in the same session.
- Frame spikes line up with spawning or showing new visuals.

## Prevention

- **Pre-warm during loading:** while a loading screen is visible, briefly show the objects, particles and effects that will appear in gameplay, ideally where they are hidden or behind the loading screen, then remove them.
- **Pre-emit particles:** start particle systems briefly during loading so their materials are compiled.
- **Keep materials stable:** avoid creating new `ShaderMaterial`s or changing shader code at runtime.
- **Share materials:** reuse material resources rather than duplicating them per instance.
- **Load in advance:** `ResourceLoader.load_threaded_request()` can load resources in the background during loading screens.

## Shader tips for mobile

- Keep shaders simple; avoid heavy loops and many texture samples on mobile.
- Prefer built-in material features over custom shaders when they suffice.
- Test on real devices: driver behaviour differs between GPUs.

## Checklist

- [ ] Hitches reproduced and timed on device.
- [ ] Objects/effects that appear later are shown during loading.
- [ ] No runtime material or shader creation in gameplay hot paths.
- [ ] Re-tested: first appearance no longer hitches.
