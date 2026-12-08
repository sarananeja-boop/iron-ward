extends CanvasLayer

## Act 0 — "The Eclipse" 52-Second Skippable 2.5D Motion-Panel Cutscene
## Implements data/cutscenes/ACT0_ECLIPSE_CUTSCENE_SPEC.md with graceful fallbacks
## for eclipse_01_dusk_beacon.png and the incoming voiceover WAVs.

const PANEL_PATHS := [
	"res://assets/cutscenes/eclipse/eclipse_01_dusk_beacon.png",
	"res://assets/cutscenes/eclipse/eclipse_02_dreadnought_eclipse.png",
	"res://assets/cutscenes/eclipse/eclipse_03_drop_spikes.png",
	"res://assets/cutscenes/eclipse/eclipse_04_orrik_last_stand.png",
	"res://assets/cutscenes/eclipse/eclipse_05_awakening_void.png",
]
const PANEL_01_FALLBACK := "res://concept_art/03_act0_homeworld_offworld.png"

const AUDIO_SCORE := "res://assets/audio/music/cutscene_eclipse_score.wav"
const AUDIO_NARRATION_CANDIDATES := [
	"res://assets/audio/cutscenes/cutscene_eclipse_narration_kael_v2.wav",
	"res://assets/audio/dialogue/cutscene_eclipse_narration_kael_v2.wav",
	"res://assets/audio/cutscenes/cutscene_eclipse_narration.wav",
]
const AUDIO_ORRIK_CANDIDATES := [
	"res://assets/audio/dialogue/mentor_orrik_eclipse.wav",
	"res://assets/audio/cutscenes/mentor_orrik_eclipse.wav",
	"res://assets/audio/dialogue/mentor_orrik_eclipse_placeholder.wav",
]
const AUDIO_KAEL_BEAT_PLACEHOLDERS := {
	0: "res://assets/audio/cutscenes/eclipse_kael_01_placeholder.wav",
	1: "res://assets/audio/cutscenes/eclipse_kael_02_placeholder.wav",
	2: "res://assets/audio/cutscenes/eclipse_kael_03_placeholder.wav",
	4: "res://assets/audio/cutscenes/eclipse_kael_05_placeholder.wav",
}
const SFX_IMPACT := "res://assets/audio/weapons/heavy_cleaver_impact_01.wav"
const SFX_DEFLECT := "res://assets/audio/weapons/light_steel_deflect_01.wav"
const SFX_AWAKENING := "res://assets/audio/awakening_surge.wav"

const NEXT_SCENE := "res://scenes/planets/planet_01/arena_greybox.tscn"
const TOTAL_DURATION := 52.0

var _panel_a: TextureRect
var _panel_b: TextureRect
var _tint_rect: ColorRect
var _fade_rect: ColorRect
var _subtitle_label: Label
var _skip_label: Label
var _skip_bar: ProgressBar
var _embers: GPUParticles2D

var _score_player: AudioStreamPlayer
var _vo_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer

var _elapsed: float = 0.0
var _current_beat: int = -1
var _skip_hold: float = 0.0
var _finished: bool = false
var _shake_timer: float = 0.0
var _shake_mag: float = 0.0
var _narration_fired: bool = false
var _using_master_narration: bool = false
var _deflect_fired: bool = false
var _textures: Array[Texture2D] = []


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	for p: String in AUDIO_NARRATION_CANDIDATES:
		if ResourceLoader.exists(p):
			_using_master_narration = true
			break
	_load_panel_textures()
	_build_ui()
	_start_score()
	_enter_beat(0)


