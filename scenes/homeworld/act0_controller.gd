extends Node3D

## Act 0 — "The Last Afternoon on Valen" (Full Living Prologue & World-Building Controller):
##   Phase 1 — MORNING_DUTIES: Sunlit Valen morning -> Orrik sends Kael into the bustling Poor Quarter
##             to deliver lamp oil to Old Harl, ring the Memorial Chime, and talk with Sera at the viaduct
##             (kicking off Sera's mini side-quest "Sky-Glass & Warm Cider" + lively shop/villager interactions).
##   Phase 2 — COMBAT_TRIALS: Warm afternoon -> Return to Orrik for the voiced 5-Trial Combat Mastery
##             Gauntlet & Vane Legacy Cutscene inside the chalk sparring ring.
##   Phase 3 — GOLDEN_DUSK: Rich amber sunset -> Orrik hands over Bram's Vanguard -> Sera waits on the
##             West Overlook Stone Steps for an intimate sitting heart-to-heart about Valen's future & Orun.
##   Phase 4 — ECLIPSE_OMEN: Light the Parapet Watch-Beacon beside moored "The Ashen Reed" -> sky plunges
##             into Eclipse ash-blue, dread horn booms, 3D Pale Tithe Dreadnought descends beneath Orun's
##             rings -> seamless transition into the refreshed 5-panel Eclipse Cutscene!

enum ProloguePhase {
	MORNING_DUTIES,
	READY_FOR_TRIALS,
	COMBAT_TRIALS,
	GOLDEN_DUSK,
	ECLIPSE_OMEN,
}

const TEX_COBBLE_DIFF := "res://assets/textures/valen/red_sandstone_pavement_diff.jpg"
const TEX_COBBLE_NOR := "res://assets/textures/valen/red_sandstone_pavement_nor.jpg"
const TEX_COBBLE_ROUGH := "res://assets/textures/valen/red_sandstone_pavement_rough.jpg"
const TEX_ORUN_BANDS := "res://assets/textures/orun_planet_bands.png"
const TEX_ORUN_RINGS := "res://assets/textures/orun_rings_alpha.png"

# Ambient & Omen Audio
const AUDIO_ACT0_AMBIENT := "res://assets/audio/music/act0_valen_sunlit_ambient.wav"
const AUDIO_QUARTER_AMBIENT := "res://assets/audio/music/valen_poor_quarter_ambience.wav"
const AUDIO_ECLIPSE_HORN := "res://assets/audio/music/valen_eclipse_omen_horn.wav"
const SFX_CHIME_RING := "res://assets/audio/weapons/light_steel_deflect_01.wav"
const SFX_SMITHY_CLANG := "res://assets/audio/combat/blade_clash_ring.wav"

# Real Voiced Prologue & Gauntlet Lines (All Sliced & Verified)
const VO_ORRIK_PROLOGUE_01 := "res://assets/audio/dialogue/orrik_prologue_01_errands.wav"
const VO_ORRIK_PROLOGUE_02 := "res://assets/audio/dialogue/orrik_prologue_02_return_spar.wav"
const VO_ORRIK_PROLOGUE_03 := "res://assets/audio/dialogue/orrik_prologue_03_vanguard.wav"
const VO_ORRIK_PROLOGUE_04 := "res://assets/audio/dialogue/orrik_prologue_04_beacon.wav"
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

const QUEST_ACT0 := "res://data/quests/mq_00_homeworld_vigil.tres"
const ECLIPSE_CUTSCENE := "res://scenes/cutscenes/eclipse_cutscene.tscn"

const RING_CENTER := Vector3(0.5, 0.0, -0.5)
const RING_RADIUS := 5.45

const VILLAGER_BARKS := {
	&"villager_walk_1": ["CANYON WEAVER", "Wind's steady off the gorge today—keeps the lower mills turning and the dust out of the dye vats."],
	&"villager_walk_2": ["QUARTER HERBALIST", "Morning, Kael. Tell Orrik my rheumatism says the pressure's dropping, even if the sky looks clear."],
	&"villager_walk_3": ["DOCK RIGGING HAND", "Saw three Upper-House sky-galleons slip past the Citadel spires at dawn. All white canvas and fresh Marrow-cores."],
	&"villager_carrier_1": ["OIL PORTER", "Careful on the stairs, lad—two flasks cracked yesterday and the steps smelled like lamp-grease till dusk."],
	&"villager_carrier_2": ["MILL HAULER", "Your father helped raise that west windmill twenty winters back. Still turns truer than any timber in the canyon."],
	&"villager_chat_a": ["QUARTER MASON", "The Citadel lords hoard every clean Aether-core shard, then wonder why the lower steps burn oil till midnight."],
	&"villager_chat_c": ["ELDER'S KIN", "Good to see an Iron Ward blade walking the lower cobbles, Kael. Folks down here don't forget who looks after them."],
	&"villager_rail_1": ["CANYON SPOTTER", "Look at Orun's rings today—never seen the ice-band catch the sun quite that bright."],
	&"ward_trainee_1": ["WARD RECRUIT DAIN", "Orrik had us drilling footwork since first light. Don't let him catch you flat-footed in the chalk ring, Kael."],
	&"ward_trainee_2": ["WARD WATCHMAN CORIN", "The Ashen Reed's anchor chains are humming in the updraft. That keel-core still wants the open void."],
}

@onready var player: Node = $Player
@onready var orrik: Node = $MentorOrrik
@onready var chime_beacon: Node = $MentorTaskBeacon
@onready var hud: Node = $CombatHUD
@onready var sun_light: DirectionalLight3D = $SunLight
@onready var world_env: WorldEnvironment = $WorldEnvironment

