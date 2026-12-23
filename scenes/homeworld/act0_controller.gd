extends Node3D

## Act 0 — "The Last Afternoon on Valen" (Living AC1-Style Highland Prologue & Real-Time 3D Eclipse):
##   Phase 1 — MORNING_DUTIES: Sunlit Valen morning -> Orrik sends Kael (sword sheathed at left hip)
##             into the bustling Poor Quarter to deliver lamp oil to Old Harl, ring the Memorial Chime,
##             and talk with Sera at the West Viaduct Overlook (plus Sera's mini side-quest & market shops).
##   Phase 2 — COMBAT_TRIALS: Warm afternoon -> Return to Orrik for the voiced 5-Trial Combat Mastery
##             Gauntlet & Vane Legacy Cutscene inside the chalk sparring ring.
##   Phase 3 — GOLDEN_DUSK: Rich amber sunset -> Orrik hands over Bram's Vanguard -> Sera sits solidly on
##             the West Overlook Stone Steps for an intimate heart-to-heart about Valen's future & Orun.
##   Phase 4 — ECLIPSE_LIVE_CUTSCENE: Lighting the Parapet Watch-Beacon triggers a full 100% REAL-TIME 3D
##             IN-ENGINE ECLIPSE CUTSCENE (3 Pale Tithe Dreadnoughts descending behind Orun, blazing
##             drop-spikes slamming Valen, 10-ft Warlord vs. Mentor Orrik's Last Stand, and The Ashen Reed
##             breaking anchor and launching into the darkened rings -> seamless transition into Planet 1!).

enum ProloguePhase {
	MORNING_DUTIES,
	READY_FOR_TRIALS,
	COMBAT_TRIALS,
	GOLDEN_DUSK,
	ECLIPSE_CINEMATIC,
}

const TEX_PAVE_DIFF := "res://assets/textures/valen/red_sandstone_pavement_diff.jpg"
const TEX_PAVE_NOR := "res://assets/textures/valen/red_sandstone_pavement_nor.jpg"
const TEX_PAVE_ROUGH := "res://assets/textures/valen/red_sandstone_pavement_rough.jpg"
const TEX_ORUN_BANDS := "res://assets/textures/orun_planet_bands.png"
const TEX_ORUN_RINGS := "res://assets/textures/orun_rings_alpha.png"

# Original OG Sunlit Valen Ambient Music ONLY (zero music clash!) + Omen SFX
const AUDIO_ACT0_AMBIENT := "res://assets/audio/music/act0_valen_sunlit_ambient.wav"
const AUDIO_ECLIPSE_HORN := "res://assets/audio/music/valen_eclipse_omen_horn.wav"
const SFX_CHIME_RING := "res://assets/audio/weapons/light_steel_deflect_01.wav"
const SFX_SMITHY_CLANG := "res://assets/audio/combat/blade_clash_ring.wav"
const SFX_ERUPT := "res://assets/audio/combat/bone_earth_eruption.wav"
const SFX_AWAKENING := "res://assets/audio/awakening_surge.wav"

# Real Voiced Prologue, Gauntlet & Live Eclipse Lines
const VO_ORRIK_PROLOGUE_01 := "res://assets/audio/dialogue/orrik_prologue_01_errands.wav"
const VO_ORRIK_PROLOGUE_02 := "res://assets/audio/dialogue/orrik_prologue_02_return_spar.wav"
const VO_ORRIK_PROLOGUE_03 := "res://assets/audio/dialogue/orrik_prologue_03_vanguard.wav"
const VO_ORRIK_PROLOGUE_04 := "res://assets/audio/dialogue/orrik_prologue_04_beacon.wav"
const VO_ORRIK_ECLIPSE := "res://assets/audio/dialogue/mentor_orrik_eclipse.wav"
const VO_SERA_PROLOGUE_01 := "res://assets/audio/dialogue/sera_prologue_01_errands.wav"
const VO_SERA_PROLOGUE_02 := "res://assets/audio/dialogue/sera_prologue_02_stance.wav"
const VO_SERA_PROLOGUE_03 := "res://assets/audio/dialogue/sera_prologue_03_sunset.wav"
const VO_HARL_PROLOGUE_01 := "res://assets/audio/dialogue/harl_prologue_01_oil.wav"
const VO_HARL_PROLOGUE_02 := "res://assets/audio/dialogue/harl_prologue_02_chime.wav"
const VO_KAEL_PROLOGUE_01 := "res://assets/audio/dialogue/kael_prologue_01_chime.wav"
const VO_KAEL_PROLOGUE_02 := "res://assets/audio/dialogue/kael_prologue_02_eclipse_omen.wav"

const VO_GAUNTLET_INTRO := "res://assets/audio/dialogue/orrik_gauntlet_intro.wav"
const VO_GAUNTLET_TRIALS := "res://assets/audio/dialogue/orrik_gauntlet_trials.wav"
const VO_VANE_CINE_01 := "res://assets/audio/dialogue/orrik_vane_cine_01.wav"
const VO_VANE_CINE_02 := "res://assets/audio/dialogue/orrik_vane_cine_02.wav"
const VO_VANE_CINE_03 := "res://assets/audio/dialogue/orrik_vane_cine_03.wav"

# Newly Dubbed Act 0 Expanded VO Lines (Harl, Maren, Tovin, Sera, Kael & Valen Townsfolk)
const VO_HARL_LENS := "res://assets/audio/dialogue/harl_act0_lens.wav"
const VO_HARL_IDLE := "res://assets/audio/dialogue/harl_act0_idle.wav"
const VO_MAREN_CIDER := "res://assets/audio/dialogue/maren_act0_cider.wav"
const VO_MAREN_IDLE := "res://assets/audio/dialogue/maren_act0_idle.wav"
const VO_TOVIN_HONE := "res://assets/audio/dialogue/tovin_act0_hone.wav"
const VO_TOVIN_IDLE := "res://assets/audio/dialogue/tovin_act0_idle.wav"

const VO_SERA_SIDEQUEST_ASK := "res://assets/audio/dialogue/sera_act0_sidequest_ask.wav"
const VO_SERA_ITEMS_READY := "res://assets/audio/dialogue/sera_act0_items_ready.wav"
const VO_SERA_IDLE_HINT := "res://assets/audio/dialogue/sera_act0_idle_hint.wav"
const VO_SERA_SUNSET_GIFTS := "res://assets/audio/dialogue/sera_act0_sunset_gifts.wav"
const VO_SERA_SUNSET_SIT := "res://assets/audio/dialogue/sera_act0_sunset_sit.wav"
const VO_SERA_SUNSET_SPIRES := "res://assets/audio/dialogue/sera_act0_sunset_spires.wav"
const VO_SERA_SUNSET_PROMISE := "res://assets/audio/dialogue/sera_act0_sunset_promise.wav"

const VO_KAEL_SERA_REPLY := "res://assets/audio/dialogue/kael_act0_sera_reply.wav"
const VO_KAEL_BEACON_SERA_WAIT := "res://assets/audio/dialogue/kael_act0_beacon_sera_wait.wav"
const VO_KAEL_SUNSET_VOW := "res://assets/audio/dialogue/kael_act0_sunset_vow.wav"
const VO_KAEL_SUNSET_TOMORROW := "res://assets/audio/dialogue/kael_act0_sunset_tomorrow.wav"
const VO_KAEL_ECLIPSE_SHOUT := "res://assets/audio/dialogue/kael_act0_eclipse_shout.wav"
const VO_KAEL_BEACON_UNLIT := "res://assets/audio/dialogue/kael_act0_beacon_unlit.wav"
const VO_KAEL_RACK_WRAPPED := "res://assets/audio/dialogue/kael_act0_rack_wrapped.wav"
const VO_KAEL_RACK_CLAIMED := "res://assets/audio/dialogue/kael_act0_rack_claimed.wav"

const WARLORD_RIG := "res://assets/characters/varn_t2_rigged.glb"
const QUEST_ACT0 := "res://data/quests/mq_00_homeworld_vigil.tres"
const PLANET_01_SCENE := "res://scenes/planets/planet_01/arena_greybox.tscn"

const RING_CENTER := Vector3(0.5, 0.0, -0.5)
const RING_RADIUS := 5.45

const VILLAGER_BARKS := {
	&"villager_walk_1": [
		"CANYON WEAVER",
		"Wind's steady off the gorge today—keeps the lower mills turning and the dust out of the dye vats.",
		"res://assets/audio/dialogue/villager_w_01_wind.wav",
	],
	&"villager_walk_2": [
		"QUARTER HERBALIST",
		"Morning, Kael. Tell Orrik my rheumatism says the pressure's dropping, even if the sky looks clear.",
		"res://assets/audio/dialogue/villager_w_02_pressure.wav",
	],
	&"villager_walk_3": [
		"DOCK RIGGING HAND",
		"Saw three Upper-House sky-galleons slip past the Citadel spires at dawn—all white canvas and fresh Marrow-cores.",
		"res://assets/audio/dialogue/villager_m_01_galleons.wav",
	],
	&"villager_carrier_1": [
		"OIL PORTER",
		"Careful on the stairs, lad—two flasks cracked yesterday, and the steps smelled like lamp grease till dusk.",
		"res://assets/audio/dialogue/villager_m_02_stairs.wav",
	],
	&"villager_carrier_2": [
		"MILL HAULER",
		"Your father helped raise that west windmill twenty winters back. Still turns truer than any timber in the canyon.",
		"res://assets/audio/dialogue/villager_m_03_windmill.wav",
	],
	&"villager_chat_a": [
		"QUARTER MASON",
		"The Citadel lords hoard every clean Aether-core shard, then wonder why the lower steps burn oil till midnight.",
		"res://assets/audio/dialogue/villager_m_04_citadel.wav",
	],
	&"villager_chat_c": [
		"ELDER'S KIN",
		"Good to see an Iron Ward blade walking the lower cobbles, Kael. Folks down here don't forget who looks after them.",
		"res://assets/audio/dialogue/villager_w_03_ward.wav",
	],
	&"villager_rail_1": [
		"CANYON SPOTTER",
		"Look at Orun's rings today—never seen the ice band catch the sun quite that bright.",
		"res://assets/audio/dialogue/villager_w_04_rings.wav",
	],
	&"ward_trainee_1": [
		"WARD RECRUIT DAIN",
		"Orrik had us drilling footwork since first light. Don't let him catch you flat-footed in the chalk ring, Kael.",
		"res://assets/audio/dialogue/villager_m_05_footwork.wav",
	],
	&"ward_trainee_2": [
		"WARD WATCHMAN CORIN",
		"The Ashen Reed's anchor chains are humming in the updraft. That keel-core still wants the open void.",
		"res://assets/audio/dialogue/villager_m_06_reed.wav",
	],
}

@onready var player: Node = $Player
@onready var orrik: Node = $MentorOrrik
@onready var hud: Node = $CombatHUD
@onready var sun_light: DirectionalLight3D = $SunLight
@onready var world_env: WorldEnvironment = $WorldEnvironment

