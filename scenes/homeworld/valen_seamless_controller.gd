extends Node3D

## Unified Seamless Act 0 — "The Last Afternoon on Valen"
## ONE Continuous Connected 3D Highland Canyon World (ZERO loading screens / checkpoint portals!):
##   Zone 1: Iron Ward Courtyard & Cliffside Sky-Pier   (Y = +4.20m, Z = +21 .. +55)
##   Zone 2: District 1 — Poor Quarter Market Plaza     (Y = +4.20m -> 0.0m, Z = +21 .. -51)
##   Zone 3: District 2 — Viaduct Overlook & Barbican   (Y =  0.00m, Z = -54 .. -124)
## Includes:
##   - Physical item pickups (Lamp Oil Flasks at Sky-Pier, Brass Spyglass Lens at Harl, Steaming Cider at Maren) + Satchel UI
##   - Handcrafted 3-Tier Overlook Stone Steps for Sera (physical Spyglass & Cider gifts appear on steps at Golden Dusk!)
##   - Lantern-Lighter's Round mini-quest (3 oil braziers) + 5 Valen world-building Lore Overlays + Voiced Citizens
##   - Full Orrik 5-Trial Combat Mastery Gauntlet + Vane Legacy Cutscene inside the octagonal sandstone arena
##   - Full 4-Shot Real-Time 3D Eclipse Cutscene & The Ashen Reed Launch -> Planet 1!

const RING_CENTER := ValenSeamlessWorldBuilder.RING_CENTER_WORLD
const RING_RADIUS := 5.55
const PLANET_01_SCENE := "res://scenes/planets/planet_01/arena_greybox.tscn"
const WARLORD_RIG := "res://assets/characters/varn_t2_rigged.glb"

const AUDIO_ECLIPSE_HORN := "res://assets/audio/music/valen_eclipse_omen_horn.wav"
const SFX_ERUPT := "res://assets/audio/combat/bone_earth_eruption.wav"
const SFX_AWAKENING := "res://assets/audio/awakening_surge.wav"

const VO_ORRIK_PROLOGUE_01 := "res://assets/audio/dialogue/orrik_prologue_01_errands.wav"
const VO_ORRIK_PROLOGUE_02 := "res://assets/audio/dialogue/orrik_prologue_02_return_spar.wav"
const VO_ORRIK_PROLOGUE_03 := "res://assets/audio/dialogue/orrik_prologue_03_vanguard.wav"
const VO_ORRIK_PROLOGUE_04 := "res://assets/audio/dialogue/orrik_prologue_04_beacon.wav"
const VO_ORRIK_ECLIPSE := "res://assets/audio/dialogue/mentor_orrik_eclipse.wav"
const VO_GAUNTLET_INTRO := "res://assets/audio/dialogue/orrik_gauntlet_intro.wav"
const VO_GAUNTLET_TRIALS := "res://assets/audio/dialogue/orrik_gauntlet_trials.wav"
const VO_VANE_CINE_01 := "res://assets/audio/dialogue/orrik_vane_cine_01.wav"
const VO_VANE_CINE_02 := "res://assets/audio/dialogue/orrik_vane_cine_02.wav"
const VO_VANE_CINE_03 := "res://assets/audio/dialogue/orrik_vane_cine_03.wav"
const VO_KAEL_BEACON_SERA_WAIT := "res://assets/audio/dialogue/kael_act0_beacon_sera_wait.wav"
const VO_KAEL_ECLIPSE_SHOUT := "res://assets/audio/dialogue/kael_act0_eclipse_shout.wav"
const VO_KAEL_BEACON_UNLIT := "res://assets/audio/dialogue/kael_act0_beacon_unlit.wav"
const VO_KAEL_RACK_WRAPPED := "res://assets/audio/dialogue/kael_act0_rack_wrapped.wav"
const VO_KAEL_RACK_CLAIMED := "res://assets/audio/dialogue/kael_act0_rack_claimed.wav"
const VO_KAEL_ECLIPSE_OMEN := "res://assets/audio/dialogue/kael_prologue_02_eclipse_omen.wav"

const VILLAGER_BARKS := {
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
	&"villager_walk_1": [
		"CANYON WEAVER",
		"Wind's steady off the gorge today—keeps the lower mills turning and the dust out of the dye vats.",
		"res://assets/audio/dialogue/villager_w_01_wind.wav",
	],
	&"villager_chat_a": [
		"QUARTER MASON",
		"The Citadel lords hoard every clean Aether-core shard, then wonder why the lower steps burn oil till midnight.",
		"res://assets/audio/dialogue/villager_m_04_citadel.wav",
	],
	&"villager_rail_1": [
		"CANYON SPOTTER",
		"Look at Orun's rings today—never seen the ice band catch the sun quite that bright.",
		"res://assets/audio/dialogue/villager_w_04_rings.wav",
	],
	&"villager_carrier_1": [
		"OIL PORTER",
		"Careful on the stairs, lad—two flasks cracked yesterday, and the steps smelled like lamp grease till dusk.",
		"res://assets/audio/dialogue/villager_m_02_stairs.wav",
	],
	&"toll_warden_l": [
		"UPPER-HOUSE TOLL WARDEN",
		"The Barbican stays barred by Upper-House decree. Air pressure's dropping off Orun's outer ring—no commoner crosses before dusk.",
		"",
	],
	&"toll_warden_r": [
		"UPPER-HOUSE TOLL WARDEN",
		"Move along, Ward-blade. Your Iron Ward writ stops at the toll boom—citadel business stays above the gorge.",
		"",
	],
}

@onready var player: CharacterBody3D = $Player
@onready var orrik: Node = $MentorOrrik
@onready var hud: Node = $CombatHUD
@onready var sun_light: DirectionalLight3D = $SunLight
@onready var world_env: WorldEnvironment = $WorldEnvironment

var _refs: Dictionary = {}
var _time: float = 0.0
var _last_safe_player_pos: Vector3 = Vector3(0.0, 4.30, 42.5)
var _cull_timer: float = 0.0
var _ship_launching: bool = false
var _current_district: String = ""

# Interactable & UI State
var _near_inspectable: String = ""
var _inspect_labels: Dictionary = {}
var _dialogue_busy: bool = false
var _cine_playing: bool = false
var _cine_kind: String = ""
var _cine_token: int = 0
var _lore_panel_layer: CanvasLayer = null
var _lore_panel_active: bool = false
var _context_card_layer: CanvasLayer = null
var _context_card_root: Control = null
var _context_card_active: bool = false
var _fade_overlay: ColorRect = null
var _satchel_label: Label = null
var _satchel_panel: PanelContainer = null
var _district_label: Label = null
var _district_tween: Tween = null
var _ring_barrier: StaticBody3D = null
var _ring_colliders: Array[CollisionShape3D] = []

# Optional CLI verification screenshot support
var _screenshot_path: String = ""
var _screenshot_frames: int = 0
var _test_cam: Camera3D = null


