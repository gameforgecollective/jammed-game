class_name JamMain
extends Control
## JAMMED! — main controller. Builds every screen in code so the whole game
## remains a tiny, editable Godot project with no external art dependencies.

const TUTORIAL_STEPS := [
	{
		"title": "THE DEADLINE",
		"body": "The clock starts the moment you lock a pitch. It does not stop for menus, snacks, or existential dread. Big number = time left.",
	},
	{
		"title": "BUILD FEATURES",
		"body": "Pick a feature card with Q, W or E (or click it). Features take time and energy, and every build can introduce a bug.",
	},
	{
		"title": "TRIAGE BUGS",
		"body": "Drag a bug card onto the matching tool at the bottom. Or select a bug and press 1–5. Wrong tools make bugs worse.",
	},
	{
		"title": "TAKE CARE OF MIKA",
		"body": "Energy and morale feed your score and your build quality. Rest, encourage Mika, celebrate milestones, or risk crunch mode.",
	},
	{
		"title": "SHIP IT",
		"body": "When the required features are in, hit SPACE (or the SHIP button). Early submissions earn a bonus. A missed deadline scores almost nothing.",
	},
]

var prefs := JamPrefs.new()
var style: JamStyle
var run: JamRun
var bg: StudioBackground
var world: Control
var screen_host: Control
var fx: JamFX
var overlay_host: Control
var toast_box: VBoxContainer
var fade: ColorRect
var active_overlay: Control
var overlay_kind := ""
var overlay_panel: PanelContainer

var current_screen := "title"
var current_jam := 0
var selected_pitch := -1
var campaign_mode := true

var compact := false
var phone := false
var _layout_signature := ""

var _paused := false
var _transitioning := false
var _hud_dirty := true
var _hud_timer := 0.0
var _rival_timer := 0.0
var _last_second := -1
var _shake_strength := 0.0
var _speech_timer := 0.0
var _base_mood := "focused"
var _results_shown_for := -1

# Game screen references.
var game_root: Control
var clock_label: Label
var clock_sub: Label
var phase_label: Label
var phase_bar: Control
var jam_label: Label
var projected_label: Label
var rank_label: Label
var mika: MikaAvatar
var mood_label: Label
var speech_label: Label
var meter_energy: PanelContainer
var meter_morale: PanelContainer
var meter_hype: PanelContainer
var meter_engagement: PanelContainer
var meter_stability: PanelContainer
var coffee_button: Button
var crunch_button: Button
var feature_box: BoxContainer
var feature_cards: Dictionary = {}
var action_buttons: Dictionary = {}
var bug_grid: GridContainer
var bug_empty_label: Label
var bug_cards: Dictionary = {}
var bug_count_label: Label
var bug_hint_label: Label
var rival_rows: Dictionary = {}
var rival_feed_label: Label
var devlog_label: Label
var required_label: Label
var ship_button: Button
var tutorial_active := false
var tutorial_step := 0
var tutorial_layer: Control
var selected_bug_id := ""
var tool_buttons: Dictionary = {}
var _hand_signature := ""
var _bug_signature := ""


func _ready() -> void:
	_ensure_input_actions()
	prefs.load_prefs()
	style = JamStyle.create()
	style.reduced_motion = prefs.reduced_motion
	style.high_contrast = prefs.high_contrast
	style.colorblind = prefs.colorblind
	style.screen_shake = prefs.screen_shake
	_update_layout_flags(true)
	theme = style.make_theme()
	_build_root()
	_apply_audio_settings()
	_show_title()
	set_process(true)


func _build_root() -> void:
	bg = StudioBackground.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	world = Control.new()
	world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(world)
	screen_host = Control.new()
	screen_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_host.mouse_filter = Control.MOUSE_FILTER_PASS
	world.add_child(screen_host)
	fx = JamFX.new()
	fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx.reduced = prefs.reduced_motion
	add_child(fx)
	overlay_host = Control.new()
	overlay_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_host.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(overlay_host)
	toast_box = VBoxContainer.new()
	toast_box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	toast_box.position = Vector2(16, -96)
	toast_box.custom_minimum_size = Vector2(400, 0)
	toast_box.alignment = BoxContainer.ALIGNMENT_END
	toast_box.add_theme_constant_override("separation", 5)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_box)
	fade = ColorRect.new()
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color = Color("#06040f")
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fade)


func _process(delta: float) -> void:
	_update_layout_if_needed()
	_ensure_music()
	if current_screen == "game" and run != null and run.started and not run.ended:
		if not _paused and not tutorial_active and not run.event_open:
			run.tick(delta)
		_update_clock(delta)
		_hud_timer -= delta
		if _hud_timer <= 0.0:
			_hud_timer = 0.1
			_refresh_hud()
		_rival_timer -= delta
		if _rival_timer <= 0.0:
			_rival_timer = 0.25
			_refresh_rivals()
	if _speech_timer > 0.0:
		_speech_timer -= delta
		if _speech_timer <= 0.0 and speech_label != null:
			speech_label.text = _mika_idle_line()
	if _shake_strength > 0.0 and prefs.screen_shake and not prefs.reduced_motion:
		_shake_strength = maxf(0.0, _shake_strength - delta * 28.0)
		world.position = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength
	elif world.position != Vector2.ZERO:
		world.position = Vector2.ZERO


func _update_layout_flags(force: bool = false) -> void:
	var win := DisplayServer.window_get_size()
	if win.x <= 0 or win.y <= 0:
		win = Vector2i(int(size.x), int(size.y))
	var ratio := float(win.y) / 720.0
	var new_compact := ratio < 0.82 or win.x < 1080
	var new_phone := ratio < 0.68
	var scale_value := clampf(1.0 / maxf(0.52, ratio), 1.0, 1.4) if new_compact else 1.0
	scale_value = snappedf(scale_value, 0.05)
	var signature := "%s_%s_%.2f" % [new_compact, new_phone, scale_value]
	if not force and signature == _layout_signature:
		return
	_layout_signature = signature
	compact = new_compact
	phone = new_phone
	style.ui_scale = scale_value
	if style != null:
		theme = style.make_theme()
		if bg != null:
			bg.compact = compact


func _update_layout_if_needed() -> void:
	var before := _layout_signature
	_update_layout_flags()
	if before != _layout_signature and current_screen != "title":
		_rebuild_current_screen.call_deferred()


func _rebuild_current_screen() -> void:
	if current_screen == "game" and run != null:
		_build_game_screen()
		_refresh_hud()
	elif current_screen == "brief":
		_show_brief(current_jam)
	elif current_screen == "results" and run != null and not run.result.is_empty():
		_show_results(run.result)


# ---------------------------------------------------------------- helpers

func _screen_root() -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	return root


func _margin_root(margin: float = 14.0) -> MarginContainer:
	var margin_node := MarginContainer.new()
	margin_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin_node.add_theme_constant_override("margin_left", int(margin))
	margin_node.add_theme_constant_override("margin_right", int(margin))
	margin_node.add_theme_constant_override("margin_top", int(margin * 0.7))
	margin_node.add_theme_constant_override("margin_bottom", int(margin * 0.7))
	return margin_node


func _panel(bg_color: Color = Color("#171331"), border_color: Color = Color("#3b2d6b"), pad: float = 10.0, radius: int = 10) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style.panel_style(bg_color, border_color, radius, 1, pad))
	return panel


func _label(text: String, variation: String = "Body", color: Color = Color("#f7f2ff")) -> Label:
	return style.label(text, variation, color)


func _wrapped(text: String, variation: String = "Body", color: Color = Color("#f7f2ff")) -> Label:
	return style.wrapped_label(text, variation, color)


func _button(text: String, accent: Color = Color("#39e6ff"), min_width: float = 0.0, min_height: float = 0.0, font_size: int = 0) -> Button:
	var button_node := style.button(text, accent, min_width, font_size)
	if min_height > 0.0:
		button_node.custom_minimum_size.y = min_height
	AudioDirector.register_button(button_node)
	return button_node


func _primary(text: String, accent: Color = Color("#ff4d9d"), min_width: float = 0.0) -> Button:
	var button_node := style.primary_button(text, accent, min_width)
	AudioDirector.register_button(button_node)
	return button_node


func _chip(text: String, color: Color = Color("#39e6ff"), size: int = 11) -> PanelContainer:
	return style.chip(text, color, size)


func _clear(node: Node) -> void:
	if node == null:
		return
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _set_screen(root: Control) -> void:
	_clear(screen_host)
	screen_host.add_child(root)


func _fade_to(action: Callable) -> void:
	if _transitioning:
		return
	_transitioning = true
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, 0.18)
	await tween.finished
	action.call()
	var out := create_tween()
	out.tween_property(fade, "modulate:a", 0.0, 0.22)
	await out.finished
	_transitioning = false


func _format_time(seconds: float) -> String:
	if seconds <= 9.95 and seconds < 60.0:
		return "%.1f" % maxf(0.0, seconds)
	var total := int(ceil(maxf(0.0, seconds)))
	return "%d:%02d" % [total / 60, total % 60]


func _format_effects(effects: Dictionary) -> String:
	var bits: Array[String] = []
	for key: String in effects:
		var value: Variant = effects[key]
		match key:
			"time":
				bits.append("%+ds" % int(value))
			"energy":
				bits.append("%+d EN" % int(value))
			"morale":
				bits.append("%+d MIKA" % int(value))
			"hype":
				bits.append("%+d HYPE" % int(value))
			"engagement":
				bits.append("%+d ENGAGE" % int(value))
			"polish":
				bits.append("%+d POLISH" % int(value))
			"bugs":
				bits.append("+%d BUG" % int(value))
			"crash_chance":
				bits.append("%d%% CRASH" % int(float(value) * 100.0))
	return " · ".join(bits)


# ---------------------------------------------------------------- title