var _phase: ProloguePhase = ProloguePhase.MORNING_DUTIES
var _world_refs: Dictionary = {}
var _orun_sphere: MeshInstance3D = null
var _orun_mat: ShaderMaterial = null
var _ambient_courtyard: AudioStreamPlayer = null
var _ambient_quarter: AudioStreamPlayer = null
var _duck_timer: float = 0.0
var _time_elapsed: float = 0.0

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
var _near_inspectable: String = ""
var _inspect_labels: Dictionary = {}

# Cinematic / Dialogue concurrency control
var _cine_token: int = 0
var _cine_playing: bool = false
var _cine_kind: String = ""
var _dialogue_busy: bool = false
var _ring_barrier: StaticBody3D = null
var _ring_colliders: Array[CollisionShape3D] = []


func _ready() -> void:
	_register_act0_quest()
	_style_limestone_floor()
	_build_real_3d_planet_orun()

	var builder := ValenWorldBuilder.new()
	_world_refs = builder.build_valen_world(self)
	_wire_world_interactables()
	_build_sparring_ring_barrier()
	_start_ambient_layers()

	# In Act 0, Kael starts relaxed with his blade sheathed across his back & earns House Vane's Stance from Orrik!
	var nm := get_node_or_null("/root/NarrativeManager")
	if player:
		if nm == null or not nm.has_flag(&"flag_vane_stance_learned"):
			player.vane_stance_unlocked = false
		if player.has_method("set_weapon_sheathed"):
			player.set_weapon_sheathed(true, false)

	hud.bind_player(player)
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
		if orrik.has_method("set_prompt_text"):
			orrik.set_prompt_text("[E] Speak with Mentor Orrik")

	if chime_beacon and chime_beacon.has_signal("interacted"):
		chime_beacon.interacted.connect(_on_memorial_chime_rung)

	_refresh_prologue_tracker()

	# Opening sunlit morning send-off from Mentor Orrik (full voiced line!)
	get_tree().create_timer(1.1).timeout.connect(func() -> void:
		if is_inside_tree() and _phase == ProloguePhase.MORNING_DUTIES:
			var dur := _play_vo_2d(VO_ORRIK_PROLOGUE_01, 13.5)
			hud.show_subtitle(
				"ORRIK",
				"Before we spar, run these oil flasks down to Old Harl in the lower quarter, check the memorial chime, and tell Sera to stop sulking by the viaduct. A ward-blade knows who he's guarding.",
				dur
			)
	)


func _process(delta: float) -> void:
	_time_elapsed += delta
	if _orun_sphere != null:
		_orun_sphere.rotate_y(0.005 * delta)

	# Gentle canyon updraft bobbing on moored "The Ashen Reed"
	var ship: Node3D = _world_refs.get("ashen_reed")
	if ship != null and is_instance_valid(ship):
		var base_y: float = _world_refs.get("ashen_reed_base_y", 1.65)
		ship.position.y = base_y + sin(_time_elapsed * 0.72) * 0.32
		ship.rotation_degrees.z = sin(_time_elapsed * 0.48) * 1.15

	# Rotating wooden windmill sails & drifting sky-galleons across Valen's canyon vista
	for wm in _world_refs.get("windmills", []):
		if is_instance_valid(wm):
			if wm.name == "WindmillRotor":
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

	# Zone-based ambient audio crossfade (Courtyard breeze <-> bustling Poor Quarter windmills & chimes)
	var in_quarter: bool = (player != null and player.global_position.x < -18.5)
	var duck_db := -9.0 if _duck_timer > 0.0 else 0.0
	if _duck_timer > 0.0:
		_duck_timer = maxf(0.0, _duck_timer - delta)
	if _phase == ProloguePhase.ECLIPSE_OMEN:
		duck_db = -38.0
	if _ambient_courtyard != null:
		var target_c := (-24.0 if in_quarter else -17.0) + duck_db
		_ambient_courtyard.volume_db = lerpf(_ambient_courtyard.volume_db, target_c, 3.2 * delta)
	if _ambient_quarter != null:
		var target_q := (-14.5 if in_quarter else -30.0) + duck_db
		_ambient_quarter.volume_db = lerpf(_ambient_quarter.volume_db, target_q, 3.2 * delta)


func _duck_music(dur: float) -> void:
	_duck_timer = maxf(_duck_timer, dur)


func _play_vo_2d(wav_path: String, fallback_dur: float = 4.5) -> float:
	var dur := fallback_dur
	if wav_path != "" and ResourceLoader.exists(wav_path):
		var st := load(wav_path) as AudioStream
		if st != null:
			dur = maxf(2.0, st.get_length() + 0.35)
			CombatVFX.play_sfx_2d(self, wav_path, 4.5, 1.0, 1.0)
	_duck_music(dur)
	return dur


func _wire_world_interactables() -> void:
	# Watch-Beacon area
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

	# World-building inspectables: Bram's Oil-Cloth Bundle & Dockside Aether-Core Manifest Crate
	_add_inspect_point("bram_rack", _world_refs.get("bram_rack_pos", Vector3(-9.2, 0, 2.0)), "[E] Inspect Oil-Cloth Bundle (Bram's Blade)")
	_add_inspect_point("dock_crate", _world_refs.get("dock_crate_pos", Vector3(19.6, 0, -7.8)), "[E] Inspect Dock Oil Crate & Mooring Manifest")


