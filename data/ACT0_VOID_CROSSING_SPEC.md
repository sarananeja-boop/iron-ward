# Act 0 Finale — "The Void Crossing" (Hybrid AAA Production Spec)

> **Release Role:** Playable climax of the standalone **Act 0** release. Bridges Valen's Eclipse launch into the crash-landing on **Planet 1 (Sable)**—giving players an unforgettable supernatural space spectacle AND a lethal third-person Soulsborne deck fight right after Orrik's 5-trial gauntlet.
>
> **Core Production Rule (Zero Roblox Rule):** Never fake giant 10 km space set-pieces with GDScript primitives (`BoxMesh`/`SphereMesh`/`CylinderMesh`). Use **Veo 3.1 image-to-video** from the locked concept keyframes for the wide mythic space shots (**Beats 1 & 3**), and pour 100% of our real-time Godot 4.7 Forward+ budget into **one compact, ultra-detailed 18m × 7m playable Blender deck** (**Beat 2**).

---

## 1. Visual Direction & Locked Palette
- **Orun (NOT a Saturn copy):** Haunting pale pearl-ivory, ash-silver, and muted champagne-gold banded celestial giant (matching `assets/textures/orun_planet_bands.png`) with an eerie crescent terminator and shimmering pale-blue atmospheric aurora veils.
- **Supernatural Astral Sea:** Not empty NASA black vacuum—a mythic cosmic expanse of flowing golden-silver stardust rivers, ice-crystal reefs veined with crackling pale-blue First Marrow energy, and ancient shattered gothic stone monoliths suspended in Orun's ring plane.
- **Ships:**
  - *The Ashen Reed* (`concept_art/11_ashen_reed_galleon_3q.png`): Two-masted weathered dark-oak and iron astral sailing galleon, glowing faceted pale-blue First Marrow crystal inside hollow iron-ribbed keel bay, warm amber stern lanterns.
  - *Pale Tithe Dreadnought* (`concept_art/12_pale_tithe_dreadnought_3q.png`): Colossal fossilized fanged leviathan skull-prow, bleached bone ribcage glowing with cold blue marrow core, towering dark-stone gothic cathedral spine, hanging iron gibbet cages and spiked grappling chains.

---

## 2. Three-Beat Hybrid Architecture (4–6 Minutes Total)

### Beat 1 — Crossing Orun's Rings & Pale Tithe Ambush *(Pre-Rendered Veo 3.1 Video via `VideoStreamPlayer`)*
- **Files:** `assets/cutscenes/void_beat1_orun_crossing.ogv` (or `.mp4` via Godot-compatible video stream) + `void_beat1b_dreadnought_ambush.ogv`
- **Story:** *The Ashen Reed* glides into the luminous astral canyon of Orun's rings on critically low fuel (64% keel-core charge from Valen's Sky-Dock). Out of the glowing mist, a colossal Bone-Ribbed Void Dreadnought emerges and fires spiked iron grappling chains that slam into the caravel's starboard bulwark.
- **Transition:** Hard cut on chain impact + camera shake directly into live playable Godot 4.7 gameplay on the deck.

### Beat 2 — Deck Boarding Defense *(Live Playable Godot 4.7 Forward+ Arena)*
- **Location:** `scenes/act0_void_crossing/void_crossing_arena.tscn`
- **Stationary-Ship Architecture:** *The Ashen Reed* stays anchored at `(0, 0, 0)` for rock-solid Jolt Physics, parries, and footwork; surrounding mist, sparks, and distant ring debris drift past the rails.
- **Gameplay Waves (100% existing Soulsborne combat—no steering/turret mini-games):**
  1. **Wave 1 — Boarding Raiders (2–3 Pale Tithe Stalkers):** Fast vaulting raiders over the starboard chains—rewards Sekiro-style deflections and light combos.
  2. **Wave 2 — Boarding Lieutenant (1 Armored Void Ravager):** Drops onto mid-deck over the flickering cyan keel grate. Calcified bone-plate forces Kael to activate **House Vane's Stance (`[Q]`)** to shatter its guard.
- **Environmental Escalation:** The First Marrow keel grate dims progressively as fuel runs out; distant Dreadnought broadside flashes rattle the deck with ember showers.

### Beat 3 — Keel-Core Failure & Crash-Landing on Sable *(Pre-Rendered Veo 3.1 Video → Act 0 End Card)*
- **File:** `assets/cutscenes/void_beat3_sable_crash.ogv`
- **Story:** As the Void Ravager falls, the First Marrow crystal fractures out of the keel cage, grappling chains snap, and *The Ashen Reed* plunges nose-down out of Orun's serene pale heavens into the storm-wracked, lightning-lit orbital wreckage of **Sable** with sails catching re-entry fire.
- **Episodic Hook:** Cut to black on impact → quiet fade-in to **`END OF ACT 0 · ACT I: SABLE COMING SOON`** (with options to replay combat trials or return to Valen).

---

## 3. Godot 4.7 Look-Dev Recipe for Beat 2 (Matching Concept 3)

1. **Zero Code-Built Hero Geometry:**
   - Author one beveled, detailed **Blender `.glb`** (`assets/props/void_crossing/ashen_reed_playable_deck.glb`, ~18m × 7m): dark-oak planks with real seam bevels, recessed iron mid-deck keel grate, stern wheelhouse stairs, coiled ropes, bulwark cleats, tattered sails, and clean invisible gunwale collision.
   - Looming starboard Dreadnought silhouette + floating ring ruins: use sculpted **TRELLIS.2 / Hunyuan3D** meshes generated from `12_pale_tithe_dreadnought_3q.png` (or CC0/Sketchfab gothic cathedral `.glb`s)—never Python primitives.
