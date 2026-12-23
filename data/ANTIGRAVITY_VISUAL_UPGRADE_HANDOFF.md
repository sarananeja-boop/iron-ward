# Antigravity Master Handoff — Act 0 Visual Upgrade & Blender 5.3 Pipeline

> **Read First:** This brief consolidates our locked Act 0 visual direction, 4-district Valen architecture, Void Crossing finale, and the newly connected **Blender 5.3.1 + MCP + Poly Haven** asset pipeline so you can pick up immediately with full context.
>
> **Companion Specs Already in Repo:**
> - `data/ACT0_VOID_CROSSING_SPEC.md` — Full 3-beat Act 0 finale, Beat 2 playable deck look-dev recipe, and Veo 3.1 prompts.
> - `data/VALEN_DISTRICTS_VEO_PROMPTS.md` — All 4 Valen district visual targets and gameplay-camera preview prompts.
> - `data/ACT0_EXPANSION_ROADMAP.md` & `data/CANONICAL_NAMES_AND_DIALOGUE.md` — Narrative & canonical naming lock.

---

## 1. Core Visual Mandate ("2026 Indie/AA Bar, Zero Roblox Rule")
- **Why the old build looked like AC1 / Roblox:** Hero geometry was built from flat `BoxMesh`/`SphereMesh` primitives and raw Python vertex math without bevels, normal/roughness breakup, bounce lighting, or real foley.
- **Hard Rule Going Forward:** **Zero code-built primitive hero geometry.** Every architectural piece, ship deck, arch, lantern, and prop must come from real **Blender 5.3.1** meshes (beveled, UV-unwrapped, PBR-textured `.glb`s) or sculpted **TRELLIS.2** hero assets.
- **Scope Discipline:** Do not sprawl across half-polished zones. Pour polish into tight, unforgettable Act 0 showcase spaces first.

---

## 2. Newly Connected Local Toolchain (Live Right Now)
- **Blender 5.3.1** installed at `/Applications/Blender.app` (Apple Silicon `arm64`).
- **MCP for Blender (`localhost:9876`)** configured in `~/.gemini/config/mcp_config.json` with **Poly Haven** enabled for free CC0 PBR textures (sandstone, weathered oak, cobbles, iron), HDRIs, and props.
- **Dual Blender Workflow (TokenGremlin-style):**
  1. **Headless CLI Batch Kits:** Write repeatable `bpy` scripts in `tools/` and run `/Applications/Blender.app/Contents/MacOS/Blender --background --python tools/<script>.py` to batch-export modular `.glb` kits straight into `assets/models/`.
  2. **Live Blender MCP + Visual Critique Loop:** Use MCP tools (`execute_blender_code`, Poly Haven texture/HDRI lookup, `get_viewport_screenshot`) to inspect silhouettes, bevels, proportions, and PBR response before exporting to Godot.

---

## 3. Locked Visual Direction — Act 0 Valen (4 Districts)
- **Sky & Planet Orun (NOT Saturn orange):** Pale pearl-ivory, ash-silver, and muted champagne-gold banded gas giant (`assets/textures/orun_planet_bands.png`) hanging serenely over the highland canyons.
- **District 1 — Poor Quarter Market Plaza:** Warm sunlit bounce light, beveled sandstone steps with dry grass tufts hiding wall seams, terraced timber-and-plaster houses (4–5 modular roof/balcony variations), overhead swaying linen canopies casting slatted shadows over dusty cobbles, Tovin's smoking stone forge on the left, and Aldric's patinated-bronze statue anchoring the plaza sightline.
- **District 2 — The Viaduct Toll Gate *(User Favorite / Top Priority)*:** Massive multi-arch weathered sandstone canyon viaduct leading to a barbican toll gatehouse. Crisp ivory-and-gold Upper-House banners fluttering in canyon wind, pale-armored Toll Wardens with glowing pale-blue First Marrow lanterns halting dusty Poor Quarter oil-carts at the barrier, while a white-sailed Upper-House astral caravel glides overhead across the hazy gorge.
- **District 3 — Windmill Ridge & Quarry Terrace:** Stepped sandstone cliff trail, dark metallic Null-Iron ore veins, towering weathered oak-and-stone windmills with ochre canvas sails casting diagonal shadows over swaying golden grass, Aldric's old timber shipyard tucked beneath an overhang, overlooking the Poor Quarter roofs below.
- **District 4 — Upper-House Citadel Promenade:** Stark class-divide contrast—gleaming pale-limestone arcades, shallow specular reflecting pools, cypress trees, clean pale-blue First Marrow crystal streetlamps (zero oil smoke), and nobles overlooking the hazy, smoke-filled sandstone canyon far below.