func _show_title() -> void:
	current_screen = "title"
	run = null
	_paused = false
	selected_bug_id = ""
	_close_overlay()
	_clear(screen_host)
	bg.accent = Color("#39e6ff")
	bg.accent2 = Color("#ff4d9d")
	bg.final_stretch = false
	var margin := _margin_root(22.0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(28.0 * style.ui_scale))
	margin.add_child(row)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 10)
	row.add_child(left)
	var eyebrow := _label("A GAME JAM SPRINT", "Eyebrow", Color("#ffb03a"))
	left.add_child(eyebrow)
	var logo := _label("JAMMED!", "Title", Color("#f7f2ff"))
	logo.add_theme_font_size_override("font_size", int(92.0 * style.ui_scale))
	logo.add_theme_color_override("font_outline_color", Color("#ff4d9d"))
	logo.add_theme_constant_override("outline_size", 8)
	left.add_child(logo)
	var tagline := _wrapped("Two tired devs. Three impossible deadlines. One extremely chaotic game jam.", "H2", Color("#39e6ff"))
	tagline.custom_minimum_size = Vector2(460, 0)
	left.add_child(tagline)
	left.add_child(style.spacer(8))
	var intro := _wrapped("Build features. Chase bugs. Keep Mika alive. Ship before the clock eats you. Rivals are already posting their trailers.", "Body", Color("#b9aed6"))
	intro.custom_minimum_size = Vector2(480, 0)
	left.add_child(intro)
	left.add_child(style.spacer(10))
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 8)
	menu.custom_minimum_size = Vector2(340, 0)
	left.add_child(menu)
	var start_label := "START JAM 1"
	if prefs.campaign_unlocked > 0 and not prefs.campaign_complete():
		start_label = "CONTINUE: JAM %d" % (prefs.campaign_unlocked + 1)
	elif prefs.campaign_complete():
		start_label = "NEW CAMPAIGN"
	var start_button := _primary(start_label, Color("#ff4d9d"), 340)
	start_button.custom_minimum_size.y = 56.0 * style.ui_scale
	start_button.pressed.connect(_on_title_start)
	menu.add_child(start_button)
	var select_button := _button("JAM SELECT", Color("#39e6ff"), 340, 46)
	select_button.pressed.connect(_open_jam_select)
	menu.add_child(select_button)
	var how_button := _button("HOW TO PLAY", Color("#b6ff5c"), 340, 44)
	how_button.pressed.connect(_open_how_to_play)
	menu.add_child(how_button)
	var settings_button := _button("SETTINGS & ACCESSIBILITY", Color("#ffb03a"), 340, 44)
	settings_button.pressed.connect(_open_settings)
	menu.add_child(settings_button)
	var credits_button := _button("CREDITS", Color("#9b7bff"), 340, 40)
	credits_button.pressed.connect(_open_credits)
	menu.add_child(credits_button)
	left.add_child(style.spacer(6))
	var hint := _label("MOUSE + KEYBOARD · GAMEPAD · LANDSCAPE PHONE", "Eyebrow", Color("#7d70a8"))
	left.add_child(hint)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(340, 0)
	right.size_flags_horizontal = Control.SIZE_SHRINK_END
	right.add_theme_constant_override("separation", 10)
	row.add_child(right)
	var mika_panel := _panel(Color(0.06, 0.05, 0.14, 0.75), Color(0.22, 0.9, 1.0, 0.35), 12)
	right.add_child(mika_panel)
	var mika_col := VBoxContainer.new()
	mika_panel.add_child(mika_col)
	var title_mika := MikaAvatar.new()
	title_mika.custom_minimum_size = Vector2(220, 200)
	title_mika.expression = "excited"
	title_mika.base_expression = "happy"
	title_mika.accent = Color("#ff4d9d")
	title_mika.reduced = prefs.reduced_motion
	mika_col.add_child(title_mika)
	var bubble := _panel(Color("#0e0b22"), Color("#ff4d9d"), 9)
	mika_col.add_child(bubble)
	var bubble_text := _wrapped(JamData.get_mika_line("start"), "Body", Color("#f7f2ff"))
	bubble_text.custom_minimum_size = Vector2(250, 48)
	bubble.add_child(bubble_text)
	var status_panel := _panel(Color(0.06, 0.05, 0.14, 0.75), Color(0.22, 0.9, 1.0, 0.25), 10)
	right.add_child(status_panel)
	var status_col := VBoxContainer.new()
	status_panel.add_child(status_col)
	status_col.add_child(_label("CAMPAIGN PROGRESS", "Eyebrow", Color("#ffb03a")))
	for i in JamData.jam_count():
		var jam := JamData.get_jam(i)
		var line := HBoxContainer.new()
		var dot := _chip("JAM %d" % (i + 1), Color("#39e6ff") if i <= prefs.campaign_unlocked else Color("#3b2d6b"), 10)
		line.add_child(dot)
		var name_label := _label(str(jam.title), "SmallBold", Color("#f7f2ff"))
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(name_label)
		var best := int(prefs.campaign_best[i])
		line.add_child(_label("BEST %d" % best if best > 0 else "—", "Small", Color("#b6ff5c") if best > 0 else Color("#7d70a8")))
		status_col.add_child(line)
	var tip := _wrapped("Tip: the deadline is real, but the pause button is also real. Use it.", "Small", Color("#b9aed6"))
	status_col.add_child(tip)
	var version := _label("v1.0 · OFFLINE · ORIGINAL ART & AUDIO", "Eyebrow", Color("#7d70a8"))
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(version)
	_set_screen(margin)
	if AudioDirector.play_music("music.title"):
		pass
	else:
		AudioDirector.stop_music(0.2)
	start_button.grab_focus.call_deferred()


func _on_title_start() -> void:
	var index := clampi(prefs.campaign_unlocked, 0, JamData.jam_count() - 1)
	if prefs.campaign_complete():
		index = 0
	_fade_to(func() -> void: _show_brief(index))


# ---------------------------------------------------------------- brief

func _show_brief(index: int) -> void:
	current_screen = "brief"
	current_jam = clampi(index, 0, JamData.jam_count() - 1)
	selected_pitch = -1
	_paused = false
	_close_overlay()
	_clear(screen_host)
	var jam := JamData.get_jam(current_jam)
	bg.accent = Color(str(jam.accent))
	bg.accent2 = Color(str(jam.secondary))
	bg.final_stretch = false
	var margin := _margin_root(14.0)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root.add_child(header)
	var jam_chip := _chip("JAM %d / %d" % [current_jam + 1, JamData.jam_count()], Color(str(jam.accent)), 12)
	header.add_child(jam_chip)
	header.add_child(_label(str(jam.theme), "Eyebrow", Color("#ffb03a")))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var diff := ""
	for i in 3:
		diff += "●" if i < int(jam.difficulty) else "○"
	header.add_child(_label("DIFFICULTY %s" % diff, "SmallBold", Color("#ff5a5a")))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var columns := HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	scroll.add_child(columns)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 8)
	columns.add_child(left)
	var title := _label(str(jam.title), "H1", Color("#f7f2ff"))
	left.add_child(title)
	var blurb_panel := _panel(Color(0.06, 0.05, 0.14, 0.8), Color(str(jam.accent), 0.5), 10)
	left.add_child(blurb_panel)
	blurb_panel.add_child(_wrapped(str(jam.blurb), "Body", Color("#e8e0ff")))
	left.add_child(_label("PICK YOUR PITCH", "Eyebrow", Color("#ffb03a")))
	var pitch_row := HBoxContainer.new()
	pitch_row.add_theme_constant_override("separation", 8)
	pitch_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(pitch_row)
	var pitch_buttons: Array[Button] = []
	for i in (jam.get("pitches", []) as Array).size():
		var pitch: Dictionary = jam.pitches[i]
		var card := _button("", Color(str(pitch.get("color", "#39e6ff"))), 0, 150)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_font_size_override("font_size", int(13.0 * style.ui_scale))
		card.text = "%s\n%s\n\n%s" % [str(pitch.name).to_upper(), str(pitch.tagline), str(pitch.desc)]
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.tooltip_text = "%s\n%s\n%s" % [str(pitch.name), str(pitch.desc), _format_effects(pitch.get("effects", {}))]
		card.pressed.connect(_select_pitch.bind(i))
		pitch_row.add_child(card)
		pitch_buttons.append(card)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(320.0 * style.ui_scale, 0)
	right.add_theme_constant_override("separation", 8)
	columns.add_child(right)
	var mika_panel := _panel(Color(0.06, 0.05, 0.14, 0.8), Color(str(jam.secondary), 0.45), 9)
	right.add_child(mika_panel)
	var mika_row := HBoxContainer.new()
	mika_row.add_theme_constant_override("separation", 8)
	mika_panel.add_child(mika_row)
	var brief_mika := MikaAvatar.new()
	brief_mika.custom_minimum_size = Vector2(132, 132)
	brief_mika.expression = "worried"
	brief_mika.base_expression = "happy"
	brief_mika.accent = Color(str(jam.secondary))
	brief_mika.reduced = prefs.reduced_motion
	mika_row.add_child(brief_mika)
	var mika_text := VBoxContainer.new()
	mika_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mika_text.add_theme_constant_override("separation", 3)
	mika_row.add_child(mika_text)
	mika_text.add_child(_label("MIKA // CO-DEVELOPER", "Eyebrow", Color(str(jam.secondary))))
	var intro := _wrapped(str(jam.mika_intro), "Small", Color("#f7f2ff"))
	intro.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mika_text.add_child(intro)
	mika_text.add_child(_label("The brief is a suggestion. The deadline is not.", "Small", Color("#7d70a8")))
	var req_panel := _panel(Color(0.06, 0.05, 0.14, 0.8), Color("#ffb03a"), 9)
	right.add_child(req_panel)
	var req_col := VBoxContainer.new()
	req_panel.add_child(req_col)
	req_col.add_child(_label("REQUIRED FOR SUBMISSION", "Eyebrow", Color("#ffb03a")))
	var req_count := 0
	for feature: Dictionary in jam.features:
		if bool(feature.required):
			req_count += 1
			var row := HBoxContainer.new()
			var box := _chip("REQ", Color("#ffb03a"), 9)
			row.add_child(box)
			var text := _wrapped("%s — %ds, %d EN" % [str(feature.name), int(feature.time), int(feature.energy)], "Small", Color("#f7f2ff"))
			text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(text)
			req_col.add_child(row)
	req_col.add_child(_wrapped("Complete %d required features to unlock a clean submission. You can ship earlier in polish phase, but the judges will notice." % req_count, "Small", Color("#b9aed6")))
	var tips := _panel(Color(0.06, 0.05, 0.14, 0.65), Color("#39e6ff", 0.3), 9)
	right.add_child(tips)
	var tip_col := VBoxContainer.new()
	tips.add_child(tip_col)
	tip_col.add_child(_label("FIELD NOTES", "Eyebrow", Color("#39e6ff")))
	tip_col.add_child(_wrapped("Features spawn bugs. Bugs eat stability. Stability is 190 points of your score. Keep the board clear and Mika upright.", "Small", Color("#b9aed6")))
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	root.add_child(bottom)
	var back := _button("← BACK TO TITLE", Color("#9b7bff"), 180, 44)
	back.pressed.connect(func() -> void: _fade_to(_show_title))
	bottom.add_child(back)
	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(spacer2)
	var start := _primary("LOCK PITCH & START", Color("#b6ff5c"), 280)
	start.custom_minimum_size.y = 52.0 * style.ui_scale
	start.disabled = true
	start.pressed.connect(_start_from_brief)
	bottom.add_child(start)
	_set_screen(margin)
	_selected_pitch_buttons = pitch_buttons
	_selected_pitch_start = start
	if not pitch_buttons.is_empty():
		pitch_buttons[0].grab_focus.call_deferred()


var _selected_pitch_buttons: Array[Button] = []
var _selected_pitch_start: Button


func _select_pitch(index: int) -> void:
	selected_pitch = index
	AudioDirector.play_cue("ui.confirm")
	for i in _selected_pitch_buttons.size():
		var button_node := _selected_pitch_buttons[i]
		var accent := Color(str(JamData.get_jam(current_jam).pitches[i].get("color", "#39e6ff")))
		var selected := i == index
		button_node.add_theme_stylebox_override("normal", style.button_style(Color("#2a2158") if selected else Color("#1d1740"), accent if selected else Color(accent, 0.35), accent if selected else Color.TRANSPARENT))
		button_node.add_theme_stylebox_override("hover", style.button_style(Color("#2a2158"), accent, accent))
	if _selected_pitch_start != null:
		_selected_pitch_start.disabled = false


func _start_from_brief() -> void:
	if selected_pitch < 0:
		return
	var jam := JamData.get_jam(current_jam)
	run = JamRun.new()
	run.setup(current_jam, not prefs.tutorial_done)
	_connect_run()
	run.begin_with_pitch(selected_pitch)
	run.tutorial = not prefs.tutorial_done
	_fade_to(func() -> void:
		_build_game_screen()
		_refresh_hud()
		if not prefs.tutorial_done:
			_start_tutorial()
	)


func _connect_run() -> void:
	run.state_changed.connect(_mark_hud_dirty)
	run.phase_changed.connect(_on_phase_changed)
	run.event_opened.connect(_on_event_opened)
	run.event_closed.connect(_on_event_closed)
	run.toast.connect(_on_toast)
	run.mika_says.connect(_on_mika_says)
	run.fx_requested.connect(_on_fx)
	run.warning.connect(_on_warning)
	run.finished.connect(_on_finished)
	run.rival_event.connect(_on_rival_event)


