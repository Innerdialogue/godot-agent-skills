# godot-agent-skills: agent instructions

## Purpose

This repository contains three portable AI agent skills for Godot 4 and GDScript: `godot-gdscript-debugging`, `godot-scene-architecture`, and `godot-mobile-performance`. Each skill's `SKILL.md` and `references/` folder live under `skills/<name>/`, with before/after examples under `examples/<name>/` and POSIX `sh` and PowerShell installers under `scripts/`.

## Repository layout

```
godot-agent-skills/
├── README.md                 # pitch, skill table, install commands, examples, verification, licence
├── AGENTS.md                 # this file
├── llms.txt                  # machine-readable index of the skills and repository files
├── LICENSE                   # MIT licence
├── .gitignore
├── .github/workflows/ci.yml  # read-only CI (contents: read)
├── scripts/
│   ├── install.sh            # POSIX sh installer (--list, --all, --target, --dry-run, --help)
│   ├── install.ps1           # Windows PowerShell installer (-List, -All, -Target, -DryRun, -Skills)
│   └── verify.sh             # verification script
├── skills/
│   └── <name>/
│       ├── SKILL.md
│       └── references/
└── examples/
    └── <name>/
        ├── README.md
        ├── before/
        └── after/
```

## Verifying changes

```sh
sh scripts/verify.sh
sh -n scripts/install.sh
```

`scripts/verify.sh` validates the three `SKILL.md` frontmatter blocks, resolves relative Markdown links in `skills/` and `examples/`, and checks the example `.gd` and `.tscn` files. The optional headless Godot check is skipped when no `godot` or `godot4` binary is on `PATH`. The script exits non-zero on any failure. Also check that every relative link in `README.md`, `AGENTS.md`, and `llms.txt` resolves, and test the installer against a temporary directory, for example `sh scripts/install.sh --all --target "$(mktemp -d)"`.

## Rules for agents editing this repository

- The skill content (`skills/`, `examples/`, and `scripts/verify.sh`) is reviewed work. Change skill logic, wording, examples, or verifier checks only when the owner asks for it.
- Keep the layout uniform: every skill lives at `skills/<name>/SKILL.md` with its `references/` folder, and the folder name must equal the frontmatter `name`.
- When adding, renaming, or removing a skill, update the skill lists in `scripts/install.sh` and `scripts/install.ps1`, the README skill and example tables, and `llms.txt`.
- Keep `scripts/install.sh` and `scripts/verify.sh` POSIX `sh` / `dash` compatible (no bashisms) and executable.
- Keep the installers safe: they must keep refusing unknown skill names and names containing path separators or `..`, and must not install into this repository's own `skills/` directory.
- Do not weaken `scripts/verify.sh` checks to make a run pass; fix the cause instead.
- Keep CI read-only: `.github/workflows/ci.yml` must keep `permissions: contents: read`, with no deploy steps, publishing, or secrets.
- Do not commit Godot caches (`.godot/`), `*.import` files, or scratch files.

## Privacy and licence rules

- Use `Innerdialogue` / `innerdialogue` only for the owner or author; never add personal names, personal email addresses, or private URLs.
- Keep the `LICENSE` (MIT, `Copyright (c) 2026 innerdialogue`) unchanged unless the owner decides otherwise.
