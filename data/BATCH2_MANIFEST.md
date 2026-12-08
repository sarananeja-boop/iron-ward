# Batch 2 Asset Manifest (3D Pipeline & Audio Specs)

Drop the Batch 2 media files from Gemini into `incoming_batch2/` for automated conversion and sorting.

| Asset | Target Path | Rig / Scale Spec for Antigravity |
| :--- | :--- | :--- |
| **Stalker Enemy** | `concept_art/05_enemy_stalker_sheet.png` | Quadruped (`RIG_Stalker_Quad`), ~1.3m shoulder height, fast lunging ambusher (`0.6s` wind-up telegraph) |
| **Void Ravager Enemy** | `concept_art/06_enemy_void_ravager_apose.png` | Heavy Humanoid (`RIG_Heavy_8.5ft` / `UAL1`+`UAL2` scaled `1.4x`), stagger-bar bruiser |
| **Orrik (Mentor NPC)** | `concept_art/07_npc_mentor_orrik_apose.png` | Humanoid (`RIG_Human_6ft` / `UAL1`+`UAL2` `1.0x`), Act 0 Courtyard sparring master |
| **Ship Hub Props** | `concept_art/08_ship_hub_props_sheet.png` | 3 static `.glb` props (no rigging): Star Map Orrery, Weapon & Biomass Bench, Beacon Archive Terminal |
| **Act 0 Ambient Theme** | `assets/audio/music/act0_valen_sunlit_ambient.*` | Seamless loop for `scenes/homeworld/act0_courtyard.tscn` |
| **Marshal Varn Boss Intro** | `assets/audio/bosses/boss_varn_intro.wav` | Triggered on Planet 1 viaduct boss intro camera sweep (add subtle helmet reverb) |
| **Orrik Eclipse Sacrifice** | `assets/audio/dialogue/mentor_orrik_eclipse.wav` | Triggered during Act 0 Eclipse escape sequence / 2.5D cutscene |
