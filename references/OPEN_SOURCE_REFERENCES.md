# Open-source foundations and technical references

These projects informed the workflow. This Skill does not bundle their binaries or silently install third-party plugins into a user project.

## 1. Godot Game Harness — MIT

Repository: https://github.com/jonathancaruso/godot-game-harness

Useful ideas adopted in this Skill:
- a full author → build → observe → iterate loop;
- test logic headlessly, then render a real scene under Xvfb + software OpenGL;
- save PNG evidence for an AI agent to inspect;
- run a new screenshot after each meaningful change.

The upstream README documents `make test`, `make shot`, and `make check`; `HARNESS.md` explains the screenshot loop and scene/test structure.

## 2. Godot QA — MIT

Repository: https://github.com/youichi-uda/godot-qa

Useful ideas:
- deterministic playtest scenarios;
- replaying input events;
- checking node state / UI text;
- screenshot baselines and pixel-diff thresholds;
- machine-readable JSON/JUnit reports.

The Skill detects an existing `addons/godot_qa/runner.gd` and can run the project’s installed QA runner. It does not inject the addon without user consent.

## 3. Godot MCP — open-source runtime bridge

Repository: https://github.com/OREBRON/godot-mcp

Useful ideas:
- inspect runtime scene tree and node state;
- run/stop a game and read its output;
- send input, step frames, capture runtime screenshots.

Important limitation: an MCP server is a separate integration, not a feature that an ordinary `SKILL.md` ZIP can register inside claude.ai. Use only if the selected Claude surface provides MCP server configuration and the server can run inside its cloud workspace. Do not claim this Skill has MCP tools unless they have actually been connected.

## 4. Godot official command-line documentation

https://docs.godotengine.org/en/4.x/tutorials/editor/command_line_tutorial.html

Relevant options include `--headless`, `--path`, `--log-file`, `--rendering-method`, `--rendering-driver`, `--write-movie`, and `--quit-after`.

## 5. Godot official downloads/releases

https://godotengine.org/download/archive/
https://github.com/godotengine/godot/releases

The runtime bootstrap downloads official Linux x86_64 editor builds from the Godot 4.7.2 stable release asset path (`Godot_v4.7.2-stable_linux.x86_64.zip`) and verifies the release `SHA512-SUMS.txt` before executing the binary. Pin the exact project-compatible engine version rather than following beta/latest automatically. Godot 4.8 was still beta3 on 9 November 2026; this package defaults to stable 4.7.2 as of 16 November 2026.

## Important Claude platform boundary

Anthropic documents that claude.ai code execution uses an isolated sandboxed container; network egress and installable packages depend on plan / organization configuration. Docker-in-Docker, GPU passthrough, a persistent VM, unlimited disk, or unrestricted apt access are not guaranteed by Skills. This Skill detects and reports those boundaries rather than bypassing them.