---

## 4. Locked Visual Direction — Act 0 Finale ("The Void Crossing")
Full spec in `data/ACT0_VOID_CROSSING_SPEC.md`:
- **Beats 1 & 3 (Wide Mythic Space Cutscenes — Pre-rendered Veo 3.1):**
  - *Beat 1:* *The Ashen Reed* crossing Orun's supernatural golden-silver astral mist canyon and ice reefs; colossal *Pale Tithe* bone-ribbed gothic cathedral Dreadnought emerging from aurora fog and firing spiked iron grappling chains.
  - *Beat 3:* First Marrow keel crystal shattering on empty fuel; snapped chains; *The Ashen Reed* plunging in fiery re-entry toward Sable's lightning-lit orbital wreckage → `END OF ACT 0 · ACT I: SABLE COMING SOON`.
  - Play via `VideoStreamPlayer` (`.ogv` via `ffmpeg`) with `[Space]` skip and hard cut on chain impact into Beat 2.
- **Beat 2 (Live Playable Godot 4.7 Forward+ Deck Combat Arena — `scenes/act0_void_crossing/void_crossing_arena.tscn`):**
  - Stationary 18m × 7m Blender `.glb` deck (`ashen_reed_playable_deck.glb`) with beveled dark-oak planks, recessed iron mid-deck keel grate, stern stairs, ropes, and invisible gunwale collision.
  - Sculpted Dreadnought silhouette looming starboard in animated volumetric `FogVolume` astral mist (no primitive meshes).
  - 2 combat waves (Pale Tithe Stalkers → Armored Void Ravager requiring House Vane's Stance `[Q]`).

---

## 5. Mandatory Godot 4.7 Forward+ Look-Dev Checklist
Apply to every upgraded Act 0 scene before calling it done:
1. **Modular Blender `.glb` Kits + Poly Haven PBR:** Real bevels, normal/roughness/AO maps, and `Decal` grime/wear breaking up flat walls and floors.
2. **Bounce Light & Specular Response:** `LightmapGI` or `SDFGI`, `SSIL`, `SSAO`, `SSR` + `ReflectionProbe` (especially wet/frost-slick deck planks at `roughness 0.20–0.40` and Citadel reflecting pools), AgX tonemapping.
3. **Atmosphere & Motion:** Volumetric `FogVolume` canyon haze / astral mist, `MultiMeshInstance3D` instanced wind-swaying grass/debris/fluttering banners, emissive ribbon greatsword slash trail + sparks + 3-frame hit-stop.
4. **Real Cinematic Foley:** CC0/Freesound hull creaks, canyon wind, heavy iron chains, forge hammer, bone-shatter impacts (zero reused placeholder sword clangs).
5. **Visual Sign-Off Gate:** Render/capture an actual frame from the Godot gameplay camera (and Blender viewport) and verify silhouette, lighting contrast, and seam breakup before marking any pass complete.

---

## 6. Recommended Execution Order
1. **Verify Blender MCP:** Run a quick scene check + viewport screenshot via Blender MCP.
2. **Build First Proving-Ground Slice:** Start with **District 2 (Viaduct Toll Gate)** OR **Beat 2 (*The Ashen Reed* Playable Deck)**—generate the modular beveled `.glb` kit in Blender 5.3 with Poly Haven PBR textures, verify in Blender viewport, then wire into Godot 4.7 Forward+ with full look-dev.
3. **Wire Veo Cutscenes (Optional/Parallel):** Once keyframes are placed in `concept_art/void_crossing/`, automate Google Flow generation (`data/ACT0_VOID_CROSSING_SPEC.md` Section 4) and hook up `VideoStreamPlayer`.
