# Voiceover Manifest (Status: 45 Lines Integrated & Verified Across Act 0 & Planet 1)

All master reels in `DROP_HERE/` have been inspected, sliced into individual `24000 Hz` mono 16-bit PCM WAVs in `res://assets/audio/dialogue/` (and `res://assets/audio/bosses/`), imported cleanly into Godot 4.7.2, and routed through `act0_controller.gd`'s exclusive single-voice bus (`_play_vo_exclusive`) so **zero dialogue lines overlap** and every subtitle duration syncs automatically to the spoken recording.

---

## 1. Newly Integrated Act 0 Dubbed Lines (31 Lines from 7 Reels)

### Old Harl (`harl_act0_expanded_lines.wav`)
| Status | Filename | Length | Scene / Moment |
|---|---|---:|---|
| `[✓]` | `harl_act0_lens.wav` | `11.75s` | Handing Kael Sera's brass spyglass lens |
| `[✓]` | `harl_act0_idle.wav` | `7.52s` | Idle repeat line after oil delivery |

### Maren — Provisioner (`maren_provisioner_lines.wav`)
| Status | Filename | Length | Scene / Moment |
|---|---|---:|---|
| `[✓]` | `maren_act0_cider.wav` | `7.50s` | First visit — two stoneware cups of hot ginger cider |
| `[✓]` | `maren_act0_idle.wav` | `5.82s` | Idle repeat line at spice & cider stall |

### Tovin — Ironsmith (`tovin_ironsmith_lines.wav`, duplicate take 3 discarded)
| Status | Filename | Length | Scene / Moment |
|---|---|---:|---|
| `[✓]` | `tovin_act0_hone.wav` | `10.20s` | First visit — honing Null-Iron blade fuller |
| `[✓]` | `tovin_act0_idle.wav` | `4.20s` | Idle repeat line at forge |

### Sera Expanded & Sunset Steps (`sera_act0_expanded_lines.wav`)
| Status | Filename | Length | Scene / Moment |
|---|---|---:|---|
| `[✓]` | `sera_act0_sidequest_ask.wav` | `11.28s` | Morning side-quest hook (Harl's brass lens + Maren's cider) |
| `[✓]` | `sera_act0_items_ready.wav` | `8.30s` | Repeat line once Kael has both side-quest items |
| `[✓]` | `sera_act0_idle_hint.wav` | `7.42s` | Repeat hint before Kael collects both items |
| `[✓]` | `sera_act0_sunset_gifts.wav` | `8.97s` | Sunset Steps Shot 1 (when Kael brings lens/cider) |
| `[✓]` | `sera_act0_sunset_sit.wav` | `8.05s` | Sunset Steps Shot 1 (when Kael arrives without gifts) |
| `[✓]` | `sera_act0_sunset_spires.wav` | `10.55s` | Sunset Steps Shot 2 — Upper Houses & Marrow-cores |
| `[✓]` | `sera_act0_sunset_promise.wav` | `12.83s` | Sunset Steps Shot 4 — "Don't weigh anchor without me... Same steps tomorrow?" |

### Kael Expanded, Inspects & Sunset Steps (`kael_act0_expanded_lines.wav`)
| Status | Filename | Length | Scene / Moment |
|---|---|---:|---|
| `[✓]` | `kael_act0_sera_reply.wav` | `7.92s` | Morning conversation reply to Sera |
| `[✓]` | `kael_act0_beacon_sera_wait.wav` | `5.54s` | Dusk reminder to meet Sera on the West Overlook Steps |
| `[✓]` | `kael_act0_sunset_vow.wav` | `14.58s` | Sunset Steps Shot 3 — Kael's vow to sail past Orun's rings |
| `[✓]` | `kael_act0_sunset_tomorrow.wav` | `1.55s` | Sunset Steps Closing — "Same steps tomorrow, Sera." |
| `[✓]` | `kael_act0_eclipse_shout.wav` | `1.69s` | Real-Time 3D Eclipse Launch — "Orrik! Sera! Hold on!" |
| `[✓]` | `kael_act0_beacon_unlit.wav` | `7.46s` | Inspecting Parapet Watch-Beacon before dusk |
| `[✓]` | `kael_act0_rack_wrapped.wav` | `9.38s` | Inspecting Bram's wrapped Null-Iron blade rack |
| `[✓]` | `kael_act0_rack_claimed.wav` | `6.87s` | Inspecting empty oil-cloth rack after earning Vanguard |

### Valen Townsfolk Men & Women (`valen_townfolk_men.wav`, `valen_townfolk_women.wav`)
| Status | Filename | Length | NPC Bark Assignment |
|---|---|---:|---|
| `[✓]` | `villager_w_01_wind.wav` | `6.08s` | Canyon Weaver (`villager_walk_1`) |
| `[✓]` | `villager_w_02_pressure.wav` | `5.70s` | Quarter Herbalist (`villager_walk_2`) |
| `[✓]` | `villager_m_01_galleons.wav` | `7.24s` | Dock Rigging Hand (`villager_walk_3`) |
| `[✓]` | `villager_m_02_stairs.wav` | `6.10s` | Oil Porter (`villager_carrier_1`) |
| `[✓]` | `villager_m_03_windmill.wav` | `5.98s` | Mill Hauler (`villager_carrier_2`) |
| `[✓]` | `villager_m_04_citadel.wav` | `6.20s` | Quarter Mason (`villager_chat_a`) |
| `[✓]` | `villager_w_03_ward.wav` | `5.98s` | Elder's Kin (`villager_chat_c`) |
| `[✓]` | `villager_w_04_rings.wav` | `5.14s` | Canyon Spotter (`villager_rail_1`) |
| `[✓]` | `villager_m_05_footwork.wav` | `5.86s` | Ward Recruit Dain (`ward_trainee_1`) |
| `[✓]` | `villager_m_06_reed.wav` | `5.53s` | Ward Watchman Corin (`ward_trainee_2`) |

---

## 2. Previously Integrated Gauntlet, Prologue & Boss Lines (All Active)
- **Mentor Orrik (`res://assets/audio/dialogue/`):** `orrik_prologue_01_errands.wav` .. `04_beacon.wav`, `orrik_gauntlet_intro.wav`, `orrik_gauntlet_trials.wav`, `orrik_trial1_start.wav` .. `orrik_trial5_break.wav`, `orrik_vane_cine_01..03.wav`, `orrik_act0_intro.wav`, `orrik_spar_start.wav`, `orrik_deflect_01..03.wav`, `orrik_hit_01..03.wav`, `orrik_spar_complete.wav`, `mentor_orrik_eclipse.wav`.
- **Prologue Core (`res://assets/audio/dialogue/`):** `harl_prologue_01_oil.wav`, `harl_prologue_02_chime.wav`, `sera_prologue_01_errands.wav` .. `03_sunset.wav`, `kael_prologue_01_chime.wav`, `kael_prologue_02_eclipse_omen.wav`.
- **Marshal Varn (`res://assets/audio/bosses/`):** `boss_varn_intro.wav`, `boss_varn_phase2.wav`, `boss_varn_defeat.wav`.