func _mark_hud_dirty() -> void:
	_hud_dirty = true


# ---------------------------------------------------------------- game screen

func _build_game_screen() -> void:
	current_screen = "game"
	_paused = false
	_close_overlay()
	_clear(screen_host)
	var jam := run.jam
	bg.accent = Color(str(jam.accent))
	bg.accent2 = Color(str(jam.secondary))
	bg.compact = compact
	var margin := _margin_root(8.0)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)
	game_root = root
	# Top bar.
	var top_panel := _panel(Color(0.04, 0.03, 0.1, 0.92), Color(str(jam.accent), 0.45), 8)
	top_panel.custom_minimum_size.y = 54.0 * style.ui_scale
	root.add_child(top_panel)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	top_panel.add_child(top)
	var jam_col := VBoxContainer.new()
	jam_col.add_theme_constant_override("separation", -2)
	top.add_child(jam_col)
	jam_label = _label("JAM %d · %s" % [current_jam + 1, str(jam.title).to_upper()], "Eyebrow", Color(str(jam.accent)))
	jam_label.add_theme_font_size_override("font_size", int(10.0 * style.ui_scale))
	jam_col.add_child(jam_label)
	phase_label = _label("PRODUCTION", "SmallBold", Color("#39e6ff"))
	phase_label.add_theme_font_size_override("font_size", int(13.0 * style.ui_scale))
	jam_col.add_child(phase_label)
	var spacer_top := Control.new()
	spacer_top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer_top)
	var projected_col := VBoxContainer.new()
	projected_col.add_theme_constant_override("separation", -2)
	projected_col.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(projected_col)
	projected_label = _label("0 PTS", "SmallBold", Color("#b6ff5c"))
	projected_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	projected_col.add_child(projected_label)
	rank_label = _label("#1 OF 4", "Small", Color("#b9aed6"))
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	projected_col.add_child(rank_label)
	var clock_col := VBoxContainer.new()
	clock_col.add_theme_constant_override("separation", -6)
	clock_col.custom_minimum_size.x = 110.0 * style.ui_scale
	top.add_child(clock_col)
	clock_label = _label("2:30", "Clock", Color("#f7f2ff"))
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_label.add_theme_font_size_override("font_size", int(38.0 * style.ui_scale))
	clock_col.add_child(clock_label)
	clock_sub = _label("DEADLINE", "Eyebrow", Color("#ffb03a"))
	clock_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_sub.add_theme_font_size_override("font_size", int(9.0 * style.ui_scale))
	clock_col.add_child(clock_sub)
	var pause_button := _button("II", Color("#9b7bff"), 44, 40, 14)
	pause_button.tooltip_text = "Pause (Esc / Start)"
	pause_button.pressed.connect(_toggle_pause)
	top.add_child(pause_button)
	# Phase progress bar.
	phase_bar = Control.new()
	phase_bar.custom_minimum_size.y = 10.0 * style.ui_scale
	phase_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	phase_bar.draw.connect(_draw_phase_bar)
	root.add_child(phase_bar)
	# Middle columns.
	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 8)
	root.add_child(middle)
	_build_left_column(middle, jam)
	_build_center_column(middle, jam)
	_build_right_column(middle, jam)
	# Bottom tool dock.
	_build_bottom_bar(root, jam)
	_set_screen(margin)
	_hand_signature = ""
	_bug_signature = ""
	_refresh_hand(true)
	_refresh_bugs(true)
	_refresh_hud()
	_update_clock(0.0)


func _build_left_column(parent: HBoxContainer, jam: Dictionary) -> void:
	var panel := _panel(Color(0.05, 0.04, 0.12, 0.88), Color(str(jam.accent), 0.35), 8)
	panel.custom_minimum_size.x = 206.0 * style.ui_scale
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	panel.add_child(col)
	mika = MikaAvatar.new()
	mika.custom_minimum_size = Vector2(0, 118.0 * style.ui_scale)
	mika.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mika.base_expression = "happy"
	mika.accent = Color(str(jam.secondary))
	mika.reduced = prefs.reduced_motion
	col.add_child(mika)
	var name_row := HBoxContainer.new()
	col.add_child(name_row)
	name_row.add_child(_label("MIKA", "SmallBold", Color("#f7f2ff")))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(spacer)
	mood_label = _label("FOCUSED", "SmallBold", Color("#b6ff5c"))
	mood_label.add_theme_font_size_override("font_size", int(9.0 * style.ui_scale))
	name_row.add_child(mood_label)
	speech_label = _wrapped(_mika_idle_line(), "Small", Color("#e8e0ff"))
	speech_label.custom_minimum_size.y = 36.0 * style.ui_scale
	speech_label.max_lines_visible = 2
	speech_label.clip_text = true
	col.add_child(speech_label)
	meter_energy = style.make_meter("ENERGY", Color("#39e6ff"), 100.0)
	meter_morale = style.make_meter("MIKA MORALE", Color("#ff4d9d"), 65.0)
	meter_hype = style.make_meter("HYPE", Color("#ffb03a"), 10.0)
	meter_engagement = style.make_meter("DEVLOG ENGAGE", Color("#b6ff5c"), 0.0)
	meter_stability = style.make_meter("STABILITY", Color("#9b7bff"), 100.0)
	for meter: PanelContainer in [meter_energy, meter_morale, meter_hype, meter_engagement, meter_stability]:
		meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_child(meter)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 4)
	col.add_child(buttons)
	coffee_button = _button("COFFEE x2", Color("#ffb03a"), 0, 34, 10)
	coffee_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coffee_button.tooltip_text = "Drink coffee: +22 energy, -6 morale. (C)"
	coffee_button.pressed.connect(_drink_coffee)
	buttons.add_child(coffee_button)
	crunch_button = _button("CRUNCH", Color("#ff5a5a"), 0, 34, 10)
	crunch_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	crunch_button.tooltip_text = "Crunch: actions 28% faster, cost 45% more energy, morale drains. (B)"
	crunch_button.pressed.connect(_toggle_crunch)
	buttons.add_child(crunch_button)