func _ready() -> void:
	get_viewport().use_taa = true

	var nm := get_node_or_null("/root/NarrativeManager")
	var cli_cam := ""
	var cli_tod := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			_screenshot_path = arg.substr("--screenshot=".length())
		elif arg.begins_with("--cam="):
			cli_cam = arg.substr("--cam=".length())
		elif arg.begins_with("--tod="):
			cli_tod = arg.substr("--tod=".length())

	if nm != null:
		nm.ensure_act0_quest_started()
		nm.ensure_act0_ambient_music()
		if cli_tod != "":
			nm.act0_time_of_day = cli_tod
			if cli_tod == "sunset":
				nm.act0_phase = nm.Act0Phase.GOLDEN_DUSK
				nm.act0_has_spyglass_lens = true
				nm.act0_has_spiced_cider = true
		if _screenshot_path != "":
			nm.act0_opening_shown = true

	if sun_light:
		sun_light.look_at_from_position(Vector3(0.0, 48.0, 0.0), Vector3(-5.2, 40.4, 4.0), Vector3.UP)

	var builder := ValenSeamlessWorldBuilder.new()
	_refs = builder.build_seamless_valen(self)

	_build_overlays_and_satchel_ui()
	_build_sparring_ring_barrier()
	_wire_all_world_interactables()
	_align_player_start()
	_sync_physical_quest_props()

	if hud != null and player != null:
		hud.bind_player(player)
		Act0Shared.refresh_hud_quest_tracker(hud, nm)

	if orrik != null:
		orrik.rotation = Vector3.ZERO
		if orrik.visuals:
			orrik.visuals.rotation.y = PI
		orrik.set("ring_center", RING_CENTER)
		if orrik.has_signal("subtitle_spoken"):
			orrik.subtitle_spoken.connect(func(sp: String, txt: String, dur: float) -> void:
				hud.show_subtitle(sp, txt, dur)
				if nm != null:
					nm.duck_act0_music(dur)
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
		_sync_orrik_prompt()

	var tod: String = nm.act0_time_of_day if nm != null else "morning"
	Act0Shared.apply_time_of_day_environment(self, sun_light, world_env, tod, true, true)
	if nm != null and int(nm.act0_phase) == int(nm.Act0Phase.GOLDEN_DUSK):
		_seat_sera_on_overlook_steps()

	_refresh_all_ui()

	if cli_cam != "":
		_setup_verification_camera(cli_cam)

	if nm == null or not nm.act0_opening_shown:
		if nm != null:
			nm.act0_opening_shown = true
		_show_opening_context_card()


func _process(delta: float) -> void:
	_time += delta

	var orun: MeshInstance3D = _refs.get("orun_sphere")
	if orun != null:
		orun.rotate_y(0.0018 * delta)

	var ship: Node3D = _refs.get("ashen_reed")
	if ship != null and is_instance_valid(ship) and not _ship_launching:
		var base_y: float = _refs.get("ashen_reed_base_y", 5.75)
		ship.position.y = base_y + sin(_time * 0.72) * 0.24
		ship.rotation_degrees.z = sin(_time * 0.48) * 0.95

	var caravel: Node3D = _refs.get("caravel")
	if caravel != null and is_instance_valid(caravel):
		var cbase: Vector3 = _refs.get("caravel_base_pos", Vector3(-156.0, 134.0, -460.5))
		caravel.position.x = cbase.x + sin(_time * 0.05) * 14.0
		caravel.position.y = cbase.y + sin(_time * 0.28) * 1.2

	var fl: OmniLight3D = _refs.get("forge_light")
	if fl != null and is_instance_valid(fl):
		fl.light_energy = 2.65 + sin(_time * 7.8) * 0.30 + cos(_time * 13.4) * 0.18

	var tl: OmniLight3D = _refs.get("torch_light")
	if tl != null and is_instance_valid(tl):
		tl.light_energy = 5.0 + sin(_time * 7.3) * 0.45

	var orbs: Array = _refs.get("plasma_orbs", [])
	for i in range(orbs.size()):
		var o: Node3D = orbs[i]
		if is_instance_valid(o):
			o.position.y = 1.88 + sin(_time * 2.2 + float(i) * 1.7) * 0.025

	# Void-fall safety net: track last grounded position and recover instantly if player ever slips below floor
	if player != null and not _cine_playing and _test_cam == null:
		if player.is_on_floor() and player.global_position.y >= -0.25:
			_last_safe_player_pos = player.global_position
		elif player.global_position.y < -3.0:
			player.global_position = _last_safe_player_pos + Vector3(0.0, 0.45, 0.0)
			player.velocity = Vector3.ZERO

	# Smart 60-FPS distance culling & District Arrival Banner updates (4x/sec)
	_cull_timer -= delta
	if _cull_timer <= 0.0:
		_cull_timer = 0.25
		_update_distance_culling_and_district_banner()

	if _screenshot_path != "":
		_screenshot_frames += 1
		if _screenshot_frames == 26:
			var img := get_viewport().get_texture().get_image()
			if img:
				var err := img.save_png(_screenshot_path)
				print("[ValenSeamless] Saved screenshot to %s (err=%d)" % [_screenshot_path, err])
			get_tree().quit()


func _update_distance_culling_and_district_banner() -> void:
	var ref_z := 35.0
	if _test_cam != null and _test_cam.current:
		ref_z = _test_cam.global_position.z
	elif player != null:
		ref_z = player.global_position.z

	var cg: Dictionary = _refs.get("cull_groups", {})
	for n in cg.get("courtyard", []):
		if is_instance_valid(n):
			n.visible = (ref_z > -12.0)
	for n in cg.get("d1", []):
		if is_instance_valid(n):
			n.visible = (ref_z > -76.0 and ref_z < 30.0)
	for n in cg.get("d2", []):
		if is_instance_valid(n):
			n.visible = (ref_z < -24.0)

	if _cine_playing or _test_cam != null or player == null:
		return
	var new_dist := "IRON WARD COURTYARD"
	if ref_z < -53.5:
		new_dist = "DISTRICT II  ·  VIADUCT OVERLOOK"
	elif ref_z < 20.2:
		new_dist = "DISTRICT I  ·  POOR QUARTER MARKET"
	if new_dist != _current_district:
		var was_empty := (_current_district == "")
		_current_district = new_dist
		if not was_empty:
			_show_district_arrival_banner(new_dist)


func _show_district_arrival_banner(title_txt: String) -> void:
	if _district_label == null:
		return
	_district_label.text = title_txt
	if _district_tween != null and _district_tween.is_valid():
		_district_tween.kill()
	_district_label.modulate.a = 0.0
	_district_tween = create_tween()
	_district_tween.tween_property(_district_label, "modulate:a", 1.0, 0.55)
	_district_tween.tween_interval(2.2)
	_district_tween.tween_property(_district_label, "modulate:a", 0.0, 0.75)


func _align_player_start() -> void:
	if player == null:
		return
	var nm := get_node_or_null("/root/NarrativeManager")
	player.global_position = Vector3(0.0, 4.25, 42.5)
	player.velocity = Vector3.ZERO
	var vis := player.get_node_or_null("Visuals") as Node3D
	if vis != null:
		vis.rotation.y = 0.0
	if player.get("vane_stance_unlocked") != null:
		player.set("vane_stance_unlocked", nm != null and nm.has_flag(&"flag_vane_stance_learned"))
	if player.has_method("set_weapon_sheathed"):
		player.call("set_weapon_sheathed", true, false)

	var pivot := player.get_node_or_null("CameraPivot") as Node3D
	if pivot != null:
		pivot.global_position = player.global_position + Vector3(0.0, 1.72, 0.0)
		pivot.rotation_degrees = Vector3(3.5, 0.0, 0.0)
	var spring := player.get_node_or_null("CameraPivot/SpringArm3D") as SpringArm3D
	if spring != null:
		spring.spring_length = 3.70
		spring.position = Vector3(0.35, 0.22, 0.0)
		var pcam := spring.get_node_or_null("Camera3D") as Camera3D
		if pcam != null:
			pcam.fov = 68.0
			pcam.far = 2800.0


# =========================================================================
# WORLD INTERACTABLES, PHYSICAL PICKUPS, BRAZIERS & LORE OVERLAYS
# =========================================================================
func _wire_all_world_interactables() -> void:
	var add_ip := func(key: String, pos: Vector3, prompt: String, radius: float, label_y: float) -> void:
		_inspect_labels[key] = Act0Shared.create_inspect_point(
			self, key, pos, prompt, radius, label_y,
			func() -> void:
				_near_inspectable = key
				var lbl: Label3D = _inspect_labels.get(key)
				if lbl:
					lbl.visible = not _cine_playing and not _lore_panel_active,
			func() -> void:
				if _near_inspectable == key:
					_near_inspectable = ""
				var lbl: Label3D = _inspect_labels.get(key)
				if lbl:
					lbl.visible = false
		)

	# Zone 1 — Iron Ward Courtyard & Sky-Pier
	add_ip.call("oil_pickup", _refs["oil_pickup_pos"], "[E] Take Lamp Oil Flasks for Old Harl", 2.8, 1.85)
	add_ip.call("watch_beacon", _refs["watch_pos"], "[E] Inspect Parapet Watch-Beacon", 3.2, 2.25)
	add_ip.call("bram_rack", _refs["bram_rack_pos"], "[E] Inspect Oil-Cloth Bundle (Bram's Blade)", 2.7, 1.95)
	add_ip.call("ashen_reed_manifest", Vector3(24.2, ValenSeamlessWorldBuilder.COURTYARD_Y, 32.8), "[E] Inspect The Ashen Reed Mooring Manifest", 2.8, 1.95)

	# Zone 2 — District 1 Poor Quarter Market
	add_ip.call("forge_lore", _refs["forge_lore_pos"], "[E] Inspect Null-Iron Anvil & Pale Tithe Bone-Shard", 2.6, 1.75)
	add_ip.call("hero_statue", Vector3(0.0, 0.0, -18.5), "[E] Inspect Monument — Aldric of the First Keel", 3.8, 2.65)
	add_ip.call("memorial_chime", _refs["chime_pos"], "[E] Ring Quarter Memorial Chime", 3.1, 2.35)
	add_ip.call("edict_board", _refs["edict_board_pos"], "[E] Read Upper-House 80% First Marrow Tax Edict", 2.8, 2.20)

	# Mini-Quest: 3 Oil Braziers along District 1
	var braziers: Dictionary = _refs.get("braziers", {})
	for bid: String in braziers.keys():
		var binfo: Dictionary = braziers[bid]
		add_ip.call("brazier:" + bid, binfo["pos"], "[E] Light %s" % binfo["label"], 2.6, 1.95)

	# Zone 3 — District 2 Viaduct Checkpoint
	add_ip.call("toll_barrier", _refs["toll_checkpoint_pos"], "[E] Inspect Upper-House Viaduct Toll Barrier", 3.2, 2.05)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if _lore_panel_active and (event.keycode == KEY_SPACE or event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_E or event.physical_keycode == KEY_X):
		_close_lore_panel()
		return
	if _context_card_active and (event.keycode == KEY_SPACE or event.keycode == KEY_ESCAPE):
		_dismiss_opening_context_card()
		return
	if _cine_playing and event.keycode == KEY_SPACE:
		match _cine_kind:
			"gauntlet_intro": _finish_gauntlet_intro_into_trial1()
			"vane_legacy": _finish_vane_cutscene_into_drill()
			"sera_steps": _finish_sera_sunset_steps()
			"eclipse_live": _transition_to_planet_01()
		return
	if event.keycode == KEY_G and not _cine_playing:
		_enter_golden_dusk(true)
		return
	if event.keycode == KEY_P and not _cine_playing:
		_play_eclipse_live_cinematic()
		return
	if event.keycode == KEY_F12:
		var img := get_viewport().get_texture().get_image()
		if img: img.save_png("user://valen_seamless_capture.png")
		return
	if event.physical_keycode == KEY_E and not _cine_playing and not _dialogue_busy:
		_handle_world_interact()


func _handle_world_interact() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")

	if _near_inspectable == "oil_pickup":
		_pickup_courtyard_oil_flasks()
		return
	if _near_inspectable == "watch_beacon":
		if nm != null and int(nm.act0_phase) == int(nm.Act0Phase.GOLDEN_DUSK):
			_play_eclipse_live_cinematic()
		else:
			var dur: float = nm.play_act0_vo_exclusive(VO_KAEL_BEACON_UNLIT, 7.5) if nm else 7.5
			hud.show_subtitle("KAEL", "The parapet watch-beacon stays unlit until dusk. Orrik wants the morning duties and trials finished before the ring sets.", dur)
		return
	if _near_inspectable == "hero_statue":
		_open_custom_lore_panel(
			"MONUMENT OF VALEN  ·  POOR QUARTER PLAZA",
			"ALDRIC OF THE FIRST KEEL — \"THE SKY-BREAKER\"",
			"\"Three centuries past, when Valen's canyon froze beneath Orun's shadow, Aldric forged the First Keel from raw Null-Iron and sailed alone beyond the ice rings.\n\n"
			+ "He returned dragging a single living crystal of the First Marrow—enough to raise the Upper Plateau, turn the canyon windmills, and found the Iron Ward so no sky-lord could chain the common folk.\n\n"
			+ "When Aldric weighed anchor a second time for the outer dead-star reefs, neither ship nor captain returned. Within a generation, the Upper Houses walled off the Citadel plateau, taxed every Marrow shard, and left Aldric's bronze statue down here with the lamp-oil cutters who still remember his oath.\"",
			&"flag_lore_aldric_statue"
		)
		return
	if _near_inspectable == "edict_board":
		_open_custom_lore_panel(
			"UPPER-HOUSE DECREE  ·  NORTH BRIDGE ARCH",
			"THE EIGHTY-PERCENT FIRST MARROW TITHE",
			"\"BY ORDER OF THE CITADEL COUNCIL: Eighty percent of every refined First Marrow shard harvested along Orun's inner reefs is owed to the Upper Plateau spires and sky-galleon fleet.\n\n"
			+ "Commoners of the Poor Quarter shall illuminate their terraces with rendered lamp oil and wind-milled tallow. Unauthorized crossing past the Viaduct Barbican Toll Gate carries seizure of cargo and forfeiture of blade.\n\n"
			+ "NOTE SCRATCHED IN CHALK BELOW: 'They keep the stars warm up top while we ration grease down here. — Iron Ward'\"",
			&"flag_lore_tax_edict"
		)
		return
	if _near_inspectable == "forge_lore":
		_open_custom_lore_panel(
			"TOVIN'S SMITHY  ·  NULL-IRON & PALE TITHE BONE",
			"WHY NORMAL STEEL SHATTERS BEYOND ORUN'S RINGS",
			"Resting beside Tovin's quench barrel is a pale, serrated slab of Pale Tithe bone-plate scarred by broken Highland sword tips.\n\n"
			+ "Only heavy Null-Iron mined from Valen's deep canyon quarries—tempered by House Vane's stance—can bite through the calcified armor worn by the Pale Tithe raiders who prowl the outer reefs.\n\n"
			+ "Bram Vane forged Vanguard from the purest Null-Iron seam in the canyon before sailing for Sable.",
			&"flag_lore_null_iron"
		)
		return
	if _near_inspectable == "ashen_reed_manifest":
		_open_custom_lore_panel(
			"IRON WARD SKY-PIER  ·  MOORING MANIFEST",
			"THE ASHEN REED — KEEL CORE STATUS: 64%",
			"VESSEL: The Ashen Reed (Two-Masted Null-Iron Astral Caravel)\n"
			+ "KEEL CORE CHARGE: 64% (Low Reserve — Upper Houses seized the last inner-ring Marrow allotment)\n\n"
			+ "CAPTAIN'S LOG (ORRIK): 'Anchor chains are humming against the canyon updraft. Sixty-four percent is barely enough to clear Orun's inner ice belt if we ever have to break berth in a hurry. Keep the lamp oil flowing to the Quarter until the sky settles.'",
			&"flag_lore_ashen_reed"
		)
		return
	if _near_inspectable == "toll_barrier":
		_open_custom_lore_panel(
			"DISTRICT II  ·  VIADUCT BARBICAN CHECKPOINT",
			"THE CITADEL LOCKDOWN",
			"Heavy crimson-and-ivory Upper-House timber bars the viaduct approach toward the white spires.\n\n"
			+ "Oil-porters from the Poor Quarter wait idly beside their carts while Upper-House Toll Wardens watch the horizon. Even the barometers on the barbican towers have been dropping since dawn—an eerie stillness before Orun's rings dip.",
			&"flag_lore_toll_lockdown"
		)
		return
	if _near_inspectable == "bram_rack":
		if nm != null and int(nm.act0_phase) == int(nm.Act0Phase.GOLDEN_DUSK):
			var d1: float = nm.play_act0_vo_exclusive(VO_KAEL_RACK_CLAIMED, 6.9)
			hud.show_subtitle("KAEL", "Empty oil-cloth left on the rack. Vanguard is finally in my hand — where my father meant it to be.", d1)
		else:
			var d2: float = nm.play_act0_vo_exclusive(VO_KAEL_RACK_WRAPPED, 9.4) if nm else 9.4
			hud.show_subtitle("KAEL", "Bram Vane's Null-Iron blade — still bound in oiled canvas since he shipped out for Sable. Orrik won't unwrap it until I earn the Vane Form.", d2)
		return
	if _near_inspectable == "memorial_chime":
		_ring_memorial_chime()
		return
	if _near_inspectable.begins_with("brazier:"):
		_light_market_brazier(_near_inspectable.substr("brazier:".length()))
		return

	# Story NPCs
	var harl: ValenTownNPC = _refs.get("npc_harl")
	if harl != null and harl.is_player_near():
		_interact_with_harl(harl)
		return
	var sera: ValenTownNPC = _refs.get("npc_sera")
	if sera != null and sera.is_player_near():
		if nm != null and int(nm.act0_phase) == int(nm.Act0Phase.GOLDEN_DUSK):
			_play_sera_sunset_steps_scene()
		else:
			_interact_with_sera_morning(sera)
		return
	var maren: ValenTownNPC = _refs.get("npc_maren")
	if maren != null and maren.is_player_near():
		_interact_with_maren(maren)
		return
	var tovin: ValenTownNPC = _refs.get("npc_tovin")
	if tovin != null and tovin.is_player_near():
		_interact_with_tovin(tovin)
		return

	# Living Voiced Citizens & Toll Wardens across all 3 districts!
	for v in _refs.get("villager_npcs", []):
		if v is ValenTownNPC and v.is_player_near():
			var bark: Array = VILLAGER_BARKS.get(v.npc_id, [v.display_name.to_upper(), "Fair winds over Valen today, Kael.", ""])
			var vo_p: String = bark[2] if bark.size() > 2 else ""
			var dur: float = nm.play_act0_vo_exclusive(vo_p, 5.2) if nm else 5.2
			v.face_point(player.global_position, true)
			v.speak_vo("", dur)
			hud.show_subtitle(bark[0], bark[1], dur)
			return


# =========================================================================
# PHYSICAL ITEM PICKUPS, MINI-QUESTS & STORY INTERACTIONS
# =========================================================================
func _pickup_courtyard_oil_flasks() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null:
		return
	if nm.act0_done_harl_oil:
		hud.show_subtitle("OIL SUPPLY CRATE", "The Iron Ward oil crate is empty—Old Harl's stalls are already stocked for the night.", 3.6)
		return
	if nm.act0_has_oil_flasks:
		hud.show_subtitle("KAEL", "Already got the lamp oil flasks packed in my satchel. Time to carry them down to Old Harl in the Poor Quarter.", 4.2)
		return

	nm.act0_has_oil_flasks = true
	CombatVFX.play_sfx_2d(self, Act0Shared.SFX_CHIME_RING, -5.0, 1.15, 1.25)
	if hud and hud.has_method("show_banner"):
		hud.show_banner("COLLECTED — IRON WARD LAMP OIL FLASKS", Color(0.96, 0.78, 0.36))
	hud.show_subtitle("KAEL", "Packed the amber lamp oil flasks into my satchel. Old Harl's Oil & Rigging stall is just down the grand steps.", 4.6)
	_sync_physical_quest_props()
	_refresh_all_ui()


func _light_market_brazier(bid: String) -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	var braziers: Dictionary = _refs.get("braziers", {})
	if nm == null or not braziers.has(bid):
		return
	if bid in nm.act0_lit_brazier_ids:
		hud.show_subtitle("OIL BRAZIER", "Warm amber flame crackles steadily, pushing back the canyon chill.", 3.0)
		return

	nm.act0_lit_brazier_ids.append(bid)
	nm.act0_braziers_lit = nm.act0_lit_brazier_ids.size()
	CombatVFX.play_sfx_2d(self, Act0Shared.SFX_CHIME_RING, -4.5, 1.25, 1.35)
	var binfo: Dictionary = braziers[bid]
	CombatVFX.spawn_deflect_sparks(self, (binfo["pos"] as Vector3) + Vector3(0.0, 1.35, 0.0))
	_sync_physical_quest_props()
	if nm.act0_braziers_lit >= 3:
		if hud and hud.has_method("show_banner"):
			hud.show_banner("POOR QUARTER LANTERNS LIT (3 / 3) — IRON WARD DUTY HONORED", Color(1.0, 0.76, 0.34))
		hud.show_subtitle("KAEL", "All three quarter braziers burning bright. Folks down here won't be left in the dark tonight.", 4.4)
	else:
		if hud and hud.has_method("show_banner"):
			hud.show_banner("MARKET BRAZIER LIT (%d / 3)" % nm.act0_braziers_lit, Color(0.96, 0.74, 0.34))
	_refresh_all_ui()


func _sync_physical_quest_props() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null:
		return

	# 1. Courtyard Oil Flask Pickup (bottles + glint vanish once Kael picks them up!)
	var oil_node: Node3D = _refs.get("oil_pickup_node")
	if oil_node != null:
		var bottles := oil_node.get_node_or_null("AmberOilFlasks_A")
		var glint := oil_node.get_node_or_null("OilPickupGlint")
		var show_pickup: bool = (not nm.act0_has_oil_flasks and not nm.act0_done_harl_oil)
		if bottles: bottles.visible = show_pickup
		if glint: glint.visible = show_pickup
	var oil_lbl: Label3D = _inspect_labels.get("oil_pickup")
	if oil_lbl:
		oil_lbl.text = "[E] Take Lamp Oil Flasks for Old Harl" if (not nm.act0_has_oil_flasks and not nm.act0_done_harl_oil) else "[E] Inspect Empty Oil Supply Crate"

	# 2. Delivered Oil Flasks on Harl's counter (appear ONLY after Kael delivers them!)
	var deliv_oil: Node3D = _refs.get("harl_delivered_oil_node")
	if deliv_oil != null:
		deliv_oil.visible = nm.act0_done_harl_oil

	# 3. Brass Spyglass Lens on Harl's counter & Steaming Cider Cups on Maren's counter
	var h_lens: Node3D = _refs.get("harl_lens_prop")
	if h_lens != null:
		h_lens.visible = not nm.act0_has_spyglass_lens
	var m_cider: Node3D = _refs.get("maren_cider_prop")
	if m_cider != null:
		m_cider.visible = not nm.act0_has_spiced_cider

	# 4. Sera's Overlook Stone Steps Physical Gift Props (visible in GOLDEN_DUSK once collected!)
	var is_dusk := int(nm.act0_phase) == int(nm.Act0Phase.GOLDEN_DUSK)
	var s_spy: Node3D = _refs.get("sera_gift_spyglass")
	if s_spy != null:
		s_spy.visible = is_dusk and nm.act0_has_spyglass_lens
	var s_cid: Node3D = _refs.get("sera_gift_cider")
	if s_cid != null:
		s_cid.visible = is_dusk and nm.act0_has_spiced_cider

	# 5. Oil Braziers flame FX
	var braziers: Dictionary = _refs.get("braziers", {})
	for bid: String in braziers.keys():
		var lit: bool = bid in nm.act0_lit_brazier_ids
		var fx: Node3D = braziers[bid]["fx"]
		if fx: fx.visible = lit
		var blbl: Label3D = _inspect_labels.get("brazier:" + bid)
		if blbl:
			blbl.text = "[E] %s (Lit)" % braziers[bid]["label"] if lit else "[E] Light %s" % braziers[bid]["label"]

	# 6. Harl / Maren / Tovin / Chime / Watch prompts
	var harl: ValenTownNPC = _refs.get("npc_harl")
	if harl != null:
		if not nm.act0_done_harl_oil:
			harl.set_prompt_text("[E] Deliver Lamp Oil Flasks to Old Harl" if nm.act0_has_oil_flasks else "[E] Speak with Old Harl (Needs Oil Flasks from Sky-Pier)")
		elif nm.act0_sera_sidequest_active and not nm.act0_has_spyglass_lens:
			harl.set_prompt_text("[E] Collect Sera's Brass Spyglass Lens from Old Harl")
		else:
			harl.set_prompt_text("[E] Speak with Old Harl")

	var chime_lbl: Label3D = _inspect_labels.get("memorial_chime")
	if chime_lbl != null:
		chime_lbl.text = "[E] Ring Quarter Memorial Chime (Honored)" if nm.act0_done_chime else "[E] Ring Quarter Memorial Chime"

	var watch_lbl: Label3D = _inspect_labels.get("watch_beacon")
	if watch_lbl != null:
		if is_dusk:
			watch_lbl.text = "[E] Light Sunset Watch-Beacon" if nm.act0_done_sera_sunset_steps else "[E] Light Watch-Beacon (Tip: Sit with Sera on the Overlook Steps first!)"
		else:
			watch_lbl.text = "[E] Inspect Parapet Watch-Beacon"


func _ring_memorial_chime() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	_dialogue_busy = true
	CombatVFX.play_sfx_2d(self, Act0Shared.SFX_CHIME_RING, -3.5, 0.86, 0.92)
	CombatVFX.spawn_deflect_sparks(self, ValenSeamlessWorldBuilder.CHIME_POS + Vector3(0.0, 2.0, 0.0))
	if nm != null and not nm.act0_done_chime:
		nm.act0_done_chime = true
		nm.set_flag(&"flag_act0_chime_rung", true)
		nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_chime_rung")
		var dur: float = nm.play_act0_vo_exclusive(Act0Shared.VO_KAEL_PROLOGUE_01, 5.8)
		hud.show_subtitle("KAEL", "Bram Vane. First Ward. Still waiting for the ship that never came home.", dur)
		_on_duty_progressed()
		await get_tree().create_timer(minf(dur, 4.5), true, false, true).timeout
	else:
		hud.show_subtitle("MEMORIAL CHIME", "Tarnished bronze tubes ring softly in the canyon breeze, inscribed with the names of fallen Iron Ward sailors.", 4.2)
		await get_tree().create_timer(1.4, true, false, true).timeout
	if is_inside_tree():
		_dialogue_busy = false


func _interact_with_harl(harl: ValenTownNPC) -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null: return
	_dialogue_busy = true
	harl.face_point(player.global_position, true)

	if not nm.act0_done_harl_oil:
		if not nm.act0_has_oil_flasks:
			# Physical quest loop: remind Kael to actually fetch the oil flasks from the Courtyard Sky-Pier crate!
			var di: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_IDLE, 6.2)
			harl.speak_vo("", di)
			hud.show_subtitle("OLD HARL", "Empty-handed, lad? Orrik stacked the amber lamp oil flasks by the Courtyard Sky-Pier crate—fetch 'em and bring 'em down here!", 6.0)
			if hud and hud.has_method("show_banner"):
				hud.show_banner("FETCH LAMP OIL FLASKS FROM THE COURTYARD SKY-PIER", Color(0.96, 0.78, 0.36))
			await get_tree().create_timer(2.4, true, false, true).timeout
			if is_inside_tree():
				_dialogue_busy = false
				_refresh_all_ui()
			return

		nm.act0_done_harl_oil = true
		nm.act0_has_oil_flasks = false
		nm.set_flag(&"flag_act0_harl_oil", true)
		nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_harl_oil")
		_sync_physical_quest_props()
		if hud and hud.has_method("show_banner"):
			hud.show_banner("DELIVERED — IRON WARD LAMP OIL FLASKS", Color(0.96, 0.80, 0.40))
		var d1: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_PROLOGUE_01, 11.5)
		harl.speak_vo("", d1)
		hud.show_subtitle("OLD HARL", "Ah, Bram's boy—always on time with the lamp oil. The Upper Citadel forgot we exist down here, but the Iron Ward never did.", d1)
		await get_tree().create_timer(d1, true, false, true).timeout
		if not is_inside_tree(): return
		var d2: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_PROLOGUE_02, 11.5)
		harl.speak_vo("", d2)
		hud.show_subtitle("OLD HARL", "Your father built half these windmills with his own hands before the war took him. Ring the quarter chime before you head back up—keeps the old names from fading.", d2)
		await get_tree().create_timer(d2, true, false, true).timeout
		if not is_inside_tree(): return
		_on_duty_progressed()
	elif nm.act0_sera_sidequest_active and not nm.act0_has_spyglass_lens:
		nm.act0_has_spyglass_lens = true
		_sync_physical_quest_props()
		var dl: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_LENS, 11.8)
		harl.speak_vo("", dl)
		CombatVFX.play_sfx_2d(self, Act0Shared.SFX_CHIME_RING, -6.0, 1.35, 1.45)
		hud.show_subtitle("OLD HARL", "Sera sent you for the brass spyglass lens? Ha—I ground the rim smooth this morning. Take it up to her. Girl's got eyes bigger than this canyon.", dl)
		if hud and hud.has_method("show_banner"):
			hud.show_banner("COLLECTED — POLISHED BRASS SPYGLASS LENS", Color(0.92, 0.82, 0.54))
		_refresh_all_ui()
		await get_tree().create_timer(minf(dl, 3.0), true, false, true).timeout
	else:
		var di2: float = nm.play_act0_vo_exclusive(Act0Shared.VO_HARL_IDLE, 7.6)
		harl.speak_vo("", di2)
		hud.show_subtitle("OLD HARL", "Lamps are burning steady tonight thanks to you, Kael. Don't keep Orrik waiting in that chalk ring.", di2)
		await get_tree().create_timer(minf(di2, 2.2), true, false, true).timeout

	if is_inside_tree():
		_dialogue_busy = false
		_refresh_all_ui()