func _add_inspect_point(key: String, pos: Vector3, prompt_txt: String) -> void:
	var holder := Node3D.new()
	holder.name = "Inspect_" + key
	holder.position = pos
	add_child(holder)

	var lbl := Label3D.new()
	lbl.position = Vector3(0.0, 1.85, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 22
	lbl.outline_size = 7
	lbl.modulate = Color(0.95, 0.90, 0.76)
	lbl.text = prompt_txt
	lbl.visible = false
	holder.add_child(lbl)
	_inspect_labels[key] = lbl

	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 9
	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 2.6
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
			wp.text = "[E] Light Watch-Beacon (Tip: Meet Sera on the Overlook Steps first!)"
		else:
			wp.text = "[E] Light Sunset Watch-Beacon (Trigger The Eclipse)"
	else:
		wp.text = "[E] Inspect Parapet Watch-Beacon"
	wp.visible = _watch_beacon_near and not _cine_playing


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed):
		return

	if _cine_playing and event.keycode == KEY_SPACE:
		match _cine_kind:
			"gauntlet_intro":
				_finish_gauntlet_intro_into_trial1()
			"vane_legacy":
				_finish_vane_cutscene_into_drill()
			"sera_steps":
				_finish_sera_sunset_steps()
			"eclipse_omen":
				_launch_eclipse_cutscene()
		return

	if event.keycode == KEY_M:
		_abort_act0_cinematic()
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().change_scene_to_file("res://scenes/hub/star_map_menu.tscn")
		return
	if event.keycode == KEY_T and not _cine_playing:
		_play_vane_legacy_cutscene()
		return
	if event.keycode == KEY_G and not _cine_playing:
		# Dev / preview shortcut: jump cleanly to Golden Dusk so Sera's Sunset Steps & Eclipse Omen can be tested immediately!
		_enter_golden_dusk(true)
		return
	if event.keycode == KEY_P:
		_abort_act0_cinematic()
		_launch_eclipse_cutscene()
		return

	if event.physical_keycode == KEY_E and not _cine_playing and not _dialogue_busy:
		_handle_world_interact()


func _handle_world_interact() -> void:
	# 1. Watch-Beacon at the Sky-Dock
	if _watch_beacon_near:
		if _phase == ProloguePhase.GOLDEN_DUSK:
			_play_eclipse_omen_sequence()
		else:
			hud.show_subtitle("KAEL", "The parapet watch-beacon stays unlit until dusk—Orrik wants the morning duties and trials finished before the ring sets.", 4.8)
		return

	# 2. Old Harl (Oil delivery + Sera's brass spyglass lens)
	var harl: ValenTownNPC = _world_refs.get("harl_npc")
	if harl != null and harl.is_player_near():
		_interact_with_harl(harl)
		return

	# 3. Sera (Morning viaduct conversation OR Golden Dusk Sunset Steps sitting scene!)
	var sera: ValenTownNPC = _world_refs.get("sera_npc")
	if sera != null and sera.is_player_near():
		if _phase == ProloguePhase.GOLDEN_DUSK:
			_play_sera_sunset_steps_scene()
		else:
			_interact_with_sera_morning(sera)
		return

	# 4. Poor Quarter Market Shopkeepers (Maren's Spice & Cider Stall, Tovin's Smithy)
	for shop_npc in _world_refs.get("shop_npcs", []):
		if shop_npc is ValenTownNPC and shop_npc.is_player_near():
			_interact_with_shop(shop_npc)
			return

	# 5. World-building inspectables
	if _near_inspectable == "bram_rack":
		if _phase == ProloguePhase.GOLDEN_DUSK:
			hud.show_subtitle("KAEL", "Empty oil-cloth left on the rack—Vanguard is finally in my hand where my father meant it to be.", 4.6)
		else:
			hud.show_subtitle("KAEL", "Bram Vane's Null-Iron blade, still bound in oiled canvas since he shipped out for Sable. Orrik won't unwrap it until I earn the Vane form.", 5.8)
		return
	if _near_inspectable == "dock_crate":
		hud.show_subtitle("DOCK MANIFEST", "The Ashen Reed — Keel Core Charge: 64%. Upper Houses tax clean Marrow shards at 80%; Iron Ward rations lamp oil to keep the lower quarter lit.", 6.4)
		return

	# 6. Living Valen Citizens (grounded ambient one-liners)
	for v in _world_refs.get("villager_npcs", []):
		if v is ValenTownNPC and v.is_player_near():
			var bark: Array = VILLAGER_BARKS.get(v.npc_id, [v.display_name.to_upper(), "Fair winds over the canyon today, Kael."])
			v.speak_vo("", 4.2)
			hud.show_subtitle(bark[0], bark[1], 4.6)
			return


# =========================================================================
# PHASE 1 — MORNING DUTIES, SHOPS & SERA'S MINI SIDE-QUEST
# =========================================================================

func _interact_with_harl(harl: ValenTownNPC) -> void:
	_dialogue_busy = true
	if player:
		harl.face_point(player.global_position, true)

	if not _done_harl_oil:
		_done_harl_oil = true
		var nm := get_node_or_null("/root/NarrativeManager")
		if nm:
			nm.set_flag(&"flag_act0_harl_oil")
		var d1 := harl.speak_vo(VO_HARL_PROLOGUE_01, 11.5, true)
		_duck_music(d1)
		hud.show_subtitle("OLD HARL", "Ah, Bram's boy—always on time with the lamp oil. The Upper Citadel forgot we exist down here, but the Iron Ward never did.", d1)
		await get_tree().create_timer(d1, true, false, true).timeout
		if not is_inside_tree():
			return
		var d2 := harl.speak_vo(VO_HARL_PROLOGUE_02, 11.5, true)
		_duck_music(d2)
		hud.show_subtitle("OLD HARL", "Your father built half these windmills with his own hands before the war took him. Ring the quarter chime before you head back up—keeps the old names from fading.", d2)
		await get_tree().create_timer(d2, true, false, true).timeout
		if not is_inside_tree():
			return
		harl.set_prompt_text("[E] Speak with Old Harl")
		_check_morning_duties_complete()
	elif _sera_sidequest_active and not _has_spyglass_lens:
		_has_spyglass_lens = true
		harl.speak_vo("", 5.2)
		CombatVFX.play_sfx_2d(self, SFX_CHIME_RING, -6.0, 1.35, 1.45)
		hud.show_subtitle("OLD HARL", "Sera sent you for the brass spyglass lens? Ha—I ground the rim smooth this morning. Take it up to her; girl's got eyes bigger than this canyon.", 5.8)
		if hud and hud.has_method("show_banner"):
			hud.show_banner("RECEIVED — POLISHED BRASS SPYGLASS LENS", Color(0.92, 0.82, 0.54))
		harl.set_prompt_text("[E] Speak with Old Harl")
		await get_tree().create_timer(2.4, true, false, true).timeout
	else:
		harl.speak_vo("", 4.2)
		hud.show_subtitle("OLD HARL", "Lamps are burning steady tonight thanks to you, Kael. Don't keep Orrik waiting in that chalk ring.", 4.6)
		await get_tree().create_timer(1.6, true, false, true).timeout

	_dialogue_busy = false
	_refresh_prologue_tracker()