func _build_center_column(parent: HBoxContainer, jam: Dictionary) -> void:
	var center_panel := _panel(Color(0.05, 0.04, 0.12, 0.82), Color(str(jam.accent), 0.3), 8)
	center_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(center_panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	center_panel.add_child(col)
	var header := HBoxContainer.new()
	col.add_child(header)
	header.add_child(_label("BUILD QUEUE", "SmallBold", Color("#39e6ff")))
	required_label = _label("0/3 REQUIRED", "SmallBold", Color("#ffb03a"))
	header.add_child(required_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	header.add_child(_label("Q / W / E", "Small", Color("#7d70a8")))
	feature_box = VBoxContainer.new()
	feature_box.add_theme_constant_override("separation", 5)
	feature_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(feature_box)
	var action_header := HBoxContainer.new()
	col.add_child(action_header)
	action_header.add_child(_label("WORK ACTIONS", "Eyebrow", Color("#ffb03a")))
	var action_spacer := Control.new()
	action_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_header.add_child(action_spacer)
	action_header.add_child(_label("keys in [brackets]", "Small", Color("#7d70a8")))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	col.add_child(grid)
	var actions := [
		{"id": "refactor", "label": "REFACTOR", "key": "A", "color": "#39e6ff"},
		{"id": "test", "label": "TEST", "key": "S", "color": "#b6ff5c"},
		{"id": "polish", "label": "POLISH", "key": "D", "color": "#ff4d9d"},
		{"id": "devlog", "label": "DEVLOG", "key": "F", "color": "#ffb03a"},
		{"id": "rest", "label": "REST", "key": "Z", "color": "#9b7bff"},
		{"id": "encourage", "label": "ENCOURAGE", "key": "X", "color": "#ff4d9d"},
		{"id": "celebrate", "label": "CELEBRATE", "key": "C", "color": "#b6ff5c"},
	]
	for action: Dictionary in actions:
		var accent := Color(str(action.color))
		var button_node := _button("%s\n[%s]" % [str(action.label), str(action.key)], accent, 0, 34.0 * style.ui_scale, 10)
		button_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button_node.pressed.connect(_on_action_button.bind(str(action.id)))
		grid.add_child(button_node)
		action_buttons[str(action.id)] = button_node
	devlog_label = _wrapped("No devlogs yet. The audience is waiting.", "Small", Color("#b9aed6"))
	devlog_label.max_lines_visible = 2
	devlog_label.clip_text = true
	devlog_label.custom_minimum_size.y = 26.0 * style.ui_scale
	col.add_child(devlog_label)


func _build_right_column(parent: HBoxContainer, jam: Dictionary) -> void:
	var right_col := VBoxContainer.new()
	right_col.custom_minimum_size.x = 408.0 * style.ui_scale
	right_col.add_theme_constant_override("separation", 6)
	parent.add_child(right_col)
	var bug_panel := _panel(Color(0.04, 0.03, 0.1, 0.97), Color(str(jam.secondary), 0.35), 8)
	bug_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(bug_panel)
	var bug_col := VBoxContainer.new()
	bug_col.add_theme_constant_override("separation", 4)
	bug_panel.add_child(bug_col)
	var header := HBoxContainer.new()
	bug_col.add_child(header)
	header.add_child(_label("BUG BOARD", "SmallBold", Color("#ff5a5a")))
	bug_count_label = _label("0 BUGS", "SmallBold", Color("#ffb03a"))
	header.add_child(bug_count_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var triage := _button("TRIAGE [T]", Color("#b6ff5c"), 92, 26, 9)
	triage.pressed.connect(_open_tool_picker)
	header.add_child(triage)
	bug_hint_label = _label("Drag a bug onto its matching tool. Click a bug, then press 1–5.", "Small", Color("#b9aed6"))
	bug_hint_label.add_theme_font_size_override("font_size", int(10.0 * style.ui_scale))
	bug_col.add_child(bug_hint_label)
	bug_grid = GridContainer.new()
	bug_grid.columns = 2
	bug_grid.add_theme_constant_override("h_separation", 5)
	bug_grid.add_theme_constant_override("v_separation", 5)
	bug_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bug_col.add_child(bug_grid)
	bug_empty_label = _label("No bugs. Suspicious. Ship something.", "Small", Color("#7d70a8"))
	bug_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bug_col.add_child(bug_empty_label)
	var rival_panel := _panel(Color(0.05, 0.04, 0.12, 0.85), Color("#9b7bff", 0.35), 7)
	right_col.add_child(rival_panel)
	var rival_col := VBoxContainer.new()
	rival_col.add_theme_constant_override("separation", 3)
	rival_panel.add_child(rival_col)
	var rival_header := HBoxContainer.new()
	rival_col.add_child(rival_header)
	rival_header.add_child(_label("RIVAL JAMMERS", "Eyebrow", Color("#9b7bff")))
	var rival_spacer := Control.new()
	rival_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rival_header.add_child(rival_spacer)
	rival_header.add_child(_label("LIVE", "SmallBold", Color("#ff5a5a")))
	for rival: Dictionary in run.rivals:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		rival_col.add_child(row)
		var avatar := RivalAvatar.new()
		avatar.custom_minimum_size = Vector2(26, 26)
		avatar.rival_id = str(rival.id)
		avatar.team_color = Color(str(rival.color))
		avatar.accent = Color(str(rival.accent))
		avatar.reduced = prefs.reduced_motion
		row.add_child(avatar)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", -3)
		row.add_child(info)
		var name_line := HBoxContainer.new()
		info.add_child(name_line)
		name_line.add_child(_label(str(rival.name), "SmallBold", Color(str(rival.color))))
		var tag := _label(str(rival.tag), "Small", Color("#7d70a8"))
		tag.add_theme_font_size_override("font_size", int(8.0 * style.ui_scale))
		name_line.add_child(tag)
		var bar := ProgressBar.new()
		bar.custom_minimum_size.y = 6.0 * style.ui_scale
		bar.show_percentage = false
		bar.max_value = 100.0
		bar.value = float(rival.progress)
		var bg_style := StyleBoxFlat.new()
		bg_style.bg_color = Color(1, 1, 1, 0.08)
		bg_style.set_corner_radius_all(3)
		var fill_style := StyleBoxFlat.new()
		fill_style.bg_color = Color(str(rival.color))
		fill_style.set_corner_radius_all(3)
		bar.add_theme_stylebox_override("background", bg_style)
		bar.add_theme_stylebox_override("fill", fill_style)
		info.add_child(bar)
		rival_rows[str(rival.id)] = {"bar": bar, "name": str(rival.name)}
	rival_feed_label = _wrapped("The rivals are typing...", "Small", Color("#b9aed6"))
	rival_feed_label.max_lines_visible = 1
	rival_feed_label.clip_text = true
	rival_feed_label.add_theme_font_size_override("font_size", int(9.0 * style.ui_scale))
	rival_col.add_child(rival_feed_label)


func _build_bottom_bar(parent: VBoxContainer, jam: Dictionary) -> void:
	var panel := _panel(Color(0.04, 0.03, 0.1, 0.95), Color(str(jam.accent), 0.5), 4)
	panel.custom_minimum_size.y = 60.0 * style.ui_scale
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	panel.add_child(row)
	var label_col := VBoxContainer.new()
	label_col.custom_minimum_size.x = 58.0 * style.ui_scale
	row.add_child(label_col)
	label_col.add_child(_label("BUG", "Eyebrow", Color("#ff5a5a")))
	label_col.add_child(_label("TOOLS", "Eyebrow", Color("#ff5a5a")))
	for tool: Dictionary in JamData.TOOLS:
		var tool_button := JamCards.ToolButton.new()
		tool_button.setup(tool, compact, style)
		tool_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tool_button.bug_dropped.connect(_on_bug_dropped)
		tool_button.tool_clicked.connect(_on_tool_clicked)
		row.add_child(tool_button)
		tool_buttons[str(tool.id)] = tool_button
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var hint_col := VBoxContainer.new()
	hint_col.add_theme_constant_override("separation", -2)
	row.add_child(hint_col)
	var hint := _label("SPACE ship · ESC pause · TAB bug", "SmallBold", Color("#b9aed6"))
	hint.add_theme_font_size_override("font_size", int(9.0 * style.ui_scale))
	hint_col.add_child(hint)
	var hint2 := _label("Mouse drag works too.", "Small", Color("#7d70a8"))
	hint2.add_theme_font_size_override("font_size", int(9.0 * style.ui_scale))
	hint_col.add_child(hint2)
	ship_button = _primary("SHIP IT! [SPACE]", Color("#ffe066"), 158)
	ship_button.custom_minimum_size.y = 46.0 * style.ui_scale
	ship_button.pressed.connect(_open_ship_confirm)
	row.add_child(ship_button)


func _draw_phase_bar() -> void:
	if phase_bar == null or run == null:
		return
	var w := phase_bar.size.x
	var h := phase_bar.size.y
	var fraction := run.get_phase_fraction()
	phase_bar.draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.08))
	phase_bar.draw_rect(Rect2(0, 0, w * fraction, h), Color("#39e6ff"))
	var marks := [0.52, 0.78, 0.92]
	for mark: float in marks:
		phase_bar.draw_line(Vector2(w * mark, 0), Vector2(w * mark, h), Color(0, 0, 0, 0.6), 2.0)


# ---------------------------------------------------------------- HUD refresh

func _refresh_hud() -> void:
	if run == null or clock_label == null or not is_instance_valid(clock_label):
		return
	style.set_meter(meter_energy, run.energy)
	style.set_meter(meter_morale, run.morale)
	style.set_meter(meter_hype, run.hype)
	style.set_meter(meter_engagement, run.engagement)
	style.set_meter(meter_stability, run.get_stability())
	required_label.text = "%d/%d REQUIRED" % [run.get_required_done(), run.get_required_total()]
	required_label.add_theme_color_override("font_color", Color("#b6ff5c") if run.get_required_done() >= run.get_required_total() else Color("#ffb03a"))
	projected_label.text = "%d PTS" % run.get_projected_score()
	rank_label.text = "#%d OF 4" % run.get_projected_rank()
	phase_label.text = str(JamRun.PHASE_NAMES.get(run.phase, "PRODUCTION"))
	phase_label.add_theme_color_override("font_color", Color("#ff5a5a") if run.phase == "submission" else (Color("#ffb03a") if run.phase == "polish" else Color("#39e6ff")))
	mood_label.text = str(run.get_mika_mood()).to_upper()
	var mood_color := Color("#b6ff5c")
	if run.get_mika_mood() == "exhausted":
		mood_color = Color("#ff5a5a")
	elif run.get_mika_mood() == "worried":
		mood_color = Color("#ffb03a")
	elif run.get_mika_mood() == "hyped":
		mood_color = Color("#ff4d9d")
	mood_label.add_theme_color_override("font_color", mood_color)
	mika.set_base(run.get_mika_expression())
	coffee_button.text = "COFFEE x%d" % run.coffee
	coffee_button.disabled = run.coffee <= 0 or run.ended
	crunch_button.text = "CRUNCH ON" if run.crunch else "CRUNCH OFF"
	crunch_button.add_theme_stylebox_override("normal", style.button_style(Color("#3a1420") if run.crunch else Color("#1d1740"), Color("#ff5a5a") if run.crunch else Color("#ff5a5a", 0.4), Color("#ff5a5a") if run.crunch else Color.TRANSPARENT))
	crunch_button.disabled = run.ended
	devlog_label.text = "No devlogs yet. The audience is waiting."
	if not run.log_entries.is_empty():
		var entry: Dictionary = run.log_entries[0]
		devlog_label.text = "DEVLOG · %s  (%d likes)" % [str(entry.headline), int(entry.likes)]
		if bool(entry.get("viral", false)):
			devlog_label.add_theme_color_override("font_color", Color("#b6ff5c"))
		else:
			devlog_label.add_theme_color_override("font_color", Color("#b9aed6"))
	ship_button.disabled = not run.can_ship()
	_refresh_action_buttons()
	_refresh_hand()
	_refresh_bugs()
	_refresh_rivals()


func _refresh_action_buttons() -> void:
	var labels := {
		"refactor": ["REFACTOR", "A"],
		"test": ["TEST", "S"],
		"polish": ["POLISH", "D"],
		"devlog": ["DEVLOG", "F"],
		"rest": ["REST", "Z"],
		"encourage": ["ENCOURAGE", "X"],
		"celebrate": ["CELEBRATE", "C"],
		"ship": ["SHIP IT!", "SPACE"],
	}
	for id: String in action_buttons:
		var button_node: Button = action_buttons[id]
		if not is_instance_valid(button_node):
			continue
		var pair: Array = labels.get(id, [id.to_upper(), "?"])
		if id == "ship":
			button_node.text = "%s\n[%s]" % [str(pair[0]), str(pair[1])]
			button_node.disabled = not run.can_ship()
			continue
		var cost := run.action_cost(id)
		var line := "%s\n%d%s · %dEN" % [str(pair[0]), int(ceil(float(cost.time))), "s", int(ceil(float(cost.energy)))]
		if id == "celebrate":
			line = "CELEBRATE\n%s" % ("READY!" if run.celebrate_ready else "milestone")
		elif id == "devlog" and run.devlog_cooldown > 0.0:
			line = "DEVLOG\ncooling %ds" % int(ceil(run.devlog_cooldown))
		elif id == "rest":
			line = "REST\n%d%s · +30EN" % [int(ceil(float(cost.time))), "s"]
		elif id == "encourage":
			line = "ENCOURAGE\n%d%s · +16 MIKA" % [int(ceil(float(cost.time))), "s"]
		button_node.text = line
		var disabled := run.ended or run.time_left <= 0.5
		if id == "celebrate":
			disabled = disabled or not run.celebrate_ready
		elif id == "devlog":
			disabled = disabled or run.devlog_cooldown > 0.0
		else:
			disabled = disabled or not run.can_afford(float(cost.energy))
		button_node.disabled = disabled


func _refresh_hand(force: bool = false) -> void:
	if run == null or feature_box == null or not is_instance_valid(feature_box):
		return
	var ids: Array[String] = []
	for feature: Dictionary in run.hand:
		ids.append(str(feature.id))
	var signature := ",".join(ids)
	if not force and signature == _hand_signature:
		for id: String in feature_cards:
			var card: Button = feature_cards[id]
			if is_instance_valid(card):
				var feature := _find_hand_feature(id)
				if not feature.is_empty():
					var cost := run.feature_cost(id)
					card.update_affordability(run.can_afford(float(cost.get("energy", 8.0))) and run.time_left > 0.5, run.phase != "submission")
		return
	_hand_signature = signature
	feature_cards.clear()
	_clear(feature_box)
	for i in run.hand.size():
		var feature: Dictionary = run.hand[i]
		var card := JamCards.FeatureCard.new()
		card.setup(feature, ["Q", "W", "E"][mini(i, 2)], compact, style)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if phone:
			card.custom_minimum_size.y = 108.0 * style.ui_scale
		card.feature_chosen.connect(_on_feature_chosen)
		feature_box.add_child(card)
		feature_cards[str(feature.id)] = card
		var cost := run.feature_cost(str(feature.id))
		card.update_affordability(run.can_afford(float(cost.get("energy", 8.0))) and run.time_left > 0.5, run.phase != "submission")
	if feature_cards.is_empty():
		feature_box.add_child(_label("Hand empty. Ship the thing!", "Small", Color("#7d70a8")))


func _find_hand_feature(id: String) -> Dictionary:
	for feature: Dictionary in run.hand:
		if str(feature.id) == id:
			return feature
	return {}


func _refresh_bugs(force: bool = false) -> void:
	if run == null or bug_grid == null or not is_instance_valid(bug_grid):
		return
	var signature := ""
	for bug: Dictionary in run.bugs:
		signature += "%s:%d:%d;" % [str(bug.id), int(bug.severity), int(float(bug.age) / 2.0)]
	if not force and signature == _bug_signature:
		return
	_bug_signature = signature
	bug_cards.clear()
	_clear(bug_grid)
	for bug: Dictionary in run.bugs:
		var card := JamCards.BugCard.new()
		card.setup(bug, compact, style)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.bug_selected.connect(_on_bug_selected)
		card.bug_drag_started.connect(_on_bug_drag_started)
		card.gui_input.connect(_on_bug_gui_input.bind(str(bug.id)))
		bug_grid.add_child(card)
		bug_cards[str(bug.id)] = card
		if str(bug.id) == selected_bug_id:
			card.set_selected(true)
	bug_empty_label.visible = run.bugs.is_empty()
	bug_count_label.text = "%d BUG%s" % [run.bugs.size(), "" if run.bugs.size() == 1 else "S"]
	bug_count_label.add_theme_color_override("font_color", Color("#ff5a5a") if run.bugs.size() >= 4 else Color("#ffb03a"))
	for tool_id: String in tool_buttons:
		var tool_button: JamCards.ToolButton = tool_buttons[tool_id]
		if is_instance_valid(tool_button):
			tool_button.set_selected(false)


func _refresh_rivals() -> void:
	if run == null or rival_rows.is_empty():
		return
	for rival: Dictionary in run.rivals:
		var row: Dictionary = rival_rows.get(str(rival.id), {})
		if row.is_empty():
			continue
		var bar: ProgressBar = row.bar
		if is_instance_valid(bar):
			bar.value = float(rival.progress)
	if rival_feed_label != null and not run.rivals.is_empty():
		var lead: Dictionary = run.rivals[0]
		for rival: Dictionary in run.rivals:
			if float(rival.progress) > float(lead.progress):
				lead = rival
		rival_feed_label.text = "%s: %s · %d%%" % [str(lead.name), str(lead.status).to_upper(), int(lead.progress)]


func _update_clock(delta: float) -> void:
	if run == null or clock_label == null or not is_instance_valid(clock_label):
		return
	clock_label.text = _format_time(run.time_left)
	var sec := int(ceil(run.time_left))
	if sec != _last_second:
		_last_second = sec
		if sec <= 10 and sec > 0 and run.started and not run.ended:
			AudioDirector.play_cue("jam.tick", 1.0 + (10 - sec) * 0.03)
	clock_label.add_theme_color_override("font_color", Color("#ff5a5a") if run.time_left <= 20.0 else (Color("#ffb03a") if run.time_left <= 45.0 else Color("#f7f2ff")))
	clock_sub.text = "SECONDS LEFT" if run.time_left < 60.0 else "DEADLINE"
	if run.is_final_stretch() and not prefs.reduced_motion:
		var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.012) * 0.035
		clock_label.pivot_offset = clock_label.size * 0.5
		clock_label.scale = Vector2.ONE * pulse
	else:
		clock_label.scale = Vector2.ONE
	bg.final_stretch = run.is_final_stretch() and not run.ended