var _phase: ProloguePhase = ProloguePhase.MORNING_DUTIES
var _world_refs: Dictionary = {}
var _orun_sphere: MeshInstance3D = null
var _orun_mat: ShaderMaterial = null
var _ambient_player: AudioStreamPlayer = null
var _vo_player: AudioStreamPlayer = null
var _fade_overlay: ColorRect = null
var _context_card_layer: CanvasLayer = null
var _context_card_root: Control = null
var _context_card_active: bool = false
var _lore_panel_layer: CanvasLayer = null
var _lore_panel_active: bool = false
var _opening_vo_played: bool = false
var _duck_timer: float = 0.0
var _time_elapsed: float = 0.0
var _ship_launching: bool = false

# Morning Duties & Sera Mini Side-Quest State
var _done_harl_oil: bool = false
var _done_chime: bool = false
var _done_sera_morning: bool = false
var _sera_sidequest_active: bool = false
var _has_spyglass_lens: bool = false
var _has_spiced_cider: bool = false
var _done_sera_sunset_steps: bool = false
var _smithy_honed: bool = false
var _spar_done: bool = false

# Interactable proximity tracking
var _watch_beacon_near: bool = false
var _west_gate_near: bool = false
var _west_gate_label: Label3D = null
var _spawn_from_d1: Marker3D = null
var _near_inspectable: String = ""
var _inspect_labels: Dictionary = {}

# Optional CLI screenshot capture for automated visual verification
var _screenshot_path: String = ""
var _screenshot_frames: int = 0

# Cinematic / Dialogue concurrency control
var _cine_token: int = 0
var _cine_playing: bool = false
var _cine_kind: String = ""
var _dialogue_busy: bool = false
var _ring_barrier: StaticBody3D = null
var _ring_colliders: Array[CollisionShape3D] = []


func _ready() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	var cli_spawn := ""
	var cli_tod := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			_screenshot_path = arg.substr("--screenshot=".length())
		elif arg.begins_with("--spawn="):
			cli_spawn = arg.substr("--spawn=".length())
		elif arg.begins_with("--tod="):
			cli_tod = arg.substr("--tod=".length())

	if nm != null:
		nm.ensure_act0_quest_started()
		nm.ensure_act0_ambient_music()
		if cli_spawn != "":
			nm.act0_next_spawn_id = cli_spawn
		if cli_tod != "":
			nm.act0_time_of_day = cli_tod
			if cli_tod == "sunset":
				nm.act0_phase = nm.Act0Phase.GOLDEN_DUSK
		if _screenshot_path != "":
			# Avoid blocking CLI verification screenshots with the opening context card
			nm.act0_opening_shown = true
		_pull_state_from_narrative_manager()
	else:
		_register_act0_quest()

	_style_limestone_floor()
	_build_real_3d_planet_orun()
	_build_shared_vo_and_fade()

	# Build upgraded Courtyard + Sky-Dock + Vista; retire legacy ZoneC_PoorQuarter blockout (District 1 is now canonical!)
	var builder := ValenWorldBuilder.new()
	_world_refs = builder.build_valen_world(self, false)
	_wire_world_interactables()
	_build_west_gate_and_spawn()
	_build_sparring_ring_barrier()
	_start_og_sunlit_ambient()

	# Spawn Kael cleanly at SpawnFromD1 when returning from District 1, else default courtyard start
	if player:
		var spawn_id: String = nm.act0_next_spawn_id if nm != null else "default"
		if spawn_id == "from_d1" and _spawn_from_d1 != null:
			Act0Shared.spawn_player_at_marker(player, _spawn_from_d1, nm, 4.0)
		else:
			if nm == null or not nm.has_flag(&"flag_vane_stance_learned"):
				player.vane_stance_unlocked = false
			else:
				player.vane_stance_unlocked = true
			if player.has_method("set_weapon_sheathed"):
				var sheathed: bool = nm.act0_weapon_sheathed if nm != null else true
				player.set_weapon_sheathed(sheathed, false)
			if nm != null:
				nm.act0_next_spawn_id = "default"

	hud.bind_player(player)
	Act0Shared.refresh_hud_quest_tracker(hud, nm)
	if orrik:
		if orrik.has_signal("subtitle_spoken"):
			orrik.subtitle_spoken.connect(func(sp: String, txt: String, dur: float) -> void:
				hud.show_subtitle(sp, txt, dur)
				_duck_music(dur)
			)
		if orrik.has_signal("trial_ui_updated"):
			orrik.trial_ui_updated.connect(func(title: String, goal: String, controls_hint: String, active: bool) -> void:
				if hud and hud.has_method("set_trial_status"):
					hud.set_trial_status(title, goal, controls_hint, active)
			)
		if orrik.has_signal("interact_requested"):
			orrik.interact_requested.connect(_on_orrik_interacted)
		if orrik.has_signal("gauntlet_intro_requested"):
			orrik.gauntlet_intro_requested.connect(_play_gauntlet_intro_cutscene)
		if orrik.has_signal("vane_lesson_requested"):
			orrik.vane_lesson_requested.connect(_play_vane_legacy_cutscene)
		if orrik.has_signal("spar_completed"):
			orrik.spar_completed.connect(_on_spar_completed)
		_sync_orrik_for_current_phase()

	# Sync Courtyard lighting immediately to persisted time-of-day ("morning", "afternoon", or "sunset")
	var tod: String = nm.act0_time_of_day if nm != null else "morning"
	if tod != "morning":
		_transition_time_of_day(tod, true)
	if _phase == ProloguePhase.GOLDEN_DUSK:
		var wl: OmniLight3D = _world_refs.get("watch_light")
		if wl:
			wl.light_energy = 3.2

	_refresh_prologue_tracker()

	if nm == null or not nm.act0_opening_shown:
		if nm != null:
			nm.act0_opening_shown = true
		_show_opening_context_card()
	else:
		_opening_vo_played = true


func _pull_state_from_narrative_manager() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null:
		return
	nm.sync_act0_story_flags()
	_phase = int(nm.act0_phase) as ProloguePhase
	_done_harl_oil = nm.act0_done_harl_oil
	_done_chime = nm.act0_done_chime
	_done_sera_morning = nm.act0_done_sera_morning
	_sera_sidequest_active = nm.act0_sera_sidequest_active
	_has_spyglass_lens = nm.act0_has_spyglass_lens
	_has_spiced_cider = nm.act0_has_spiced_cider
	_done_sera_sunset_steps = nm.act0_done_sera_sunset_steps
	_smithy_honed = nm.act0_smithy_honed
	_spar_done = nm.act0_spar_done


func _push_state_to_narrative_manager() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null:
		return
	nm.act0_phase = int(_phase)
	nm.act0_done_harl_oil = _done_harl_oil
	nm.act0_done_chime = _done_chime
	nm.act0_done_sera_morning = _done_sera_morning
	nm.act0_sera_sidequest_active = _sera_sidequest_active
	nm.act0_has_spyglass_lens = _has_spyglass_lens
	nm.act0_has_spiced_cider = _has_spiced_cider
	nm.act0_done_sera_sunset_steps = _done_sera_sunset_steps
	nm.act0_smithy_honed = _smithy_honed
	nm.act0_spar_done = _spar_done
	nm.sync_act0_story_flags()


func _sync_orrik_for_current_phase() -> void:
	if orrik == null:
		return
	if _spar_done or _phase == ProloguePhase.GOLDEN_DUSK:
		orrik.set("_spar_done", true)
	if orrik.has_method("set_prompt_text"):
		match _phase:
			ProloguePhase.READY_FOR_TRIALS:
				orrik.set_prompt_text("[E] Report to Orrik & Begin Combat Trials")
			ProloguePhase.GOLDEN_DUSK:
				orrik.set_prompt_text("[E] Speak with Mentor Orrik")
			_:
				orrik.set_prompt_text("[E] Speak with Mentor Orrik")


func _build_west_gate_and_spawn() -> void:
	_spawn_from_d1 = Marker3D.new()
	_spawn_from_d1.name = "SpawnFromD1"
	# Placed cleanly just past the West Gate threshold facing East (+X -> yaw -90 deg) toward Orrik & The Ashen Reed!
	_spawn_from_d1.position = Vector3(-12.6, 0.1, 3.5)
	_spawn_from_d1.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	add_child(_spawn_from_d1)

	var gate_pos: Vector3 = _world_refs.get("west_gate_pos", Vector3(-15.8, 0.0, 3.5))
	var gate := Act0Shared.create_zone_gate(
		self,
		"WestGateToDistrict1",
		gate_pos,
		"[E] Descend to District 1 — Poor Quarter Market",
		2.8,
		func() -> void:
			_west_gate_near = true
			if _west_gate_label:
				_west_gate_label.visible = not _cine_playing and _phase != ProloguePhase.COMBAT_TRIALS,
		func() -> void:
			_west_gate_near = false
			if _west_gate_label:
				_west_gate_label.visible = false
	)
	_west_gate_label = gate["label"]


func _show_opening_context_card() -> void:
	## Grounded atmospheric opening world-context card so a brand-new player immediately understands
	## Valen's 3-tier society (Upper Houses, Iron Ward, Poor Quarter), First Marrow Aether-Cores,
	## and who Kael Vane & Mentor Orrik are — before Orrik delivers his sunlit morning send-off!
	_context_card_active = true
	_context_card_layer = CanvasLayer.new()
	_context_card_layer.name = "Act0OpeningContextCard"
	_context_card_layer.layer = 82
	add_child(_context_card_layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.modulate.a = 0.0
	_context_card_layer.add_child(root)
	_context_card_root = root

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0.03, 0.03, 0.04, 0.56)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -410
	panel.offset_right = 410
	panel.offset_top = -155
	panel.offset_bottom = 155
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.055, 0.05, 0.90)
	sb.border_color = Color(0.76, 0.64, 0.40, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 34
	sb.content_margin_right = 34
	sb.content_margin_top = 24
	sb.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", sb)
	root.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var k_lbl := Label.new()
	k_lbl.text = "PROLOGUE  ·  THREE CENTURIES AFTER ALDRIC'S FIRST KEEL"
	k_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k_lbl.add_theme_font_size_override("font_size", 12)
	k_lbl.add_theme_color_override("font_color", Color(0.84, 0.72, 0.44))
	vb.add_child(k_lbl)

	var title_lbl := Label.new()
	title_lbl.text = "VALEN — CANYON MOON OF RINGED ORUN"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 24)
	title_lbl.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84))
	vb.add_child(title_lbl)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0, 1)
	rule.color = Color(0.76, 0.64, 0.40, 0.48)
	vb.add_child(rule)

	var body := Label.new()
	body.text = (
		"High on the white plateau, the Upper Houses hoard refined First Marrow Aether-Cores to sail the void in luxury.\n\n"
		+ "Down in the sandstone canyon, the Poor Quarter survives on wooden windmills and lamp oil—guarded only by the Iron Ward.\n\n"
		+ "You are Kael Vane, orphan of a Ward captain lost beyond Orun's rings, raised by Mentor Orrik beneath the Citadel's shadow."
	)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 15)
	body.add_theme_color_override("font_color", Color(0.90, 0.87, 0.80))
	vb.add_child(body)

	var hint := Label.new()
	hint.text = "[Space] Continue"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.72, 0.68, 0.58, 0.85))
	vb.add_child(hint)

	var tw := create_tween()
	tw.tween_property(root, "modulate:a", 1.0, 0.65)

	# Start the 9.5s reading timer AFTER initial frames render so cold shader compile never eats the card!
	_arm_context_card_autodismiss()