func _interact_with_maren(maren: ValenTownNPC) -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null: return
	_dialogue_busy = true
	maren.face_point(player.global_position, true)
	if not nm.act0_has_spiced_cider:
		nm.act0_has_spiced_cider = true
		_sync_physical_quest_props()
		var dm: float = nm.play_act0_vo_exclusive(Act0Shared.VO_MAREN_CIDER, 7.6)
		maren.speak_vo("", dm)
		hud.show_subtitle("MAREN — PROVISIONER", "Two stoneware cups of hot ginger cider on the house, Kael. Tell Sera she owes me a story next time she climbs back from the viaduct.", dm)
		if hud and hud.has_method("show_banner"):
			hud.show_banner("COLLECTED — WARM HIGHLAND SPICED CIDER (×2)", Color(0.95, 0.74, 0.42))
		if player and player.has_node("HealthComponent"):
			var hc := player.get_node("HealthComponent")
			if hc.has_method("heal"): hc.call("heal", 40.0)
		_refresh_all_ui()
		await get_tree().create_timer(minf(dm, 2.2), true, false, true).timeout
	else:
		var dmi: float = nm.play_act0_vo_exclusive(Act0Shared.VO_MAREN_IDLE, 5.9)
		maren.speak_vo("", dmi)
		hud.show_subtitle("MAREN — PROVISIONER", "Fresh flatbread and saffron salt from the lower terraces. Just keep those cider cups warm till dusk, lad.", dmi)
		await get_tree().create_timer(minf(dmi, 2.0), true, false, true).timeout
	if is_inside_tree():
		_dialogue_busy = false
		_refresh_all_ui()


