# Cosmic Hybrid RPG

A 3D dark sci-fi **Age-of-Sail Cosmic Highlands** action RPG built in **Godot 4.7.2** (GDScript, Jolt Physics, Forward+).

Inspired by *Sekiro*, *Bloodborne*, *Dark Souls*, and *Berserk*, the game pairs lethal steel-on-steel martial dueling (deflects, posture breaks, quickstep dodges, and Siphon rally healing) with dormant alien bio-energy surges across handcrafted alien worlds.

---

## Core Design Pillars

- **Snappy, High-Risk Martial Combat:** No passive turtling—survival relies on timed **Deflects**, directional **Quickstep Dodges** (with i-frames and attack-recovery cancels), posture breaks, visceral executions, and interactive blade-locks.
- **Hybrid Duality (Stance Toggle + Awakening Surge):** Swap seamlessly between disciplined **Human Kinetic / Iron Ward** strikes and the volatile **Vane Stance / Alien Bio-Energy** form, then unleash **Awakening Surge** at full gauge for empowered bursts.
- **Siphon Window (Rally Loop):** Taking damage leaves a decaying 3-second Ghost HP pool; aggressive counter-attacks siphon Ghost HP back into real health.
- **Age-of-Sail Cosmic Highlands World:** Sunlit limestone canyons, wind-driven mills, and Null-Iron blades contrast against pale-blue **First Marrow** crystalline Aether-Galleons and the towering, bone-grafted **Pale Tithe** warlords—zero generic sci-fi neon or jet thrusters.
- **Data-Driven Architecture:** Combat stats, weapons, lore entries, beacon logs, planets, and quests live in Godot `.tres` Resources (`res://data/`), decoupled cleanly via signals and the `NarrativeManager` autoload.

---

## Playable Scenes & Current Progress

| Scene | Path | Description |
| :--- | :--- | :--- |
| **Planet 1 Combat Arena (Main Scene)** | `res://scenes/planets/planet_01/arena_greybox.tscn` | Great Viaduct combat vertical slice vs. **Vanguard Duelist** (2-phase boss), 3-weapon carousel, deflects, Siphon rally, Awakening Surge, and voiced lore beacons. |
| **Act 0 — Valen Courtyard (Prologue)** | `res://scenes/homeworld/act0_courtyard.tscn` | Sunlit highland homeworld under the ringed gas giant **Orun**: Mentor **Orrik** sparring trials, **Sera** side-quest, Poor Quarter bazaar, voiced cast, and real-time 3D Eclipse trigger. |
| **Act 0 — Seamless Valen World** | `res://scenes/homeworld/valen_seamless_world.tscn` | Expanding seamless multi-district Valen world connecting District 1 (Poor Quarter Plaza) and District 2 (Viaduct Toll Gate). |
| **District 1 Showcase** | `res://scenes/homeworld/d1_poor_quarter_showcase.tscn` | Standalone showcase of the Poor Quarter Market Plaza & Aldric of the First Keel bronze statue. |
| **District 2 Showcase** | `res://scenes/homeworld/d2_viaduct_showcase.tscn` | Standalone showcase of the Canyon Viaduct & Upper-House Barbican Toll Gatehouse. |
| **Star Map Hub** | `res://scenes/hub/star_map_menu.tscn` | Multi-planet progression UI (*Valen → Sable → Kald-Hold → Sora → The Threshold*). |
| **Real-Time Eclipse Cutscene** | `res://scenes/cutscenes/eclipse_cutscene.tscn` | In-engine 3D Pale Tithe Dreadnought descent & homeworld Eclipse sequence. |

---

## Controls

| Action | Input |
| :--- | :--- |
| Move | `W` `A` `S` `D` |
| Camera / Look | Mouse |
| Jump | `Space` |
| Quickstep Dodge / Roll | `C` / `Ctrl` / tap `Shift` |
| Sprint | Hold `Shift` |
| Light Attack (3-Hit Combo) | `LMB` (tap) |
| Heavy Attack | `V` or hold `LMB` |
| Guard / Timed Deflect | `RMB` |
| Weapon Art | `Z` |
| Toggle Stance (Iron Ward / Vane Stance) | `Q` |
| Awakening Surge | `R` |
| Healing Injector | `F` |
| Target Lock-On | `Tab` |
| Switch Weapon (`Vanguard`, `Marrow-Cleaver`, `Vein-Pike`) | `1` `2` `3` or `Mouse Wheel` |
| Sheathe / Unsheathe Blade | `X` |
| Interact (NPCs, Beacons, Objects) | `E` |
| Star Map / Lore / Dev Scene Shortcuts | `M` (Star Map) |