func _arm_context_card_autodismiss() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree() or not _context_card_active:
		return
	await get_tree().create_timer(9.5, true, false, true).timeout
	if is_inside_tree() and _context_card_active:
		_dismiss_opening_context_card()


func _dismiss_opening_context_card() -> void:
	if not _context_card_active:
		return
	_context_card_active = false
	if _context_card_root != null and is_instance_valid(_context_card_root):
		var tw := create_tween()
		tw.tween_property(_context_card_root, "modulate:a", 0.0, 0.65)
		tw.tween_callback(func() -> void:
			if _context_card_layer != null and is_instance_valid(_context_card_layer):
				_context_card_layer.queue_free()
				_context_card_layer = null
				_context_card_root = null
		)
	_trigger_opening_orrik_sendoff()


func _trigger_opening_orrik_sendoff() -> void:
	if _opening_vo_played:
		return
	_opening_vo_played = true
	get_tree().create_timer(0.55).timeout.connect(func() -> void:
		if is_inside_tree() and _phase == ProloguePhase.MORNING_DUTIES and not _dialogue_busy and not _cine_playing:
			var dur := _play_vo_exclusive(VO_ORRIK_PROLOGUE_01, 13.5)
			hud.show_subtitle(
				"ORRIK",
				"Before we spar, run these oil flasks down to Old Harl in the lower quarter, check the memorial chime, and tell Sera to stop sulking by the viaduct. A ward-blade knows who he's guarding.",
				dur
			)
	)


func _build_shared_vo_and_fade() -> void:
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 90
	add_child(fade_layer)
	_fade_overlay = ColorRect.new()
	_fade_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	fade_layer.add_child(_fade_overlay)


func _stop_all_voices() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.stop_act0_vo()
	if _vo_player != null and _vo_player.playing:
		_vo_player.stop()
	if orrik != null and orrik.has_method("stop_voice"):
		orrik.stop_voice()


func _play_vo_exclusive(wav_path: String, fallback_dur: float = 4.5) -> float:
	## Single exclusive voice bus routed through NarrativeManager (ZERO overlap within or across scene switches!).
	_stop_all_voices()
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		return nm.play_act0_vo_exclusive(wav_path, fallback_dur)
	return fallback_dur


func _process(delta: float) -> void:
	_time_elapsed += delta
	if _orun_sphere != null:
		_orun_sphere.rotate_y(0.005 * delta)

	# Gentle canyon updraft bobbing on moored "The Ashen Reed" (disabled while launching during Eclipse!)
	var ship: Node3D = _world_refs.get("ashen_reed")
	if ship != null and is_instance_valid(ship) and not _ship_launching:
		var base_y: float = _world_refs.get("ashen_reed_base_y", 1.65)
		ship.position.y = base_y + sin(_time_elapsed * 0.72) * 0.28
		ship.rotation_degrees.z = sin(_time_elapsed * 0.48) * 1.05

	for wm in _world_refs.get("windmills", []):
		if is_instance_valid(wm) and wm.name == "WindmillRotor":
			wm.rotate_z(-0.42 * delta)
	for dg in _world_refs.get("distant_galleons", []):
		var gnode: Node3D = dg["node"]
		if is_instance_valid(gnode):
			gnode.position.x += float(dg["speed"]) * delta
			gnode.position.y = float(dg["base_y"]) + sin(_time_elapsed * 0.5 + gnode.position.x * 0.05) * 0.65
			if gnode.position.x > 115.0:
				gnode.position.x = -115.0
			elif gnode.position.x < -115.0:
				gnode.position.x = 115.0

	# Keep persistent ambient music eclipse-fade synced via NarrativeManager!
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.set_act0_music_eclipse_fade(_phase == ProloguePhase.ECLIPSE_CINEMATIC)

	if _screenshot_path != "":
		_screenshot_frames += 1
		if _screenshot_frames == 20:
			var img := get_viewport().get_texture().get_image()
			if img:
				var err := img.save_png(_screenshot_path)
				print("[Act0Courtyard] Saved screenshot to %s (err=%d)" % [_screenshot_path, err])
			get_tree().quit()


func _duck_music(dur: float) -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.duck_act0_music(dur)


func _wire_world_interactables() -> void:
	var w_area: Area3D = _world_refs.get("watch_area")
	if w_area != null:
		w_area.body_entered.connect(func(b: Node3D) -> void:
			if b.is_in_group("player"):
				_watch_beacon_near = true
				_update_watch_prompt()
		)
		w_area.body_exited.connect(func(b: Node3D) -> void:
			if b.is_in_group("player"):
				_watch_beacon_near = false
				var wp: Label3D = _world_refs.get("watch_prompt")
				if wp:
					wp.visible = false
		)

	# Courtyard inspectables (Aldric Monument & Memorial Chime now live in upgraded District 1 Market!)
	_add_inspect_point("bram_rack", _world_refs.get("bram_rack_pos", Vector3(-9.2, 0, 2.0)), "[E] Inspect Oil-Cloth Bundle (Bram's Blade)", 2.5)
	_add_inspect_point("dock_crate", _world_refs.get("dock_crate_pos", Vector3(19.6, 0, -7.8)), "[E] Inspect Dock Oil Crate & Mooring Manifest", 2.5)


func _add_inspect_point(key: String, pos: Vector3, prompt_txt: String, radius: float = 2.6) -> void:
	var holder := Node3D.new()
	holder.name = "Inspect_" + key
	holder.position = pos
	add_child(holder)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 2.55 if key == "hero_statue" else (2.25 if key == "memorial_chime" else 1.85), 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 23
	lbl.outline_size = 7
	lbl.modulate = Color(0.96, 0.90, 0.74)
	lbl.text = prompt_txt
	lbl.visible = false
	holder.add_child(lbl)
	_inspect_labels[key] = lbl

	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 9
	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = radius
	col.shape = sp
	area.add_child(col)
	holder.add_child(area)
	area.body_entered.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			_near_inspectable = key
			lbl.visible = not _cine_playing
	)
	area.body_exited.connect(func(b: Node3D) -> void:
		if b.is_in_group("player"):
			if _near_inspectable == key:
				_near_inspectable = ""
			lbl.visible = false
	)


func _update_watch_prompt() -> void:
	var wp: Label3D = _world_refs.get("watch_prompt")
	if wp == null:
		return
	if _phase == ProloguePhase.GOLDEN_DUSK:
		if not _done_sera_sunset_steps:
			wp.text = "[E] Light Watch-Beacon (Tip: Sit with Sera on the Overlook Steps first!)"
		else:
			wp.text = "[E] Light Sunset Watch-Beacon"
	else:
		wp.text = "[E] Inspect Parapet Watch-Beacon"
	wp.visible = _watch_beacon_near and not _cine_playing


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed):
		return

	if _lore_panel_active and (event.keycode == KEY_SPACE or event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_E or event.physical_keycode == KEY_X):
		_close_lore_panel()
		return

	if _context_card_active and (event.keycode == KEY_SPACE or event.keycode == KEY_ESCAPE):
		_dismiss_opening_context_card()
		return

	if _cine_playing and event.keycode == KEY_SPACE:
		match _cine_kind:
			"gauntlet_intro":
				_finish_gauntlet_intro_into_trial1()
			"vane_legacy":
				_finish_vane_cutscene_into_drill()
			"sera_steps":
				_finish_sera_sunset_steps()
			"eclipse_live":
				_transition_to_planet_01()
		return

	if event.keycode == KEY_M:
		_abort_act0_cinematic()
		var nm_m := get_node_or_null("/root/NarrativeManager")
		if nm_m != null:
			nm_m.stop_act0_ambient_music()
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().change_scene_to_file("res://scenes/hub/star_map_menu.tscn")
		return
	if event.keycode == KEY_T and not _cine_playing:
		_play_vane_legacy_cutscene()
		return
	if event.keycode == KEY_G and not _cine_playing:
		_enter_golden_dusk(true)
		return
	if event.keycode == KEY_P and not _cine_playing:
		_play_eclipse_live_cinematic()
		return

	if event.physical_keycode == KEY_E and not _cine_playing and not _dialogue_busy:
		_handle_world_interact()


func _handle_world_interact() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null and nm.is_scene_transitioning():
		return

	# Priority order guarantees pressing [E] at a Zone Gate / Shrine / Monument / Story NPC NEVER simultaneously fires a passing villager!
	if _west_gate_near and _phase != ProloguePhase.COMBAT_TRIALS:
		_push_state_to_narrative_manager()
		if nm != null:
			nm.transition_to_scene(Act0Shared.SCENE_D1_MARKET, "from_courtyard", player)
		return

	if _watch_beacon_near:
		if _phase == ProloguePhase.GOLDEN_DUSK:
			_play_eclipse_live_cinematic()
		else:
			var dur := _play_vo_exclusive(VO_KAEL_BEACON_UNLIT, 7.5)
			hud.show_subtitle("KAEL", "The parapet watch-beacon stays unlit until dusk. Orrik wants the morning duties and trials finished before the ring sets.", dur)
		return

	if _near_inspectable == "hero_statue":
		_inspect_aldric_statue()
		return

	if _near_inspectable == "memorial_chime":
		_ring_memorial_chime()
		return

	var harl: ValenTownNPC = _world_refs.get("harl_npc")
	if harl != null and harl.is_player_near():
		_interact_with_harl(harl)
		return

	var sera: ValenTownNPC = _world_refs.get("sera_npc")
	if sera != null and sera.is_player_near():
		if _phase == ProloguePhase.GOLDEN_DUSK:
			_play_sera_sunset_steps_scene()
		else:
			_interact_with_sera_morning(sera)
		return

	for shop_npc in _world_refs.get("shop_npcs", []):
		if shop_npc is ValenTownNPC and shop_npc.is_player_near():
			_interact_with_shop(shop_npc)
			return

	if _near_inspectable == "bram_rack":
		if _phase == ProloguePhase.GOLDEN_DUSK:
			var dur := _play_vo_exclusive(VO_KAEL_RACK_CLAIMED, 6.9)
			hud.show_subtitle("KAEL", "Empty oil-cloth left on the rack. Vanguard is finally in my hand — where my father meant it to be.", dur)
		else:
			var dur := _play_vo_exclusive(VO_KAEL_RACK_WRAPPED, 9.4)
			hud.show_subtitle("KAEL", "Bram Vane's Null-Iron blade — still bound in oiled canvas since he shipped out for Sable. Orrik won't unwrap it until I earn the Vane Form.", dur)
		return
	if _near_inspectable == "dock_crate":
		hud.show_subtitle("DOCK MANIFEST", "The Ashen Reed — Keel Core Charge: 64%. Upper Houses tax clean Marrow shards at 80%; the Iron Ward rations lamp oil to keep the lower quarter lit.", 6.8)
		return

	for v in _world_refs.get("villager_npcs", []):
		if v is ValenTownNPC and v.is_player_near():
			var bark: Array = VILLAGER_BARKS.get(v.npc_id, [v.display_name.to_upper(), "Fair winds over the canyon today, Kael.", ""])
			var vo_path: String = bark[2] if bark.size() > 2 else ""
			var dur := _play_vo_exclusive(vo_path, 5.2)
			if player:
				v.face_point(player.global_position, true)
			v.speak_vo("", dur)
			hud.show_subtitle(bark[0], bark[1], dur)
			return