func _interact_with_tovin(tovin: ValenTownNPC) -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null: return
	_dialogue_busy = true
	tovin.face_point(player.global_position, true)
	CombatVFX.play_sfx_2d(self, Act0Shared.SFX_SMITHY_CLANG, -4.0, 1.05, 1.15)
	CombatVFX.spawn_deflect_sparks(self, tovin.global_position + Vector3(0.0, 1.05, 0.35))
	if not nm.act0_smithy_honed:
		nm.act0_smithy_honed = true
		var dt: float = nm.play_act0_vo_exclusive(Act0Shared.VO_TOVIN_HONE, 10.3)
		tovin.speak_vo("", dt)
		hud.show_subtitle("TOVIN — IRONSMITH", "There. Drew a clean whetstone edge down your Null-Iron fuller. Upper Houses laugh at heavy steel till a Marrow-grafted giant comes knocking.", dt)
		if hud and hud.has_method("show_banner"):
			hud.show_banner("BLADE HONED — NULL-IRON EDGE KEEN", Color(0.86, 0.88, 0.92))
		await get_tree().create_timer(minf(dt, 2.4), true, false, true).timeout
	else:
		var dti: float = nm.play_act0_vo_exclusive(Act0Shared.VO_TOVIN_IDLE, 4.3)
		tovin.speak_vo("", dti)
		hud.show_subtitle("TOVIN — IRONSMITH", "Edge is singing true, Kael. Don't let Orrik chip it in the chalk ring.", dti)
		await get_tree().create_timer(minf(dti, 2.0), true, false, true).timeout
	if is_inside_tree():
		_dialogue_busy = false


func _interact_with_sera_morning(sera: ValenTownNPC) -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null: return
	_dialogue_busy = true
	sera.face_point(player.global_position, true)

	if not nm.act0_done_sera_morning:
		nm.act0_done_sera_morning = true
		nm.act0_sera_sidequest_active = true
		nm.set_flag(&"flag_act0_sera_met", true)
		nm.report_event(QuestObjectiveData.ObjectiveType.CUSTOM_FLAG, &"flag_act0_sera_met")

		var d1: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_PROLOGUE_01, 7.6)
		sera.speak_vo("", d1)
		hud.show_subtitle("SERA", "Running oil flasks for the lower quarter again, Kael? The Upper Houses sit behind stone walls while the Iron Ward plays errand boy.", d1)
		await get_tree().create_timer(d1, true, false, true).timeout
		if not is_inside_tree(): return

		var dk: float = nm.play_act0_vo_exclusive(Act0Shared.VO_KAEL_SERA_REPLY, 8.0)
		hud.show_subtitle("KAEL", "Someone has to keep their lamps lit, Sera. If the Citadel won't spare a single Marrow-core shard, the Ward steps in.", dk)
		await get_tree().create_timer(dk, true, false, true).timeout
		if not is_inside_tree(): return

		var d2: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_PROLOGUE_02, 10.6)
		sera.speak_vo("", d2)
		hud.show_subtitle("SERA", "Orrik still hasn't taught you Bram's stance, has he? Don't waste it when he does. When the Pale Tithe ships finally drop below the ring, straight iron won't be enough to save Valen.", d2)
		await get_tree().create_timer(d2, true, false, true).timeout
		if not is_inside_tree(): return

		var d3: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_PROLOGUE_03, 5.8)
		sera.speak_vo("", d3)
		hud.show_subtitle("SERA", "Go on—Orrik's waiting by the chalk ring. Try not to let him knock you onto your back before sunset.", d3)
		await get_tree().create_timer(d3, true, false, true).timeout
		if not is_inside_tree(): return

		var d4: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SIDEQUEST_ASK, 11.4)
		sera.speak_vo("", d4)
		hud.show_subtitle("SERA", "Oh, and if Old Harl finished grinding my brass spyglass lens, grab it — and two cups of Maren's spiced cider. Meet me on these steps at sunset once Orrik's done with you.", d4)
		if hud and hud.has_method("show_banner"):
			hud.show_banner("SIDE QUEST — SKY-GLASS & WARM CIDER (SERA)", Color(0.88, 0.78, 0.56))
		sera.set_prompt_text("[E] Speak with Sera")
		_on_duty_progressed()
	else:
		if nm.act0_has_spyglass_lens and nm.act0_has_spiced_cider:
			var dr: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_ITEMS_READY, 8.4)
			sera.speak_vo("", dr)
			hud.show_subtitle("SERA", "You actually found the lens and Maren's cider? Keep them warm — go finish Orrik's trials, then sit with me on these steps at dusk.", dr)
			await get_tree().create_timer(minf(dr, 2.2), true, false, true).timeout
		else:
			var dh: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_IDLE_HINT, 7.5)
			sera.speak_vo("", dh)
			hud.show_subtitle("SERA", "Old Harl's got my brass lens and Maren's pouring spiced cider back in the market plaza. Finish up with Orrik — I'll save you a seat on these steps at sunset.", dh)
			await get_tree().create_timer(minf(dh, 2.2), true, false, true).timeout

	if is_inside_tree():
		_dialogue_busy = false
		_refresh_all_ui()