func _load_panel_textures() -> void:
	_textures.clear()
	for i in range(PANEL_PATHS.size()):
		var p: String = PANEL_PATHS[i]
		if ResourceLoader.exists(p):
			_textures.append(load(p) as Texture2D)
		elif i == 0 and ResourceLoader.exists(PANEL_01_FALLBACK):
			_textures.append(load(PANEL_01_FALLBACK) as Texture2D)
		else:
			_textures.append(null)


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.02, 0.03, 1.0)
	root.add_child(bg)

	_panel_a = _make_panel_rect()
	root.add_child(_panel_a)

	_panel_b = _make_panel_rect()
	_panel_b.modulate.a = 0.0
	root.add_child(_panel_b)

	# Atmospheric tint overlay (warm dusk -> cold ash-blue Eclipse)
	_tint_rect = ColorRect.new()
	_tint_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tint_rect.color = Color(0.28, 0.14, 0.06, 0.18)
	root.add_child(_tint_rect)

	# Subtle 2D drifting embers / ash overlay
	_embers = GPUParticles2D.new()
	_embers.position = Vector2(640, 560)
	_embers.amount = 36
	_embers.lifetime = 3.8
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(680, 360, 1)
	pm.direction = Vector3(0.4, -1.0, 0.0)
	pm.spread = 28.0
	pm.initial_velocity_min = 24.0
	pm.initial_velocity_max = 68.0
	pm.gravity = Vector3(0, -12, 0)
	pm.scale_min = 2.0
	pm.scale_max = 5.0
	pm.color = Color(1.0, 0.56, 0.18, 0.55)
	_embers.process_material = pm
	root.add_child(_embers)

	# Centered Subtitle Strip (zero clutter)
	var sub_bg := PanelContainer.new()
	sub_bg.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	sub_bg.offset_left = -430
	sub_bg.offset_right = 430
	sub_bg.offset_top = -104
	sub_bg.offset_bottom = -38
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.025, 0.04, 0.72)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sub_bg.add_theme_stylebox_override("panel", sb)
	root.add_child(sub_bg)

	_subtitle_label = Label.new()
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.add_theme_font_size_override("font_size", 18)
	_subtitle_label.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
	sub_bg.add_child(_subtitle_label)

	# Bottom-Right Skip Prompt (appears after 2 seconds)
	var skip_box := VBoxContainer.new()
	skip_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	skip_box.offset_left = -220
	skip_box.offset_right = -20
	skip_box.offset_top = -54
	skip_box.offset_bottom = -16
	root.add_child(skip_box)

	_skip_label = Label.new()
	_skip_label.text = "[Hold Space / Esc to Skip]"
	_skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_label.add_theme_font_size_override("font_size", 12)
	_skip_label.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, 0.0))
	skip_box.add_child(_skip_label)

	_skip_bar = ProgressBar.new()
	_skip_bar.custom_minimum_size = Vector2(180, 4)
	_skip_bar.max_value = 0.85
	_skip_bar.value = 0.0
	_skip_bar.show_percentage = false
	_skip_bar.visible = false
	skip_box.add_child(_skip_bar)

	# Full-screen fade-to-black curtain
	_fade_rect = ColorRect.new()
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	root.add_child(_fade_rect)
	var ftw := create_tween()
	ftw.tween_property(_fade_rect, "color:a", 0.0, 1.2)

	_score_player = AudioStreamPlayer.new()
	add_child(_score_player)
	_vo_player = AudioStreamPlayer.new()
	add_child(_vo_player)
	_sfx_player = AudioStreamPlayer.new()
	add_child(_sfx_player)


func _make_panel_rect() -> TextureRect:
	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.pivot_offset = Vector2(576, 324)
	return tr


func _start_score() -> void:
	if ResourceLoader.exists(AUDIO_SCORE):
		_score_player.stream = load(AUDIO_SCORE) as AudioStream
		_score_player.volume_db = -30.0
		_score_player.play()
		var tw := create_tween()
		tw.tween_property(_score_player, "volume_db", -14.5, 1.5)


func _play_first_existing_vo(candidates: Array, vol_db: float = 5.0) -> void:
	for p: String in candidates:
		if ResourceLoader.exists(p):
			_vo_player.stream = load(p) as AudioStream
			_vo_player.volume_db = vol_db
			_vo_player.play()
			return


func _play_sfx(path: String, vol_db: float = 0.0, pitch: float = 1.0) -> void:
	if ResourceLoader.exists(path):
		_sfx_player.stream = load(path) as AudioStream
		_sfx_player.volume_db = vol_db
		_sfx_player.pitch_scale = pitch
		_sfx_player.play()