# =========================================================================
# PHASE 1 — MORNING DUTIES, SHOPS & SERA'S MINI SIDE-QUEST
# =========================================================================

func _inspect_aldric_statue() -> void:
	## Legendary Hero Monument Lore Card — establishes Valen's founding history, the First Marrow divide,
	## and plants a long-arc narrative flag (`flag_lore_aldric_statue`) for callbacks on Planets 1–4!
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.set_flag(&"flag_lore_aldric_statue", true)
	CombatVFX.play_sfx_2d(self, SFX_CHIME_RING, -7.5, 0.72, 0.78)
	_open_lore_panel(
		"MONUMENT OF VALEN  ·  POOR QUARTER PLAZA",
		"ALDRIC OF THE FIRST KEEL — \"THE SKY-BREAKER\"",
		"\"Three centuries past, when Valen's canyon froze beneath Orun's shadow, Aldric forged the First Keel from raw Null-Iron and sailed alone beyond the ice rings.\n\n"
		+ "He returned dragging a single living crystal of the First Marrow—enough to raise the Upper Plateau, turn the canyon windmills, and found the Iron Ward so no sky-lord could chain the common folk.\n\n"
		+ "When Aldric weighed anchor a second time for the outer dead-star reefs, neither ship nor captain returned. Within a generation, the Upper Houses walled off the Citadel plateau, taxed every Marrow shard, and left Aldric's bronze statue down here with the lamp-oil cutters who still remember his oath.\""
	)


func _open_lore_panel(kicker: String, title: String, body_text: String) -> void:
	_close_lore_panel()
	_lore_panel_active = true
	if player and player.has_method("set_input_locked"):
		player.set_input_locked(true)

	_lore_panel_layer = CanvasLayer.new()
	_lore_panel_layer.name = "MonumentLoreOverlay"
	_lore_panel_layer.layer = 85
	add_child(_lore_panel_layer)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.02, 0.03, 0.62)
	_lore_panel_layer.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -390
	panel.offset_right = 390
	panel.offset_top = -185
	panel.offset_bottom = 185
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.055, 0.048, 0.94)
	sb.border_color = Color(0.76, 0.64, 0.38, 0.90)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 32
	sb.content_margin_right = 32
	sb.content_margin_top = 24
	sb.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", sb)
	_lore_panel_layer.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var k := Label.new()
	k.text = kicker
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_theme_font_size_override("font_size", 12)
	k.add_theme_color_override("font_color", Color(0.84, 0.72, 0.44))
	vb.add_child(k)

	var t := Label.new()
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 21)
	t.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84))
	vb.add_child(t)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0, 1)
	rule.color = Color(0.76, 0.64, 0.38, 0.50)
	vb.add_child(rule)

	var b := Label.new()
	b.text = body_text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color(0.90, 0.86, 0.78))
	vb.add_child(b)

	var foot := Label.new()
	foot.text = "[E / Space / Esc] Close Inscription"
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_font_size_override("font_size", 12)
	foot.add_theme_color_override("font_color", Color(0.72, 0.68, 0.58))
	vb.add_child(foot)


func _close_lore_panel() -> void:
	_lore_panel_active = false
	if _lore_panel_layer != null and is_instance_valid(_lore_panel_layer):
		_lore_panel_layer.queue_free()
		_lore_panel_layer = null
	if player and not _cine_playing and player.has_method("set_input_locked"):
		player.set_input_locked(false)


func _ring_memorial_chime() -> void:
	_dialogue_busy = true
	CombatVFX.play_sfx_2d(self, SFX_CHIME_RING, -3.5, 0.86, 0.92)
	if not _done_chime:
		_done_chime = true
		var nm := get_node_or_null("/root/NarrativeManager")
		if nm:
			nm.set_flag(&"flag_act0_chime_rung", true)
			nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_chime_rung")
		var dur := _play_vo_exclusive(VO_KAEL_PROLOGUE_01, 5.8)
		hud.show_subtitle("KAEL", "Bram Vane. First Ward. Still waiting for the ship that never came home.", dur)
		var lbl: Label3D = _inspect_labels.get("memorial_chime")
		if lbl:
			lbl.text = "[E] Ring Quarter Memorial Chime (Honored)"
		_check_morning_duties_complete()
		_refresh_prologue_tracker()
		await get_tree().create_timer(minf(dur, 4.5), true, false, true).timeout
	else:
		hud.show_subtitle("MEMORIAL CHIME", "Tarnished bronze tubes ring softly in the canyon breeze, inscribed with the names of fallen Iron Ward sailors.", 4.2)
		await get_tree().create_timer(1.4, true, false, true).timeout
	_dialogue_busy = false


func _interact_with_harl(harl: ValenTownNPC) -> void:
	_dialogue_busy = true
	if player:
		harl.face_point(player.global_position, true)

	if not _done_harl_oil:
		_done_harl_oil = true
		var nm := get_node_or_null("/root/NarrativeManager")
		if nm:
			nm.set_flag(&"flag_act0_harl_oil", true)
			nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_harl_oil")
		var d1 := _play_vo_exclusive(VO_HARL_PROLOGUE_01, 11.5)
		harl.speak_vo("", d1)
		hud.show_subtitle("OLD HARL", "Ah, Bram's boy—always on time with the lamp oil. The Upper Citadel forgot we exist down here, but the Iron Ward never did.", d1)
		await get_tree().create_timer(d1, true, false, true).timeout
		if not is_inside_tree():
			return
		var d2 := _play_vo_exclusive(VO_HARL_PROLOGUE_02, 11.5)
		harl.speak_vo("", d2)
		hud.show_subtitle("OLD HARL", "Your father built half these windmills with his own hands before the war took him. Ring the quarter chime before you head back up—keeps the old names from fading.", d2)
		await get_tree().create_timer(d2, true, false, true).timeout
		if not is_inside_tree():
			return
		harl.set_prompt_text("[E] Speak with Old Harl")
		_check_morning_duties_complete()
	elif _sera_sidequest_active and not _has_spyglass_lens:
		_has_spyglass_lens = true
		var dl := _play_vo_exclusive(VO_HARL_LENS, 11.8)
		harl.speak_vo("", dl)
		CombatVFX.play_sfx_2d(self, SFX_CHIME_RING, -6.0, 1.35, 1.45)
		hud.show_subtitle("OLD HARL", "Sera sent you for the brass spyglass lens? Ha—I ground the rim smooth this morning. Take it up to her. Girl's got eyes bigger than this canyon.", dl)
		if hud and hud.has_method("show_banner"):
			hud.show_banner("RECEIVED — POLISHED BRASS SPYGLASS LENS", Color(0.92, 0.82, 0.54))
		harl.set_prompt_text("[E] Speak with Old Harl")
		await get_tree().create_timer(minf(dl, 3.0), true, false, true).timeout
	else:
		var di := _play_vo_exclusive(VO_HARL_IDLE, 7.6)
		harl.speak_vo("", di)
		hud.show_subtitle("OLD HARL", "Lamps are burning steady tonight thanks to you, Kael. Don't keep Orrik waiting in that chalk ring.", di)
		await get_tree().create_timer(minf(di, 2.2), true, false, true).timeout

	_dialogue_busy = false
	_refresh_prologue_tracker()


func _interact_with_sera_morning(sera: ValenTownNPC) -> void:
	_dialogue_busy = true
	if player:
		sera.face_point(player.global_position, true)

	if not _done_sera_morning:
		_done_sera_morning = true
		_sera_sidequest_active = true
		var nm := get_node_or_null("/root/NarrativeManager")
		if nm:
			nm.set_flag(&"flag_act0_sera_met", true)
			nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_sera_met")

		var d1 := _play_vo_exclusive(VO_SERA_PROLOGUE_01, 7.6)
		sera.speak_vo("", d1)
		hud.show_subtitle("SERA", "Running oil flasks for the lower quarter again, Kael? The Upper Houses sit behind stone walls while the Iron Ward plays errand boy.", d1)
		await get_tree().create_timer(d1, true, false, true).timeout
		if not is_inside_tree():
			return

		var dk := _play_vo_exclusive(VO_KAEL_SERA_REPLY, 8.0)
		hud.show_subtitle("KAEL", "Someone has to keep their lamps lit, Sera. If the Citadel won't spare a single Marrow-core shard, the Ward steps in.", dk)
		await get_tree().create_timer(dk, true, false, true).timeout
		if not is_inside_tree():
			return

		var d2 := _play_vo_exclusive(VO_SERA_PROLOGUE_02, 10.6)
		sera.speak_vo("", d2)
		hud.show_subtitle("SERA", "Orrik still hasn't taught you Bram's stance, has he? Don't waste it when he does. When the Pale Tithe ships finally drop below the ring, straight iron won't be enough to save Valen.", d2)
		await get_tree().create_timer(d2, true, false, true).timeout
		if not is_inside_tree():
			return

		var d3 := _play_vo_exclusive(VO_SERA_PROLOGUE_03, 5.8)
		sera.speak_vo("", d3)
		hud.show_subtitle("SERA", "Go on—Orrik's waiting by the chalk ring. Try not to let him knock you onto your back before sunset.", d3)
		await get_tree().create_timer(d3, true, false, true).timeout
		if not is_inside_tree():
			return

		var d4 := _play_vo_exclusive(VO_SERA_SIDEQUEST_ASK, 11.4)
		sera.speak_vo("", d4)
		hud.show_subtitle(
			"SERA",
			"Oh, and if Old Harl finished grinding my brass spyglass lens, grab it — and two cups of Maren's spiced cider. Meet me on these steps at sunset once Orrik's done with you.",
			d4
		)
		if hud and hud.has_method("show_banner"):
			hud.show_banner("SIDE QUEST — SKY-GLASS & WARM CIDER (SERA)", Color(0.88, 0.78, 0.56))
		var harl: ValenTownNPC = _world_refs.get("harl_npc")
		if harl and not _has_spyglass_lens:
			harl.set_prompt_text("[E] Ask Old Harl for Sera's Brass Spyglass Lens")
		sera.set_prompt_text("[E] Speak with Sera")
		_check_morning_duties_complete()
	else:
		if _has_spyglass_lens and _has_spiced_cider:
			var dr := _play_vo_exclusive(VO_SERA_ITEMS_READY, 8.4)
			sera.speak_vo("", dr)
			hud.show_subtitle("SERA", "You actually found the lens and Maren's cider? Keep them warm — go finish Orrik's trials, then sit with me on these steps at dusk.", dr)
			await get_tree().create_timer(minf(dr, 2.2), true, false, true).timeout
		else:
			var dh := _play_vo_exclusive(VO_SERA_IDLE_HINT, 7.5)
			sera.speak_vo("", dh)
			hud.show_subtitle("SERA", "Old Harl's got my brass lens and Maren's pouring spiced cider over by the red awning. Finish up with Orrik — I'll save you a seat at sunset.", dh)
			await get_tree().create_timer(minf(dh, 2.2), true, false, true).timeout

	_dialogue_busy = false
	_refresh_prologue_tracker()