---

## Project Structure

```text
cosmic-hybrid-rpg/
├── project.godot               # Godot 4.7.2 project config (Forward+, Jolt Physics)
├── PILLARS.md                  # Locked design pillars & vertical slice contract
├── COMBAT_SPEC.md              # Milestone 1 combat spec & tickets
├── STORY_DIRECTION_V2.md       # Grounded lore, factions, and planet narrative arc
├── scenes/
│   ├── player/                 # Kael Vane controller, SpringArm3D rig, combat state machine
│   ├── enemies/                # Vanguard Duelist 2-phase boss & enemy rigs
│   ├── planets/planet_01/      # Sable wreckage arena & ground mist shaders
│   ├── homeworld/              # Act 0 Valen courtyard, Orrik mentor, seamless & district showcases
│   ├── hub/                    # Star Map menu & planet warp UI
│   ├── cutscenes/              # Real-time 3D Eclipse sequence
│   └── trailer/                # In-engine teaser camera capture scenes
├── scripts/
│   ├── combat/                 # Reusable Hitbox3D, Hurtbox3D, HealthComponent, VFX, WeaponData, Rig controller
│   └── world/                  # Valen world builders & town NPC controllers
├── systems/
│   └── narrative/              # NarrativeManager autoload, Quests, Lore, Beacons, Planet progression
├── data/                       # .tres Resources (stats, weapons, quests, lore, beacons, planets) & design specs
├── ui/                         # Combat HUD (HP + Ghost Siphon bar, Stamina, Awakening, Injectors, Boss Bar)
├── assets/                     # 3D PBR rigs/models (.glb), CC0 textures, HDRIs, animations, music & VO
├── tools/                      # Python / Blender / Godot asset & rigging pipeline scripts
└── addons/                     # Godot editor plugins
```

---

## Getting Started

### Requirements
- **Godot Engine 4.7.2** (Standard / GDScript — no C#/.NET required)
- Hardware supporting **Forward+** rendering (Vulkan / Metal on macOS)

### Running the Project
1. Clone the repository:
   ```bash
   git clone https://github.com/sarananeja-boop/cosmic-hybrid-rpg.git
   cd cosmic-hybrid-rpg
   ```
2. Open **Godot 4.7.2**, click **Import**, and select `project.godot`.
3. Wait for Godot to finish its initial `.godot/` asset import pass.
4. Press **F5** to launch the default combat arena (`scenes/planets/planet_01/arena_greybox.tscn`), or open `scenes/homeworld/act0_courtyard.tscn` / `scenes/homeworld/valen_seamless_world.tscn` and press **F6** to explore Act 0 Valen.

> **Note on heavy source files:** Raw Blender `.blend` source kits (`tools/blend_sources/`), local caches (`.godot/`), and raw recordings are excluded via `.gitignore` to keep the repository clean and within GitHub file-size limits. All runtime-ready `.glb` meshes and textures required to play the game are included.

---

## Roadmap

- [x] **Milestone 1 — Combat Vertical Slice:** Third-person controller, quickstep dodge & i-frames, Sekiro deflects, 3-hit combos, Stance toggle, Awakening Surge, Siphon rally, 2-phase boss, and Combat HUD.
- [x] **Milestone 2 — Narrative & Act 0 Foundation:** `NarrativeManager` quest/lore/beacon system, Star Map UI, 3-weapon carousel, sunlit Act 0 Valen courtyard, voiced cast (31+ lines), Mentor Orrik sparring, Sera side-quest, and real-time 3D Eclipse cutscene.
- [ ] **Milestone 2.x — Act 0 Multi-District Expansion:** Seamless Valen expansion across District 1 (Poor Quarter), District 2 (Viaduct Toll Gate), District 3 (Windmill Ridge & Quarry), and District 4 (Citadel Promenade). See [`data/ACT0_EXPANSION_ROADMAP.md`](data/ACT0_EXPANSION_ROADMAP.md).
- [ ] **Milestone 3+ — Multi-Planet Campaign & Void Transit:** Playable Aether-Galleon transit between *Sable*, *Kald-Hold*, *Sora*, and *The Threshold*.

---

## Asset & Tooling Credits

- **Textures, HDRIs & Market Props:** [Poly Haven](https://polyhaven.com/) (CC0)
- **Humanoid Base Animations:** Quaternius Universal Animation Library (CC0) & Mixamo retargeted animation library
- **Character & Environment Pipeline:** Custom Python/Blender/PBR utilities in `tools/`

---

## License

This project is released under the [MIT License](LICENSE).
