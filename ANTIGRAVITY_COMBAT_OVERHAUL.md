# ANTIGRAVITY_COMBAT_OVERHAUL.md — From Greybox Bean to Real Sekiro/Bloodborne Feel

Use the live **Godot AI MCP** bridge to overhaul the combat feel, character rigs, VFX, SFX, and arena visuals in `~/cosmic-hybrid-rpg`. Do NOT leave capsules or silent floating rectangles.

## Phase A — Replace Capsules With Real Rigged Humanoid + Animations
1. Download the free CC0 **Quaternius Universal Animation Library** (`UAL1_Standard.glb` & `UAL2_Standard.glb`) into `res://assets/animations/` (anonymous itch.io CC0 download or any clean CC0 humanoid `.glb` rig with locomotion + sword melee animations).
2. In `scenes/player/player.tscn`, replace `BodyMesh` + `ShoulderMantle` inside `Visuals` with the rigged humanoid `.glb` (dark weathered charcoal material matching our locked protagonist art).
3. Attach the player's forged steel sword (`BladeMesh` + `Hitbox3D`) to the character's **right hand bone** via `BoneAttachment3D` so swings follow real arm motion.
4. Wire an `AnimationTree` / `AnimationPlayer` into `scenes/player/player.gd` for:
   - `Idle`, `Run`, `Sprint`, `Quickstep/Dodge`, `Attack_1`, `Attack_2`, `Attack_3`, `Guard`, `Hit_React`, `Death`.
5. Scale a second rigged humanoid to `1.55x` height (~9.5–10 ft) for `scenes/enemies/vanguard_duelist.tscn` with dark obsidian/bone armor materials and a `BoneAttachment3D` greatsword in its hand.

## Phase B — Combat Juice (SFX + Sparks + Knockback + Trails)
1. Wire the 5 pre-generated SFX files in `res://assets/audio/` (`slash.wav`, `deflect_clang.wav`, `hit_impact.wav`, `dodge_whoosh.wav`, `awakening_surge.wav`) via `AudioStreamPlayer3D` with slight random pitch variation (`0.92`–`1.08`) so no two swings sound identical.
2. Add `GPUParticles3D` spark bursts at the weapon impact point:
   - **Perfect Deflect (`RMB`):** Explosive golden spark shower + brief point-light flash + `deflect_clang.wav`.
   - **Normal Hit:** Sharp metallic/crimson sparks (or pale cyan-blue sparks in Alien Stance) + `hit_impact.wav`.
3. Add **physical hit recoil & knockback** on `vanguard_duelist.gd` when struck or deflected, plus a visible **blade slash arc mesh/trail** during active attack frames.

## Phase C — Upgrade Arena Visuals (No Flat Box)
1. Replace the flat grey floor in `scenes/planets/planet_01/arena_greybox.tscn` with a textured procedural noise/normal-mapped weathered stone courtyard (`StandardMaterial3D` with `NoiseTexture2D` bump/roughness variation).
2. Add 4 flickering iron/stone braziers with warm orange firelight (`OmniLight3D` + rising ember `GPUParticles3D`) contrasting against the cold cosmic twilight sky.
3. Run the scene via Godot AI MCP, inspect console output, and verify **0 errors** before finishing.
