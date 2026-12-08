# Act 0 — "The Eclipse" 2.5D Motion-Panel Cutscene Spec

Ready-to-wire Godot `CanvasLayer` + `AnimationPlayer` timeline (~52 seconds total). Uses 5 painted `16:9` keyframes (`assets/cutscenes/eclipse/eclipse_01..05.png`), `cutscene_eclipse_narration.wav`, `mentor_orrik_eclipse.wav`, and `cutscene_eclipse_score.ogg`.

## Timeline & AnimationPlayer Tracks

| Time | Panel | Camera Motion (`TextureRect` scale/pos) | Audio & VFX Cues |
| :--- | :--- | :--- | :--- |
| **00:00 – 00:10** | `eclipse_01_dusk_beacon.png` | Slow zoom-in `1.00 -> 1.08`, pan slightly right toward the ringed gas giant | Start `cutscene_eclipse_score` (fade in 1.5s). Start `cutscene_eclipse_narration.wav` at `00:01.5` ("For twenty years..."). Subtle warm ember `GPUParticles2D`. |
| **00:10 – 00:21** | `eclipse_02_dreadnought_eclipse.png` | Crossfade `1.0s` → slow tilt upward `y: +25 -> -25`, zoom `1.04 -> 1.12` | Dread horn swell hits at `00:15`. Dim warm vignette into cold ash-blue `ColorRect` tint. Narration: "We were wrong. When the Pale Tithe blotted out the ring..." |
| **00:21 – 00:31** | `eclipse_03_drop_spikes.png` | Hard cut on impact! `0.35s` screen shake (`±14px`), fast pull-back `1.16 -> 1.05` | Play heavy impact SFX (`heavy_cleaver_impact_01.wav` pitched `-6st`). Increase drifting ember/ash particles. Narration: "...they came to harvest what slept in my blood." |
| **00:31 – 00:42** | `eclipse_04_orrik_last_stand.png` | Crossfade `0.6s` → slow push-in toward Orrik `1.02 -> 1.14`, subtle thruster rumble shake | Play `mentor_orrik_eclipse.wav` at `00:32.0` ("They didn't come for the spires, Kael..."). Steel deflect ring (`light_steel_deflect_01.wav`) right at `00:41.5` on cut-to-black. |
| **00:42 – 00:52** | `eclipse_05_awakening_void.png` | Fade from black `0.8s` → calm slow drift `1.00 -> 1.07` toward the cracked viewport | Play `awakening_surge.wav` softly (`-8 dB`) as pale-blue veins appear. Final narration beat ("And the dark beyond the Fracture."). Fade to black `1.5s` → load **Star-Skiff Hub / Planet 1**. |

## Player Experience Rules
- **Always Skippable:** Show a subtle bottom-right `[Hold Space / Esc to Skip]` hint after 2 seconds.
- **Zero UI Clutter:** Hide `CombatHUD` while cutscene plays; show clean centered subtitles matching the audio lines.
