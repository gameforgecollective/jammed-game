class_name JamStyle
extends RefCounted
## Shared palette, typography and control factories for JAMMED!'s neon studio look.

const FONT_TITLE := preload("res://assets/template/fonts/display/generic_title.tres")
const FONT_HEADING := preload("res://assets/template/fonts/display/generic_heading.tres")
const FONT_EYEBROW := preload("res://assets/template/fonts/display/generic_eyebrow.tres")
const FONT_BODY := preload("res://assets/template/fonts/ui_regular.tres")
const FONT_MEDIUM := preload("res://assets/template/fonts/ui_medium.tres")
const FONT_BOLD := preload("res://assets/template/fonts/ui_bold.tres")

# Default palette: deep jam-room navy with hot neon accents.
const BG := Color("#0c0a1c")
const BG2 := Color("#15102e")
const PANEL := Color("#171331")
const PANEL_HI := Color("#211a44")
const BORDER := Color("#3b2d6b")
const TEXT := Color("#f7f2ff")
const MUTED := Color("#b9aed6")
const SUBTLE := Color("#7d70a8")
const PINK := Color("#ff4d9d")
const CYAN := Color("#39e6ff")
const LIME := Color("#b6ff5c")
const ORANGE := Color("#ffb03a")
const RED := Color("#ff5a5a")
const PURPLE := Color("#9b7bff")
const YELLOW := Color("#ffe066")

var ui_scale := 1.0
var compact := false
var reduced_motion := false
var high_contrast := false
var colorblind := true
var screen_shake := true


static func create() -> JamStyle:
	return JamStyle.new()


func panel_color() -> Color:
	return Color("#05040d") if high_contrast else PANEL


func panel_hi_color() -> Color:
	return Color("#0c0a18") if high_contrast else PANEL_HI


func border_color() -> Color:
	return Color("#ffffff") if high_contrast else BORDER


func text_color() -> Color:
	return Color.WHITE if high_contrast else TEXT


func muted_color() -> Color:
	return Color("#e6ddff") if high_contrast else MUTED


func make_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font = FONT_BODY
	theme.default_font_size = int(round(15.0 * ui_scale))
	_add_variation(theme, "Title", FONT_TITLE, int(round(64.0 * ui_scale)), text_color())
	_add_variation(theme, "H1", FONT_TITLE, int(round(34.0 * ui_scale)), text_color())
	_add_variation(theme, "H2", FONT_HEADING, int(round(22.0 * ui_scale)), text_color())
	_add_variation(theme, "H3", FONT_HEADING, int(round(17.0 * ui_scale)), text_color())
	_add_variation(theme, "Eyebrow", FONT_EYEBROW, int(round(11.0 * ui_scale)), muted_color())
	_add_variation(theme, "Body", FONT_BODY, int(round(15.0 * ui_scale)), text_color())
	_add_variation(theme, "BodyBold", FONT_BOLD, int(round(15.0 * ui_scale)), text_color())
	_add_variation(theme, "Small", FONT_BODY, int(round(12.0 * ui_scale)), muted_color())
	_add_variation(theme, "SmallBold", FONT_BOLD, int(round(12.0 * ui_scale)), text_color())
	_add_variation(theme, "Mono", FONT_MEDIUM, int(round(14.0 * ui_scale)), text_color())
	_add_variation(theme, "Big", FONT_TITLE, int(round(42.0 * ui_scale)), text_color())
	_add_variation(theme, "Clock", FONT_TITLE, int(round(46.0 * ui_scale)), text_color())
	_add_variation(theme, "Meter", FONT_HEADING, int(round(14.0 * ui_scale)), text_color())
	theme.set_stylebox("panel", "PanelContainer", panel_style(panel_color(), border_color()))
	theme.set_stylebox("panel", "Panel", panel_style(panel_color(), border_color()))
	theme.set_color("font_color", "Label", text_color())
	theme.set_font("font", "Label", FONT_BODY)
	theme.set_font_size("font_size", "Label", int(round(15.0 * ui_scale)))
	theme.set_stylebox("normal", "Button", button_style(Color("#1d1740"), Color("#4b3a86"), CYAN))
	theme.set_stylebox("hover", "Button", button_style(Color("#2a2158"), CYAN, CYAN))
	theme.set_stylebox("pressed", "Button", button_style(Color("#120e28"), CYAN, CYAN))
	theme.set_stylebox("focus", "Button", focus_style(CYAN))
	theme.set_stylebox("disabled", "Button", button_style(Color("#121022"), Color("#2c2550"), Color.TRANSPARENT))
	theme.set_color("font_color", "Button", text_color())
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_focus_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", CYAN)
	theme.set_color("font_disabled_color", "Button", Color("#665c8a"))
	theme.set_font("font", "Button", FONT_BOLD)
	theme.set_font_size("font_size", "Button", int(round(14.0 * ui_scale)))
	theme.set_stylebox("panel", "TooltipPanel", panel_style(Color("#0b0818"), CYAN, 6, 1, 10.0))
	theme.set_color("font_color", "TooltipLabel", text_color())
	theme.set_font_size("font_size", "TooltipLabel", int(round(13.0 * ui_scale)))
	theme.set_font("font", "TooltipLabel", FONT_BODY)
	theme.set_constant("separation", "VBoxContainer", int(round(8.0 * ui_scale)))
	theme.set_constant("separation", "HBoxContainer", int(round(8.0 * ui_scale)))
	theme.set_constant("h_separation", "GridContainer", int(round(8.0 * ui_scale)))
	theme.set_constant("v_separation", "GridContainer", int(round(8.0 * ui_scale)))
	return theme


