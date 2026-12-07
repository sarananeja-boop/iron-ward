# PILLARS.md — Locked Prototype Design Contract (v1.0)

**Engine:** Godot 4.7.2 (GDScript, Jolt Physics, Forward+ / Metal on macOS)  
**License:** MIT (Free & Open Source)  
**North-Star Vision:** A 3D dark sci-fi cosmic-horror action RPG where a human-alien hybrid warrior flies through space between alien worlds, completing planet-based story quests to uncover their origin after cosmic giants destroyed their homeworld.  
**Milestone 1 Scope (Vertical Slice):** 1 static ship hub, 1 handcrafted alien planet combat zone, 2–3 enemy archetypes, 1 two-phase boss.  
**Agent Rule:** All decisions below are LOCKED. Implement Milestone 1 cleanly and modularly so Milestone 2+ systems (space flight, quests, new planets) plug in without rewriting combat.

## 1. Core Design Pillars

### 1.1 Snappy, Accessible High-Risk Melee
- No passive blocking shields; survival relies on responsive directional quickstep dodges (generous i-frames), spacing, and reading clear audio/visual enemy telegraphs.
- Attacks use short, committed animation loops with clean dodge-cancel windows after active hit frames, paired with hit-stop freeze frames and subtle camera shake for tactile impact.
- Enemies punish passive retreating with gap-closers, rewarding bold counter-attacks.

### 1.2 Hybrid Awakening Combat Identity
- Combat blends disciplined human kinetic combos with volatile alien bio-energy abilities, giving genuine combat depth without bloated skill trees.
- Every encounter gives the player a clear rhythm: build momentum with fast human strikes, break guards or punish openings with alien reach, and unleash an Awakening surge.

### 1.3 Stylized Cosmic-Horror Atmosphere
- Enemies outscale the player in reach, silhouette, or unnatural movement; combat focuses on readable 1v1 to 1v3 duels.
- Visual quality comes from stylized 3D models elevated by Godot 4.7 lighting (volumetric fog, `AreaLight3D`, AgX tone mapping, emissive alien VFX) rather than AAA photorealistic textures.

### 1.4 Data-Driven, Scalable Architecture
- Combat stats, hitboxes, frame data, and enemy states live in external `.tres`/JSON data files for fast solo tuning.
- Planet scenes, ship hub, and combat systems are strictly decoupled so space-flight transit and quest modules can be added in Milestone 2+.

## 2. Locked Design Decisions

### 2.1 Hybrid Duality Mechanic — Stance Toggle + Awakening Surge
- **Stance Toggle:** One button swaps weapon state on a single character rig (**Human Kinetic** = fast 3-hit combos, agile quicksteps, low stamina; **Alien Bio-Energy** = wider reach, heavy stagger, higher stamina).
- **Awakening Surge:** Landing melee hits fills an Awakening Gauge. Activating at 100% triggers a 10-second hybrid overdrive (speed boost, glowing aura VFX, empowered alien burst finisher).

### 2.2 Aggression Reward Loop — Siphon Window (Rally)
- Taking damage leaves a 3-second decaying ghost-HP bar; landing melee hits siphons ghost HP back into real health via a float timer and hit callback.

### 2.3 Progression & Planet Structure — Hub-and-Spoke Planets (Scalable to Space Flight)
- **Milestone 1:** Static ship hub launching into 1 discrete, handcrafted planet level (1 boss) via clean scene loading.
- **Milestone 2+:** Insert a playable 3D space-flight transit layer between planets and modular planet-specific story quests.

### 2.4 Core Resource & Risk Loop — Refillable Injectors + Stamina + Biomass
- Stamina governs attacks/dodges; 4 healing injectors refill automatically at planet beacons (no tedious farming).
- Enemies drop **Biomass** (upgrade currency); dying leaves Biomass at the death spot with 1 recovery run.

## 3. Hard Milestone-1 Anti-Goals
1. **No Full Space-Flight System Yet (Deferred to Milestone 2):** Use ship-hub warp selection until ground combat feels great.
2. **No Dialogue Trees, Quest Journal, or Cutscenes Yet (Deferred to Milestone 2):** Use minimal UI text/beacon logs for Milestone 1.
3. **No Crafting, Inventory Grid, or Loot Tables:** Fixed upgradable hybrid loadout only.
4. **No Multiplayer, Co-op, or Invasions:** Strictly single-player local state.
5. **No Custom Photorealistic Modeling:** Use free CC0 3D asset packs + Godot shaders/lighting until combat locks.