func _on_memorial_chime_rung(bd: BeaconLogData) -> void:
	if bd and bd.lore_entry and hud:
		hud.show_lore_panel(bd.lore_entry)
	CombatVFX.play_sfx_2d(self, SFX_CHIME_RING, -2.0, 0.86, 0.92)
	if not _done_chime:
		_done_chime = true
		var dur := _play_vo_2d(VO_KAEL_PROLOGUE_01, 5.8)
		hud.show_subtitle("KAEL", "Bram Vane. First Ward. Still waiting for the ship that never came home.", dur)
		_check_morning_duties_complete()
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
			nm.set_flag(&"flag_act0_sera_met")

		# Multi-beat back-and-forth conversation establishing Sera's fire + her Mini Side-Quest!
		var d1 := sera.speak_vo(VO_SERA_PROLOGUE_01, 7.6, true)
		_duck_music(d1)
		hud.show_subtitle("SERA", "Running oil flasks for the lower quarter again, Kael? The Upper Houses sit behind stone walls while the Iron Ward plays errand boy.", d1)
		await get_tree().create_timer(d1, true, false, true).timeout
		if not is_inside_tree():
			return

		hud.show_subtitle("KAEL", "Someone has to keep their lamps lit, Sera. If the Citadel won't spare a single Marrow-core shard, the Ward steps in.", 4.6)
		await get_tree().create_timer(4.6, true, false, true).timeout
		if not is_inside_tree():
			return

		var d2 := sera.speak_vo(VO_SERA_PROLOGUE_02, 10.6, true)
		_duck_music(d2)
		hud.show_subtitle("SERA", "Orrik still hasn't taught you Bram's stance, has he? Don't waste it when he does. When the Pale Tithe ships finally drop below the ring, straight iron won't be enough to save Valen.", d2)
		await get_tree().create_timer(d2, true, false, true).timeout
		if not is_inside_tree():
			return

		var d3 := sera.speak_vo(VO_SERA_PROLOGUE_03, 5.8, true)
		_duck_music(d3)
		hud.show_subtitle("SERA", "Go on—Orrik's waiting by the chalk ring. Try not to let him knock you onto your back before sunset.", d3)
		await get_tree().create_timer(d3, true, false, true).timeout
		if not is_inside_tree():
			return

		# Mini Side-Quest hook leading straight into the Sunset Steps scene!
		sera.speak_vo("", 6.2)
		hud.show_subtitle(
			"SERA",
			"Oh—and if Old Harl finished grinding my brass spyglass lens, grab it and two cups of Maren's spiced cider. Meet me on these steps at sunset once Orrik's done with you.",
			6.6
		)
		if hud and hud.has_method("show_banner"):
			hud.show_banner("SIDE QUEST — SKY-GLASS & WARM CIDER (SERA)", Color(0.88, 0.78, 0.56))
		var harl: ValenTownNPC = _world_refs.get("harl_npc")
		if harl and not _has_spyglass_lens:
			harl.set_prompt_text("[E] Ask Old Harl for Sera's Brass Spyglass Lens")
		sera.set_prompt_text("[E] Speak with Sera")
		_check_morning_duties_complete()
	else:
		sera.speak_vo("", 4.8)
		if _has_spyglass_lens and _has_spiced_cider:
			hud.show_subtitle("SERA", "You actually found the lens AND Maren's cider? Keep them warm—go finish Orrik's trials, then sit with me on these steps at dusk.", 5.4)
		else:
			hud.show_subtitle("SERA", "Old Harl's got my brass lens and Maren's pouring spiced cider over by the red awning. Finish up with Orrik—I'll save you a seat at sunset.", 5.4)
		await get_tree().create_timer(2.0, true, false, true).timeout

	_dialogue_busy = false
	_refresh_prologue_tracker()