func _add_variation(theme: Theme, name: String, font: Font, size: int, color: Color) -> void:
	theme.set_type_variation(name, "Label")
	theme.set_font("font", name, font)
	theme.set_font_size("font_size", name, size)
	theme.set_color("font_color", name, color)


func panel_style(bg: Color = PANEL, border: Color = BORDER, radius: int = 12, width: int = 1, pad: float = 12.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = pad
	style.content_margin_right = pad
	style.content_margin_top = pad
	style.content_margin_bottom = pad
	style.anti_aliasing = true
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0.0, 3.0)
	return style


func button_style(bg: Color, border: Color, glow: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12.0 * ui_scale
	style.content_margin_right = 12.0 * ui_scale
	style.content_margin_top = 7.0 * ui_scale
	style.content_margin_bottom = 7.0 * ui_scale
	if glow.a > 0.0:
		style.shadow_color = Color(glow, 0.25)
		style.shadow_size = 7
		style.shadow_offset = Vector2(0.0, 0.0)
	return style


func focus_style(color: Color = CYAN) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color.TRANSPARENT
	style.border_color = color
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_expand_margin_all(3.0)
	style.shadow_color = Color(color, 0.5)
	style.shadow_size = 6
	return style


func label(text: String, variation: String = "Body", color: Color = TEXT) -> Label:
	var result := Label.new()
	result.text = text
	result.theme_type_variation = variation
	result.add_theme_color_override("font_color", color)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


func wrapped_label(text: String, variation: String = "Body", color: Color = TEXT) -> Label:
	var result := label(text, variation, color)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return result


func button(text: String, accent: Color = CYAN, min_width: float = 0.0, font_size: int = 0) -> Button:
	var result := Button.new()
	result.text = text
	result.focus_mode = Control.FOCUS_ALL
	result.custom_minimum_size = Vector2(min_width, 42.0 * ui_scale)
	result.add_theme_stylebox_override("normal", button_style(Color("#1d1740"), Color(accent, 0.55), Color.TRANSPARENT))
	result.add_theme_stylebox_override("hover", button_style(Color("#2a2158"), accent, accent))
	result.add_theme_stylebox_override("pressed", button_style(Color("#120e28"), accent, accent))
	result.add_theme_stylebox_override("focus", focus_style(accent))
	result.add_theme_stylebox_override("disabled", button_style(Color("#121022"), Color("#2c2550"), Color.TRANSPARENT))
	result.add_theme_color_override("font_color", text_color())
	result.add_theme_color_override("font_hover_color", Color.WHITE)
	result.add_theme_color_override("font_focus_color", Color.WHITE)
	result.add_theme_color_override("font_pressed_color", accent)
	result.add_theme_color_override("font_disabled_color", Color("#665c8a"))
	if font_size > 0:
		result.add_theme_font_size_override("font_size", int(round(font_size * ui_scale)))
	add_press_juice(result)
	return result


func primary_button(text: String, accent: Color = PINK, min_width: float = 0.0) -> Button:
	var result := button(text, accent, min_width)
	result.custom_minimum_size.y = maxf(result.custom_minimum_size.y, 48.0 * ui_scale)
	result.add_theme_stylebox_override("normal", button_style(accent.darkened(0.15), accent.lightened(0.3), accent))
	result.add_theme_stylebox_override("hover", button_style(accent, Color.WHITE, accent))
	result.add_theme_stylebox_override("pressed", button_style(accent.darkened(0.3), accent, accent))
	result.add_theme_stylebox_override("focus", focus_style(Color.WHITE))
	result.add_theme_color_override("font_color", Color("#100b1e"))
	result.add_theme_color_override("font_hover_color", Color("#100b1e"))
	result.add_theme_color_override("font_focus_color", Color("#100b1e"))
	result.add_theme_color_override("font_pressed_color", Color("#100b1e"))
	return result


func chip(text: String, accent: Color = CYAN, font_size: int = 12) -> PanelContainer:
	var result := PanelContainer.new()
	var style := panel_style(Color(accent, 0.12), Color(accent, 0.45), 6, 1, 6.0)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	result.add_theme_stylebox_override("panel", style)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label_node := label(text, "SmallBold", accent)
	label_node.add_theme_font_size_override("font_size", int(round(font_size * ui_scale)))
	result.add_child(label_node)
	return result


func key_cap(text: String, accent: Color = CYAN) -> PanelContainer:
	var result := chip(text, accent, 11)
	result.set_meta("key_cap", true)
	return result


func spacer(height: float) -> Control:
	var result := Control.new()
	result.custom_minimum_size.y = height * ui_scale
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


func hsep() -> HSeparator:
	var result := HSeparator.new()
	result.add_theme_constant_override("separation", int(6.0 * ui_scale))
	var line := StyleBoxLine.new()
	line.color = Color(border_color(), 0.6)
	line.thickness = 1
	result.add_theme_stylebox_override("separator", line)
	return result


func add_press_juice(control: Button) -> void:
	if control.has_meta("jam_press_juice"):
		return
	control.set_meta("jam_press_juice", true)
	control.button_down.connect(func() -> void:
		if reduced_motion:
			return
		control.pivot_offset = control.size * 0.5
		var tween := control.create_tween()
		tween.tween_property(control, "scale", Vector2(0.96, 0.94), 0.05)
	)
	control.button_up.connect(func() -> void:
		var tween := control.create_tween()
		tween.tween_property(control, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)


func make_meter(label_text: String, color: Color, value: float = 50.0, show_value: bool = true) -> PanelContainer:
	var holder := PanelContainer.new()
	holder.add_theme_stylebox_override("panel", panel_style(Color(0.04, 0.03, 0.09, 0.65), Color(color, 0.25), 7, 1, 7.0))
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	holder.add_child(column)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	column.add_child(row)
	var title := label(label_text, "SmallBold", color)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	var value_label := label("", "SmallBold", text_color())
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)
	var bar := MeterBar.new()
	bar.custom_minimum_size = Vector2(0.0, 8.0 * ui_scale)
	bar.fill_color = color
	bar.value = value
	bar.show_value_label = false
	column.add_child(bar)
	holder.set_meta("meter_bar", bar)
	holder.set_meta("meter_label", value_label)
	holder.set_meta("meter_title", title)
	holder.set_meta("meter_color", color)
	if not show_value:
		value_label.visible = false
	return holder


func set_meter(holder: PanelContainer, value: float, max_value: float = 100.0) -> void:
	if holder == null:
		return
	var bar: MeterBar = holder.get_meta("meter_bar", null) as MeterBar
	if bar != null:
		bar.max_value = max_value
		bar.value = value
		bar.queue_redraw()
	var value_label: Label = holder.get_meta("meter_label", null) as Label
	if value_label != null:
		value_label.text = "%d%%" % int(round(value / maxf(1.0, max_value) * 100.0))
	var color: Color = holder.get_meta("meter_color", CYAN)
	if value_label != null and value <= max_value * 0.25:
		value_label.add_theme_color_override("font_color", RED)
	elif value_label != null:
		value_label.add_theme_color_override("font_color", color)


func pulse(control: Control, strength: float = 1.08) -> void:
	if reduced_motion or control == null:
		return
	control.pivot_offset = control.size * 0.5
	var tween := control.create_tween()
	tween.tween_property(control, "scale", Vector2.ONE * strength, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


class MeterBar:
	extends Control
	var value := 50.0
	var max_value := 100.0
	var fill_color := Color("#39e6ff")
	var show_value_label := true
	var warn_color := Color("#ff5a5a")
	var high_contrast := false
	var colorblind := true
	var reduced_motion := false
	var _ghost := 50.0
	var _time := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ghost = value

	func _process(delta: float) -> void:
		_time += delta
		if absf(_ghost - value) > 0.1:
			_ghost = move_toward(_ghost, value, delta * 45.0)
			queue_redraw()

	func _draw() -> void:
		var ratio := clampf(value / maxf(1.0, max_value), 0.0, 1.0)
		var ghost_ratio := clampf(_ghost / maxf(1.0, max_value), 0.0, 1.0)
		var rect := Rect2(Vector2.ZERO, size)
		draw_rect(rect, Color(1.0, 1.0, 1.0, 0.09 if not high_contrast else 0.2))
		if ghost_ratio > ratio:
			draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * ghost_ratio, size.y)), Color(warn_color, 0.35))
		var color := fill_color
		if ratio <= 0.25:
			color = warn_color
		elif ratio <= 0.45:
			color = Color("#ffb03a")
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * ratio, size.y)), color)
		if colorblind:
			# Pattern overlay: diagonal ticks give a non-colour cue for fill level.
			var tick_x := 0.0
			while tick_x < size.x * ratio:
				draw_line(Vector2(tick_x, size.y), Vector2(minf(tick_x + 3.0, size.x), 0.0), Color(0.0, 0.0, 0.0, 0.22), 1.0)
				tick_x += 6.0
		draw_rect(rect, Color(1.0, 1.0, 1.0, 0.18 if not high_contrast else 0.45), false, 1.0)
		if show_value_label:
			var font := ThemeDB.fallback_font
			draw_string(font, Vector2(size.x - 4.0, size.y - 2.0), "%d" % int(value), HORIZONTAL_ALIGNMENT_RIGHT, -1.0, 10, Color.WHITE)