func _on_duty_progressed() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null and nm.check_act0_morning_duties_complete():
		Act0Shared.apply_time_of_day_environment(self, sun_light, world_env, "afternoon", true, false)
		_sync_orrik_prompt()
		if hud and hud.has_method("show_banner"):
			hud.show_banner("MORNING DUTIES COMPLETE — RETURN TO ORRIK IN THE COURTYARD", Color(0.92, 0.84, 0.58))
	_sync_physical_quest_props()
	_refresh_all_ui()


# =========================================================================
# PHASE 2 — ORRIK'S 5-TRIAL GAUNTLET & VANE LEGACY CUTSCENE (IN NEW ARENA!)
# =========================================================================
func _sync_orrik_prompt() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if orrik == null or nm == null: return
	if nm.act0_spar_done or int(nm.act0_phase) == int(nm.Act0Phase.GOLDEN_DUSK):
		orrik.set("_spar_done", true)
	if orrik.has_method("set_prompt_text"):
		if int(nm.act0_phase) == int(nm.Act0Phase.READY_FOR_TRIALS):
			orrik.set_prompt_text("[E] Report to Orrik & Begin Combat Trials")
		else:
			orrik.set_prompt_text("[E] Speak with Mentor Orrik")


func _on_orrik_interacted() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm == null or _cine_playing or _dialogue_busy: return
	var ph: int = int(nm.act0_phase)
	if ph == int(nm.Act0Phase.MORNING_DUTIES):
		_dialogue_busy = true
		var dur: float = nm.play_act0_vo_exclusive(VO_ORRIK_PROLOGUE_01, 13.5)
		hud.show_subtitle("ORRIK", "Before we spar, grab those oil flasks by the Sky-Pier and run them down to Old Harl in the Poor Quarter, check the memorial chime, and tell Sera to stop sulking by the viaduct. A ward-blade knows who he's guarding.", dur)
		await get_tree().create_timer(minf(dur, 3.5), true, false, true).timeout
		if is_inside_tree(): _dialogue_busy = false
	elif ph == int(nm.Act0Phase.READY_FOR_TRIALS):
		_dialogue_busy = true
		nm.act0_phase = nm.Act0Phase.COMBAT_TRIALS
		var dur2: float = nm.play_act0_vo_exclusive(VO_ORRIK_PROLOGUE_02, 7.4)
		hud.show_subtitle("ORRIK", "Back in one piece. Good. Drop the satchel and step into the chalk ring—time to earn what your father left you.", dur2)
		await get_tree().create_timer(dur2, true, false, true).timeout
		if is_inside_tree():
			_dialogue_busy = false
			if orrik: orrik.request_gauntlet_start()
	elif ph == int(nm.Act0Phase.GOLDEN_DUSK):
		_dialogue_busy = true
		var dur3: float = nm.play_act0_vo_exclusive(VO_ORRIK_PROLOGUE_04, 5.5)
		hud.show_subtitle("ORRIK", "Light the parapet watch-beacon before the ring sets. Tonight we drink to Bram.", dur3)
		await get_tree().create_timer(2.2, true, false, true).timeout
		if is_inside_tree(): _dialogue_busy = false


func _stop_all_voices() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null: nm.stop_act0_vo()
	if orrik != null and orrik.has_method("stop_voice"): orrik.stop_voice()


func _abort_cinematic() -> void:
	_cine_token += 1
	_cine_playing = false
	_cine_kind = ""
	_stop_all_voices()
	if player:
		player.set_physics_process(true)
		if player.get("weapon_root"): player.weapon_root.visible = true
		if player.has_method("release_cinematic_camera"): player.release_cinematic_camera()
		if player.has_method("set_input_locked"): player.set_input_locked(false)
	if hud and hud.has_method("set_letterbox"): hud.set_letterbox(false)
	_refresh_all_ui()


func _finish_gauntlet_intro_into_trial1() -> void:
	_abort_cinematic()
	if player and player.has_method("set_weapon_sheathed"): player.set_weapon_sheathed(false, true)
	_set_ring_barrier_enabled(true)
	if orrik and orrik.has_method("start_sparring"): orrik.start_sparring()


func _finish_vane_cutscene_into_drill() -> void:
	_abort_cinematic()
	_set_ring_barrier_enabled(true)
	if player and player.has_method("unlock_vane_stance"): player.unlock_vane_stance(true)
	if orrik and orrik.has_method("begin_vane_guard_drill"): orrik.begin_vane_guard_drill()