func _on_action_button(action_id: String) -> void:
	if run == null or run.ended or _paused:
		return
	if action_id == "ship":
		_open_ship_confirm()
		return
	if run.perform_action(action_id):
		AudioDirector.play_cue("jam.action")
		_hud_dirty = true


func _drink_coffee() -> void:
	if run == null or _paused:
		return
	if run.drink_coffee():
		AudioDirector.play_cue("jam.coffee")
		_shake(2.0)


func _toggle_crunch() -> void:
	if run == null or _paused:
		return
	if run.toggle_crunch():
		AudioDirector.play_cue("jam.crunch" if run.crunch else "ui.cancel")


func _on_feature_chosen(feature_id: String) -> void:
	if run == null or run.ended or _paused:
		return
	if run.implement_feature(feature_id):
		AudioDirector.play_cue("jam.build")
		_hud_dirty = true
		_shake(3.0)


func _on_bug_selected(bug_id: String) -> void:
	selected_bug_id = bug_id
	AudioDirector.play_cue("ui.confirm")
	for id: String in bug_cards:
		var card: JamCards.BugCard = bug_cards[id]
		if is_instance_valid(card):
			card.set_selected(id == bug_id)
	bug_hint_label.text = "Selected: %s. Drag it to a tool, press 1–5, or press T." % _bug_symptom(bug_id)


func _on_bug_drag_started(bug_id: String) -> void:
	selected_bug_id = bug_id
	for id: String in bug_cards:
		var card: JamCards.BugCard = bug_cards[id]
		if is_instance_valid(card):
			card.set_selected(id == bug_id)


func _on_bug_gui_input(event: InputEvent, bug_id: String) -> void:
	if event is InputEventMouseButton and event.double_click and event.button_index == MOUSE_BUTTON_LEFT:
		selected_bug_id = bug_id
		_open_tool_picker()


func _bug_symptom(bug_id: String) -> String:
	for bug: Dictionary in run.bugs:
		if str(bug.id) == bug_id:
			return str(bug.symptom)
	return "unknown bug"


func _on_tool_clicked(tool_id: String) -> void:
	if run == null or run.ended or _paused:
		return
	if selected_bug_id.is_empty():
		if run.bugs.is_empty():
			_on_toast("No bugs to fix. Suspicious.", "#b6ff5c")
			return
		selected_bug_id = str(run.bugs[0].id)
		_on_bug_selected(selected_bug_id)
		_on_toast("Bug selected. Click a tool again or press 1–5.", "#ffb03a")
		return
	_apply_tool(selected_bug_id, tool_id)


func _on_bug_dropped(bug_id: String, tool_id: String) -> void:
	if run == null or run.ended or _paused:
		return
	_apply_tool(bug_id, tool_id)


func _apply_tool(bug_id: String, tool_id: String) -> void:
	if not run.apply_tool(bug_id, tool_id):
		return
	selected_bug_id = ""
	AudioDirector.play_cue("jam.fix")
	_hud_dirty = true
	_shake(4.0)
	bug_hint_label.text = "Drag a bug onto its matching tool. Click a bug, then press 1–5."


func _open_tool_picker() -> void:
	if run == null or run.ended or _paused:
		return
	if run.bugs.is_empty():
		_on_toast("No bugs. Go build something questionable.", "#b6ff5c")
		return
	if selected_bug_id.is_empty():
		selected_bug_id = str(run.bugs[0].id)
		_on_bug_selected(selected_bug_id)
	var content := _open_overlay("tool", 600.0)
	content.add_child(_label("CHOOSE A TOOL", "H1", Color("#b6ff5c")))
	content.add_child(_wrapped("Bug: %s\nMatch the symptom to the right debugging toy. A wrong tool makes it worse." % _bug_symptom(selected_bug_id), "Body", Color("#e8e0ff")))
	content.add_child(style.spacer(4))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	content.add_child(grid)
	for tool: Dictionary in JamData.TOOLS:
		var button_node := _button("%s\n%s\n[%s]" % [str(tool.name), str(tool.desc), str(tool.key)], Color(str(tool.color)), 0, 78, 12)
		button_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button_node.pressed.connect(func() -> void:
			var bug := selected_bug_id
			_close_overlay()
			_apply_tool(bug, str(tool.id))
		)
		grid.add_child(button_node)
	var close := _button("CANCEL", Color("#9b7bff"), 0, 40)
	close.pressed.connect(_close_overlay)
	content.add_child(close)


# ---------------------------------------------------------------- overlays

func _open_overlay(kind: String, width: float = 620.0, scrollable: bool = true) -> VBoxContainer:
	_close_overlay()
	overlay_kind = kind
	active_overlay = Control.new()
	active_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	active_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_host.add_child(active_overlay)
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.01, 0.06, 0.78)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	active_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	active_overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style.panel_style(Color("#14102b"), Color("#39e6ff", 0.55), 14, 2, 16.0))
	panel.custom_minimum_size.x = width * style.ui_scale
	panel.custom_minimum_size.y = 0.0
	center.add_child(panel)
	overlay_panel = panel
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	panel.add_child(content)
	if scrollable:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size = Vector2(width * style.ui_scale, minf(590.0 * style.ui_scale, size.y - 40.0))
		scroll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		panel.remove_child(content)
		scroll.add_child(content)
		panel.add_child(scroll)
		content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return content


func _close_overlay() -> void:
	if active_overlay != null and is_instance_valid(active_overlay):
		active_overlay.queue_free()
	active_overlay = null
	overlay_panel = null
	overlay_kind = ""


func _toggle_pause() -> void:
	if current_screen != "game" or run == null or run.ended:
		return
	if overlay_kind == "pause":
		_resume_game()
	elif overlay_kind == "":
		_open_pause()
	elif overlay_kind in ["settings", "howto", "jamselect", "credits", "tool", "ship"]:
		_close_overlay()


func _open_pause() -> void:
	if run == null or run.ended:
		return
	_paused = true
	AudioDirector.set_game_paused(true)
	AudioDirector.play_cue("game.pause")
	var content := _open_overlay("pause", 620.0)
	content.add_child(_label("PAUSED", "H1", Color("#f7f2ff")))
	content.add_child(_label("%s · %s LEFT · %d PTS PROJECTED" % [str(run.jam.title), _format_time(run.time_left), run.get_projected_score()], "Eyebrow", Color("#ffb03a")))
	content.add_child(style.hsep())
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 8)
	content.add_child(stats)
	stats.add_child(_chip("ENERGY %d" % int(run.energy), Color("#39e6ff")))
	stats.add_child(_chip("MIKA %d" % int(run.morale), Color("#ff4d9d")))
	stats.add_child(_chip("BUGS %d" % run.bugs.size(), Color("#ff5a5a")))
	stats.add_child(_chip("REQUIRED %d/%d" % [run.get_required_done(), run.get_required_total()], Color("#b6ff5c")))
	var resume := _primary("RESUME", Color("#b6ff5c"), 0)
	resume.pressed.connect(_resume_game)
	content.add_child(resume)
	var how := _button("HOW TO PLAY", Color("#39e6ff"), 0, 42)
	how.pressed.connect(func() -> void:
		_close_overlay()
		_open_how_to_play()
	)
	content.add_child(how)
	var settings := _button("SETTINGS & ACCESSIBILITY", Color("#ffb03a"), 0, 42)
	settings.pressed.connect(func() -> void:
		_close_overlay()
		_open_settings()
	)
	content.add_child(settings)
	var restart := _button("RESTART THIS JAM", Color("#9b7bff"), 0, 42)
	restart.pressed.connect(func() -> void:
		_close_overlay()
		_fade_to(_show_brief.bind(current_jam))
	)
	content.add_child(restart)
	var quit := _button("QUIT TO TITLE", Color("#ff5a5a"), 0, 42)
	quit.pressed.connect(func() -> void:
		_close_overlay()
		_fade_to(_show_title)
	)
	content.add_child(quit)
	content.add_child(_label("The clock is paused. The rivals are not. They never are.", "Small", Color("#7d70a8")))
	resume.grab_focus.call_deferred()


func _resume_game() -> void:
	_close_overlay()
	_paused = false
	AudioDirector.set_game_paused(false)
	AudioDirector.play_cue("ui.confirm")


