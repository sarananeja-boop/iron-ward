# AGENTS.md — Antigravity Coding Agent Instructions

Read `PILLARS.md` and `COMBAT_SPEC.md` before creating or editing any files.

## Project Rules
- **Engine:** Godot 4.7.2, GDScript only (no C#), Jolt Physics, Forward+ renderer.
- **Scope:** Implement **Milestone 1** only. Do not build space flight, dialogue trees, crafting, or multiplayer.
- **Data-Driven:** Store combat stats (HP, stamina, damage, dodge i-frames, combo timings) in `.tres` Resource files (`res://data/`) so values can be tuned in the Inspector without editing code.
- **Clean Architecture:** Decouple `player/`, `enemies/`, `combat/`, `levels/`, and `ui/` using Godot signals (`EventBus` autoload if needed) so Milestone 2+ systems can plug in cleanly.
- **Verification:** After each step, run the scene via Godot AI MCP, check the console for errors/warnings, and fix any issues before reporting completion.

## Folder Structure
- `res://scenes/hub/` — Static ship hub scene
- `res://scenes/planets/planet_01/` — Handcrafted alien planet combat zone + boss arena
- `res://scenes/player/` — Player scene, camera rig, state machine
- `res://scenes/enemies/` — Basic enemies + Phase 1/2 Boss
- `res://scripts/` — Reusable combat components (Hitbox, Hurtbox, Health, Stamina, Awakening)
- `res://data/` — `.tres` Resource files for weapons, stances, and enemy stats
- `res://ui/` — Minimal HUD (Health + Ghost Siphon bar, Stamina, Awakening Gauge, Injectors, Boss Bar)