func _interact_with_shop(shop_npc: ValenTownNPC) -> void:
	_dialogue_busy = true
	_stop_all_voices()
	if player:
		shop_npc.face_point(player.global_position, true)

	if shop_npc.npc_id == &"npc_maren":
		if not _has_spiced_cider:
			_has_spiced_cider = true
			var dm := _play_vo_exclusive(VO_MAREN_CIDER, 7.6)
			shop_npc.speak_vo("", dm)
			hud.show_subtitle("MAREN — PROVISIONER", "Two stoneware cups of hot ginger cider on the house, Kael. Tell Sera she owes me a story next time she climbs back from the viaduct.", dm)
			if hud and hud.has_method("show_banner"):
				hud.show_banner("RECEIVED — WARM HIGHLAND SPICED CIDER (×2)", Color(0.95, 0.74, 0.42))
			if player and player.has_node("HealthComponent"):
				var hc := player.get_node("HealthComponent")
				if hc.has_method("heal"):
					hc.heal(40.0)
			await get_tree().create_timer(minf(dm, 2.2), true, false, true).timeout
		else:
			var dmi := _play_vo_exclusive(VO_MAREN_IDLE, 5.9)
			shop_npc.speak_vo("", dmi)
			hud.show_subtitle("MAREN — PROVISIONER", "Fresh flatbread and saffron salt from the lower terraces. Just keep those cider cups warm till dusk, lad.", dmi)
			await get_tree().create_timer(minf(dmi, 2.0), true, false, true).timeout
	elif shop_npc.npc_id == &"npc_tovin":
		CombatVFX.play_sfx_2d(self, SFX_SMITHY_CLANG, -4.0, 1.05, 1.15)
		CombatVFX.spawn_deflect_sparks(self, shop_npc.global_position + Vector3(0.0, 1.05, 0.35))
		if not _smithy_honed:
			_smithy_honed = true
			var dt := _play_vo_exclusive(VO_TOVIN_HONE, 10.3)
			shop_npc.speak_vo("", dt)
			hud.show_subtitle("TOVIN — IRONSMITH", "There. Drew a clean whetstone edge down your Null-Iron fuller. Upper Houses laugh at heavy steel till a Marrow-grafted giant comes knocking.", dt)
			if hud and hud.has_method("show_banner"):
				hud.show_banner("BLADE HONED — NULL-IRON EDGE KEEN", Color(0.86, 0.88, 0.92))
			await get_tree().create_timer(minf(dt, 2.4), true, false, true).timeout
		else:
			var dti := _play_vo_exclusive(VO_TOVIN_IDLE, 4.3)
			shop_npc.speak_vo("", dti)
			hud.show_subtitle("TOVIN — IRONSMITH", "Edge is singing true, Kael. Don't let Orrik chip it in the chalk ring.", dti)
			await get_tree().create_timer(minf(dti, 2.0), true, false, true).timeout

	_dialogue_busy = false
	_refresh_prologue_tracker()


func _check_morning_duties_complete() -> void:
	if _phase == ProloguePhase.MORNING_DUTIES and _done_harl_oil and _done_chime and _done_sera_morning:
		_phase = ProloguePhase.READY_FOR_TRIALS
		_transition_time_of_day("afternoon")
		if orrik and orrik.has_method("set_prompt_text"):
			orrik.set_prompt_text("[E] Report to Orrik & Begin Combat Trials")
		if hud and hud.has_method("show_banner"):
			hud.show_banner("MORNING DUTIES COMPLETE — RETURN TO ORRIK", Color(0.92, 0.84, 0.58))
		_refresh_prologue_tracker()


# =========================================================================
# PHASE 2 — ORRIK'S 5-TRIAL COMBAT MASTERY GAUNTLET & VANE LEGACY CUTSCENE
# =========================================================================

func _on_orrik_interacted() -> void:
	if _cine_playing or _dialogue_busy:
		return
	match _phase:
		ProloguePhase.MORNING_DUTIES:
			_dialogue_busy = true
			var dur := _play_vo_exclusive(VO_ORRIK_PROLOGUE_01, 13.5)
			hud.show_subtitle(
				"ORRIK",
				"Before we spar, run these oil flasks down to Old Harl in the lower quarter, check the memorial chime, and tell Sera to stop sulking by the viaduct. A ward-blade knows who he's guarding.",
				dur
			)
			await get_tree().create_timer(minf(dur, 3.5), true, false, true).timeout
			_dialogue_busy = false
		ProloguePhase.READY_FOR_TRIALS:
			_dialogue_busy = true
			_phase = ProloguePhase.COMBAT_TRIALS
			_push_state_to_narrative_manager()
			var dur := _play_vo_exclusive(VO_ORRIK_PROLOGUE_02, 7.4)
			hud.show_subtitle("ORRIK", "Back in one piece. Good. Drop the satchel and step into the chalk ring—time to earn what your father left you.", dur)
			await get_tree().create_timer(dur, true, false, true).timeout
			_dialogue_busy = false
			if is_inside_tree() and orrik:
				orrik.request_gauntlet_start()
		ProloguePhase.GOLDEN_DUSK:
			_dialogue_busy = true
			var dur := _play_vo_exclusive(VO_ORRIK_PROLOGUE_04, 5.5)
			hud.show_subtitle("ORRIK", "Light the parapet watch-beacon before the ring sets. Tonight we drink to Bram.", dur)
			await get_tree().create_timer(2.2, true, false, true).timeout
			_dialogue_busy = false


func _abort_act0_cinematic() -> void:
	_cine_token += 1
	_cine_playing = false
	_cine_kind = ""
	_stop_all_voices()
	if player and player.get("weapon_root"):
		player.weapon_root.visible = true
	if player and player.has_method("release_cinematic_camera"):
		player.release_cinematic_camera()
	if player and player.has_method("set_input_locked"):
		player.set_input_locked(false)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(false)


func _finish_gauntlet_intro_into_trial1() -> void:
	_abort_act0_cinematic()
	if player and player.has_method("set_weapon_sheathed"):
		player.set_weapon_sheathed(false, true)
	_set_ring_barrier_enabled(true)
	if orrik and orrik.has_method("start_sparring"):
		orrik.start_sparring()


func _finish_vane_cutscene_into_drill() -> void:
	_abort_act0_cinematic()
	_set_ring_barrier_enabled(true)
	if player and player.has_method("unlock_vane_stance"):
		player.unlock_vane_stance(true)
	if orrik and orrik.has_method("begin_vane_guard_drill"):
		orrik.begin_vane_guard_drill()