func _open_settings() -> void:
	var content := _open_overlay("settings", 680.0)
	content.add_child(_label("SETTINGS", "H1", Color("#f7f2ff")))
	content.add_child(_label("Accessibility and audio. Changes save immediately.", "Small", Color("#b9aed6")))
	content.add_child(style.hsep())
	content.add_child(_label("AUDIO", "Eyebrow", Color("#ffb03a")))
	content.add_child(_volume_row("MUSIC", prefs.music_volume, func(value: float) -> void:
		prefs.music_volume = value
		_apply_audio_settings()
		prefs.save_prefs()
	))
	content.add_child(_volume_row("SOUND FX", prefs.sfx_volume, func(value: float) -> void:
		prefs.sfx_volume = value
		_apply_audio_settings()
		prefs.save_prefs()
	))
	content.add_child(_volume_row("UI", prefs.ui_volume, func(value: float) -> void:
		prefs.ui_volume = value
		_apply_audio_settings()
		prefs.save_prefs()
	))
	content.add_child(style.hsep())
	content.add_child(_label("ACCESSIBILITY", "Eyebrow", Color("#b6ff5c")))
	content.add_child(_check_row("Screen shake", prefs.screen_shake, func(value: bool) -> void:
		prefs.screen_shake = value
		style.screen_shake = value
		prefs.save_prefs()
	))
	content.add_child(_check_row("Reduced motion (no bob, shake, confetti spin)", prefs.reduced_motion, func(value: bool) -> void:
		prefs.reduced_motion = value
		style.reduced_motion = value
		fx.reduced = value
		prefs.save_prefs()
		_rebuild_current_screen.call_deferred()
	))
	content.add_child(_check_row("High contrast text and panels", prefs.high_contrast, func(value: bool) -> void:
		prefs.high_contrast = value
		style.high_contrast = value
		theme = style.make_theme()
		prefs.save_prefs()
	))
	content.add_child(_check_row("Colorblind meter patterns", prefs.colorblind, func(value: bool) -> void:
		prefs.colorblind = value
		style.colorblind = value
		prefs.save_prefs()
	))
	content.add_child(_wrapped("All core actions work with mouse, keyboard and gamepad. The bug board supports drag-and-drop, click-then-tool, number keys, and a gamepad-friendly tool picker.", "Small", Color("#b9aed6")))
	content.add_child(style.hsep())
	var replay := _button("REPLAY TUTORIAL ON NEXT RUN", Color("#39e6ff"), 0, 42)
	replay.pressed.connect(func() -> void:
		prefs.tutorial_done = false
		prefs.save_prefs()
		_on_toast("Tutorial will play on your next jam.", "#39e6ff")
	)
	content.add_child(replay)
	var reset := _button("RESET AUDIO & ACCESSIBILITY", Color("#ff5a5a"), 0, 38)
	reset.pressed.connect(func() -> void:
		prefs.music_volume = 72.0
		prefs.sfx_volume = 80.0
		prefs.ui_volume = 78.0
		prefs.screen_shake = true
		prefs.reduced_motion = false
		prefs.high_contrast = false
		prefs.colorblind = true
		style.reduced_motion = false
		style.high_contrast = false
		style.colorblind = true
		fx.reduced = false
		_apply_audio_settings()
		prefs.save_prefs()
		theme = style.make_theme()
		_open_settings()
	)
	content.add_child(reset)
	var close := _primary("DONE", Color("#b6ff5c"), 0)
	close.pressed.connect(_close_settings)
	content.add_child(close)


func _close_settings() -> void:
	_close_overlay()
	if current_screen == "game" and run != null and not run.ended:
		_paused = false
		AudioDirector.set_game_paused(false)
	_rebuild_current_screen.call_deferred()


func _volume_row(text: String, value: float, callback: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var label_node := _label(text, "SmallBold", Color("#f7f2ff"))
	label_node.custom_minimum_size.x = 100.0 * style.ui_scale
	row.add_child(label_node)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 26.0 * style.ui_scale
	row.add_child(slider)
	var value_label := _label("%d%%" % int(value), "SmallBold", Color("#39e6ff"))
	value_label.custom_minimum_size.x = 48.0
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)
	slider.value_changed.connect(func(new_value: float) -> void:
		value_label.text = "%d%%" % int(new_value)
		callback.call(new_value)
	)
	return row


func _check_row(text: String, value: bool, callback: Callable) -> Control:
	var row := HBoxContainer.new()
	var label_node := _label(text, "Body", Color("#f7f2ff"))
	label_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label_node)
	var check := CheckButton.new()
	check.button_pressed = value
	check.focus_mode = Control.FOCUS_ALL
	check.toggled.connect(func(new_value: bool) -> void: callback.call(new_value))
	row.add_child(check)
	return row


func _open_how_to_play() -> void:
	var content := _open_overlay("howto", 760.0)
	content.add_child(_label("HOW TO JAM", "H1", Color("#f7f2ff")))
	content.add_child(_label("A short guide to shipping something stupid and beautiful.", "Small", Color("#b9aed6")))
	content.add_child(style.hsep())
	content.add_child(_label("THE LOOP", "Eyebrow", Color("#39e6ff")))
	content.add_child(_wrapped("Pick a pitch, then build required features before the clock hits zero. Every feature costs time and energy and may spawn a bug. Bugs reduce stability; stability is a huge chunk of your final score. Post devlogs for hype and engagement. Keep Mika's morale up or your build quality tanks.", "Body", Color("#e8e0ff")))
	content.add_child(_label("CONTROLS", "Eyebrow", Color("#ffb03a")))
	content.add_child(_wrapped("Mouse: click feature cards and work actions. Drag bug cards onto the matching tool. Double-click a bug (or press T) to open the tool picker.", "Body", Color("#e8e0ff")))
	content.add_child(_wrapped("Keyboard: Q / W / E build features. 1–5 use tools on the selected bug. [ and ] cycle bugs. A refactor, S test, D polish, F devlog, Z rest, X encourage, C celebrate, V coffee, B crunch. SPACE ship. ESC pause.", "Body", Color("#e8e0ff")))
	content.add_child(_wrapped("Gamepad: D-pad / left stick moves focus. A activates. X opens the tool picker for the selected bug. LB / RB cycle bugs. Y ships. Start pauses.", "Body", Color("#e8e0ff")))
	content.add_child(_label("BUG TRIAGE", "Eyebrow", Color("#ff5a5a")))
	content.add_child(_wrapped("Each bug type has one matching tool: Logic → Stack Trace, Visual → Frame Debugger, Audio → Mute Button, Crash → Crash Helmet, Weird → Rubber Duck. A wrong tool raises severity, costs extra time and morale, and can spawn another bug.", "Body", Color("#e8e0ff")))
	content.add_child(_label("SCORING", "Eyebrow", Color("#b6ff5c")))
	content.add_child(_wrapped("Final score combines feature completeness, stability, polish, hype, team energy/morale and devlog engagement, plus an early-submission bonus and penalties for severe bugs and crashes. Rank is compared against three rival teams. Multiple endings, from Legendary Hit to The Clock Wins.", "Body", Color("#e8e0ff")))
	content.add_child(_label("TEAM CARE", "Eyebrow", Color("#ff4d9d")))
	content.add_child(_wrapped("Rest restores energy. Encourage restores Mika's morale. Celebrate when the vertical slice is done. Coffee is a bargain with your conscience. Crunch mode makes actions faster but drains energy and morale fast. Ship when you're ready, or when the clock makes the decision for you.", "Body", Color("#e8e0ff")))
	content.add_child(style.hsep())
	var replay := _button("REPLAY TUTORIAL ON NEXT RUN", Color("#39e6ff"), 0, 42)
	replay.pressed.connect(func() -> void:
		prefs.tutorial_done = false
		prefs.save_prefs()
		_on_toast("Tutorial will play on your next jam.", "#39e6ff")
	)
	content.add_child(replay)
	var close := _primary("GOT IT", Color("#b6ff5c"), 0)
	close.pressed.connect(func() -> void:
		_close_overlay()
		if current_screen == "game" and run != null and not run.ended:
			_paused = false
			AudioDirector.set_game_paused(false)
	)
	content.add_child(close)


func _open_credits() -> void:
	var content := _open_overlay("credits", 560.0)
	content.add_child(_label("CREDITS", "H1", Color("#f7f2ff")))
	content.add_child(_wrapped("JAMMED! — A Game Jam Sprint\n\nA tiny management game about making tiny games. Team Half-Baked is fictional. The deadlines are fictional. The feeling of shipping at 3 AM is very real.", "Body", Color("#e8e0ff")))
	content.add_child(style.hsep())
	content.add_child(_label("CODE, ART, MUSIC & TEXT", "Eyebrow", Color("#39e6ff")))
	content.add_child(_wrapped("Created originally for this project. Every character, icon, background, sound and line of text is original. No licensed IP, no third-party game assets, no real energy-drink sponsors.", "Body", Color("#e8e0ff")))
	content.add_child(_label("WITH THANKS", "Eyebrow", Color("#ff4d9d")))
	content.add_child(_wrapped("To every jammer who has ever shipped a beautiful mess with a friend, and to every rubber duck that has listened to a bug report at 4 AM.", "Body", Color("#e8e0ff")))
	var close := _primary("CLOSE", Color("#b6ff5c"), 0)
	close.pressed.connect(_close_overlay)
	content.add_child(close)


func _open_jam_select() -> void:
	var content := _open_overlay("jamselect", 660.0)
	content.add_child(_label("JAM SELECT", "H1", Color("#f7f2ff")))
	content.add_child(_wrapped("Pick any jam you've unlocked. Later jams are harder, longer, and more chaotic. Your best score is saved locally.", "Small", Color("#b9aed6")))
	content.add_child(style.hsep())
	for i in JamData.jam_count():
		var jam := JamData.get_jam(i)
		var unlocked := i <= prefs.campaign_unlocked
		var best := int(prefs.campaign_best[i])
		var text := "JAM %d · %s\n%s%s" % [i + 1, str(jam.title), "BEST %d" % best if best > 0 else "NOT PLAYED YET", "" if unlocked else "  ·  LOCKED"]
		var button_node := _button(text, Color(str(jam.accent)) if unlocked else Color("#3b2d6b"), 0, 64, 14)
		button_node.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button_node.disabled = not unlocked
		button_node.pressed.connect(func() -> void:
			_close_overlay()
			_fade_to(_show_brief.bind(i))
		)
		content.add_child(button_node)
	var close := _button("CANCEL", Color("#9b7bff"), 0, 40)
	close.pressed.connect(_close_overlay)
	content.add_child(close)


# ---------------------------------------------------------------- events

func _on_event_opened(event: Dictionary) -> void:
	if run == null:
		return
	_close_overlay()
	_paused = true
	var content := _open_overlay("event", 700.0)
	var top := HBoxContainer.new()
	content.add_child(top)
	top.add_child(_chip("EVENT", Color("#ff4d9d"), 12))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	top.add_child(_label("THE CLOCK IS PAUSED. CHOOSE.", "Eyebrow", Color("#ffb03a")))
	content.add_child(_label(str(event.get("title", "Something Happened")), "H2", Color("#f7f2ff")))
	content.add_child(_label("FROM: %s" % str(event.get("speaker", "System")).to_upper(), "SmallBold", Color("#39e6ff")))
	content.add_child(_wrapped(str(event.get("body", "")), "Body", Color("#e8e0ff")))
	content.add_child(style.hsep())
	var choices: Array = event.get("choices", [])
	for i in choices.size():
		var choice: Dictionary = choices[i]
		var accent := Color("#39e6ff")
		if i == 0:
			accent = Color("#ff4d9d")
		elif i == 1:
			accent = Color("#b6ff5c")
		else:
			accent = Color("#ffb03a")
		var button_node := _button("%d · %s\n%s\n%s" % [i + 1, str(choice.label), str(choice.detail), _format_effects(choice.get("effects", {}))], accent, 0, 76, 12)
		button_node.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button_node.pressed.connect(_resolve_event.bind(i))
		content.add_child(button_node)
	content.add_child(_label("No wrong answers. Only consequences.", "Small", Color("#7d70a8")))
	AudioDirector.play_cue("jam.event")
	if content.get_child_count() > 4:
		var first_choice: Control = content.get_child(5) as Control
		if first_choice != null:
			first_choice.grab_focus.call_deferred()


func _resolve_event(index: int) -> void:
	if run == null or not run.event_open:
		return
	if run.resolve_event(index):
		_close_overlay()
		_paused = false
		AudioDirector.set_game_paused(false)
		AudioDirector.play_cue("jam.event")
		_shake(5.0)


func _on_event_closed() -> void:
	if overlay_kind == "event":
		_close_overlay()
	_paused = false
	AudioDirector.set_game_paused(false)


# ---------------------------------------------------------------- ship & results