func _process(delta: float) -> void:
	if _finished:
		return

	_elapsed += delta

	# Show skip prompt softly after 2s
	if _elapsed >= 2.0:
		_skip_label.add_theme_color_override("font_color", Color(0.76, 0.78, 0.82, clampf((_elapsed - 2.0) * 0.8, 0.0, 0.82)))

	# Hold Space or Esc to Skip cleanly
	var holding_skip := Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_ESCAPE)
	if holding_skip:
		_skip_hold += delta
		_skip_bar.visible = true
		_skip_bar.value = _skip_hold
		if _skip_hold >= 0.85:
			_finish_cutscene()
			return
	else:
		_skip_hold = maxf(0.0, _skip_hold - delta * 2.5)
		_skip_bar.value = _skip_hold
		_skip_bar.visible = _skip_hold > 0.02

	# Timed VO / SFX cues + automatic score ducking whenever dialogue speaks!
	if _score_player and _score_player.playing and _elapsed > 1.5:
		var target_score_db := -20.5 if (_vo_player and _vo_player.playing) else -13.5
		_score_player.volume_db = lerpf(_score_player.volume_db, target_score_db, 4.5 * delta)

	if not _narration_fired and _elapsed >= 1.5:
		_narration_fired = true
		if _using_master_narration:
			_play_first_existing_vo(AUDIO_NARRATION_CANDIDATES, 5.0)
		elif AUDIO_KAEL_BEAT_PLACEHOLDERS.has(0):
			_play_first_existing_vo([AUDIO_KAEL_BEAT_PLACEHOLDERS[0]], 5.0)
	if not _deflect_fired and _elapsed >= 41.5:
		_deflect_fired = true
		_play_sfx(SFX_DEFLECT, 2.0, 1.0)
		var btw := create_tween()
		btw.tween_property(_fade_rect, "color:a", 1.0, 0.35)

	# Update active panel beat
	var beat := 0
	if _elapsed >= 42.0:
		beat = 4
	elif _elapsed >= 31.0:
		beat = 3
	elif _elapsed >= 21.0:
		beat = 2
	elif _elapsed >= 10.0:
		beat = 1

	if beat != _current_beat:
		_enter_beat(beat)

	_animate_active_panel(delta)

	if _elapsed >= TOTAL_DURATION:
		_finish_cutscene()


func _enter_beat(beat: int) -> void:
	_current_beat = beat
	var tex: Texture2D = _textures[beat] if beat < _textures.size() else null

	match beat:
		0:
			_panel_a.texture = tex
			_panel_a.scale = Vector2(1.0, 1.0)
			_panel_a.position = Vector2.ZERO
			_tint_rect.color = Color(0.28, 0.14, 0.06, 0.22)
			_subtitle_label.text = "\"For twenty years we thought the sky above Valen belonged to the Upper Houses.\""
		1:
			_crossfade_to(tex, 1.0, Vector2(1.04, 1.04), Vector2(0, 25))
			var tw := create_tween()
			tw.tween_property(_tint_rect, "color", Color(0.06, 0.10, 0.18, 0.30), 2.5)
			_subtitle_label.text = "\"We were wrong. When the Pale Tithe blotted out the ring, they didn't come to conquer...\""
			if not _using_master_narration and AUDIO_KAEL_BEAT_PLACEHOLDERS.has(1):
				_play_first_existing_vo([AUDIO_KAEL_BEAT_PLACEHOLDERS[1]], 5.0)
		2:
			# Hard cut on drop-spike impact + screen shake + heavy low-pitched boom!
			_panel_a.texture = tex
			_panel_b.modulate.a = 0.0
			_panel_a.scale = Vector2(1.16, 1.16)
			_panel_a.position = Vector2.ZERO
			_shake_timer = 0.40
			_shake_mag = 14.0
			_embers.amount = 72
			_play_sfx(SFX_IMPACT, 2.0, 0.70)
			_subtitle_label.text = "\"...they came to harvest what slept in my blood.\""
			if not _using_master_narration and AUDIO_KAEL_BEAT_PLACEHOLDERS.has(2):
				get_tree().create_timer(0.65).timeout.connect(func() -> void:
					if is_inside_tree() and _current_beat == 2:
						_play_first_existing_vo([AUDIO_KAEL_BEAT_PLACEHOLDERS[2]], 5.0)
				)
		3:
			_crossfade_to(tex, 0.6, Vector2(1.02, 1.02), Vector2.ZERO)
			_shake_timer = 8.0
			_shake_mag = 2.2
			_play_first_existing_vo(AUDIO_ORRIK_CANDIDATES, 5.5)
			_subtitle_label.text = "ORRIK: \"They didn't come for the spires, Kael—they came for your blood! Get to the Ashen Reed!\""
		4:
			_panel_a.texture = tex
			_panel_b.modulate.a = 0.0
			_panel_a.scale = Vector2(1.00, 1.00)
			_panel_a.position = Vector2.ZERO
			_shake_timer = 0.0
			_tint_rect.color = Color(0.04, 0.10, 0.16, 0.18)
			var ftw := create_tween()
			ftw.tween_property(_fade_rect, "color:a", 0.0, 0.8)
			_play_sfx(SFX_AWAKENING, -9.0, 0.92)
			_subtitle_label.text = "\"All that stayed with me was his blade... and the dark beyond the Fracture.\""
			if not _using_master_narration and AUDIO_KAEL_BEAT_PLACEHOLDERS.has(4):
				get_tree().create_timer(1.0).timeout.connect(func() -> void:
					if is_inside_tree() and _current_beat == 4:
						_play_first_existing_vo([AUDIO_KAEL_BEAT_PLACEHOLDERS[4]], 5.0)
				)
			get_tree().create_timer(8.2).timeout.connect(func() -> void:
				if is_inside_tree() and not _finished:
					var end_tw := create_tween()
					end_tw.tween_property(_fade_rect, "color:a", 1.0, 1.5)
			)