func _play_gauntlet_intro_cutscene() -> void:
	if player == null or orrik == null:
		return
	_stop_all_voices()
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	_cine_kind = "gauntlet_intro"
	if player.has_method("set_input_locked"):
		player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)

	var orrik_pos := Vector3(0.5, 0.1, -2.4)
	var kael_pos := Vector3(0.5, 0.1, 1.5)
	if player.has_method("set_weapon_sheathed"):
		player.set_weapon_sheathed(false, false)
	orrik.global_position = orrik_pos
	player.global_position = kael_pos
	orrik.visuals.rotation.y = PI
	player.visuals.rotation.y = 0.0
	orrik.state = orrik.State.CUTSCENE
	if orrik.get("prompt_label"):
		orrik.prompt_label.visible = false
	orrik.visuals.play_anim("mixamo/Orrik_Master_Idle", 0.12, 0.92, true)
	player.visuals.play_anim("Sword_Idle", 0.12, 1.0, true)

	var cam1_start := orrik_pos + Vector3(-0.95, 1.60, 2.75)
	var cam1_end := orrik_pos + Vector3(-0.70, 1.56, 2.35)
	var look1 := orrik_pos + Vector3(0.0, 1.44, 0.0)
	player.start_cinematic_shot(cam1_start, cam1_end, look1, 45.0, 0.35, true)
	var s1_dur: float = orrik.speak_line(
		"Before your father left for Sable, he made me swear not to pass down his form until your fundamentals held under pressure.",
		4.0,
		VO_GAUNTLET_INTRO
	)

	await get_tree().create_timer(s1_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	var cam2_start := kael_pos + Vector3(1.15, 1.68, 1.85)
	var cam2_end := kael_pos + Vector3(0.95, 1.64, 1.45)
	var look2 := orrik_pos + Vector3(0.0, 1.38, 0.0)
	player.start_cinematic_shot(cam2_start, cam2_end, look2, 48.0, 0.30, true)
	orrik.visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.16, 0.90, true)
	var s2_dur: float = orrik.speak_line(
		"Five trials, Kael. Strikes, footwork, deflection, steel art—stand through all four, and I'll teach you House Vane's stance.",
		4.2,
		VO_GAUNTLET_TRIALS
	)

	await get_tree().create_timer(s2_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return
	_finish_gauntlet_intro_into_trial1()


func _play_vane_legacy_cutscene() -> void:
	if player == null or orrik == null:
		return
	_stop_all_voices()
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	_cine_kind = "vane_legacy"
	if player.has_method("set_input_locked"):
		player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)

	var orrik_pos := Vector3(0.5, 0.1, -2.4)
	var kael_pos := Vector3(0.5, 0.1, 1.4)
	orrik.global_position = orrik_pos
	player.global_position = kael_pos
	orrik.visuals.rotation.y = PI
	player.visuals.rotation.y = 0.0
	orrik.state = orrik.State.CUTSCENE
	if orrik.get("prompt_label"):
		orrik.prompt_label.visible = false
	orrik.visuals.play_anim("mixamo/Orrik_Master_Idle", 0.12, 0.92, true)
	player.visuals.play_anim("Sword_Idle", 0.12, 1.0, true)

	var cam1_start := orrik_pos + Vector3(1.05, 1.62, 2.85)
	var cam1_end := orrik_pos + Vector3(0.75, 1.58, 2.45)
	var look1 := orrik_pos + Vector3(0.0, 1.44, 0.0)
	player.start_cinematic_shot(cam1_start, cam1_end, look1, 44.0, 0.32, true)
	var v1_dur: float = orrik.speak_line(
		"Your fundamentals hold, Kael. Now hear me clearly: plain Highland iron skips right off Pale Tithe bone-plate.",
		4.0,
		VO_VANE_CINE_01
	)

	await get_tree().create_timer(v1_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	var mid := (orrik_pos + kael_pos) * 0.5
	var cam2_start := mid + Vector3(4.5, 1.76, 0.6)
	var cam2_end := mid + Vector3(4.1, 1.70, -0.4)
	var look2 := mid + Vector3(0.0, 1.32, 0.0)
	player.start_cinematic_shot(cam2_start, cam2_end, look2, 48.0, 0.25, true)
	orrik.demonstrate_vane_stance()
	var v2_dur: float = orrik.speak_line(
		"Before Bram shipped out for Sable, he made me swear I'd pass down House Vane's stance. Weight low. Spine coiled. One committed arc to shatter stone and bone alike.",
		4.5,
		VO_VANE_CINE_02
	)

	await get_tree().create_timer(v2_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	var cam3_start := orrik_pos + Vector3(-1.35, 1.66, 0.85)
	var cam3_end := orrik_pos + Vector3(-1.10, 1.62, 1.35)
	var look3 := kael_pos + Vector3(0.0, 1.36, 0.0)
	player.start_cinematic_shot(cam3_start, cam3_end, look3, 46.0, 0.28, true)
	player.unlock_vane_stance(true)
	var v3_dur: float = orrik.speak_line(
		"There it is—Bram's own form. Now earn it. I won't stand still—deflect my counters, shift into the Vane Stance with [Q], and shatter my guard three times.",
		4.2,
		VO_VANE_CINE_03
	)

	await get_tree().create_timer(v3_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return
	_finish_vane_cutscene_into_drill()


func _on_spar_completed() -> void:
	_spar_done = true
	_set_ring_barrier_enabled(false)
	if hud and hud.has_method("show_banner"):
		hud.show_banner("STANCE MASTERED — HOUSE VANE'S FORM", Color(0.92, 0.84, 0.58))
	_enter_golden_dusk(false)


# =========================================================================
# PHASE 3 — GOLDEN DUSK: VANGUARD HANDOVER & GROUNDED SUNSET STEPS SCENE
# =========================================================================

func _enter_golden_dusk(is_shortcut: bool) -> void:
	_phase = ProloguePhase.GOLDEN_DUSK
	_spar_done = true
	_done_harl_oil = true
	_done_chime = true
	_done_sera_morning = true
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.act0_time_of_day = "sunset"
	_push_state_to_narrative_manager()
	_set_ring_barrier_enabled(false)
	_transition_time_of_day("sunset")

	# Sheath blade at left hip (Sera now waits seated on the District 2 Viaduct Overlook Bench!)
	if player and player.has_method("set_weapon_sheathed"):
		player.set_weapon_sheathed(true, false)
	if nm != null:
		nm.act0_weapon_sheathed = true

	var wl: OmniLight3D = _world_refs.get("watch_light")
	if wl:
		wl.light_energy = 3.2
	_sync_orrik_for_current_phase()
	_update_watch_prompt()
	_refresh_prologue_tracker()

	if not is_shortcut:
		# Clean sequential handover with ZERO audio overlap!
		_dialogue_busy = true
		var d3 := _play_vo_exclusive(VO_ORRIK_PROLOGUE_03, 10.4)
		hud.show_subtitle(
			"ORRIK",
			"Your father wrapped Vanguard in oil-cloth before he shipped out to Sable. Plain iron won't bite through Pale Tithe bone—this will. Take it, Kael.",
			d3
		)
		await get_tree().create_timer(d3, true, false, true).timeout
		if not is_inside_tree():
			return
		var d4 := _play_vo_exclusive(VO_ORRIK_PROLOGUE_04, 5.5)
		hud.show_subtitle("ORRIK", "Light the parapet watch-beacon before the ring sets. Tonight we drink to Bram.", d4)
		await get_tree().create_timer(d4, true, false, true).timeout
		_dialogue_busy = false
		if is_inside_tree() and hud:
			var dk_wait := _play_vo_exclusive(VO_KAEL_BEACON_SERA_WAIT, 5.6)
			hud.show_subtitle("KAEL", "Before I light the watch-beacon... Sera's waiting down on the West Overlook steps.", dk_wait)


func _play_sera_sunset_steps_scene() -> void:
	## Grounded Sunset Steps heart-to-heart: BOTH Kael & Sera sit solidly on the stone bench (feet at Y=-4.20,
	## hips resting on the Y=-3.76 stone bench top — ZERO sitting on air!).
	var sera: ValenTownNPC = _world_refs.get("sera_npc")
	if player == null or sera == null:
		return

	_stop_all_voices()
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	_cine_kind = "sera_steps"
	if player.has_method("set_input_locked"):
		player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)
	sera.set_prompt_enabled(false)

	if player.has_method("set_weapon_sheathed"):
		player.set_weapon_sheathed(true, false)

	var bench_base: Vector3 = _world_refs.get("sunset_steps_pos", Vector3(-44.8, -4.2, -9.8))
	var sera_pos := bench_base + Vector3(-0.62, 0.0, -0.02)
	var kael_pos := bench_base + Vector3(0.58, 0.0, -0.02)
	sera.global_position = sera_pos
	sera.rotation_degrees = Vector3(0.0, 174.0, 0.0)
	player.global_position = kael_pos
	player.visuals.rotation.y = deg_to_rad(6.0)
	if player.weapon_root:
		player.weapon_root.visible = false
	sera.play_pose("Sitting_Idle_Loop", 0.12, 0.88)
	player.visuals.play_anim("Sitting_Idle_Loop", 0.12, 0.88, true)

	var brought_gifts := _has_spyglass_lens or _has_spiced_cider

	# Shot 1: Wide scenic two-shot from behind Kael & Sera seated solidly on the stone bench overlooking Orun & the Citadel
	var cam1_s := bench_base + Vector3(0.25, 1.55, 3.65)
	var cam1_e := bench_base + Vector3(-0.15, 1.48, 3.15)
	var look1 := bench_base + Vector3(0.0, 1.35, -8.0)
	player.start_cinematic_shot(cam1_s, cam1_e, look1, 48.0, 0.25, true)
	sera.play_pose("Sitting_Talking_Loop", 0.16, 0.88)
	var s1_dur := 0.0
	if brought_gifts:
		s1_dur = _play_vo_exclusive(VO_SERA_SUNSET_GIFTS, 9.1)
		hud.show_subtitle("SERA", "Look at that — Harl's brass lens and Maren's hot cider, both still intact. Maybe Orrik didn't rattle your skull as hard as I hoped.", s1_dur)
	else:
		s1_dur = _play_vo_exclusive(VO_SERA_SUNSET_SIT, 8.2)
		hud.show_subtitle("SERA", "You made it — before the ring dipped. Come on, sit — my legs are still aching from watching the viaduct since noon.", s1_dur)
	await get_tree().create_timer(s1_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 2: Golden-hour side profile showing both seated cleanly on the stone bench
	var cam2_s := bench_base + Vector3(3.15, 1.25, -0.45)
	var cam2_e := bench_base + Vector3(2.75, 1.22, -0.75)
	var look2 := sera_pos + Vector3(0.0, 0.95, 0.0)
	player.start_cinematic_shot(cam2_s, cam2_e, look2, 42.0, 0.22, true)
	var s2_dur := _play_vo_exclusive(VO_SERA_SUNSET_SPIRES, 10.7)
	hud.show_subtitle("SERA", "Look up at those white spires, Kael. Every lamp down here burns cheap oil while the Upper Houses float on clean Marrow-cores and pretend the canyon doesn't exist.", s2_dur)
	await get_tree().create_timer(s2_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 3: Reverse profile on Kael answering
	var cam3_s := bench_base + Vector3(-3.05, 1.24, -0.50)
	var cam3_e := bench_base + Vector3(-2.65, 1.22, -0.80)
	var look3 := kael_pos + Vector3(0.0, 0.95, 0.0)
	player.start_cinematic_shot(cam3_s, cam3_e, look3, 42.0, 0.22, true)
	sera.play_pose("Sitting_Idle_Loop", 0.18, 0.88)
	player.visuals.play_anim("Sitting_Talking_Loop", 0.18, 0.90, true)
	var s3_dur := _play_vo_exclusive(VO_KAEL_SUNSET_VOW, 14.8)
	hud.show_subtitle("KAEL", "It won't stay like this. Orrik gave me Vanguard today. Once The Ashen Reed's keel-core is topped off, I'm sailing past Orun's rings — to find what happened to my father, and bring back enough Aether-cores to light every terrace down here.", s3_dur)
	await get_tree().create_timer(s3_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 4: Close front-quarter two-shot in warm lantern rim light
	var cam4_s := bench_base + Vector3(0.45, 1.20, -2.45)
	var cam4_e := bench_base + Vector3(0.10, 1.16, -2.08)
	var look4 := bench_base + Vector3(0.0, 0.92, 0.0)
	player.start_cinematic_shot(cam4_s, cam4_e, look4, 40.0, 0.20, true)
	player.visuals.play_anim("Sitting_Idle_Loop", 0.18, 0.88, true)
	sera.play_pose("Sitting_Talking_Loop", 0.18, 0.88)
	var s4_dur := _play_vo_exclusive(VO_SERA_SUNSET_PROMISE, 13.0)
	hud.show_subtitle("SERA", "Then don't you dare weigh anchor without me, Kael Vane. One way or another, we're getting Valen out from under the Citadel's shadow. Now go light that watch-beacon before Orrik yells across the whole gorge. ...Same steps tomorrow?", s4_dur)
	await get_tree().create_timer(s4_dur, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	player.visuals.play_anim("Sitting_Talking_Loop", 0.16, 0.90, true)
	var s5_dur := _play_vo_exclusive(VO_KAEL_SUNSET_TOMORROW, 2.2)
	hud.show_subtitle("KAEL", "Same steps tomorrow, Sera.", s5_dur)
	await get_tree().create_timer(maxf(s5_dur, 2.2), true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	_finish_sera_sunset_steps()


func _finish_sera_sunset_steps() -> void:
	_abort_act0_cinematic()
	_done_sera_sunset_steps = true
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.set_flag(&"flag_act0_sera_sunset_pact", true)
	if player:
		var bench_base: Vector3 = _world_refs.get("sunset_steps_pos", Vector3(-44.8, -4.2, -9.8))
		player.global_position = bench_base + Vector3(0.55, 0.05, 2.25)
		player.visuals.play_anim("Idle_Loop", 0.15, 1.0, true)
	var sera: ValenTownNPC = _world_refs.get("sera_npc")
	if sera:
		sera.play_pose("Sitting_Idle_Loop", 0.16, 0.88)
		sera.set_prompt_enabled(true)
		sera.set_prompt_text("[E] Sit with Sera on the Overlook Steps (Replay)")
	if hud and hud.has_method("show_banner"):
		hud.show_banner("PACT MADE — LIGHT THE PARAPET WATCH-BEACON", Color(0.95, 0.72, 0.36))
	_update_watch_prompt()
	_refresh_prologue_tracker()


# =========================================================================
# PHASE 4 — 100% REAL-TIME 3D IN-ENGINE ECLIPSE CUTSCENE (ZERO 2D SLIDESHOW!)
# =========================================================================

func _play_eclipse_live_cinematic() -> void:
	## Organic, seamless real-time 3D in-engine Eclipse sequence right inside live Valen:
	##   Shot 1: Beacon ignites -> Sky plunges into Eclipse twilight -> Dreadnought fleet descends beneath Orun
	##   Shot 2: Blazing Pale Tithe Drop-Spikes slam into Valen's courtyard & roofs with real shockwaves & ash
	##   Shot 3: 10-ft 3D Pale Tithe Warlord confronts Mentor Orrik at the dock gate — Orrik clashes steel & yells his real VO!
	##   Shot 4: The Ashen Reed's keel core flares & the wooden Aether-Galleon lifts off into the eclipsed rings of Orun
	##   Shot 5: Fade through dark void -> seamless transition straight into Planet 1 (Sable)!
	if _cine_playing or player == null:
		return
	_stop_all_voices()
	_phase = ProloguePhase.ECLIPSE_CINEMATIC
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	_cine_kind = "eclipse_live"
	if player.has_method("set_input_locked"):
		player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)
	_update_hud_waypoints()
	var wp: Label3D = _world_refs.get("watch_prompt")
	if wp:
		wp.visible = false

	# --- SHOT 1: Beacon flare + Sky Eclipse + Colossal 3D Dreadnought Fleet Descending Beneath Orun ---
	var wl: OmniLight3D = _world_refs.get("watch_light")
	if wl:
		wl.light_energy = 8.5
		wl.omni_range = 22.0
	CombatVFX.spawn_deflect_sparks(self, Vector3(22.2, 2.0, -1.2))
	CombatVFX.play_sfx_2d(self, SFX_CHIME_RING, -3.0, 0.62, 0.68)
	_transition_time_of_day("eclipse")

	var dread: Node3D = _world_refs.get("dreadnought")
	if dread != null:
		dread.visible = true
		dread.position = Vector3(36.0, 102.0, -132.0)
		var dtw := create_tween()
		dtw.tween_property(dread, "position", Vector3(32.0, 52.0, -104.0), 9.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		# Spawn 2 flanking escort Dreadnought silhouettes in the eclipsed sky!
		for offset in [Vector3(-62.0, 18.0, -34.0), Vector3(58.0, 26.0, -45.0)]:
			var flank := dread.duplicate() as Node3D
			flank.scale = Vector3.ONE * 0.72
			flank.position = dread.position + offset
			dread.get_parent().add_child(flank)
			var ftw := create_tween()
			ftw.tween_property(flank, "position", Vector3(32.0, 52.0, -104.0) + offset * 0.85, 10.5).set_trans(Tween.TRANS_SINE)

	if ResourceLoader.exists(AUDIO_ECLIPSE_HORN):
		CombatVFX.play_sfx_2d(self, AUDIO_ECLIPSE_HORN, 2.5, 1.0, 1.0)

	player.global_position = Vector3(20.2, 0.08, -1.5)
	player.visuals.rotation.y = deg_to_rad(-140.0)
	if player.has_method("set_weapon_sheathed"):
		player.set_weapon_sheathed(false, false)
	player.visuals.play_anim("Sword_Idle", 0.14, 0.95, true)

	player.start_cinematic_shot(
		Vector3(18.6, 1.78, 0.65),
		Vector3(19.5, 2.02, -0.40),
		Vector3(32.0, 48.0, -104.0),
		54.0, 0.22, true
	)
	await get_tree().create_timer(2.2, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	var k_dur := _play_vo_exclusive(VO_KAEL_PROLOGUE_02, 3.6)
	hud.show_subtitle("KAEL", "Orrik... the ring's going dark. That's not a storm...", k_dur)
	await get_tree().create_timer(k_dur + 0.6, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# --- SHOT 2: Blazing 3D Pale Tithe Drop-Spikes Slamming Into Valen's Courtyard! ---
	player.start_cinematic_shot(
		Vector3(-9.5, 4.8, 12.2),
		Vector3(-6.2, 3.8, 9.8),
		Vector3(4.5, 1.6, -4.5),
		52.0, 0.30, true
	)
	_spawn_falling_drop_spike(Vector3(3.5, 0.0, -5.5), 0.15)
	_spawn_falling_drop_spike(Vector3(-4.2, 0.0, -8.2), 0.95)
	_spawn_falling_drop_spike(Vector3(8.4, 0.0, 1.2), 1.65)
	await get_tree().create_timer(3.4, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# --- SHOT 3: 10-ft 3D Pale Tithe Warlord Lands & Mentor Orrik's Last Stand at the Sky-Dock Gate! ---
	var warlord := _spawn_eclipse_warlord(Vector3(11.2, 0.08, -4.8))
	if orrik != null:
		orrik.state = orrik.State.CUTSCENE
		orrik.global_position = Vector3(15.2, 0.08, -4.8)
		# Orrik's rig faces -Z at 0 deg -> +90 deg faces -X (West) directly toward the 10-ft Warlord!
		orrik.visuals.rotation.y = deg_to_rad(90.0)
		orrik.visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.12, 0.95, true)
		if orrik.get("prompt_label"):
			orrik.prompt_label.visible = false

	# Grounded eye-level hero two-shot framing Orrik bracing against the towering 10-ft skull-helmed Warlord!
	player.start_cinematic_shot(
		Vector3(13.8, 1.82, 0.85),
		Vector3(14.4, 1.72, -0.25),
		Vector3(13.0, 1.55, -4.8),
		46.0, 0.28, true
	)
	CombatVFX.spawn_ground_shockwave(self, Vector3(11.2, 0.05, -4.8), 6.5)
	CombatVFX.play_sfx_2d(self, SFX_ERUPT, 0.5, 0.88, 0.96)
	player.add_camera_shake(0.35)

	var o_dur := _play_vo_exclusive(VO_ORRIK_ECLIPSE, 6.2)
	hud.show_subtitle("ORRIK", "Get to The Ashen Reed, Kael! Don't look back—survive!", o_dur)

	# Mid-line steel clash explosion between Orrik and the 10-ft Warlord!
	await get_tree().create_timer(minf(2.6, o_dur * 0.5), true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return
	if warlord != null and is_instance_valid(warlord):
		var w_rig: HumanoidRigController = warlord.get_node_or_null("Visuals") as HumanoidRigController
		if w_rig:
			w_rig.play_anim("mixamo/Great_Sword_Slash", 0.08, 0.92, true)
	CombatVFX.spawn_blade_clash_burst(self, Vector3(13.4, 1.65, -4.8), true)
	CombatVFX.play_sfx_2d(self, SFX_SMITHY_CLANG, 2.0, 0.86, 0.94)
	player.add_camera_shake(0.45)

	await get_tree().create_timer(maxf(1.8, o_dur - 2.6), true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# --- SHOT 4: The Ashen Reed Breaks Anchor & Ascends Into the Eclipsed Rings of Orun! ---
	var ship: Node3D = _world_refs.get("ashen_reed")
	_ship_launching = true
	player.start_cinematic_shot(
		Vector3(19.5, 2.6, 2.2),
		Vector3(21.2, 3.8, -0.6),
		Vector3(34.5, 11.5, -10.5),
		56.0, 0.25, true
	)
	CombatVFX.play_sfx_2d(self, SFX_AWAKENING, 1.5, 0.90, 0.98)
	CombatVFX.spawn_deflect_sparks(self, Vector3(24.1, 0.8, -8.2))
	CombatVFX.spawn_deflect_sparks(self, Vector3(24.1, 0.8, -1.6))

	if ship != null and is_instance_valid(ship):
		var stw := create_tween().set_parallel(true)
		stw.tween_property(ship, "position", Vector3(46.0, 26.0, -36.0), 5.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		stw.tween_property(ship, "rotation_degrees", Vector3(14.0, -42.0, -6.0), 5.6).set_trans(Tween.TRANS_SINE)

	var k_shout_dur := _play_vo_exclusive(VO_KAEL_ECLIPSE_SHOUT, 2.2)
	hud.show_subtitle("KAEL", "Orrik! Sera! Hold on!", maxf(k_shout_dur, 3.2))
	await get_tree().create_timer(3.8, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Smooth cinematic fade to black -> Planet 1 (Sable)!
	if _fade_overlay != null:
		var ftw := create_tween()
		ftw.tween_property(_fade_overlay, "color:a", 1.0, 1.4)
		await ftw.finished
	if token != _cine_token or not is_inside_tree():
		return

	_transition_to_planet_01()


func _spawn_falling_drop_spike(impact_pos: Vector3, delay_s: float) -> void:
	await get_tree().create_timer(delay_s, true, false, true).timeout
	if not is_inside_tree() or _phase != ProloguePhase.ECLIPSE_CINEMATIC:
		return
	var spike := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.72
	cm.bottom_radius = 0.14
	cm.height = 5.4
	cm.radial_segments = 6
	spike.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.15, 0.17)
	mat.metallic = 0.65
	mat.roughness = 0.42
	mat.emission_enabled = true
	mat.emission = Color(0.95, 0.42, 0.12)
	mat.emission_energy_multiplier = 1.4
	spike.material_override = mat
	spike.position = impact_pos + Vector3(8.0, 42.0, -14.0)
	spike.rotation_degrees = Vector3(18.0, 0.0, 12.0)
	add_child(spike)

	var tw := create_tween()
	tw.tween_property(spike, "position", impact_pos + Vector3(0.0, 2.2, 0.0), 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if is_inside_tree():
			CombatVFX.spawn_ground_shockwave(self, impact_pos + Vector3(0.0, 0.08, 0.0), 5.5)
			CombatVFX.spawn_blade_clash_burst(self, impact_pos + Vector3(0.0, 1.1, 0.0), true)
			CombatVFX.play_sfx_2d(self, SFX_ERUPT, -1.5, 0.85, 1.05)
			if player:
				player.add_camera_shake(0.32)
	)


func _spawn_eclipse_warlord(pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "EclipseWarlord"
	root.position = pos
	root.rotation_degrees.y = 90.0
	add_child(root)

	var vis := Node3D.new()
	vis.name = "Visuals"
	vis.set_script(load("res://scripts/combat/humanoid_rig_controller.gd"))
	root.add_child(vis)
	var rig := vis as HumanoidRigController
	if ResourceLoader.exists(WARLORD_RIG):
		var inst := (load(WARLORD_RIG) as PackedScene).instantiate() as Node3D
		inst.name = "RigModel"
		inst.scale = Vector3.ONE * 1.58  # Towering 10-ft Pale Tithe Giant!
		vis.add_child(inst)
		rig.setup_rig()
		var wroot := Node3D.new()
		wroot.name = "WarlordBlade"
		vis.add_child(wroot)
		CharacterWardrobe.build_weapon_mesh(wroot, WeaponData.WeaponStyle.CLEAVER)
		wroot.scale = Vector3.ONE * 0.95
		rig.attach_weapon_to_right_palm(wroot, Vector3(90.0, 0.0, 0.0))
		rig.play_anim("mixamo/Great_Sword_Idle", 0.0, 0.85, true)
	return root


func _transition_to_planet_01() -> void:
	_abort_act0_cinematic()
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.stop_act0_ambient_music()
		nm.report_event(QuestObjectiveData.ObjectiveType.REACH_ZONE, &"zone_act0_landing_pad")
		nm.set_flag(&"flag_hub_arrived", true)
		nm.set_flag(&"flag_vanguard_unlocked", true)
	if ResourceLoader.exists(PLANET_01_SCENE):
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		get_tree().change_scene_to_file(PLANET_01_SCENE)


# =========================================================================
# DYNAMIC TIME-OF-DAY ATMOSPHERE (Morning -> Afternoon -> Golden Dusk -> Eclipse)
# =========================================================================

func _transition_time_of_day(preset: String, instant: bool = false) -> void:
	if sun_light == null or world_env == null or world_env.environment == null:
		return
	var env := world_env.environment
	var sky_mat := env.sky.sky_material as ProceduralSkyMaterial if env.sky else null
	var dur := 2.4

	var sun_col := Color(1.0, 0.95, 0.84)
	var sun_energy := 1.85
	var sun_rot := Vector3(-45.0, -30.0, 0.0)
	var sky_top := Color(0.16, 0.40, 0.74)
	var sky_hor := Color(0.80, 0.86, 0.90)
	var fog_col := Color(0.78, 0.80, 0.84)
	var fog_den := 0.0018
	var lantern_boost := 1.45

	match preset:
		"afternoon":
			sun_col = Color(1.0, 0.90, 0.74)
			sun_energy = 1.90
			sun_rot = Vector3(-34.0, -42.0, 0.0)
			sky_top = Color(0.18, 0.36, 0.66)
			sky_hor = Color(0.88, 0.80, 0.68)
			fog_col = Color(0.84, 0.76, 0.66)
			fog_den = 0.0020
			lantern_boost = 1.75
		"sunset":
			sun_col = Color(1.0, 0.64, 0.32)
			sun_energy = 1.65
			sun_rot = Vector3(-16.0, -56.0, 0.0)
			sky_top = Color(0.16, 0.18, 0.34)
			sky_hor = Color(0.96, 0.56, 0.28)
			fog_col = Color(0.86, 0.56, 0.34)
			fog_den = 0.0024
			lantern_boost = 2.95
		"eclipse":
			dur = 2.0
			sun_col = Color(0.54, 0.42, 0.44)
			sun_energy = 0.44
			sun_rot = Vector3(-12.0, -60.0, 0.0)
			sky_top = Color(0.03, 0.03, 0.07)
			sky_hor = Color(0.32, 0.14, 0.10)
			fog_col = Color(0.16, 0.14, 0.18)
			fog_den = 0.0044
			lantern_boost = 4.2

	if _orun_mat != null:
		var orun_tint := Vector3(sky_hor.r * 0.65, sky_hor.g * 0.72, sky_hor.b * 0.85)
		_orun_mat.set_shader_parameter("sky_tint", orun_tint)

	if instant:
		sun_light.light_color = sun_col
		sun_light.light_energy = sun_energy
		sun_light.rotation_degrees = sun_rot
		env.fog_light_color = fog_col
		env.fog_density = fog_den
		if sky_mat != null:
			sky_mat.sky_top_color = sky_top
			sky_mat.sky_horizon_color = sky_hor
		for l in _world_refs.get("lantern_lights", []):
			if is_instance_valid(l):
				l.light_energy = lantern_boost
	else:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(sun_light, "light_color", sun_col, dur)
		tw.tween_property(sun_light, "light_energy", sun_energy, dur)
		tw.tween_property(sun_light, "rotation_degrees", sun_rot, dur)
		tw.tween_property(env, "fog_light_color", fog_col, dur)
		tw.tween_property(env, "fog_density", fog_den, dur)
		if sky_mat != null:
			tw.tween_property(sky_mat, "sky_top_color", sky_top, dur)
			tw.tween_property(sky_mat, "sky_horizon_color", sky_hor, dur)
		for l in _world_refs.get("lantern_lights", []):
			if is_instance_valid(l):
				tw.tween_property(l, "light_energy", lantern_boost, dur)


func _refresh_prologue_tracker() -> void:
	if hud == null:
		return
	var nm := get_node_or_null("/root/NarrativeManager")
	_push_state_to_narrative_manager()
	Act0Shared.refresh_hud_quest_tracker(hud, nm)
	_update_hud_waypoints()
	Act0Shared.refresh_sidequest_tracker(hud, nm)


func _update_hud_waypoints() -> void:
	if hud == null or not hud.has_method("set_objective_waypoints"):
		return
	var wps: Array = []
	var gold := Color(0.96, 0.84, 0.48)
	var gate_pos: Vector3 = _world_refs.get("west_gate_pos", Vector3(-15.8, 0.0, 3.5))

	match _phase:
		ProloguePhase.MORNING_DUTIES:
			if not _done_harl_oil or not _done_chime or not _done_sera_morning:
				wps.append({"label": "WEST GATE -> DISTRICT 1 MARKET", "pos": gate_pos + Vector3(0.0, 2.8, 0.0), "color": gold})
		ProloguePhase.READY_FOR_TRIALS:
			if orrik:
				wps.append({"label": "ORRIK (TRIALS)", "pos": orrik.global_position + Vector3(0, 2.3, 0), "color": gold})
		ProloguePhase.GOLDEN_DUSK:
			if not _done_sera_sunset_steps:
				wps.append({"label": "WEST GATE -> SERA (D2 OVERLOOK)", "pos": gate_pos + Vector3(0.0, 2.8, 0.0), "color": gold})
			wps.append({"label": "WATCH-BEACON", "pos": Vector3(22.2, 2.5, -1.2), "color": Color(1.0, 0.65, 0.30)})
		ProloguePhase.ECLIPSE_CINEMATIC:
			pass
	hud.set_objective_waypoints(wps)


# =========================================================================
# FOUNDATION HELPERS
# =========================================================================

func _register_act0_quest() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm and ResourceLoader.exists(QUEST_ACT0):
		var q := load(QUEST_ACT0) as QuestData
		if q:
			nm.register_quest(q)
			nm.start_quest(q.quest_id)
			nm.tracked_quest_id = q.quest_id
			nm.tracked_quest_changed.emit(q.quest_id)
			call_deferred("_force_act0_quest_tracker", q.quest_id)


func _force_act0_quest_tracker(qid: StringName) -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.tracked_quest_id = qid
		nm.tracked_quest_changed.emit(qid)
	if hud and hud.has_method("_refresh_quest_tracker"):
		hud._refresh_quest_tracker()


func _style_limestone_floor() -> void:
	var floor_mesh := get_node_or_null("CourtyardFloor/MeshInstance3D") as MeshInstance3D
	if floor_mesh == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.84, 0.77, 0.65)
	mat.roughness = 0.85
	if ResourceLoader.exists(TEX_PAVE_DIFF):
		mat.albedo_texture = load(TEX_PAVE_DIFF)
	if ResourceLoader.exists(TEX_PAVE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_PAVE_NOR)
		mat.normal_scale = 1.5
	if ResourceLoader.exists(TEX_PAVE_ROUGH):
		mat.roughness_texture = load(TEX_PAVE_ROUGH)
	mat.uv1_scale = Vector3(0.20, 0.20, 0.20)
	mat.uv1_triplanar = true
	floor_mesh.material_override = mat


func _build_real_3d_planet_orun() -> void:
	var orun_root := Node3D.new()
	orun_root.name = "PlanetOrun3D"
	orun_root.position = Vector3(95.0, 128.0, -330.0)
	add_child(orun_root)

	var planet := MeshInstance3D.new()
	planet.name = "OrunSphere"
	var sm := SphereMesh.new()
	sm.radius = 58.0
	sm.height = 116.0
	sm.radial_segments = 64
	sm.rings = 32
	planet.mesh = sm
	planet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	planet.rotation_degrees = Vector3(12.0, -25.0, 22.0)

	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D band_tex : source_color;
uniform vec3 sun_dir = vec3(0.55, 0.62, 0.55);
uniform vec3 sky_tint = vec3(0.32, 0.56, 0.82);

void fragment() {
	vec3 tex_col = texture(band_tex, UV).rgb;
	vec3 world_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float ndl = clamp(dot(world_n, normalize(sun_dir)), 0.0, 1.0);
	float lit = smoothstep(0.02, 0.72, ndl);
	vec3 col = mix(sky_tint * 0.92, mix(tex_col, sky_tint, 0.24), lit);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	col = mix(col, sky_tint * 1.08, fres * 0.52);
	ALBEDO = col;
}
"""
	var pmat := ShaderMaterial.new()
	pmat.shader = sh
	if ResourceLoader.exists(TEX_ORUN_BANDS):
		pmat.set_shader_parameter("band_tex", load(TEX_ORUN_BANDS))
	planet.material_override = pmat
	orun_root.add_child(planet)
	_orun_sphere = planet
	_orun_mat = pmat

	var rings := MeshInstance3D.new()
	rings.name = "OrunRings"
	var rmesh := PlaneMesh.new()
	rmesh.size = Vector2(280.0, 280.0)
	rings.mesh = rmesh
	rings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rings.rotation_degrees = Vector3(24.0, -14.0, 24.0)

	var rmat := StandardMaterial3D.new()
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.disable_fog = true
	rmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rmat.albedo_color = Color(0.96, 0.95, 0.92, 0.80)
	if ResourceLoader.exists(TEX_ORUN_RINGS):
		rmat.albedo_texture = load(TEX_ORUN_RINGS)
	rings.material_override = rmat
	orun_root.add_child(rings)


func _build_sparring_ring_barrier() -> void:
	_ring_barrier = StaticBody3D.new()
	_ring_barrier.name = "SparringRingBarrier"
	_ring_barrier.collision_layer = 1
	_ring_barrier.collision_mask = 0
	add_child(_ring_barrier)
	_ring_colliders.clear()

	var seg_count := 20
	var seg_width := (TAU * RING_RADIUS / float(seg_count)) + 0.35
	for i in range(seg_count):
		var ang := float(i) * TAU / float(seg_count)
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(seg_width, 5.0, 0.45)
		col.shape = box
		col.position = RING_CENTER + Vector3(cos(ang) * (RING_RADIUS + 0.18), 2.5, sin(ang) * (RING_RADIUS + 0.18))
		col.rotation.y = -ang + PI * 0.5
		col.disabled = true
		_ring_barrier.add_child(col)
		_ring_colliders.append(col)


func _set_ring_barrier_enabled(enabled: bool) -> void:
	for col in _ring_colliders:
		if is_instance_valid(col):
			col.set_deferred("disabled", not enabled)
	if enabled and player != null:
		var offset: Vector3 = player.global_position - RING_CENTER
		offset.y = 0.0
		if offset.length() > RING_RADIUS - 0.85:
			var clamped := offset.normalized() * (RING_RADIUS - 1.1)
			player.global_position = Vector3(RING_CENTER.x + clamped.x, player.global_position.y, RING_CENTER.z + clamped.z)


func _start_og_sunlit_ambient() -> void:
	# Ambient Valen music is owned persistently by NarrativeManager so it flows seamlessly across all 3 scenes!
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.ensure_act0_ambient_music()