func _open_ship_confirm() -> void:
	if run == null or run.ended:
		return
	if not run.can_ship():
		_on_toast("Finish all required features first, or reach polish phase.", "#ff5a5a")
		AudioDirector.play_cue("ui.cancel")
		return
	_paused = true
	AudioDirector.set_game_paused(true)
	var content := _open_overlay("ship", 620.0)
	content.add_child(_label("SHIP IT?", "H1", Color("#ffe066")))
	content.add_child(_wrapped("This is the part where the game becomes real. The judges will score the build as it is right now — bugs and all.", "Body", Color("#e8e0ff")))
	content.add_child(style.hsep())
	var grid := GridContainer.new()
	grid.columns = 2
	content.add_child(grid)
	grid.add_child(_label("REQUIRED FEATURES", "SmallBold", Color("#b9aed6")))
	grid.add_child(_label("%d / %d" % [run.get_required_done(), run.get_required_total()], "SmallBold", Color("#b6ff5c")))
	grid.add_child(_label("STABILITY", "SmallBold", Color("#b9aed6")))
	grid.add_child(_label("%d%%" % int(run.get_stability()), "SmallBold", Color("#9b7bff")))
	grid.add_child(_label("OPEN BUGS", "SmallBold", Color("#b9aed6")))
	grid.add_child(_label("%d" % run.bugs.size(), "SmallBold", Color("#ff5a5a")))
	grid.add_child(_label("PROJECTED SCORE", "SmallBold", Color("#b9aed6")))
	grid.add_child(_label("%d PTS" % run.get_projected_score(), "SmallBold", Color("#39e6ff")))
	grid.add_child(_label("TIME LEFT", "SmallBold", Color("#b9aed6")))
	grid.add_child(_label(_format_time(run.time_left), "SmallBold", Color("#ffb03a")))
	if run.get_required_done() < run.get_required_total():
		content.add_child(_wrapped("Warning: required features are missing. The judges will call the game 'a bold prototype'. That is not a compliment.", "Small", Color("#ff5a5a")))
	else:
		content.add_child(_wrapped("All required features are in. Mika is already practicing her acceptance speech.", "Small", Color("#b6ff5c")))
	var confirm := _primary("SHIP IT!", Color("#ffe066"), 0)
	confirm.pressed.connect(_confirm_ship)
	content.add_child(confirm)
	var keep := _button("KEEP WORKING", Color("#39e6ff"), 0, 42)
	keep.pressed.connect(func() -> void:
		_close_overlay()
		_paused = false
		AudioDirector.set_game_paused(false)
	)
	content.add_child(keep)
	confirm.grab_focus.call_deferred()


func _confirm_ship() -> void:
	_close_overlay()
	_paused = false
	AudioDirector.set_game_paused(false)
	AudioDirector.play_cue("jam.ship")
	_shake(7.0)
	fx.burst("confetti", size * 0.5, 1.4)
	run.ship()


func _on_finished(result: Dictionary) -> void:
	if run == null:
		return
	_results_shown_for = current_jam
	prefs.record_jam(current_jam, int(result.get("score", 0)))
	var missed := bool(result.get("missed", false))
	AudioDirector.play_cue("game.defeat" if missed else "game.victory")
	fx.burst("crash" if missed else "confetti", size * 0.5, 1.5)
	_shake(10.0)
	await get_tree().create_timer(1.0).timeout
	if run == null or run.result != result:
		return
	_show_results(result)


func _show_results(result: Dictionary) -> void:
	current_screen = "results"
	_paused = false
	_close_overlay()
	_clear(screen_host)
	var ending: Dictionary = result.get("ending", JamData.get_ending("glitch"))
	var ending_color := Color(str(ending.get("color", "#b6ff5c")))
	bg.accent = ending_color
	bg.accent2 = Color("#ff4d9d")
	bg.final_stretch = false
	var margin := _margin_root(14.0)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_col)
	title_col.add_child(_label("JAM %d COMPLETE" % (current_jam + 1), "Eyebrow", Color("#ffb03a")))
	title_col.add_child(_label(str(result.get("jam_title", "JAMMED!")), "H1", Color("#f7f2ff")))
	title_col.add_child(_label("PITCH: %s" % str(result.get("pitch", "No pitch")).to_upper(), "SmallBold", Color("#39e6ff")))
	var score_col := VBoxContainer.new()
	header.add_child(score_col)
	var score_label := _label(str(result.get("score", 0)), "Title", ending_color)
	score_label.add_theme_font_size_override("font_size", int(64.0 * style.ui_scale))
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score_col.add_child(score_label)
	score_col.add_child(_label("FINAL SCORE", "Eyebrow", Color("#b9aed6")))
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 360.0 * style.ui_scale
	left.add_theme_constant_override("separation", 6)
	body.add_child(left)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", style.panel_style(Color(ending_color, 0.14), ending_color, 20, 3, 8.0))
	badge.custom_minimum_size = Vector2(0, 132.0 * style.ui_scale)
	left.add_child(badge)
	var badge_center := CenterContainer.new()
	badge.add_child(badge_center)
	var grade := _label(str(result.get("grade", "C")), "Title", ending_color)
	grade.add_theme_font_size_override("font_size", int(88.0 * style.ui_scale))
	grade.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	grade.add_theme_constant_override("outline_size", 6)
	badge_center.add_child(grade)
	left.add_child(_label(str(ending.get("title", "GLITCHY BUT LOVABLE")), "H2", ending_color))
	left.add_child(_label(str(ending.get("subtitle", "")), "SmallBold", Color("#b9aed6")))
	left.add_child(_wrapped(str(ending.get("body", "")), "Body", Color("#e8e0ff")))
	var rank_panel := _panel(Color(0.05, 0.04, 0.12, 0.9), ending_color, 9)
	left.add_child(rank_panel)
	var rank_col := VBoxContainer.new()
	rank_panel.add_child(rank_col)
	rank_col.add_child(_label("PLACED #%d OF 4" % int(result.get("rank", 4)), "H3", ending_color))
	var rankings: Array = result.get("rankings", [])
	for row: Dictionary in rankings:
		var line := HBoxContainer.new()
		var pos := _label("#%d" % (rankings.find(row) + 1), "SmallBold", Color("#b9aed6"))
		pos.custom_minimum_size.x = 30.0
		line.add_child(pos)
		var name_label := _label(str(row.name), "SmallBold", Color(str(row.color)))
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(name_label)
		if str(row.id) == "player":
			line.add_child(_chip("YOU", ending_color, 9))
		line.add_child(_label("%d" % int(row.score), "SmallBold", Color("#f7f2ff")))
		rank_col.add_child(line)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	body.add_child(right)
	var stat_panel := _panel(Color(0.05, 0.04, 0.12, 0.9), Color("#39e6ff", 0.35), 9)
	right.add_child(stat_panel)
	var stat_grid := GridContainer.new()
	stat_grid.columns = 3
	stat_grid.add_theme_constant_override("h_separation", 14)
	stat_grid.add_theme_constant_override("v_separation", 6)
	stat_panel.add_child(stat_grid)
	var stats := [
		["FEATURES", "%d/%d" % [int(result.get("required_done", 0)), int(result.get("required_total", 0))]],
		["STABILITY", "%d%%" % int(result.get("stability", 0))],
		["POLISH", "%d%%" % int(result.get("polish", 0))],
		["HYPE", "%d%%" % int(result.get("hype", 0))],
		["TEAM", "%d/%d" % [int(result.get("energy", 0)), int(result.get("morale", 0))]],
		["ENGAGEMENT", "%d%%" % int(result.get("engagement", 0))],
		["DEVLOGS", "%d" % int(result.get("devlogs", 0))],
		["BUGS FIXED", "%d" % int(result.get("bugs_fixed", 0))],
		["CRASHES", "%d" % int(result.get("crashes", 0))],
	]
	for stat: Array in stats:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", -2)
		cell.add_child(_label(str(stat[0]), "Eyebrow", Color("#7d70a8")))
		cell.add_child(_label(str(stat[1]), "H3", Color("#f7f2ff")))
		stat_grid.add_child(cell)
	var post_panel := _panel(Color(0.05, 0.04, 0.12, 0.9), Color("#ffb03a", 0.4), 9)
	right.add_child(post_panel)
	var post_col := VBoxContainer.new()
	post_panel.add_child(post_col)
	post_col.add_child(_label("POSTMORTEM", "Eyebrow", Color("#ffb03a")))
	post_col.add_child(_wrapped(str(result.get("postmortem", "")), "Small", Color("#e8e0ff")))
	var mika_quote := _panel(Color(0.05, 0.04, 0.12, 0.9), Color("#ff4d9d", 0.4), 9)
	right.add_child(mika_quote)
	var quote_row := HBoxContainer.new()
	mika_quote.add_child(quote_row)
	var result_mika := MikaAvatar.new()
	result_mika.custom_minimum_size = Vector2(68, 68)
	result_mika.expression = "sleepy" if bool(result.get("missed", false)) else "excited"
	result_mika.base_expression = "happy"
	result_mika.accent = Color("#ff4d9d")
	result_mika.reduced = prefs.reduced_motion
	quote_row.add_child(result_mika)
	var quote := _wrapped("MIKA: “%s”" % str(result.get("mika_quote", "")), "Body", Color("#f7f2ff"))
	quote.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	quote_row.add_child(quote)
	if prefs.campaign_complete():
		var campaign := prefs.campaign_ending()
		var campaign_panel := _panel(Color(0.06, 0.05, 0.14, 0.95), Color("#b6ff5c", 0.6), 10)
		root.add_child(campaign_panel)
		var campaign_col := VBoxContainer.new()
		campaign_panel.add_child(campaign_col)
		campaign_col.add_child(_label("CAMPAIGN COMPLETE", "Eyebrow", Color("#b6ff5c")))
		campaign_col.add_child(_label(str(campaign.get("title", "JAM LEGENDS")), "H2", Color("#b6ff5c")))
		campaign_col.add_child(_wrapped(str(campaign.get("body", "")), "Body", Color("#e8e0ff")))
		campaign_col.add_child(_label("BEST SCORES: %d · %d · %d  (TOTAL %d)" % [int(prefs.campaign_best[0]), int(prefs.campaign_best[1]), int(prefs.campaign_best[2]), prefs.campaign_total()], "SmallBold", Color("#ffb03a")))
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	root.add_child(buttons)
	var title_button := _button("TITLE", Color("#9b7bff"), 140, 46)
	title_button.pressed.connect(func() -> void: _fade_to(_show_title))
	buttons.add_child(title_button)
	var retry := _button("RETRY THIS JAM", Color("#39e6ff"), 180, 46)
	retry.pressed.connect(_quick_restart)
	buttons.add_child(retry)
	var spacer_buttons := Control.new()
	spacer_buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(spacer_buttons)
	if current_jam < JamData.jam_count() - 1:
		var next := _primary("NEXT JAM →", Color("#b6ff5c"), 200)
		next.custom_minimum_size.y = 50.0 * style.ui_scale
		next.pressed.connect(func() -> void: _fade_to(_show_brief.bind(current_jam + 1)))
		buttons.add_child(next)
		next.grab_focus.call_deferred()
	else:
		var again := _primary("PLAY AGAIN", Color("#b6ff5c"), 200)
		again.custom_minimum_size.y = 50.0 * style.ui_scale
		again.pressed.connect(func() -> void: _fade_to(_show_brief.bind(0)))
		buttons.add_child(again)
		again.grab_focus.call_deferred()
	_set_screen(margin)


func _quick_restart() -> void:
	if selected_pitch < 0:
		_fade_to(_show_brief.bind(current_jam))
		return
	run = JamRun.new()
	run.setup(current_jam, false)
	_connect_run()
	run.begin_with_pitch(selected_pitch)
	_fade_to(func() -> void:
		_build_game_screen()
		_refresh_hud()
	)


# ---------------------------------------------------------------- tutorial

