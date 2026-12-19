# Godot Cloud Visual Lab

**Author and maintainer:** `_lybyd0`  
**Purpose:** remote Godot 4 execution, automated validation, screenshot capture, and visual regression support.

Godot Cloud Visual Lab is a set of scripts and a Claude Skill designed to run Godot projects inside a remote Linux sandbox. It aims to make the development loop reproducible without requiring the game developer to install the engine and its dependencies on a local workstation.

## Technical scope

- Runtime discovery and one-time provisioning of a pinned Godot release.
- Headless project import and scripted test execution.
- Xvfb and Mesa software rendering for GUI capture in headless Linux environments.
- Targeted retests after a change, rather than rerunning every scenario.
- Screenshot capture, image metrics, and reference-image comparison.
- Diagnostic commands and optional Docker execution.
- Reports and artifacts saved to a predictable output directory.

## Workflow

```mermaid
flowchart TD
    A[Godot project directory] --> B[Locate cached engine]
    B -->|Not available| C[Provision pinned release]
    B --> D[Validate project]
    C --> D
    D --> E[Headless checks / project tests]
    E --> F[Visual capture with Xvfb]
    F --> G[Inspect PNG evidence]
    G --> H[Report results and remaining issues]
```

Image metrics are supporting diagnostics, not a replacement for inspecting the actual screenshots. A headless pass does not prove visual correctness.

## Repository layout

- `SKILL.md` — host-facing workflow and constraints.
- `scripts/` — provisioning, diagnostics, validation, retesting, capture, and image comparison.
- `tests/` — shell-level orchestration smoke test and fixture project.
- `references/` — ODATT execution profile, style/context notes, change protocol, and open-source references.
- `container/` — optional Docker image and usage notes.

## Quick start

```bash
bash scripts/doctor.sh /path/to/godot-project
bash scripts/odatt_validate.sh /path/to/godot-project
```

To rerun only affected checks:

```bash
bash scripts/odatt_retest.sh /path/to/godot-project 'nuvens' 'nuvens nuvens_canto'
```

The commands and presets in the references are tuned to the ODATT project. Adapt the project-specific test names and capture targets before using them on another game.

## Validation boundary

The included shell smoke test uses a mock Godot executable to validate orchestration and artifact handling. It does not constitute an end-to-end gameplay test with the real Godot engine. A real validation run must provision or locate the pinned engine, import the actual game project, execute its tests, capture real frames, and inspect the resulting images.

The remote sandbox, network access, installed packages, CPU/RAM limits, and graphics backend depend on the host environment. This project does not bypass sandbox or network restrictions.

## Author

**`_lybyd0` — project author and maintainer.** This repository provides automation tooling and a Skill; it does not redistribute the Godot engine.