2. **Wet/Frost-Slick Specular Deck:**
   - Roughness map with icy/wet streaks (`roughness 0.20–0.40`) + **`ssr_enabled = true`** + **`ReflectionProbe`** covering the deck so amber lanterns, cyan keel light, and sword arcs visibly reflect off the planks.
3. **Warm-vs-Cool Lighting Discipline:**
   - Low ambient light (`ambient_light_energy <= 0.35`).
   - Cold pale-blue `OmniLight3D` (`#5CE1FF`, shadow-casting) shining upward through the iron keel grate.
   - Warm flickering amber deck lanterns (`#FF9838`, hero lanterns shadow-casting).
   - Crisp grazing rim sunlight from Orun outlining Kael's cloak and the Void Ravager's bone armor.
4. **Custom 2:1 Skybox + Volumetric Astral Mist:**
   - Seamless 2:1 equirectangular skybox matching Concept 1/3 (pale-ivory Orun, glowing rings, aurora ribbons, floating monoliths).
   - Animated 3D noise `FogVolume` drifting along the deck rails so the grappled Dreadnought emerges from real volumetric mist.
5. **Hero Combat VFX & Real Foley:**
   - Wide, tapered **emissive ribbon sword-trail shader** (white-hot core, golden-amber flame edge, alpha-dissolve tail) + AgX bloom + directional sparks + 3-frame hit-stop on bone-plate breaks.
   - Real CC0/Freesound foley: creaking oak hull loop, low astral wind hum, heavy iron chain groan, bone-shatter impact, deep sub-bass hit (zero placeholder sword-clang reuse).
6. **Visual Sign-Off Gate:**
   - Capture an in-engine screenshot from the exact gameplay camera angle and compare side-by-side against **Concept 3** before marking Beat 2 complete.

---

## 4. Exact Google Flow (Veo 3.1) Image-to-Video Prompts

Save the generated concept keyframes into `concept_art/void_crossing/` (`beat1_orun_sea.png`, `beat2_dreadnought_ambush.png`, `beat4_sable_crash.png`) and run these in **Google Flow (Veo 3.1, 16:9, Image-to-Video with Native Audio)**:

### Clip 1 — Beat 1: Crossing Orun's Rings (`beat1_orun_sea.png` as start frame)
> **Prompt:** Slow, majestic cinematic drone shot gliding behind the weathered two-masted wooden astral sailing galleon as it sails forward through the glowing golden-silver cosmic mist canyon of planet Orun's rings. Tattered ochre sails billow gently in the astral wind; pale-blue First Marrow crystal light pulses softly inside the hollow iron-ribbed keel bay while warm amber stern lanterns glow. Shimmering ice dust and crackling pale-blue energy drift past ancient gothic stone ruins on the flanking ice cliffs as the colossal pale pearl-ivory ringed planet Orun looms serenely ahead. Deep resonant orchestral low strings, creaking oak hull timber, ethereal crystalline cosmic wind hum. Photorealistic dark-fantasy film lighting, smooth steady camera motion, no text, no UI.

### Clip 2 — Beat 1B: Pale Tithe Dreadnought Ambush (`beat2_dreadnought_ambush.png` as start frame)
> **Prompt:** Dramatic cinematic push-in as the colossal Pale Tithe bone-ribbed gothic cathedral warship surges menacingly forward out of glowing pale-blue astral fog and aurora light, its massive fossilized skull prow dripping frost and its glowing cyan marrow core blazing inside the giant ribcage. Hanging iron gibbet cages sway violently as heavy spiked iron grappling chains launch forward across the mist toward the smaller wooden sailing galleon below, slamming into the timber hull with a shower of sparks and splintering wood. Thunderous low brass dread horn, rattling heavy iron chains, booming sub-bass hull impact, roaring cosmic wind. Photorealistic dark-fantasy cinema, intense scale, no text, no UI.

### Clip 3 — Beat 3: Keel-Core Failure & Descent to Sable (`beat4_sable_crash.png` as start frame)
> **Prompt:** Intense tragic cinematic tracking shot as the pale-blue crystal core inside the iron-ribbed keel of the two-masted wooden sailing galleon violently fractures and shatters into dying cyan sparks. Snapped iron grappling chains whip wildly behind the hull as the ship pitches nose-down out of the serene starry sky of pale-ivory ringed planet Orun, plunging into the dark, lightning-lit storm clouds and shattered orbital wreckage of the ruined planet below. Tattered ochre sails ignite with blazing orange-gold atmospheric re-entry fire and swirling ember streaks as the camera shakes from turbulence. Shattering crystal resonance, roaring re-entry wind and fire, distant thunder, tragic cello swell. Photorealistic dark-fantasy cutscene, no text, no UI.

---

## 5. Antigravity Automation Handoff Checklist
1. **Browser-Automated Veo Generation (Free):** Have Antigravity's browser agent open `labs.google/fx/tools/flow` in your logged-in Chrome session, upload each keyframe from `concept_art/void_crossing/`, paste the 3 prompts above (50 free daily credits), and download the outputs to `assets/cutscenes/`.
2. **Godot Video Bridge:** Convert downloaded `.mp4`s via `ffmpeg` to Godot-compatible `.ogv` (Theora) or `.mp4` (if using GDExtension/plugin) and wire `VideoStreamPlayer` + `[Space]` skip + seamless cut into `scenes/act0_void_crossing/void_crossing_arena.tscn`.
3. **Playable Deck Arena:** Build `ashen_reed_playable_deck.glb` + Beat 2 combat waves + visual sign-off screenshot comparison against Concept 3.