func _play_gauntlet_intro_cutscene() -> void:
	if player == null or orrik == null: return
	_stop_all_voices()
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true; _cine_kind = "gauntlet_intro"
	if _satchel_panel: _satchel_panel.visible = false
	if player.has_method("set_input_locked"): player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"): hud.set_letterbox(true)

	var orrik_pos := RING_CENTER + Vector3(0.0, 0.05, -2.0)
	var kael_pos := RING_CENTER + Vector3(0.0, 0.05, 1.9)
	if player.has_method("set_weapon_sheathed"): player.set_weapon_sheathed(false, false)
	orrik.rotation = Vector3.ZERO
	orrik.global_position = orrik_pos; player.global_position = kael_pos
	orrik.visuals.rotation.y = PI; player.visuals.rotation.y = 0.0
	orrik.state = orrik.State.CUTSCENE
	orrik.visuals.play_anim("mixamo/Orrik_Master_Idle", 0.12, 0.92, true)
	player.visuals.play_anim("Sword_Idle", 0.12, 1.0, true)

	player.start_cinematic_shot(orrik_pos + Vector3(-0.95, 1.60, 2.75), orrik_pos + Vector3(-0.70, 1.56, 2.35), orrik_pos + Vector3(0.0, 1.44, 0.0), 45.0, 0.35, true)
	var s1: float = orrik.speak_line("Before your father left for Sable, he made me swear not to pass down his form until your fundamentals held under pressure.", 4.0, VO_GAUNTLET_INTRO)
	await get_tree().create_timer(s1, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	player.start_cinematic_shot(kael_pos + Vector3(1.15, 1.68, 1.85), kael_pos + Vector3(0.95, 1.64, 1.45), orrik_pos + Vector3(0.0, 1.38, 0.0), 48.0, 0.30, true)
	orrik.visuals.play_anim("mixamo/Sword_And_Shield_Block_Idle", 0.16, 0.90, true)
	var s2: float = orrik.speak_line("Five trials, Kael. Strikes, footwork, deflection, steel art—stand through all four, and I'll teach you House Vane's stance.", 4.2, VO_GAUNTLET_TRIALS)
	await get_tree().create_timer(s2, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return
	_finish_gauntlet_intro_into_trial1()


func _play_vane_legacy_cutscene() -> void:
	if player == null or orrik == null: return
	_stop_all_voices()
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true; _cine_kind = "vane_legacy"
	if _satchel_panel: _satchel_panel.visible = false
	if player.has_method("set_input_locked"): player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"): hud.set_letterbox(true)

	var orrik_pos := RING_CENTER + Vector3(0.0, 0.05, -2.0)
	var kael_pos := RING_CENTER + Vector3(0.0, 0.05, 1.8)
	orrik.rotation = Vector3.ZERO
	orrik.global_position = orrik_pos; player.global_position = kael_pos
	orrik.visuals.rotation.y = PI; player.visuals.rotation.y = 0.0
	orrik.state = orrik.State.CUTSCENE

	player.start_cinematic_shot(orrik_pos + Vector3(1.05, 1.62, 2.85), orrik_pos + Vector3(0.75, 1.58, 2.45), orrik_pos + Vector3(0.0, 1.44, 0.0), 44.0, 0.32, true)
	var v1: float = orrik.speak_line("Your fundamentals hold, Kael. Now hear me clearly: plain Highland iron skips right off Pale Tithe bone-plate.", 4.0, VO_VANE_CINE_01)
	await get_tree().create_timer(v1, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	orrik.demonstrate_vane_stance()
	player.start_cinematic_shot(orrik_pos + Vector3(-1.35, 1.48, 2.25), orrik_pos + Vector3(-0.95, 1.42, 1.95), orrik_pos + Vector3(0.0, 1.28, 0.0), 46.0, 0.28, true)
	var v2: float = orrik.speak_line("Your father built the Vane Form to crack that shell—drop your center, commit your whole shoulder, and drive straight through heavy guard.", 5.2, VO_VANE_CINE_02)
	await get_tree().create_timer(v2, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	player.start_cinematic_shot(kael_pos + Vector3(1.10, 1.55, 1.95), kael_pos + Vector3(0.85, 1.50, 1.55), orrik_pos + Vector3(0.0, 1.35, 0.0), 45.0, 0.28, true)
	var v3: float = orrik.speak_line("Shift into House Vane's stance with [Q] and shatter my iron guard three times. Show me Bram's blood still remembers.", 5.0, VO_VANE_CINE_03)
	await get_tree().create_timer(v3, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return
	_finish_vane_cutscene_into_drill()


func _on_spar_completed() -> void:
	_enter_golden_dusk(false)


# =========================================================================
# PHASE 3 — GOLDEN DUSK & SERA'S HANDCRAFTED OVERLOOK STONE STEPS CUTSCENE
# =========================================================================
func _seat_sera_on_overlook_steps() -> void:
	var sera: ValenTownNPC = _refs.get("npc_sera")
	var steps: Node3D = _refs.get("sera_steps_node")
	var nm := get_node_or_null("/root/NarrativeManager")
	if sera == null or steps == null:
		return
	sera.global_position = steps.to_global(Vector3(-0.62, 0.02, -0.02))
	sera.global_rotation = Vector3(0.0, steps.global_rotation.y + deg_to_rad(174.0), 0.0)
	sera.role = ValenTownNPC.Role.SITTING
	sera.play_pose("Sitting_Idle_Loop", 0.08, 0.90)
	sera.set_prompt_text("[E] Sit with Sera on the Overlook Stone Steps (Replay)" if (nm != null and nm.act0_done_sera_sunset_steps) else "[E] Sit with Sera on the Overlook Stone Steps")


func _enter_golden_dusk(is_shortcut: bool) -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.act0_phase = nm.Act0Phase.GOLDEN_DUSK
		nm.act0_time_of_day = "sunset"
		nm.act0_spar_done = true
		nm.act0_done_harl_oil = true
		nm.act0_done_chime = true
		nm.act0_done_sera_morning = true
		nm.sync_act0_story_flags()
	_set_ring_barrier_enabled(false)
	Act0Shared.apply_time_of_day_environment(self, sun_light, world_env, "sunset", true, is_shortcut)
	if player and player.has_method("set_weapon_sheathed"):
		player.set_weapon_sheathed(true, false)
	var wl: OmniLight3D = _refs.get("watch_light")
	if wl: wl.light_energy = 3.2
	_seat_sera_on_overlook_steps()
	_sync_physical_quest_props()
	_sync_orrik_prompt()
	_refresh_all_ui()

	if not is_shortcut and nm != null:
		_dialogue_busy = true
		var d3: float = nm.play_act0_vo_exclusive(VO_ORRIK_PROLOGUE_03, 10.4)
		hud.show_subtitle("ORRIK", "Your father wrapped Vanguard in oil-cloth before he shipped out to Sable. Plain iron won't bite through Pale Tithe bone—this will. Take it, Kael.", d3)
		await get_tree().create_timer(d3, true, false, true).timeout
		if not is_inside_tree(): return
		var d4: float = nm.play_act0_vo_exclusive(VO_ORRIK_PROLOGUE_04, 5.5)
		hud.show_subtitle("ORRIK", "Light the parapet watch-beacon before the ring sets. Tonight we drink to Bram.", d4)
		await get_tree().create_timer(d4, true, false, true).timeout
		if not is_inside_tree(): return
		_dialogue_busy = false
		var dk: float = nm.play_act0_vo_exclusive(VO_KAEL_BEACON_SERA_WAIT, 5.6)
		hud.show_subtitle("KAEL", "Before I light the watch-beacon... Sera's waiting down on the Viaduct Overlook steps.", dk)


func _play_sera_sunset_steps_scene() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	var sera: ValenTownNPC = _refs.get("npc_sera")
	var steps: Node3D = _refs.get("sera_steps_node")
	if nm == null or player == null or sera == null or steps == null: return

	_stop_all_voices()
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true; _cine_kind = "sera_steps"
	if _satchel_panel: _satchel_panel.visible = false
	if player.has_method("set_input_locked"): player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"): hud.set_letterbox(true)
	sera.set_prompt_enabled(false)
	if player.has_method("set_weapon_sheathed"): player.set_weapon_sheathed(true, false)

	_sync_physical_quest_props()
	var sera_pos := steps.to_global(Vector3(-0.62, 0.04, -0.02))
	var kael_pos := steps.to_global(Vector3( 0.58, 0.04, -0.02))
	# Pause player physics during seated pose so Jolt step collider never fights/jitters Kael's seated capsule!
	player.set_physics_process(false)
	sera.global_position = sera_pos
	sera.global_rotation = Vector3(0.0, steps.global_rotation.y + deg_to_rad(174.0), 0.0)
	player.global_position = kael_pos; player.velocity = Vector3.ZERO
	var pvis := player.get_node_or_null("Visuals") as Node3D
	if pvis: pvis.rotation.y = steps.global_rotation.y + deg_to_rad(-6.0)
	if player.get("weapon_root"): player.weapon_root.visible = false
	sera.play_pose("Sitting_Idle_Loop", 0.12, 0.88)
	if pvis and pvis.has_method("play_anim"): pvis.call("play_anim", "Sitting_Idle_Loop", 0.12, 0.88, true)

	var brought_gifts := bool(nm.act0_has_spyglass_lens or nm.act0_has_spiced_cider)

	# Shot 1: Wide scenic two-shot behind Kael & Sera seated solidly on the 3-tier stone steps overlooking gorge, caravel & Orun
	player.call("start_cinematic_shot", steps.to_global(Vector3(0.35, 1.80, 3.25)), steps.to_global(Vector3(-0.05, 1.72, 2.80)), steps.to_global(Vector3(-0.20, 1.55, -14.0)), 48.0, 0.25, true)
	sera.play_pose("Sitting_Talking_Loop", 0.16, 0.88)
	var s1 := 0.0
	if brought_gifts:
		s1 = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SUNSET_GIFTS, 9.1)
		hud.show_subtitle("SERA", "Look at that — Harl's brass lens and Maren's hot cider, both still intact. Maybe Orrik didn't rattle your skull as hard as I hoped.", s1)
	else:
		s1 = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SUNSET_SIT, 8.2)
		hud.show_subtitle("SERA", "You made it — before the ring dipped. Come on, sit — my legs are still aching from watching the viaduct since noon.", s1)
	await get_tree().create_timer(s1, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	# Shot 2: Golden-hour side profile on Sera
	player.call("start_cinematic_shot", steps.to_global(Vector3(2.85, 1.32, -0.45)), steps.to_global(Vector3(2.45, 1.28, -0.75)), sera_pos + Vector3(0, 0.95, 0), 42.0, 0.22, true)
	var s2: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SUNSET_SPIRES, 10.7)
	hud.show_subtitle("SERA", "Look up at those white spires, Kael. Every lamp down here burns cheap oil while the Upper Houses float on clean Marrow-cores and pretend the canyon doesn't exist.", s2)
	await get_tree().create_timer(s2, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	# Shot 3: Reverse profile on Kael
	player.call("start_cinematic_shot", steps.to_global(Vector3(-2.10, 1.38, -1.65)), steps.to_global(Vector3(-1.85, 1.34, -1.45)), kael_pos + Vector3(0, 0.95, 0), 42.0, 0.22, true)
	sera.play_pose("Sitting_Idle_Loop", 0.18, 0.88)
	if pvis and pvis.has_method("play_anim"): pvis.call("play_anim", "Sitting_Talking_Loop", 0.18, 0.90, true)
	var s3: float = nm.play_act0_vo_exclusive(Act0Shared.VO_KAEL_SUNSET_VOW, 14.8)
	hud.show_subtitle("KAEL", "It won't stay like this. Orrik gave me Vanguard today. Once The Ashen Reed's keel-core is topped off, I'm sailing past Orun's rings — to find what happened to my father, and bring back enough Aether-cores to light every terrace down here.", s3)
	await get_tree().create_timer(s3, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	# Shot 4: Close front-quarter two-shot in warm lantern light
	player.call("start_cinematic_shot", steps.to_global(Vector3(0.55, 1.28, -2.35)), steps.to_global(Vector3(0.15, 1.24, -1.98)), steps.to_global(Vector3(0.0, 0.95, 0.0)), 40.0, 0.20, true)
	if pvis and pvis.has_method("play_anim"): pvis.call("play_anim", "Sitting_Idle_Loop", 0.18, 0.88, true)
	sera.play_pose("Sitting_Talking_Loop", 0.18, 0.88)
	var s4: float = nm.play_act0_vo_exclusive(Act0Shared.VO_SERA_SUNSET_PROMISE, 13.0)
	hud.show_subtitle("SERA", "Then don't you dare weigh anchor without me, Kael Vane. One way or another, we're getting Valen out from under the Citadel's shadow. Now go light that watch-beacon before Orrik yells across the whole gorge. ...Same steps tomorrow?", s4)
	await get_tree().create_timer(s4, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	if pvis and pvis.has_method("play_anim"): pvis.call("play_anim", "Sitting_Talking_Loop", 0.16, 0.90, true)
	var s5: float = nm.play_act0_vo_exclusive(Act0Shared.VO_KAEL_SUNSET_TOMORROW, 2.2)
	hud.show_subtitle("KAEL", "Same steps tomorrow, Sera.", s5)
	await get_tree().create_timer(maxf(s5, 2.2), true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return
	_finish_sera_sunset_steps()


func _finish_sera_sunset_steps() -> void:
	_abort_cinematic()
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.act0_done_sera_sunset_steps = true
		nm.set_flag(&"flag_act0_sera_sunset_pact", true)
	var steps: Node3D = _refs.get("sera_steps_node")
	if player != null and steps != null:
		player.global_position = steps.to_global(Vector3(0.60, 0.06, -1.85))
		var pvis := player.get_node_or_null("Visuals") as Node3D
		if pvis and pvis.has_method("play_anim"): pvis.call("play_anim", "Idle_Loop", 0.15, 1.0, true)
	var sera: ValenTownNPC = _refs.get("npc_sera")
	if sera != null:
		sera.play_pose("Sitting_Idle_Loop", 0.16, 0.88)
		sera.set_prompt_enabled(true)
		sera.set_prompt_text("[E] Sit with Sera on the Overlook Stone Steps (Replay)")
	if hud and hud.has_method("show_banner"):
		hud.show_banner("PACT MADE — RETURN TO THE COURTYARD & LIGHT THE WATCH-BEACON", Color(0.95, 0.72, 0.36))
	_sync_physical_quest_props()
	_refresh_all_ui()


# =========================================================================
# PHASE 4 — REAL-TIME 3D IN-ENGINE ECLIPSE CUTSCENE -> PLANET 1
# =========================================================================
func _play_eclipse_live_cinematic() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	if player == null: return
	_stop_all_voices()
	_cine_token += 1
	var token := _cine_token
	_cine_playing = true; _cine_kind = "eclipse_live"
	if nm != null:
		nm.act0_phase = nm.Act0Phase.ECLIPSE_CINEMATIC
		nm.set_act0_music_eclipse_fade(true)
	if player.has_method("set_input_locked"): player.set_input_locked(true)
	if hud and hud.has_method("set_letterbox"): hud.set_letterbox(true)
	if hud and hud.has_method("set_trial_status"): hud.set_trial_status("", "", "", false)

	CombatVFX.play_sfx_2d(self, AUDIO_ECLIPSE_HORN, 2.0, 0.96, 1.02)
	var wl: OmniLight3D = _refs.get("watch_light")
	if wl: wl.light_energy = 7.5
	var wpos: Vector3 = _refs.get("watch_pos", Vector3(23.8, 4.2, 35.7))
	CombatVFX.spawn_blade_clash_burst(self, wpos + Vector3(0, 1.4, 0), true)

	# Darken sky dramatically into Eclipse twilight
	if sun_light and world_env and world_env.environment:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(sun_light, "light_color", Color(0.54, 0.40, 0.42), 1.8)
		tw.tween_property(sun_light, "light_energy", 0.55, 1.8)
		tw.tween_property(world_env.environment, "fog_light_color", Color(0.16, 0.14, 0.18), 1.8)

	var dread: Node3D = _refs.get("dreadnought")
	if dread:
		dread.visible = true
		dread.position = Vector3(44.0, 108.0, -135.0)
		var dtw := create_tween()
		dtw.tween_property(dread, "position", Vector3(22.0, 56.0, -78.0), 8.5).set_trans(Tween.TRANS_SINE)

	# Shot 1: Watch-Beacon ignition looking up at the descending Pale Tithe Dreadnought & Orun
	player.call("start_cinematic_shot", wpos + Vector3(-5.0, 2.5, 4.0), wpos + Vector3(-3.0, 3.2, 2.0), Vector3(18.0, 48.0, -90.0), 54.0, 0.25, true)
	var d_omen: float = nm.play_act0_vo_exclusive(VO_KAEL_ECLIPSE_OMEN, 6.2) if nm else 6.2
	hud.show_subtitle("KAEL", "Orun's rings—they're going dark! Those aren't Upper-House galleons... Pale Tithe Dreadnoughts!", d_omen)
	await get_tree().create_timer(minf(d_omen, 5.2), true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	# Shot 2: Orrik's Last Stand in the Octagonal Sparring Arena!
	if orrik:
		orrik.global_position = RING_CENTER + Vector3(0.0, 0.05, 0.0)
		orrik.visuals.rotation.y = 0.0
		orrik.visuals.play_anim("mixamo/Great_Sword_Slash", 0.08, 0.90, true)
	CombatVFX.spawn_ground_shockwave(self, RING_CENTER + Vector3(0, 0.08, -3.5), 5.5)
	CombatVFX.play_sfx_2d(self, SFX_ERUPT, -1.0, 0.88, 1.02)
	player.call("start_cinematic_shot", RING_CENTER + Vector3(-4.5, 2.4, 5.8), RING_CENTER + Vector3(-2.5, 2.0, 4.2), RING_CENTER + Vector3(0.0, 1.4, -1.0), 48.0, 0.25, true)
	var d_orrik: float = nm.play_act0_vo_exclusive(VO_ORRIK_ECLIPSE, 7.2) if nm else 7.2
	hud.show_subtitle("ORRIK", "Kael—get aboard The Ashen Reed NOW! Break anchor and make for Sable! I'll hold the terrace!", d_orrik)
	await get_tree().create_timer(minf(d_orrik, 5.4), true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	# Shot 3: The Ashen Reed snaps its mooring chains and launches into the darkened sky!
	_ship_launching = true
	var ship: Node3D = _refs.get("ashen_reed")
	player.call("start_cinematic_shot", wpos + Vector3(-4.0, 3.2, 4.8), wpos + Vector3(2.0, 4.8, 2.2), Vector3(38.0, 16.0, 26.0), 56.0, 0.25, true)
	CombatVFX.play_sfx_2d(self, SFX_AWAKENING, 1.5, 0.90, 0.98)
	if ship != null and is_instance_valid(ship):
		var stw := create_tween().set_parallel(true)
		stw.tween_property(ship, "position", Vector3(68.0, 34.0, -28.0), 5.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		stw.tween_property(ship, "rotation_degrees", Vector3(14.0, -36.0, -6.0), 5.4).set_trans(Tween.TRANS_SINE)
	var d_k: float = nm.play_act0_vo_exclusive(VO_KAEL_ECLIPSE_SHOUT, 2.6) if nm else 2.6
	hud.show_subtitle("KAEL", "Orrik! Sera! Hold on!", maxf(d_k, 3.2))
	await get_tree().create_timer(3.8, true, false, true).timeout
	if token != _cine_token or not is_inside_tree(): return

	if _fade_overlay != null:
		var ftw := create_tween()
		ftw.tween_property(_fade_overlay, "color:a", 1.0, 1.3)
		await ftw.finished
	if token != _cine_token or not is_inside_tree(): return
	_transition_to_planet_01()


func _transition_to_planet_01() -> void:
	_abort_cinematic()
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null:
		nm.stop_act0_ambient_music()
		nm.report_event(QuestObjectiveData.ObjectiveType.REACH_ZONE, &"zone_act0_landing_pad")
		nm.set_flag(&"flag_hub_arrived", true)
		nm.set_flag(&"flag_vanguard_unlocked", true)
	if ResourceLoader.exists(PLANET_01_SCENE):
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		get_tree().change_scene_to_file(PLANET_01_SCENE)


# =========================================================================
# HUD, SATCHEL UI, 3D OBJECTIVE WAYPOINTS, LORE OVERLAY & OPENING CARD
# =========================================================================
func _refresh_all_ui() -> void:
	var nm := get_node_or_null("/root/NarrativeManager")
	Act0Shared.refresh_hud_quest_tracker(hud, nm)
	Act0Shared.refresh_sidequest_tracker(hud, nm)
	_refresh_satchel_ui(nm)
	_update_3d_waypoints(nm)


func _refresh_satchel_ui(nm: Node) -> void:
	if _satchel_panel == null or _satchel_label == null or nm == null:
		return
	var items: Array[String] = []
	if nm.act0_has_oil_flasks:
		items.append("• Iron Ward Lamp Oil Flasks  (Deliver to Old Harl)")
	if nm.act0_has_spyglass_lens:
		items.append("• Polished Brass Spyglass Lens  (For Sera at Dusk)")
	if nm.act0_has_spiced_cider:
		items.append("• Warm Spiced Cider ×2  (For Sera at Dusk)")
	if nm.act0_braziers_lit > 0 and nm.act0_braziers_lit < 3:
		items.append("• Quarter Oil Braziers Lit: %d / 3" % nm.act0_braziers_lit)
	if items.is_empty():
		_satchel_panel.visible = false
	else:
		_satchel_label.text = "SATCHEL\n" + "\n".join(items)
		_satchel_panel.visible = not _cine_playing


func _update_3d_waypoints(nm: Node) -> void:
	if hud == null or nm == null or not hud.has_method("set_objective_waypoints"):
		return
	var wps: Array = []
	var gold := Color(0.96, 0.84, 0.48)
	var teal := Color(0.72, 0.88, 0.94)
	var orange := Color(1.0, 0.65, 0.30)
	var harl: ValenTownNPC = _refs.get("npc_harl")
	var maren: ValenTownNPC = _refs.get("npc_maren")
	var sera: ValenTownNPC = _refs.get("npc_sera")
	var ph: int = int(nm.act0_phase)

	if ph == int(nm.Act0Phase.MORNING_DUTIES):
		if not nm.act0_done_harl_oil:
			if not nm.act0_has_oil_flasks:
				wps.append({"label": "TAKE OIL FLASKS (SKY-PIER)", "pos": (_refs["oil_pickup_pos"] as Vector3) + Vector3(0, 1.9, 0), "color": gold})
			elif harl != null:
				wps.append({"label": "OLD HARL (DELIVER OIL)", "pos": harl.global_position + Vector3(0, 2.3, 0), "color": gold})
		if not nm.act0_done_chime:
			wps.append({"label": "MEMORIAL CHIME", "pos": ValenSeamlessWorldBuilder.CHIME_POS + Vector3(0, 2.8, 0), "color": gold})
		if not nm.act0_done_sera_morning and sera != null:
			wps.append({"label": "SERA (VIADUCT OVERLOOK)", "pos": sera.global_position + Vector3(0, 2.3, 0), "color": gold})
		if nm.act0_sera_sidequest_active and not nm.act0_has_spyglass_lens and harl != null:
			wps.append({"label": "HARL (SPYGLASS LENS)", "pos": harl.global_position + Vector3(0, 2.3, 0), "color": teal})
		if nm.act0_sera_sidequest_active and not nm.act0_has_spiced_cider and maren != null:
			wps.append({"label": "MAREN (SPICED CIDER)", "pos": maren.global_position + Vector3(0, 2.3, 0), "color": teal})
	elif ph == int(nm.Act0Phase.READY_FOR_TRIALS):
		if orrik != null:
			wps.append({"label": "ORRIK (COMBAT TRIALS)", "pos": orrik.global_position + Vector3(0, 2.3, 0), "color": gold})
	elif ph == int(nm.Act0Phase.GOLDEN_DUSK):
		if not nm.act0_done_sera_sunset_steps and sera != null:
			wps.append({"label": "SERA (SUNSET STEPS)", "pos": sera.global_position + Vector3(0, 2.1, 0), "color": gold})
		wps.append({"label": "WATCH-BEACON", "pos": (_refs["watch_pos"] as Vector3) + Vector3(0, 2.4, 0), "color": orange})
	hud.call("set_objective_waypoints", wps)


func _build_overlays_and_satchel_ui() -> void:
	var ui_layer := CanvasLayer.new()
	ui_layer.name = "ValenSeamlessHUDExtras"
	ui_layer.layer = 60
	add_child(ui_layer)

	# District Arrival Title Banner (top-center subtle fade)
	_district_label = Label.new()
	_district_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_district_label.offset_top = 86.0
	_district_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_district_label.add_theme_font_size_override("font_size", 22)
	_district_label.add_theme_constant_override("outline_size", 6)
	_district_label.add_theme_color_override("font_color", Color(0.96, 0.90, 0.76))
	_district_label.add_theme_color_override("font_outline_color", Color(0.06, 0.05, 0.04, 0.92))
	_district_label.modulate.a = 0.0
	ui_layer.add_child(_district_label)

	# Compact Physical Satchel Indicator (bottom-right)
	_satchel_panel = PanelContainer.new()
	_satchel_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_satchel_panel.offset_left = -355.0
	_satchel_panel.offset_right = -20.0
	_satchel_panel.offset_top = -148.0
	_satchel_panel.offset_bottom = -52.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.055, 0.07, 0.80)
	sb.border_color = Color(0.74, 0.62, 0.36, 0.70)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 12; sb.content_margin_right = 12; sb.content_margin_top = 8; sb.content_margin_bottom = 8
	_satchel_panel.add_theme_stylebox_override("panel", sb)
	_satchel_panel.visible = false
	ui_layer.add_child(_satchel_panel)

	_satchel_label = Label.new()
	_satchel_label.add_theme_font_size_override("font_size", 13)
	_satchel_label.add_theme_color_override("font_color", Color(0.94, 0.86, 0.66))
	_satchel_panel.add_child(_satchel_label)

	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 90
	add_child(fade_layer)
	_fade_overlay = ColorRect.new()
	_fade_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	fade_layer.add_child(_fade_overlay)


func _open_custom_lore_panel(kicker: String, title_txt: String, body_txt: String, story_flag: StringName = &"") -> void:
	_close_lore_panel()
	_lore_panel_active = true
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm != null and story_flag != &"":
		nm.set_flag(story_flag, true)
		if not (String(story_flag) in nm.act0_lore_read_ids):
			nm.act0_lore_read_ids.append(String(story_flag))
	CombatVFX.play_sfx_2d(self, Act0Shared.SFX_CHIME_RING, -7.5, 0.72, 0.78)
	if player and player.has_method("set_input_locked"):
		player.set_input_locked(true)

	_lore_panel_layer = CanvasLayer.new()
	_lore_panel_layer.layer = 85
	add_child(_lore_panel_layer)
	var dim := ColorRect.new(); dim.set_anchors_preset(Control.PRESET_FULL_RECT); dim.color = Color(0.02, 0.02, 0.03, 0.62)
	_lore_panel_layer.add_child(dim)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -390; panel.offset_right = 390; panel.offset_top = -185; panel.offset_bottom = 185
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.055, 0.048, 0.94); sb.border_color = Color(0.76, 0.64, 0.38, 0.90)
	sb.set_border_width_all(2); sb.set_corner_radius_all(3)
	sb.content_margin_left = 32; sb.content_margin_right = 32; sb.content_margin_top = 24; sb.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", sb)
	_lore_panel_layer.add_child(panel)

	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 10); panel.add_child(vb)
	var k := Label.new(); k.text = kicker; k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_theme_font_size_override("font_size", 12); k.add_theme_color_override("font_color", Color(0.84, 0.72, 0.44)); vb.add_child(k)
	var t := Label.new(); t.text = title_txt; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 21); t.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84)); vb.add_child(t)
	var rule := ColorRect.new(); rule.custom_minimum_size = Vector2(0, 1); rule.color = Color(0.76, 0.64, 0.38, 0.50); vb.add_child(rule)
	var b := Label.new(); b.text = body_txt; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 15); b.add_theme_color_override("font_color", Color(0.90, 0.86, 0.78)); vb.add_child(b)
	var foot := Label.new(); foot.text = "[E / Space / Esc] Close Inscription"; foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_font_size_override("font_size", 12); foot.add_theme_color_override("font_color", Color(0.72, 0.68, 0.58)); vb.add_child(foot)


func _close_lore_panel() -> void:
	_lore_panel_active = false
	if _lore_panel_layer != null and is_instance_valid(_lore_panel_layer):
		_lore_panel_layer.queue_free()
		_lore_panel_layer = null
	if player and not _cine_playing and player.has_method("set_input_locked"):
		player.set_input_locked(false)


func _show_opening_context_card() -> void:
	_context_card_active = true
	_context_card_layer = CanvasLayer.new(); _context_card_layer.layer = 82; add_child(_context_card_layer)
	var root_c := Control.new(); root_c.set_anchors_preset(Control.PRESET_FULL_RECT); root_c.mouse_filter = Control.MOUSE_FILTER_IGNORE; root_c.modulate.a = 0.0
	_context_card_layer.add_child(root_c); _context_card_root = root_c
	var dim := ColorRect.new(); dim.set_anchors_preset(Control.PRESET_FULL_RECT); dim.mouse_filter = Control.MOUSE_FILTER_IGNORE; dim.color = Color(0.03, 0.03, 0.04, 0.56)
	root_c.add_child(dim)
	var panel := PanelContainer.new(); panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -410; panel.offset_right = 410; panel.offset_top = -155; panel.offset_bottom = 155
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.055, 0.05, 0.90); sb.border_color = Color(0.76, 0.64, 0.40, 0.85)
	sb.set_border_width_all(2); sb.set_corner_radius_all(3)
	sb.content_margin_left = 34; sb.content_margin_right = 34; sb.content_margin_top = 24; sb.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", sb); root_c.add_child(panel)
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 10); panel.add_child(vb)
	var kl := Label.new(); kl.text = "PROLOGUE  ·  THREE CENTURIES AFTER ALDRIC'S FIRST KEEL"; kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kl.add_theme_font_size_override("font_size", 12); kl.add_theme_color_override("font_color", Color(0.84, 0.72, 0.44)); vb.add_child(kl)
	var tl := Label.new(); tl.text = "VALEN — CANYON MOON OF RINGED ORUN"; tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 24); tl.add_theme_color_override("font_color", Color(0.96, 0.92, 0.84)); vb.add_child(tl)
	var rl := ColorRect.new(); rl.custom_minimum_size = Vector2(0, 1); rl.color = Color(0.76, 0.64, 0.40, 0.48); vb.add_child(rl)
	var bl := Label.new()
	bl.text = "High on the white plateau, the Upper Houses hoard refined First Marrow Aether-Cores to sail the void in luxury.\n\nDown in the sandstone canyon, the Poor Quarter survives on wooden windmills and lamp oil—guarded only by the Iron Ward.\n\nYou are Kael Vane, orphan of a Ward captain lost beyond Orun's rings, raised by Mentor Orrik beneath the Citadel's shadow."
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.add_theme_font_size_override("font_size", 15); bl.add_theme_color_override("font_color", Color(0.90, 0.87, 0.80)); vb.add_child(bl)
	var hl := Label.new(); hl.text = "[Space] Continue"; hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hl.add_theme_font_size_override("font_size", 12); hl.add_theme_color_override("font_color", Color(0.72, 0.68, 0.58, 0.85)); vb.add_child(hl)
	create_tween().tween_property(root_c, "modulate:a", 1.0, 0.65)
	_arm_context_card_autodismiss()