func _interact_with_shop(shop_npc: ValenTownNPC) -> void:
	_dialogue_busy = true
	if player:
		shop_npc.face_point(player.global_position, true)

	if shop_npc.npc_id == &"npc_maren":
		shop_npc.speak_vo("", 5.2)
		if not _has_spiced_cider:
			_has_spiced_cider = true
			hud.show_subtitle("MAREN — PROVISIONER", "Two stoneware cups of hot ginger cider on the house, Kael! Tell Sera she owes me a story next time she climbs back from the viaduct.", 5.6)
			if hud and hud.has_method("show_banner"):
				hud.show_banner("RECEIVED — WARM HIGHLAND SPICED CIDER (×2)", Color(0.95, 0.74, 0.42))
			# Refresh Kael's vitality from warm highland cider
			if player and player.has_node("HealthComponent"):
				var hc := player.get_node("HealthComponent")
				if hc.has_method("heal"):
					hc.heal(40.0)
		else:
			hud.show_subtitle("MAREN — PROVISIONER", "Fresh flatbread and saffron salt from the lower terraces—just keep those cider cups warm till dusk, lad.", 4.6)
		await get_tree().create_timer(1.8, true, false, true).timeout
	elif shop_npc.npc_id == &"npc_tovin":
		shop_npc.speak_vo("", 5.2)
		CombatVFX.play_sfx_2d(self, SFX_SMITHY_CLANG, -4.0, 1.05, 1.15)
		CombatVFX.spawn_deflect_sparks(self, shop_npc.global_position + Vector3(0.0, 1.05, 0.35))
		if not _smithy_honed:
			_smithy_honed = true
			hud.show_subtitle("TOVIN — IRONSMITH", "There—drew a clean whetstone edge down your Null-Iron fuller. Upper Houses laugh at heavy steel till a Marrow-grafted giant comes knocking.", 5.8)
			if hud and hud.has_method("show_banner"):
				hud.show_banner("BLADE HONED — NULL-IRON EDGE KEEN", Color(0.86, 0.88, 0.92))
		else:
			hud.show_subtitle("TOVIN — IRONSMITH", "Edge is singing true, Kael. Don't let Orrik chip it in the chalk ring.", 4.2)
		await get_tree().create_timer(1.8, true, false, true).timeout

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
			var dur := _play_vo_2d(VO_ORRIK_PROLOGUE_01, 13.5)
			hud.show_subtitle(
				"ORRIK",
				"Before we spar, run these oil flasks down to Old Harl in the lower quarter, check the memorial chime, and tell Sera to stop sulking by the viaduct. A ward-blade knows who he's guarding.",
				dur
			)
			await get_tree().create_timer(minf(dur, 4.0), true, false, true).timeout
			_dialogue_busy = false
		ProloguePhase.READY_FOR_TRIALS:
			_dialogue_busy = true
			_phase = ProloguePhase.COMBAT_TRIALS
			var dur := _play_vo_2d(VO_ORRIK_PROLOGUE_02, 7.4)
			hud.show_subtitle("ORRIK", "Back in one piece. Good. Drop the satchel and step into the chalk ring—time to earn what your father left you.", dur)
			await get_tree().create_timer(dur, true, false, true).timeout
			_dialogue_busy = false
			if is_inside_tree() and orrik:
				orrik.request_gauntlet_start()
		ProloguePhase.GOLDEN_DUSK:
			_dialogue_busy = true
			var dur := _play_vo_2d(VO_ORRIK_PROLOGUE_04, 5.5)
			hud.show_subtitle("ORRIK", "Light the parapet watch-beacon before the ring sets. Tonight we drink to Bram.", dur)
			await get_tree().create_timer(2.2, true, false, true).timeout
			_dialogue_busy = false


func _abort_act0_cinematic() -> void:
	_cine_token += 1
	_cine_playing = false
	_cine_kind = ""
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
# PHASE 3 — GOLDEN DUSK: VANGUARD HANDOVER & SERA'S SUNSET STEPS SCENE
# =========================================================================

func _enter_golden_dusk(is_shortcut: bool) -> void:
	_phase = ProloguePhase.GOLDEN_DUSK
	_spar_done = true
	_done_harl_oil = true
	_done_chime = true
	_done_sera_morning = true
	_set_ring_barrier_enabled(false)
	_transition_time_of_day("sunset")

	# Move Sera onto the prominent West Overlook Stone Steps (sitting, looking out across the canyon toward Orun!)
	if player and player.has_method("set_weapon_sheathed"):
		player.set_weapon_sheathed(true, false)
	var sera: ValenTownNPC = _world_refs.get("sera_npc")
	if sera != null:
		var step_pos: Vector3 = _world_refs.get("sunset_steps_pos", Vector3(-44.8, -3.70, -9.8))
		sera.global_position = step_pos + Vector3(-0.62, 0.02, -0.35)
		sera.rotation_degrees = Vector3(0.0, 168.0, 0.0)
		sera.role = ValenTownNPC.Role.SITTING
		sera.play_pose("Sitting_Idle_Loop", 0.15, 0.90)
		sera.set_prompt_text("[E] Sit with Sera on the Overlook Steps")

	var wl: OmniLight3D = _world_refs.get("watch_light")
	if wl:
		wl.light_energy = 3.2
	_update_watch_prompt()
	_refresh_prologue_tracker()

	if not is_shortcut:
		# Orrik's Golden Dusk Vanguard handover & Watch-Beacon cue (both full real VO lines!)
		_dialogue_busy = true
		var d3 := _play_vo_2d(VO_ORRIK_PROLOGUE_03, 10.4)
		hud.show_subtitle(
			"ORRIK",
			"Your father wrapped Vanguard in oil-cloth before he shipped out to Sable. Plain iron won't bite through Pale Tithe bone—this will. Take it, Kael.",
			d3
		)
		await get_tree().create_timer(d3, true, false, true).timeout
		if not is_inside_tree():
			return
		var d4 := _play_vo_2d(VO_ORRIK_PROLOGUE_04, 5.5)
		hud.show_subtitle("ORRIK", "Light the parapet watch-beacon before the ring sets. Tonight we drink to Bram.", d4)
		await get_tree().create_timer(d4, true, false, true).timeout
		_dialogue_busy = false
		if is_inside_tree() and hud:
			hud.show_subtitle("KAEL", "Before I light the watch-beacon... Sera's waiting down on the West Overlook steps.", 5.2)
	else:
		if hud and hud.has_method("show_banner"):
			hud.show_banner("GOLDEN DUSK — MEET SERA ON THE OVERLOOK STEPS", Color(0.96, 0.74, 0.36))
		# Teleport Kael gracefully near the Poor Quarter steps if previewing Dusk
		if player:
			player.global_position = Vector3(-42.0, -4.1, -6.5)


