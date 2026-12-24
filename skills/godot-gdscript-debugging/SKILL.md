---
name: godot-gdscript-debugging
description: "Use this when a Godot 4 GDScript project runs but misbehaves: null instance or invalid get_index errors, signals that fire twice or never, @onready or lifecycle ordering bugs, nodes used after queue_free(), timers or movement that depend on frame rate, or scene-change crashes. Reproduce, isolate the root cause with evidence, then fix and add a regression check. Not for parse errors reported before the game starts."
---

# Godot 4 GDScript Debugging

Find the **root cause** before changing code. Work in this order: **reproduce, read the error, isolate, state the invariant, fix one cause, verify, add a regression check.** Do not guess-and-patch.

## 1. Reproduce first

- [ ] Write down the exact steps, scene and input that trigger the bug.
- [ ] Note how often it happens: always, sometimes, or once.
- [ ] Run the smallest scene that shows it (run the current scene with F6 rather than the whole game when possible).
- [ ] If you cannot reproduce it, gather more evidence (logs, a minimal test scene). Do not "fix" it.

## 2. Read the evidence before touching code

- [ ] Open the **Debugger** panel: Errors tab, stack trace, and the remote scene tree while the game runs.
- [ ] Read the full error text. Godot errors usually name the node path, the property and the line.
- [ ] Check the Output panel for earlier warnings. The first error is often the cause; later ones are fallout.
- [ ] Add targeted `print()` or `push_warning()` calls only at suspected boundaries: lifecycle callbacks, signal handlers, scene changes.

Common error messages and where to look:

| Message (typical) | Likely cause | Reference |
|---|---|---|
| `Invalid access to property or key ... on a base object of type 'Nil'` | Node path is wrong, node not yet in the tree, or node was freed | [lifecycle-and-null-nodes.md](references/lifecycle-and-null-nodes.md) |
| `Node not found: "..." (relative to "...")` | Wrong path, renamed node, or lookup before children exist | [lifecycle-and-null-nodes.md](references/lifecycle-and-null-nodes.md) |
| `Attempt to call function '...' in base 'previously freed' ...` | Held a reference to a node after `free()` or after `queue_free()` completed | [process-timing-and-lifecycle.md](references/process-timing-and-lifecycle.md) |
| `Signal ... is already connected to given callable` | Connected again on re-entry (`_enter_tree`) or in a loop | [signals.md](references/signals.md) |
| `Cannot call method ... on a null value` after a scene change | Cached node from the old scene | [process-timing-and-lifecycle.md](references/process-timing-and-lifecycle.md) |

## 3. Isolate

- [ ] Bisect: disable or bypass half of the suspected code (a signal connection, a child node, an Autoload) and re-run.
- [ ] Check lifecycle order before logic. Many "random null" bugs are ordering bugs.
- [ ] Check whether the bug depends on timing: frame rate, physics tick, `await`, timers, deferred calls.
- [ ] Check ownership: who creates the node, who frees it, who connects to it.

## 4. State the invariant

Write one sentence that is true in correct behaviour and false in the bug, for example: "`hud` is valid whenever `_on_health_changed` runs." Turn it into an assertion where possible:

```gdscript
assert(is_instance_valid(hud), "hud must be valid when health changes")
```

## 5. Fix the cause, not the symptom

- Fix the earliest point where the invariant breaks.
- Change one thing at a time.
- Do not silence errors with broad `if x == null: return` guards unless "missing" is a valid state. A guard can hide the real ordering bug.
- Do not refactor unrelated code in the same change.

## 6. Verify and guard against regression

- [ ] Re-run the original reproduction steps. The bug must be gone.
- [ ] Re-run nearby flows: scene reloads, pause and resume, restart after game over.
- [ ] Check the Debugger for new errors or warnings.
- [ ] Add a regression check where practical: an assertion, a small test scene, or an automated test if the project uses a test framework.
- [ ] Record the root cause in one or two sentences.

Full checklist: [root-cause-verification.md](references/root-cause-verification.md).

## Decision checklist by symptom

- **Null or missing node** -> Was it looked up too early (`_init`), with a wrong path, or after being freed? See [lifecycle-and-null-nodes.md](references/lifecycle-and-null-nodes.md).
- **Handler runs twice / never / after the object is gone** -> Check connection count, connection flags and lifetime. See [signals.md](references/signals.md).
- **Jitter, speed depends on FPS, objects linger one frame** -> Check `_process` vs `_physics_process`, `delta` use, and `queue_free()` timing. See [process-timing-and-lifecycle.md](references/process-timing-and-lifecycle.md).
- **Crash during scene change or spawn** -> Check deferred operations and nodes removed while being iterated. See [lifecycle-and-null-nodes.md](references/lifecycle-and-null-nodes.md).

## Anti-patterns

- Adding null checks everywhere instead of finding why the value is null.
- Using `call_deferred()` to "make it work" without knowing which ordering problem it hides.
- Connecting signals in `_enter_tree()` and never checking for duplicates.
- Keeping node references across scene changes.
- Fixing frame-rate-dependent movement by hard-coding a frame rate.
- Declaring the bug fixed without re-running the reproduction.

## Stop rules

- Stop and report instead of guessing when you cannot reproduce the bug.
- Stop when the fix would change the save format, public APIs or unrelated systems; report the finding first.
- Stop when the same symptom returns after two different fixes: your root cause is wrong, go back to step 3.
- Stop when the error comes from an engine or plugin bug you cannot confirm; report the evidence.

## Examples

- Before: [health_bar.gd](../../examples/godot-gdscript-debugging/before/health_bar.gd), [spawner.gd](../../examples/godot-gdscript-debugging/before/spawner.gd), [health_bar.tscn](../../examples/godot-gdscript-debugging/before/health_bar.tscn)
- After: [health_bar.gd](../../examples/godot-gdscript-debugging/after/health_bar.gd), [spawner.gd](../../examples/godot-gdscript-debugging/after/spawner.gd), [health_bar.tscn](../../examples/godot-gdscript-debugging/after/health_bar.tscn)
- Walkthrough: [README.md](../../examples/godot-gdscript-debugging/README.md)