func _arm_context_card_autodismiss() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(9.5, true, false, true).timeout
	if is_inside_tree() and _context_card_active:
		_dismiss_opening_context_card()


func _dismiss_opening_context_card() -> void:
	if not _context_card_active: return
	_context_card_active = false
	if _context_card_root and is_instance_valid(_context_card_root):
		var tw := create_tween()
		tw.tween_property(_context_card_root, "modulate:a", 0.0, 0.65)
		tw.tween_callback(func() -> void:
			if _context_card_layer and is_instance_valid(_context_card_layer):
				_context_card_layer.queue_free(); _context_card_layer = null; _context_card_root = null
		)
	get_tree().create_timer(0.55).timeout.connect(func() -> void:
		var nm := get_node_or_null("/root/NarrativeManager")
		if is_inside_tree() and nm != null and int(nm.act0_phase) == int(nm.Act0Phase.MORNING_DUTIES) and not _dialogue_busy and not _cine_playing:
			var dur: float = nm.play_act0_vo_exclusive(VO_ORRIK_PROLOGUE_01, 13.5)
			hud.show_subtitle("ORRIK", "Before we spar, grab those oil flasks by the Sky-Pier and run them down to Old Harl in the Poor Quarter, check the memorial chime, and tell Sera to stop sulking by the viaduct. A ward-blade knows who he's guarding.", dur)
	)