func _play_sera_sunset_steps_scene() -> void:
	## Emotional Berserk Golden-Age "Bonfire of Dreams" moment:
	## Kael sits side-by-side next to Sera on the carved West Overlook Stone Steps facing the Poor Quarter
	## lanterns, turning windmills, Upper-House Citadel, and golden ringed Orun—talking about Valen's future
	## right before the Eclipse shatters everything!
	var sera: ValenTownNPC = _world_refs.get("sera_npc")
	if player == null or sera == null:
		return

	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	_cine_kind = "sera_steps"
	if player.has_method("set_input_locked"):
		player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)
	sera.set_prompt_enabled(false)

	# Keep Kael's sword sheathed across his back while sitting and talking with Sera!
	if player.has_method("set_weapon_sheathed"):
		player.set_weapon_sheathed(true, false)
	var step_center: Vector3 = _world_refs.get("sunset_steps_pos", Vector3(-44.8, -3.70, -9.8))
	# Place both friends seated neatly on the front edge of the stone bench facing North (-Z) toward the Viaduct & ringed Orun!
	var sera_pos := step_center + Vector3(-0.62, 0.02, -0.35)
	var kael_pos := step_center + Vector3(0.58, 0.02, -0.35)
	sera.global_position = sera_pos
	sera.rotation_degrees = Vector3(0.0, 168.0, 0.0)
	player.global_position = kael_pos
	# Note: player.visuals faces -Z at rotation.y = 0 (opposite of raw human_male +Z forward)
	player.visuals.rotation.y = deg_to_rad(14.0)
	sera.play_pose("Sitting_Idle_Loop", 0.14, 0.88)
	player.visuals.play_anim("Sitting_Idle_Loop", 0.18, 0.88, true)

	var brought_gifts := _has_spyglass_lens or _has_spiced_cider

	# Shot 1: Wide scenic two-shot from behind Kael & Sera sitting side-by-side overlooking the canyon, Citadel & ringed Orun!
	var cam1_s := step_center + Vector3(0.25, 1.55, 3.65)
	var cam1_e := step_center + Vector3(-0.15, 1.48, 3.15)
	var look1 := step_center + Vector3(0.0, 1.25, -8.0)
	player.start_cinematic_shot(cam1_s, cam1_e, look1, 48.0, 0.25, true)
	sera.play_pose("Sitting_Talking_Loop", 0.16, 0.88)
	if brought_gifts:
		hud.show_subtitle(
			"SERA",
			"Look at that—Harl's brass lens and Maren's hot cider, both still intact. Maybe Orrik didn't rattle your skull as hard as I hoped.",
			6.2
		)
	else:
		hud.show_subtitle(
			"SERA",
			"You made it before the ring dipped. Come on, sit—my legs are still aching from watching the viaduct since noon.",
			5.6
		)
	await get_tree().create_timer(6.2 if brought_gifts else 5.6, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 2: Intimate golden-hour side profile looking past Kael to Sera gazing at the Citadel spires
	var cam2_s := step_center + Vector3(2.85, 1.15, -0.65)
	var cam2_e := step_center + Vector3(2.45, 1.12, -0.95)
	var look2 := sera_pos + Vector3(0.0, 0.96, 0.0)
	player.start_cinematic_shot(cam2_s, cam2_e, look2, 42.0, 0.22, true)
	hud.show_subtitle(
		"SERA",
		"Look up at those white spires, Kael. Every lamp down here burns cheap oil while the Upper Houses float on clean Marrow-cores and pretend the canyon doesn't exist.",
		7.2
	)
	await get_tree().create_timer(7.2, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 3: Reverse warm profile on Kael answering with quiet resolve
	var cam3_s := step_center + Vector3(-2.75, 1.14, -0.70)
	var cam3_e := step_center + Vector3(-2.35, 1.12, -1.00)
	var look3 := kael_pos + Vector3(0.0, 0.96, 0.0)
	player.start_cinematic_shot(cam3_s, cam3_e, look3, 42.0, 0.22, true)
	sera.play_pose("Sitting_Idle_Loop", 0.18, 0.88)
	player.visuals.play_anim("Sitting_Talking_Loop", 0.18, 0.90, true)
	hud.show_subtitle(
		"KAEL",
		"It won't stay like this. Orrik gave me Vanguard today. Once The Ashen Reed's keel-core is topped off, I'm sailing past Orun's rings—to find what happened to my father, and bring back enough Aether-cores to light every terrace down here.",
		8.8
	)
	await get_tree().create_timer(8.8, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	# Shot 4: Close front-quarter two-shot of both friends in the warm lantern & sunset rim light — the pact before the Eclipse!
	var cam4_s := step_center + Vector3(0.45, 1.16, -2.55)
	var cam4_e := step_center + Vector3(0.10, 1.12, -2.18)
	var look4 := step_center + Vector3(0.0, 0.94, 0.0)
	player.start_cinematic_shot(cam4_s, cam4_e, look4, 40.0, 0.20, true)
	player.visuals.play_anim("Sitting_Idle_Loop", 0.18, 0.88, true)
	sera.play_pose("Sitting_Talking_Loop", 0.18, 0.88)
	hud.show_subtitle(
		"SERA",
		"Then don't you dare weigh anchor without me, Kael Vane. One way or another, we're getting Valen out from under the Citadel's shadow... Now go light that watch-beacon before Orrik yells across the whole gorge. Same steps tomorrow?",
		9.2
	)
	await get_tree().create_timer(9.2, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	player.visuals.play_anim("Sitting_Talking_Loop", 0.16, 0.90, true)
	hud.show_subtitle("KAEL", "Same steps tomorrow, Sera.", 3.4)
	await get_tree().create_timer(3.4, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	_finish_sera_sunset_steps()


func _finish_sera_sunset_steps() -> void:
	_abort_act0_cinematic()
	_done_sera_sunset_steps = true
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.set_flag(&"flag_act0_sera_sunset_pact")
	if player:
		var step_center: Vector3 = _world_refs.get("sunset_steps_pos", Vector3(-44.8, -3.70, -9.8))
		player.global_position = step_center + Vector3(0.55, 0.05, 1.95)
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
# PHASE 4 — LIVE ECLIPSE OMEN SEQUENCE -> REFRESHED 5-PANEL ECLIPSE CUTSCENE
# =========================================================================

func _play_eclipse_omen_sequence() -> void:
	if _cine_playing or player == null:
		return
	_phase = ProloguePhase.ECLIPSE_OMEN
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true
	_cine_kind = "eclipse_omen"
	if player.has_method("set_input_locked"):
		player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"):
		hud.set_letterbox(true)
	var wp: Label3D = _world_refs.get("watch_prompt")
	if wp:
		wp.visible = false

	# Beacon brazier flares dramatically!
	var wl: OmniLight3D = _world_refs.get("watch_light")
	if wl:
		wl.light_energy = 7.5
		wl.omni_range = 18.0
	CombatVFX.spawn_deflect_sparks(self, Vector3(22.2, 2.0, -1.2))
	CombatVFX.play_sfx_2d(self, SFX_CHIME_RING, -3.0, 0.65, 0.72)

	# Plunge Valen's golden dusk into cold ash-blue Eclipse dread + reveal 3D Pale Tithe Dreadnought!
	_transition_time_of_day("eclipse")
	var dread: Node3D = _world_refs.get("dreadnought")
	if dread != null:
		dread.visible = true
		dread.position = Vector3(42.0, 108.0, -135.0)
		var dtw := create_tween()
		dtw.tween_property(dread, "position", Vector3(36.0, 56.0, -108.0), 8.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Deep bone-rattling dread horn swell!
	if ResourceLoader.exists(AUDIO_ECLIPSE_HORN):
		CombatVFX.play_sfx_2d(self, AUDIO_ECLIPSE_HORN, 2.0, 1.0, 1.0)

	# Shot 1: Grounded over-Kael's-shoulder looking past the blazing beacon & moored The Ashen Reed toward the darkening sky & descending Dreadnought!
	var beacon_base := Vector3(22.2, 0.1, -1.2)
	player.global_position = Vector3(20.2, 0.1, -1.4)
	player.visuals.rotation.y = deg_to_rad(-145.0)
	player.visuals.play_anim("Sword_Idle", 0.15, 0.95, true)

	var cam_s := Vector3(18.6, 1.78, 0.65)
	var cam_e := Vector3(19.4, 2.05, -0.35)
	var look_dread := Vector3(36.0, 50.0, -108.0)
	player.start_cinematic_shot(cam_s, cam_e, look_dread, 54.0, 0.20, true)

	await get_tree().create_timer(2.6, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	var k_dur := _play_vo_2d(VO_KAEL_PROLOGUE_02, 3.6)
	hud.show_subtitle("KAEL", "Orrik... the ring's going dark. That's not a storm...", k_dur)

	await get_tree().create_timer(k_dur + 1.4, true, false, true).timeout
	if token != _cine_token or not is_inside_tree():
		return

	_launch_eclipse_cutscene()


func _launch_eclipse_cutscene() -> void:
	_abort_act0_cinematic()
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.report_event(QuestObjectiveData.ObjectiveType.REACH_ZONE, &"zone_act0_landing_pad")
	if ResourceLoader.exists(ECLIPSE_CUTSCENE):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().change_scene_to_file(ECLIPSE_CUTSCENE)


# =========================================================================
# DYNAMIC TIME-OF-DAY ATMOSPHERE (Morning -> Afternoon -> Golden Dusk -> Eclipse)
# =========================================================================

func _transition_time_of_day(preset: String) -> void:
	if sun_light == null or world_env == null or world_env.environment == null:
		return
	var env := world_env.environment
	var sky_mat := env.sky.sky_material as ProceduralSkyMaterial if env.sky else null
	var tw := create_tween().set_parallel(true)
	var dur := 2.6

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
			dur = 2.2
			sun_col = Color(0.46, 0.52, 0.68)
			sun_energy = 0.38
			sun_rot = Vector3(-12.0, -60.0, 0.0)
			sky_top = Color(0.03, 0.04, 0.08)
			sky_hor = Color(0.24, 0.14, 0.12)
			fog_col = Color(0.14, 0.16, 0.22)
			fog_den = 0.0046
			lantern_boost = 3.8

	tw.tween_property(sun_light, "light_color", sun_col, dur)
	tw.tween_property(sun_light, "light_energy", sun_energy, dur)
	tw.tween_property(sun_light, "rotation_degrees", sun_rot, dur)
	tw.tween_property(env, "fog_light_color", fog_col, dur)
	tw.tween_property(env, "fog_density", fog_den, dur)
	if sky_mat != null:
		tw.tween_property(sky_mat, "sky_top_color", sky_top, dur)
		tw.tween_property(sky_mat, "sky_horizon_color", sky_hor, dur)
	if _orun_mat != null:
		var orun_tint := Vector3(sky_hor.r * 0.65, sky_hor.g * 0.72, sky_hor.b * 0.85)
		_orun_mat.set_shader_parameter("sky_tint", orun_tint)
	for l in _world_refs.get("lantern_lights", []):
		if is_instance_valid(l):
			tw.tween_property(l, "light_energy", lantern_boost, dur)


func _refresh_prologue_tracker() -> void:
	if hud == null:
		return
	_update_hud_waypoints()
	if not hud.has_method("set_trial_status"):
		return
	if _phase == ProloguePhase.COMBAT_TRIALS:
		return  # Orrik's 5-Trial tracker drives the top-right card during trials

	match _phase:
		ProloguePhase.MORNING_DUTIES:
			# Keep HUD crisp: only show the secondary side-quest card once Sera gives "Sky-Glass & Warm Cider"
			if _sera_sidequest_active:
				var sq_lines: Array[String] = []
				sq_lines.append(("[✓] " if _has_spyglass_lens else "[ ] ") + "Get Brass Spyglass Lens from Old Harl")
				sq_lines.append(("[✓] " if _has_spiced_cider else "[ ] ") + "Grab Warm Spiced Cider from Maren's Stall")
				hud.set_trial_status(
					"SIDE QUEST — SERA'S SUNSET",
					"\n".join(sq_lines),
					"Bring both to Sera on the West Overlook Steps at Dusk",
					true
				)
			else:
				hud.set_trial_status("", "", "", false)
		ProloguePhase.READY_FOR_TRIALS:
			if _sera_sidequest_active and (not _has_spyglass_lens or not _has_spiced_cider):
				hud.set_trial_status(
					"SIDE QUEST — SERA'S SUNSET",
					"Optional: Pick up Harl's lens & Maren's cider before dusk.",
					"Or return up the West stairs to Mentor Orrik",
					true
				)
			else:
				hud.set_trial_status("", "", "", false)
		ProloguePhase.GOLDEN_DUSK:
			if not _done_sera_sunset_steps:
				hud.set_trial_status(
					"GOLDEN DUSK — SERA",
					"[★] Meet Sera on the West Overlook Stone Steps\n[ ] Light the Parapet Watch-Beacon at the East Sky-Dock",
					"Press [E] on the West Overlook Steps to sit with Sera",
					true
				)
			else:
				hud.set_trial_status("", "", "", false)
		ProloguePhase.ECLIPSE_OMEN:
			hud.set_trial_status("", "", "", false)


func _update_hud_waypoints() -> void:
	if hud == null or not hud.has_method("set_objective_waypoints"):
		return
	var wps: Array = []
	var gold := Color(0.96, 0.84, 0.48)
	var teal := Color(0.72, 0.88, 0.94)
	var harl: ValenTownNPC = _world_refs.get("harl_npc")
	var sera: ValenTownNPC = _world_refs.get("sera_npc")
	var chime_p: Vector3 = _world_refs.get("chime_pos", Vector3(-37.5, -4.2, -1.5))

	match _phase:
		ProloguePhase.MORNING_DUTIES:
			if not _done_harl_oil and harl:
				wps.append({"label": "OLD HARL (OIL)", "pos": harl.global_position + Vector3(0, 2.3, 0), "color": gold})
			if not _done_chime:
				wps.append({"label": "MEMORIAL CHIME", "pos": chime_p + Vector3(0, 2.8, 0), "color": gold})
			if not _done_sera_morning and sera:
				wps.append({"label": "SERA (OVERLOOK)", "pos": sera.global_position + Vector3(0, 2.3, 0), "color": gold})
			if _sera_sidequest_active and not _has_spyglass_lens and harl:
				wps.append({"label": "HARL (SPYGLASS LENS)", "pos": harl.global_position + Vector3(0, 2.3, 0), "color": teal})
			if _sera_sidequest_active and not _has_spiced_cider:
				wps.append({"label": "MAREN (SPICED CIDER)", "pos": Vector3(-31.2, -2.0, -5.5), "color": teal})
		ProloguePhase.READY_FOR_TRIALS:
			if orrik:
				wps.append({"label": "ORRIK (TRIALS)", "pos": orrik.global_position + Vector3(0, 2.3, 0), "color": gold})
		ProloguePhase.GOLDEN_DUSK:
			if not _done_sera_sunset_steps and sera:
				wps.append({"label": "SERA (SUNSET STEPS)", "pos": sera.global_position + Vector3(0, 2.1, 0), "color": gold})
			wps.append({"label": "WATCH-BEACON", "pos": Vector3(22.2, 2.5, -1.2), "color": Color(1.0, 0.65, 0.30)})
	hud.set_objective_waypoints(wps)


# =========================================================================
# FOUNDATION HELPERS (Quest, Floor PBR, 3D Planet Orun, Sparring Ring, Ambient Audio)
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
	mat.albedo_color = Color(0.82, 0.75, 0.63)
	mat.roughness = 0.85
	if ResourceLoader.exists(TEX_COBBLE_DIFF):
		mat.albedo_texture = load(TEX_COBBLE_DIFF)
	if ResourceLoader.exists(TEX_COBBLE_NOR):
		mat.normal_enabled = true
		mat.normal_texture = load(TEX_COBBLE_NOR)
		mat.normal_scale = 1.65
	if ResourceLoader.exists(TEX_COBBLE_ROUGH):
		mat.roughness_texture = load(TEX_COBBLE_ROUGH)
	mat.uv1_scale = Vector3(0.18, 0.18, 0.18)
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


func _start_ambient_layers() -> void:
	_ambient_courtyard = _create_looping_ambient("ValenSunlitAmbient", AUDIO_ACT0_AMBIENT, -17.0)
	_ambient_quarter = _create_looping_ambient("ValenQuarterAmbient", AUDIO_QUARTER_AMBIENT, -30.0)


func _create_looping_ambient(node_name: String, path: String, vol_db: float) -> AudioStreamPlayer:
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	if stream == null:
		return null
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * float(wav.mix_rate))
	var ap := AudioStreamPlayer.new()
	ap.name = node_name
	ap.stream = stream
	ap.volume_db = vol_db
	add_child(ap)
	ap.play()
	return ap
