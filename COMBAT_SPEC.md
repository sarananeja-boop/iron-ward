# COMBAT_SPEC.md — Milestone 1 Greybox Combat & Slice Spec

Build this in sequential tickets. Test each ticket in Godot before moving to the next.

## Ticket 1: Greybox Arena & Lighting Mood
- Create `res://scenes/planets/planet_01/arena_greybox.tscn` (`Node3D`).
- Add a flat floor (`StaticBody3D` + `MeshInstance3D` `40m x 40m`), a few cover/pillar boxes, a `WorldEnvironment` (dark cosmic sky, subtle volumetric fog, AgX tonemapping), and 1 `DirectionalLight3D` + 2 colored `AreaLight3D` / `OmniLight3D` accents for sci-fi horror atmosphere.
- Set as main scene for testing.

## Ticket 2: Third-Person Player Controller & Quickstep Dodge
- Create `res://scenes/player/player.tscn` (`CharacterBody3D` + capsule mesh + `CollisionShape3D`).
- Add a smooth SpringArm3D orbit camera (`Camera3D`) with mouse look and **Target Lock-On** (`Tab` or Middle Mouse).
- Implement responsive WASD movement, sprint, and **Quickstep Dodge** (`Space` / `Shift`): short burst dash with `0.28s` invulnerability frames (i-frames), `15` stamina cost, and dodge-cancel out of attack recovery.

## Ticket 3: Hybrid Stance Toggle + 3-Hit Melee Combo + Awakening
- Create modular `Hitbox3D` (`Area3D`) and `Hurtbox3D` (`Area3D`) components.
- **Human Kinetic Stance** (default): fast 3-hit melee combo (`LMB`), low stamina (`10` per swing), crisp slash trail/box visual.
- **Alien Bio-Energy Stance** (`Q` to toggle): slower, wider-reach sweeping attacks, higher stagger damage, `22` stamina per swing, glowing purple/cyan placeholder VFX.
- **Hit-Stop & Juice:** `0.05s` brief time-scale/animation freeze + subtle camera shake on hit.
- **Awakening Surge** (`R` when gauge = 100%): landing hits fills Awakening; activating grants 10s speed/damage boost + glowing aura + empowered heavy burst (`RMB`).

## Ticket 4: Siphon (Rally) + Injectors + HUD
- **Health & Siphon Window:** Taking damage leaves a `3.0s` decaying Ghost HP pool; landing melee hits converts Ghost HP back to real HP.
- **Healing Injectors (`F`):** 4 charges, restores 40% HP, refills at checkpoint beacons.
- **Minimal HUD:** Top-left HP bar (with visible Ghost HP bar), Stamina bar, Awakening Gauge, Injector count, and Stance indicator.

## Ticket 5: Enemy Archetypes & Two-Phase Boss
- **Enemy 1 — Stalker:** Fast melee rusher with clear `0.6s` wind-up glow/telegraph before lunging.
- **Enemy 2 — Void Ravager:** Heavy enemy with sweeping 2-hit combo and stagger meter.
- **Boss — Harvester Vanguard:** Larger silhouette, 3 telegraphed attacks, shifts to **Phase 2** at 50% HP (faster recovery, gap-closer lunge, shockwave slam). Drops Biomass on defeat.