func _crossfade_to(tex: Texture2D, dur: float, start_scale: Vector2, start_pos: Vector2) -> void:
	_panel_b.texture = _panel_a.texture
	_panel_b.scale = _panel_a.scale
	_panel_b.position = _panel_a.position
	_panel_b.modulate.a = 1.0
	_panel_a.texture = tex
	_panel_a.scale = start_scale
	_panel_a.position = start_pos
	var tw := create_tween()
	tw.tween_property(_panel_b, "modulate:a", 0.0, dur)


func _animate_active_panel(delta: float) -> void:
	var vp := get_viewport().get_visible_rect().size
	_panel_a.pivot_offset = vp * 0.5
	match _current_beat:
		0:
			var t := clampf(_elapsed / 10.0, 0.0, 1.0)
			_panel_a.scale = Vector2.ONE * lerpf(1.00, 1.08, t)
			_panel_a.position = Vector2(lerpf(0.0, -28.0, t), 0.0)
		1:
			var t := clampf((_elapsed - 10.0) / 11.0, 0.0, 1.0)
			_panel_a.scale = Vector2.ONE * lerpf(1.04, 1.12, t)
			_panel_a.position = Vector2(0.0, lerpf(25.0, -25.0, t))
		2:
			var t := clampf((_elapsed - 21.0) / 10.0, 0.0, 1.0)
			_panel_a.scale = Vector2.ONE * lerpf(1.16, 1.05, t)
			_panel_a.position = Vector2.ZERO
		3:
			var t := clampf((_elapsed - 31.0) / 11.0, 0.0, 1.0)
			_panel_a.scale = Vector2.ONE * lerpf(1.02, 1.14, t)
			_panel_a.position = Vector2.ZERO
		4:
			var t := clampf((_elapsed - 42.0) / 10.0, 0.0, 1.0)
			_panel_a.scale = Vector2.ONE * lerpf(1.00, 1.07, t)
			_panel_a.position = Vector2.ZERO

	if _shake_timer > 0.0:
		_shake_timer -= delta
		_panel_a.position += Vector2(randf_range(-_shake_mag, _shake_mag), randf_range(-_shake_mag, _shake_mag))


func _finish_cutscene() -> void:
	if _finished:
		return
	_finished = true
	var nm := get_node_or_null("/root/NarrativeManager")
	if nm:
		nm.set_flag(&"flag_hub_arrived", true)
		nm.set_flag(&"flag_vanguard_unlocked", true)
	get_tree().change_scene_to_file(NEXT_SCENE)
