# Voiceover Manifest (Status: All 14 New Lines Integrated & Verified)

All 14 newly recorded lines from `DROP_HERE/orrik_gauntlet_all_lines.wav` and `DROP_HERE/varn_phase2_defeat_all_lines.wav` have been sliced into individual `24000 Hz` mono WAV files, imported into Godot, and synced to cutscene/trial durations so no line is clipped.

---

## 1. Mentor Orrik (`res://assets/audio/dialogue/`) — 12 New Lines Integrated

| Status | Filename | Length | Scene / Moment |
|---|---|---:|---|
| `[✓]` | `orrik_gauntlet_intro.wav` | `8.01s` | Act 0 — Opening Spar Cutscene (Shot 1) |
| `[✓]` | `orrik_gauntlet_trials.wav` | `10.94s` | Act 0 — Opening Spar Cutscene (Shot 2) |
| `[✓]` | `orrik_trial1_start.wav` | `9.69s` | Trial I Start (Combos & Heavy Cleave) |
| `[✓]` | `orrik_trial1_clear.wav` | `3.29s` | Trial I Complete |
| `[✓]` | `orrik_trial2_start.wav` | `9.64s` | Trial II Start (Quickstep & Dodge-Counter) |
| `[✓]` | `orrik_trial2_clear.wav` | `4.99s` | Trial II Complete |
| `[✓]` | `orrik_trial4_start.wav` | `9.04s` | Trial IV Start (Weapon Art & Resolve) |
| `[✓]` | `orrik_trial4_clear.wav` | `3.89s` | Trial IV Complete (Triggers Legacy Scene) |
| `[✓]` | `orrik_vane_cine_01.wav` | `8.19s` | Vane Legacy Cutscene (Shot 1) |
| `[✓]` | `orrik_vane_cine_02.wav` | `12.69s` | Vane Legacy Cutscene (Shot 2 — Stance Demo) |
| `[✓]` | `orrik_vane_cine_03.wav` | `11.49s` | Vane Legacy Cutscene (Shot 3 — Kael Learns) |
| `[✓]` | `orrik_trial5_break.wav` | `6.90s` | Trial V — Mid-Duel Guard Shatter Bark |

**Retained Existing Orrik WAVs (All Active):** `orrik_act0_intro.wav`, `orrik_spar_start.wav`, `orrik_deflect_01..03.wav`, `orrik_hit_01..03.wav`, `orrik_spar_complete.wav`, `mentor_orrik_eclipse.wav`.

---

## 2. Marshal Varn (`res://assets/audio/bosses/`) — 2 New Lines Integrated

| Status | Filename | Length | Scene / Moment |
|---|---|---:|---|
| `[✓]` | `boss_varn_phase2.wav` | `7.91s` | Planet 1 — Phase II Escalation Cutscene (55% HP) |
| `[✓]` | `boss_varn_defeat.wav` | `7.79s` | Planet 1 — Warlord Felled Slow-Mo Climax |

**Retained Existing Varn WAV (Active):** `boss_varn_intro.wav`.

---

## 3. Discarded Obsolete Audio Files (`[✓]` Deleted)

1. `assets/audio/bosses/boss_varn_intro_placeholder.wav` (+ `.import`)
2. `assets/audio/dialogue/mentor_orrik_eclipse_placeholder.wav` (+ `.import`)
3. `assets/audio/cutscenes/eclipse_kael_01_placeholder.wav` (+ `.import`)
4. `assets/audio/cutscenes/eclipse_kael_02_placeholder.wav` (+ `.import`)
5. `assets/audio/cutscenes/eclipse_kael_03_placeholder.wav` (+ `.import`)
6. `assets/audio/cutscenes/eclipse_kael_05_placeholder.wav` (+ `.import`)
7. `assets/audio/arena_dread_ambient.wav` (+ `.import`) — unused legacy ambient replaced by `planet01_sable_ambient.wav`
8. `DROP_HERE/*.import` — removed duplicate Godot import sidecars and added `DROP_HERE/.gdignore` so raw master reels stay preserved outside Godot's asset scan.
