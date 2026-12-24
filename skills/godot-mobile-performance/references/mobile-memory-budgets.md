# Mobile Texture and Memory Budgets

Low-end phones have limited RAM and GPU memory. Large textures increase memory use, loading time and download size.

## Textures

- **Size to use:** do not ship a 4096 px texture for a sprite shown at 128 px. Resize source art to the largest size it is displayed at.
- **Compression:** enable VRAM compression for textures used on the GPU. Mobile GPUs commonly support ETC2; ASTC is available on many newer devices. Check the import settings and target platform support in your Godot version.
- **Mipmaps:** generate mipmaps for textures that are drawn smaller than their source size, especially in 3D and for scaled 2D. They reduce shimmering and can improve cache use. Skip them for UI that is always drawn at native size.
- **Atlases:** packing related sprites into one atlas reduces texture switches and can help batching. Keep atlas sizes within limits supported by target devices; very large atlases can fail or waste memory on low-end GPUs.
- **Lossless vs lossy:** choose per asset; pixel art often needs lossless or nearest filtering.

## Audio

- Short, frequently played sounds (UI clicks, hits): preload and keep in memory.
- Long music tracks: stream from disk to save memory.
- Use compressed audio formats for large files where quality allows.

## Scenes and loading

- Load large resources ahead of time or in the background (`ResourceLoader.load_threaded_request()`).
- Free scenes and resources no longer needed.
- Watch for leaks: nodes removed but not freed, or references kept in Autoloads.

## Checklist

- [ ] Memory and video RAM measured on a low-end target device.
- [ ] Textures sized for their display size.
- [ ] VRAM compression enabled for GPU textures.
- [ ] Mipmaps set appropriately.
- [ ] Music streamed; short effects preloaded.
- [ ] No growing memory over long play sessions.
