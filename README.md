# godot-agent-skills

[![CI](https://github.com/Innerdialogue/godot-agent-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/Innerdialogue/godot-agent-skills/actions/workflows/ci.yml)

Three portable AI agent skills for Godot 4 and GDScript game development, with before/after `.gd` and `.tscn` examples and one-command installers that copy any or all of them into the skills directory of Cursor, Claude Code, Codex, or any other path.

## Skills

| Skill | What it does |
| --- | --- |
| [`godot-gdscript-debugging`](skills/godot-gdscript-debugging/SKILL.md) | Debug Godot 4 GDScript projects that run but misbehave (null or invalid node errors, signals that fire twice or never, `@onready` and lifecycle ordering, nodes used after `queue_free()`, frame-rate-dependent movement, scene-change crashes) by reproducing, isolating the root cause with evidence, fixing one cause, and adding a regression check. |
| [`godot-scene-architecture`](skills/godot-scene-architecture/SKILL.md) | Design, review, or refactor a Godot 4 scene tree: replace brittle `get_node("../..")` paths, limit Autoloads, keep shared `Resource` data from leaking state between instances, and make scenes runnable on their own with F6, using signal-up / call-down and explicit dependencies. |
| [`godot-mobile-performance`](skills/godot-mobile-performance/SKILL.md) | Improve Godot 4 mobile performance measure-first: low FPS, frame spikes, too many draw calls, shader compilation stutter, heavy `_process` or physics cost, and memory use. Find whether the bottleneck is CPU, GPU, or memory, change one thing, and measure again on a real device. |

Each skill folder contains its `SKILL.md` (YAML frontmatter with `name` and a trigger-focused `description`) and a `references/` folder with deeper guidance that an agent loads only when needed.

## Quick install

Clone this repository, then from its root:

```sh
# List the 3 skills
sh scripts/install.sh --list

# Install all 3 skills for Cursor (~/.cursor/skills, the default target)
sh scripts/install.sh --all

# Install selected skills for Claude Code (~/.claude/skills)
sh scripts/install.sh --target claude godot-gdscript-debugging scene-architecture

# Install all 3 skills for Codex (~/.codex/skills)
sh scripts/install.sh --all --target codex

# Install into any directory, or preview without writing anything
sh scripts/install.sh --all --target ./my-skills
sh scripts/install.sh --all --target cursor --dry-run
```

On Windows (PowerShell):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/install.ps1 -List
powershell -ExecutionPolicy Bypass -File scripts/install.ps1 -All
powershell -ExecutionPolicy Bypass -File scripts/install.ps1 -Target claude -Skills godot-gdscript-debugging,scene-architecture
```

Each skill is copied as `skills/<name>/` into `<target>/<name>/`, keeping its `SKILL.md` and `references/` together. If `<target>/<name>/` already exists, it is replaced with the version from this repository. Skills can be named in full (`godot-gdscript-debugging`) or by short alias without the `godot-` prefix (`gdscript-debugging`, `scene-architecture`, `mobile-performance`). Unknown names and names containing path separators or `..` are refused, and the installers refuse to install into this repository's own `skills/` folder. Run `sh scripts/install.sh --help` or `install.ps1 -Help` for all options.

You can also copy a `skills/<name>/` folder by hand into your agent's skills directory.

## Examples

`examples/<skill>/` holds a short walkthrough plus `before/` and `after/` Godot 4 GDScript (`.gd`) and scene (`.tscn`, `format=3`) files for each skill:

| Example | Before | After |
| --- | --- | --- |
| [`godot-gdscript-debugging`](examples/godot-gdscript-debugging/README.md) | Child lookups in `_init()` leave nodes null, a Godot 3 style signal connection in `_enter_tree()` fires twice, movement ignores `delta`, and freed nodes are used after `await`. | `@onready` with `%UniqueName`, one Godot 4 callable connection in `_ready()`, `delta`-scaled movement, and validity checks after `await`. |
| [`godot-scene-architecture`](examples/godot-scene-architecture/README.md) | An enemy reaches the HUD through `get_node("../../HUD")` and calls its grandparent directly, with hard-coded stats. | An `EnemyStats` `Resource`, `@export` dependencies with defaults, `died` signals, and a level coordinator that connects enemies to the HUD. |
| [`godot-mobile-performance`](examples/godot-mobile-performance/README.md) | A new bullet and material duplicate per shot, group searches and label rebuilds every frame, and 500 separate `MeshInstance3D` nodes. | A fixed bullet pool with disabled inactive bullets, label updates only on change, and one `MultiMeshInstance3D` for the enemy group. |

The examples are standalone snippets without a `project.godot`, meant to be read alongside each skill. The mobile performance example deliberately leaves its measurement table blank: fill in real numbers from the target device.

## Repository layout

```
godot-agent-skills/
├── README.md
├── AGENTS.md                 # instructions for coding agents editing this repository
├── llms.txt                  # machine-readable index of the skills and repository files
├── LICENSE                   # MIT licence
├── .gitignore
├── .github/workflows/ci.yml  # read-only CI
├── scripts/
│   ├── install.sh            # POSIX sh installer (macOS, Linux, Git Bash, WSL)
│   ├── install.ps1           # Windows PowerShell installer
│   └── verify.sh             # verification script
├── skills/
│   └── <skill>/
│       ├── SKILL.md
│       └── references/
└── examples/
    └── <skill>/
        ├── README.md
        ├── before/
        └── after/
```

## Prerequisites

- To install: a POSIX shell (`sh`, for example `dash` or `bash`) for `scripts/install.sh`, or Windows PowerShell for `scripts/install.ps1`.
- To use the skills: a coding agent that reads `SKILL.md` skill folders, and Godot 4 for the projects the skills are used on.
- `git` to clone this repository (or download it as an archive).

## Verifying

From the repository root:

```sh
sh scripts/verify.sh
```

The script checks that each `skills/<name>/SKILL.md` has YAML frontmatter with `name` matching its folder and a non-empty `description`, that relative Markdown links in `skills/` and `examples/` resolve, and that the example `.gd` and `.tscn` files are intact (non-empty, with `extends` or `class_name`, no Godot 3 legacy syntax in `after/` scripts, and `format=3` scenes).

The headless Godot engine check is optional. When no `godot` or `godot4` binary is on `PATH`, it is skipped cleanly and the script still passes. Even when a Godot binary is present, the examples are standalone snippets without a `project.godot`, so no headless run is performed and the engine is not used to validate them.

CI runs `sh scripts/verify.sh`, syntax-checks `scripts/install.sh`, and installs all 3 skills into a temporary directory on every push and pull request to `main` (see [`.github/workflows/ci.yml`](.github/workflows/ci.yml)).

## Tested Hosts

| Host | Status |
| --- | --- |
| Cursor | Not yet tested |
| Claude Code | Not yet tested |
| Codex | Not yet tested |
| Godot 4 editor / headless engine | Not yet tested |
| Windows PowerShell (`scripts/install.ps1`) | Not yet tested |

The default target directories follow each host's documented user-level skills location; installing into them and loading the skills has not been tested end to end in any host. `scripts/install.sh` and `scripts/verify.sh` were run locally with `sh` and `dash` on Linux.

## Licence

This repository is licensed under the [MIT licence](LICENSE), `Copyright (c) 2026 innerdialogue`.