func _build_sparring_ring_barrier() -> void:
	_ring_barrier = StaticBody3D.new()
	_ring_barrier.name = "SparringRingBarrier"
	_ring_barrier.collision_layer = 1; _ring_barrier.collision_mask = 0
	add_child(_ring_barrier)
	var seg_count := 20
	var seg_width := (TAU * RING_RADIUS / float(seg_count)) + 0.35
	for i in range(seg_count):
		var ang := float(i) * TAU / float(seg_count)
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new(); box.size = Vector3(seg_width, 5.0, 0.45)
		col.shape = box
		col.position = RING_CENTER + Vector3(cos(ang) * (RING_RADIUS + 0.18), 2.5, sin(ang) * (RING_RADIUS + 0.18))
		col.rotation.y = -ang + PI * 0.5
		col.disabled = true
		_ring_barrier.add_child(col)
		_ring_colliders.append(col)


func _set_ring_barrier_enabled(enabled: bool) -> void:
	for col in _ring_colliders:
		if is_instance_valid(col): col.set_deferred("disabled", not enabled)


# =========================================================================
# CLI VISUAL VERIFICATION CAMERAS (Audit EVERY seam & zone!)
# =========================================================================
func _setup_verification_camera(cam_id: String) -> void:
	_test_cam = Camera3D.new()
	_test_cam.name = "SeamlessVerifyCam"
	_test_cam.fov = 66.0
	_test_cam.far = 2800.0
	add_child(_test_cam)

	var dz := ValenSeamlessWorldBuilder.D2_Z_OFFSET
	match cam_id:
		"courtyard":
			# Starting Courtyard view: Kael, Octagonal Arena, Orrik, open North Arch -> D1, The Ashen Reed on East Sky-Pier!
			_test_cam.global_position = Vector3(-6.2, 8.2, 48.8)
			_test_cam.look_at(Vector3(4.5, 5.5, 29.0), Vector3.UP)
		"arch_d1":
			# Walking seamlessly out of Courtyard North Archway onto top of D1 Grand Steps!
			_test_cam.global_position = Vector3(0.0, 6.4, 24.5)
			_test_cam.look_at(Vector3(0.0, 3.8, -18.5), Vector3.UP)
		"d1_to_d2":
			# Running straight through D1 North Bridge Arch directly onto D2 South Plaza & Viaduct!
			_test_cam.global_position = Vector3(0.0, 2.8, -42.5)
			_test_cam.look_at(Vector3(0.0, 2.2, dz - 20.0), Vector3.UP)
		"d2_sera":
			# Handcrafted open 3-Tier Overlook Stone Steps for Sera (3/4 plaza-side view showing all 3 steps, shawl, Sera, Spyglass & Cider gifts, and gorge!)
			var steps: Node3D = _refs.get("sera_steps_node")
			if steps != null:
				_test_cam.global_position = steps.to_global(Vector3(3.25, 1.95, -1.65))
				_test_cam.look_at(steps.to_global(Vector3(-0.35, 0.72, 0.25)), Vector3.UP)
		"d2_bridge":
			# Glitch-free Viaduct Bridge looking toward Barbican Gatehouse & grounded upright Toll Wardens!
			_test_cam.global_position = Vector3(-1.4, 2.5, dz + 6.5)
			_test_cam.look_at(Vector3(0.0, 2.2, dz - 24.0), Vector3.UP)
		_:
			return
	_test_cam.current = true