func _start_tutorial() -> void:
	if prefs.tutorial_done:
		return
	tutorial_active = true
	tutorial_step = 0
	_render_tutorial()


func _render_tutorial() -> void:
	if not tutorial_active:
		return
	_close_overlay()
	var content := _open_overlay("tutorial", 640.0, false)
	var top := HBoxContainer.new()
	content.add_child(top)
	top.add_child(_chip("TUTORIAL %d/%d" % [tutorial_step + 1, TUTORIAL_STEPS.size()], Color("#39e6ff"), 11))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	top.add_child(_label("CLOCK PAUSED", "Eyebrow", Color("#ffb03a")))
	var step: Dictionary = TUTORIAL_STEPS[tutorial_step]
	content.add_child(_label(str(step.title), "H1", Color("#f7f2ff")))
	content.add_child(_wrapped(str(step.body), "Body", Color("#e8e0ff")))
	content.add_child(style.spacer(2))
	var dots := HBoxContainer.new()
	dots.add_theme_constant_override("separation", 5)
	for i in TUTORIAL_STEPS.size():
		var dot := _chip("●", Color("#39e6ff") if i <= tutorial_step else Color("#3b2d6b"), 10)
		dots.add_child(dot)
	content.add_child(dots)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 6)
	content.add_child(buttons)
	var skip := _button("SKIP TUTORIAL", Color("#9b7bff"), 150, 40)
	skip.pressed.connect(_finish_tutorial)
	buttons.add_child(skip)
	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(spacer2)
	var next := _primary("NEXT →" if tutorial_step < TUTORIAL_STEPS.size() - 1 else "LET'S JAM!", Color("#b6ff5c"), 180)
	next.pressed.connect(_tutorial_next)
	buttons.add_child(next)
	next.grab_focus.call_deferred()


func _tutorial_next() -> void:
	tutorial_step += 1
	if tutorial_step >= TUTORIAL_STEPS.size():
		_finish_tutorial()
	else:
		_render_tutorial()


func _finish_tutorial() -> void:
	tutorial_active = false
	prefs.tutorial_done = true
	prefs.save_prefs()
	_close_overlay()
	_on_toast("Tutorial complete. The clock starts now.", "#b6ff5c")
	AudioDirector.play_cue("ui.confirm")


# ---------------------------------------------------------------- signals

func _on_phase_changed(_phase_id: String, phase_name: String) -> void:
	_on_toast("PHASE: %s" % phase_name, "#ffb03a")
	AudioDirector.play_cue("jam.phase")
	_shake(5.0)
	_hud_dirty = true


func _on_warning(seconds_left: int) -> void:
	if seconds_left <= 20:
		_shake(6.0)
		fx.burst("warning", Vector2(size.x * 0.5, 60.0), 0.8)
	_on_toast("%d SECONDS LEFT" % seconds_left, "#ff5a5a")
	AudioDirector.play_cue("jam.tick", 0.9)


func _on_toast(text: String, color: String) -> void:
	if toast_box == null:
		return
	while toast_box.get_child_count() >= 4:
		var oldest: Node = toast_box.get_child(0)
		toast_box.remove_child(oldest)
		oldest.queue_free()
	var toast_color := Color(color) if Color.html_is_valid(color) else Color("#39e6ff")
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style.panel_style(Color(0.04, 0.03, 0.1, 0.95), toast_color, 7, 1, 8.0))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label_node := _wrapped(text, "SmallBold", Color("#f7f2ff"))
	label_node.custom_minimum_size.x = 300.0 * style.ui_scale
	label_node.add_theme_font_size_override("font_size", int(11.0 * style.ui_scale))
	panel.add_child(label_node)
	toast_box.add_child(panel)
	panel.modulate.a = 0.0
	var tween := panel.create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.12)
	tween.tween_interval(3.2)
	tween.tween_property(panel, "modulate:a", 0.0, 0.3)
	tween.tween_callback(panel.queue_free)


func _on_mika_says(text: String, mood: String) -> void:
	_base_mood = mood
	if speech_label != null and is_instance_valid(speech_label):
		speech_label.text = text
		_speech_timer = 6.0
	if mika != null and is_instance_valid(mika):
		var expression := mood
		if expression == "chaotic":
			expression = "shock"
		mika.react(expression, 2.2)
	AudioDirector.play_cue("jam.morale" if mood in ["happy", "excited"] else "ui.cancel")


func _mika_idle_line() -> String:
	if run == null:
		return "Let's make something stupid and beautiful."
	if run.get_mika_mood() == "exhausted":
		return "I'm fine. I'm just staring at the ceiling for a second."
	if run.get_mika_mood() == "worried":
		return "We can fix it. We can fix it. We can fix it."
	if run.get_mika_mood() == "hyped":
		return "The feed is eating this up. We're so back."
	if run.crunch:
		return "I can smell colors. That's normal, right?"
	return "Okay. New information. We adapt."


func _on_fx(kind: String, strength: float) -> void:
	if fx == null:
		return
	var at := size * 0.5
	match kind:
		"build":
			if feature_box != null:
				at = feature_box.global_position + feature_box.size * 0.5
		"bug", "wrong":
			if bug_grid != null:
				at = bug_grid.global_position + bug_grid.size * 0.5
		"fix":
			if bug_grid != null:
				at = bug_grid.global_position + bug_grid.size * 0.5
		"coffee":
			if mika != null:
				at = mika.global_position + mika.size * 0.5
		"hearts":
			if mika != null:
				at = mika.global_position + mika.size * 0.5
	fx.burst(kind, at, strength)
	if kind in ["build", "fix", "crash", "wrong", "phase"]:
		_shake(4.0 * strength)
	if kind == "bug":
		AudioDirector.play_cue("jam.bug")
	elif kind == "fix":
		AudioDirector.play_cue("jam.fix")
	elif kind == "wrong":
		AudioDirector.play_cue("jam.wrong")
	elif kind == "crash":
		AudioDirector.play_cue("jam.crash")
		_shake(10.0 * strength)
	elif kind == "build":
		AudioDirector.play_cue("jam.build")
	elif kind == "phase":
		AudioDirector.play_cue("jam.phase")


func _on_rival_event(rival_name: String, text: String) -> void:
	if rival_feed_label != null:
		rival_feed_label.text = "%s: %s" % [rival_name, text]
	_on_toast("%s — %s" % [rival_name, text], "#9b7bff")
	AudioDirector.play_cue("jam.rival")


func _shake(amount: float) -> void:
	if prefs.screen_shake and not prefs.reduced_motion:
		_shake_strength = maxf(_shake_strength, amount)


# ---------------------------------------------------------------- audio & input

func _apply_audio_settings() -> void:
	_set_bus_volume("Music", prefs.music_volume)
	_set_bus_volume("SFX", prefs.sfx_volume)
	_set_bus_volume("UI", prefs.ui_volume)


func _ensure_music() -> void:
	if not AudioDirector.is_unlocked():
		return
	var desired := ""
	if current_screen == "title":
		desired = "music.title"
	elif current_screen == "game" and run != null and not run.ended:
		desired = "music.gameplay"
	if desired.is_empty():
		return
	if AudioDirector.get_current_music() != desired:
		AudioDirector.play_music(desired)


func _set_bus_volume(bus_name: String, value: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.001, value / 100.0)))


func _ensure_input_actions() -> void:
	_add_action("jam_pause", [KEY_ESCAPE], [JOY_BUTTON_START])
	_add_action("jam_ship", [KEY_SPACE], [JOY_BUTTON_Y])
	_add_action("jam_tool_picker", [KEY_T], [JOY_BUTTON_X])
	_add_action("jam_prev_bug", [KEY_BRACKETLEFT], [JOY_BUTTON_LEFT_SHOULDER])
	_add_action("jam_next_bug", [KEY_BRACKETRIGHT], [JOY_BUTTON_RIGHT_SHOULDER])
	# Space is reserved for SHIP, so ui_accept is Enter / gamepad A only.
	if InputMap.has_action("ui_accept"):
		InputMap.action_erase_events("ui_accept")
		var enter := InputEventKey.new()
		enter.physical_keycode = KEY_ENTER
		InputMap.action_add_event("ui_accept", enter)
		var pad := InputEventJoypadButton.new()
		pad.button_index = JOY_BUTTON_A
		InputMap.action_add_event("ui_accept", pad)


func _add_action(action: String, keys: Array, buttons: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key: int in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
	for button: int in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		InputMap.action_add_event(action, event)


func _cycle_bug(direction: int) -> void:
	if run == null or run.bugs.is_empty():
		return
	var index := 0
	for i in run.bugs.size():
		if str(run.bugs[i].id) == selected_bug_id:
			index = i
			break
	index = posmod(index + direction, run.bugs.size())
	_on_bug_selected(str(run.bugs[index].id))


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_Q, KEY_W, KEY_E]:
			if current_screen == "game" and run != null and not run.ended and not _paused and overlay_kind == "":
				var index: int = [KEY_Q, KEY_W, KEY_E].find(event.physical_keycode)
				if index >= 0 and index < run.hand.size():
					_on_feature_chosen(str(run.hand[index].id))
					get_viewport().set_input_as_handled()
				return
		if event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_5:
			if current_screen == "game" and run != null and not run.ended and not _paused and overlay_kind == "":
				var tool_index: int = int(event.physical_keycode) - int(KEY_1)
				if tool_index < JamData.TOOLS.size():
					_on_tool_clicked(str(JamData.TOOLS[tool_index].id))
					get_viewport().set_input_as_handled()
				return
		if current_screen == "game" and run != null and not run.ended and not _paused and overlay_kind == "":
			match event.physical_keycode:
				KEY_A:
					_on_action_button("refactor")
				KEY_S:
					_on_action_button("test")
				KEY_D:
					_on_action_button("polish")
				KEY_F:
					_on_action_button("devlog")
				KEY_Z:
					_on_action_button("rest")
				KEY_X:
					_on_action_button("encourage")
				KEY_C:
					_on_action_button("celebrate")
				KEY_V:
					_drink_coffee()
				KEY_B:
					_toggle_crunch()
				KEY_T:
					_open_tool_picker()
				KEY_BRACKETLEFT:
					_cycle_bug(-1)
				KEY_BRACKETRIGHT:
					_cycle_bug(1)
				KEY_SPACE:
					_open_ship_confirm()
			if event.physical_keycode in [KEY_A, KEY_S, KEY_D, KEY_F, KEY_Z, KEY_X, KEY_C, KEY_V, KEY_B, KEY_T, KEY_BRACKETLEFT, KEY_BRACKETRIGHT, KEY_SPACE]:
				get_viewport().set_input_as_handled()
	# Gamepad and action-map shortcuts.
	if event.is_action_pressed("jam_pause"):
		if current_screen == "game":
			_toggle_pause()
			get_viewport().set_input_as_handled()
		elif current_screen == "brief":
			_fade_to(_show_title)
			get_viewport().set_input_as_handled()
		elif overlay_kind != "":
			_close_overlay()
			get_viewport().set_input_as_handled()
	elif current_screen == "game" and run != null and not run.ended and not _paused and overlay_kind == "":
		if event.is_action_pressed("jam_ship"):
			_open_ship_confirm()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("jam_tool_picker"):
			_open_tool_picker()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("jam_prev_bug"):
			_cycle_bug(-1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("jam_next_bug"):
			_cycle_bug(1)
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if current_screen == "game":
			_toggle_pause()
			get_viewport().set_input_as_handled()
		elif overlay_kind != "":
			_close_overlay()
			get_viewport().set_input_as_handled()
		elif current_screen == "brief":
			_fade_to(_show_title)
			get_viewport().set_input_as_handled()
