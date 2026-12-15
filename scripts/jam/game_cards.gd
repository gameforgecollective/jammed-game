class_name JamCards
extends RefCounted
## Factory helpers for the drag-and-drop triage and feature-card controls.


class IconView extends Control:
	var icon_key := "bug"
	var icon_color := Color("#39e6ff")
	var glyph := ""
	var compact := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		queue_redraw()

	func setup(key: String, color: Color, size_px: float, compact_mode: bool = false) -> void:
		icon_key = key
		icon_color = color
		compact = compact_mode
		custom_minimum_size = Vector2(size_px, size_px)
		size = custom_minimum_size
		queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		if not glyph.is_empty():
			JamArt.draw_bug(self, r, icon_color, glyph)
		else:
			JamArt.draw_icon(self, icon_key, r, icon_color)


class BugCard extends Button:
	signal bug_selected(bug_id: String)
	signal bug_drag_started(bug_id: String)

	var bug_data: Dictionary = {}
	var compact := false
	var selected := false
	var hovered := false
	var high_contrast := false
	var ui_style: JamStyle
	var _type_label: Label
	var _severity_label: Label
	var _symptom_label: Label
	var _hint_label: Label
	var _type_color := Color("#ff5a5a")

	func setup(data: Dictionary, compact_mode: bool = false, ui: JamStyle = null) -> void:
		ui_style = ui if ui != null else JamStyle.create()
		bug_data = data
		compact = compact_mode
		_type_color = Color(str(data.get("color", "#ff5a5a")))
		custom_minimum_size = Vector2(148.0, 88.0) if compact else Vector2(164.0, 100.0)
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_DRAG
		for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())
		add_theme_color_override("font_color", Color.TRANSPARENT)
		add_theme_color_override("font_hover_color", Color.TRANSPARENT)
		add_theme_color_override("font_focus_color", Color.TRANSPARENT)
		add_theme_color_override("font_pressed_color", Color.TRANSPARENT)
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 9)
		margin.add_theme_constant_override("margin_right", 9)
		margin.add_theme_constant_override("margin_top", 7)
		margin.add_theme_constant_override("margin_bottom", 14)
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(margin)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 2)
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_child(column)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 4)
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(top)
		_type_label = ui_style.label(str(data.get("name", "Bug")), "SmallBold", _type_color)
		_type_label.add_theme_font_size_override("font_size", 11 if compact else 12)
		top.add_child(_type_label)
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(spacer)
		_severity_label = ui_style.label("SEV 1", "SmallBold", Color("#ffb03a"))
		_severity_label.add_theme_font_size_override("font_size", 10 if compact else 11)
		top.add_child(_severity_label)
		_symptom_label = ui_style.label(str(data.get("symptom", "Something is wrong.")), "Small", Color("#f7f2ff"))
		_symptom_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_symptom_label.max_lines_visible = 2
		_symptom_label.clip_text = true
		_symptom_label.add_theme_font_size_override("font_size", 11 if compact else 12)
		_symptom_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(_symptom_label)
		_hint_label = ui_style.label("DRAG TO A TOOL", "SmallBold", Color(_type_color, 0.8))
		_hint_label.add_theme_font_size_override("font_size", 9 if compact else 10)
		column.add_child(_hint_label)
		tooltip_text = "%s bug: %s\nMatch it with the %s." % [str(data.get("name", "Bug")), str(data.get("symptom", "")), str(data.get("tool", ""))]
		pressed.connect(func() -> void: bug_selected.emit(str(bug_data.get("id", ""))))
		focus_entered.connect(func() -> void: queue_redraw())
		focus_exited.connect(func() -> void: queue_redraw())
		mouse_entered.connect(func() -> void:
			hovered = true
			queue_redraw()
		)
		mouse_exited.connect(func() -> void:
			hovered = false
			queue_redraw()
		)
		queue_redraw()

	func update_data(data: Dictionary) -> void:
		bug_data = data
		_type_color = Color(str(data.get("color", "#ff5a5a")))
		if _symptom_label != null:
			_symptom_label.text = str(data.get("symptom", "Something is wrong."))
		if _severity_label != null:
			_severity_label.text = "SEV %d" % int(data.get("severity", 1))
			_severity_label.add_theme_color_override("font_color", Color("#ff5a5a") if int(data.get("severity", 1)) >= 3 else Color("#ffb03a"))
		if _type_label != null:
			_type_label.text = str(data.get("name", "Bug"))
			_type_label.add_theme_color_override("font_color", _type_color)
		tooltip_text = "%s bug: %s\nMatch it with the %s." % [str(data.get("name", "Bug")), str(data.get("symptom", "")), str(data.get("tool", ""))]
		queue_redraw()

	func set_selected(value: bool) -> void:
		selected = value
		queue_redraw()

	func _get_drag_data(_at_position: Vector2) -> Variant:
		bug_drag_started.emit(str(bug_data.get("id", "")))
		var preview := PanelContainer.new()
		preview.add_theme_stylebox_override("panel", ui_style.panel_style(Color("#1d1740"), _type_color, 8, 2, 10.0))
		var label := ui_style.label(str(bug_data.get("symptom", "Bug")), "SmallBold", Color("#f7f2ff"))
		label.custom_minimum_size = Vector2(180, 0)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		preview.add_child(label)
		set_drag_preview(preview)
		return {"type": "jam_bug", "bug_id": str(bug_data.get("id", ""))}

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var bg := Color("#1a1233")
		if hovered:
			bg = Color("#261a48")
		if selected:
			bg = Color("#2c2055")
		var style := ui_style.panel_style(bg, Color(_type_color, 0.85 if selected else 0.5), 8, 2 if selected else 1, 0.0)
		draw_style_box(style, rect)
		if selected or has_focus():
			draw_rect(rect.grow(2.0), Color(_type_color, 0.9), false, 2.0)
		# Severity pips.
		var sev := int(bug_data.get("severity", 1))
		for i in 3:
			var p := Vector2(10.0 + float(i) * 10.0, size.y - 8.0)
			draw_circle(p, 3.2, _type_color if i < sev else Color(1.0, 1.0, 1.0, 0.12))
		# Age bar.
		var age_ratio := clampf(float(bug_data.get("age", 0.0)) / 18.0, 0.0, 1.0)
		draw_rect(Rect2(Vector2(size.x - 56.0, size.y - 9.0), Vector2(46.0, 3.0)), Color(1.0, 1.0, 1.0, 0.12))
		draw_rect(Rect2(Vector2(size.x - 56.0, size.y - 9.0), Vector2(46.0 * age_ratio, 3.0)), Color("#ff5a5a") if age_ratio > 0.7 else Color("#ffb03a"))


class ToolButton extends Button:
	signal bug_dropped(bug_id: String, tool_id: String)
	signal tool_clicked(tool_id: String)

	var tool_data: Dictionary = {}
	var compact := false
	var drop_hover := false
	var selected := false
	var high_contrast := false
	var ui_style: JamStyle
	var _tool_color := Color("#39e6ff")

	func setup(data: Dictionary, compact_mode: bool = false, ui: JamStyle = null) -> void:
		ui_style = ui if ui != null else JamStyle.create()
		tool_data = data
		compact = compact_mode
		_tool_color = Color(str(data.get("color", "#39e6ff")))
		custom_minimum_size = Vector2(92.0, 48.0) if compact else Vector2(108.0, 54.0)
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())
		for key: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
			add_theme_color_override(key, Color.TRANSPARENT)
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 7)
		margin.add_theme_constant_override("margin_right", 7)
		margin.add_theme_constant_override("margin_top", 5)
		margin.add_theme_constant_override("margin_bottom", 5)
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(margin)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_child(row)
		var icon := IconView.new()
		icon.setup(str(data.get("id", "stack")), _tool_color, 24.0 if compact else 30.0, compact)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", -1)
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(column)
		var name_label := ui_style.label(str(data.get("short", "TOOL")), "SmallBold", _tool_color)
		name_label.add_theme_font_size_override("font_size", 10 if compact else 11)
		column.add_child(name_label)
		var key_label := ui_style.label("[%s]" % str(data.get("key", "?")), "Small", Color("#b9aed6"))
		key_label.add_theme_font_size_override("font_size", 9 if compact else 10)
		column.add_child(key_label)
		tooltip_text = "%s — %s" % [str(data.get("name", "Tool")), str(data.get("desc", ""))]
		pressed.connect(func() -> void: tool_clicked.emit(str(tool_data.get("id", ""))))
		mouse_entered.connect(func() -> void: queue_redraw())
		mouse_exited.connect(func() -> void:
			drop_hover = false
			queue_redraw()
		)
		focus_entered.connect(func() -> void: queue_redraw())
		focus_exited.connect(func() -> void: queue_redraw())
		queue_redraw()

	func set_selected(value: bool) -> void:
		selected = value
		queue_redraw()

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		var valid := data is Dictionary and str((data as Dictionary).get("type", "")) == "jam_bug"
		if valid != drop_hover:
			drop_hover = valid
			queue_redraw()
		return valid

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		if data is Dictionary:
			drop_hover = false
			queue_redraw()
			bug_dropped.emit(str((data as Dictionary).get("bug_id", "")), str(tool_data.get("id", "")))

	func _notification(what: int) -> void:
		if what == NOTIFICATION_DRAG_END and drop_hover:
			drop_hover = false
			queue_redraw()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var bg := Color("#1a1233")
		if drop_hover:
			bg = Color(_tool_color, 0.25)
		elif selected:
			bg = Color("#2c2055")
		var style := ui_style.panel_style(bg, Color(_tool_color, 0.95 if drop_hover else 0.45), 7, 2 if drop_hover else 1, 0.0)
		draw_style_box(style, rect)
		if drop_hover or has_focus() or selected:
			draw_rect(rect.grow(2.0), Color(_tool_color, 0.9), false, 2.0)
		# Drop target marker.
		draw_line(Vector2(8, size.y - 6), Vector2(size.x - 8, size.y - 6), Color(_tool_color, 0.25), 1.0)


class FeatureCard extends Button:
	signal feature_chosen(feature_id: String)

	var feature_data: Dictionary = {}
	var key_hint := "Q"
	var compact := false
	var high_contrast := false
	var affordable := true
	var phase_ok := true
	var _accent := Color("#39e6ff")
	var ui_style: JamStyle
	var _name_label: Label
	var _desc_label: Label
	var _cost_label: Label
	var _risk_label: Label
	var _required := false

	func setup(data: Dictionary, hint: String, compact_mode: bool = false, ui: JamStyle = null) -> void:
		ui_style = ui if ui != null else JamStyle.create()
		feature_data = data
		key_hint = hint
		compact = compact_mode
		_required = bool(data.get("required", false))
		_accent = Color("#39e6ff") if _required else (Color("#ff4d9d") if str(data.get("category", "CORE")) == "JUICE" else Color("#b6ff5c"))
		custom_minimum_size = Vector2(0.0, 90.0 if compact else 104.0)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())
		for key: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_disabled_color"]:
			add_theme_color_override(key, Color.TRANSPARENT)
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 8)
		margin.add_theme_constant_override("margin_right", 8)
		margin.add_theme_constant_override("margin_top", 6)
		margin.add_theme_constant_override("margin_bottom", 6)
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(margin)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", 2)
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_child(column)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 4)
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(top)
		var cat := ui_style.label(str(data.get("category", "CORE")), "SmallBold", _accent)
		cat.add_theme_font_size_override("font_size", 9 if compact else 10)
		top.add_child(cat)
		if _required:
			var req := ui_style.label("REQUIRED", "SmallBold", Color("#ffe066"))
			req.add_theme_font_size_override("font_size", 8 if compact else 9)
			top.add_child(req)
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(spacer)
		var key_cap := ui_style.label("[%s]" % hint, "SmallBold", Color("#b9aed6"))
		key_cap.add_theme_font_size_override("font_size", 9 if compact else 10)
		top.add_child(key_cap)
		var middle := HBoxContainer.new()
		middle.add_theme_constant_override("separation", 6)
		middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(middle)
		var icon := IconView.new()
		icon.setup(str(data.get("icon", "wrench")), _accent, 28.0 if compact else 34.0, compact)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		middle.add_child(icon)
		var text_col := VBoxContainer.new()
		text_col.add_theme_constant_override("separation", 0)
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		middle.add_child(text_col)
		_name_label = ui_style.label(str(data.get("name", "Feature")), "SmallBold", Color("#f7f2ff"))
		_name_label.add_theme_font_size_override("font_size", 11 if compact else 12)
		_name_label.custom_minimum_size.y = 15.0
		_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_name_label.max_lines_visible = 2
		text_col.add_child(_name_label)
		_desc_label = ui_style.label(str(data.get("desc", "")), "Small", Color("#b9aed6"))
		_desc_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		_desc_label.max_lines_visible = 1
		_desc_label.add_theme_font_size_override("font_size", 9 if compact else 10)
		_desc_label.custom_minimum_size.y = 16.0
		text_col.add_child(_desc_label)
		var bottom := HBoxContainer.new()
		bottom.add_theme_constant_override("separation", 6)
		bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(bottom)
		_cost_label = ui_style.label("", "SmallBold", Color("#39e6ff"))
		_cost_label.add_theme_font_size_override("font_size", 9 if compact else 10)
		bottom.add_child(_cost_label)
		_risk_label = ui_style.label("", "SmallBold", Color("#ffb03a"))
		_risk_label.add_theme_font_size_override("font_size", 9 if compact else 10)
		bottom.add_child(_risk_label)
		tooltip_text = "%s\n%s\nCost: %ds, %d energy · Bug risk: %d%%" % [str(data.get("name", "Feature")), str(data.get("desc", "")), int(float(data.get("time", 10.0))), int(float(data.get("energy", 8.0))), int(float(data.get("bug", 0.25)) * 100.0)]
		_refresh_labels()
		pressed.connect(func() -> void: feature_chosen.emit(str(feature_data.get("id", ""))))
		mouse_entered.connect(func() -> void: queue_redraw())
		mouse_exited.connect(func() -> void: queue_redraw())
		focus_entered.connect(func() -> void: queue_redraw())
		focus_exited.connect(func() -> void: queue_redraw())
		queue_redraw()

	func _refresh_labels() -> void:
		if _cost_label != null:
			_cost_label.text = "%ds · %dEN" % [int(float(feature_data.get("time", 10.0))), int(float(feature_data.get("energy", 8.0)))]
		if _risk_label != null:
			_risk_label.text = "BUG %d%%" % int(float(feature_data.get("bug", 0.25)) * 100.0)

	func update_affordability(can_afford: bool, phase_allows: bool) -> void:
		affordable = can_afford
		phase_ok = phase_allows
		disabled = not (can_afford and phase_allows)
		modulate.a = 1.0 if (can_afford and phase_allows) else 0.55
		queue_redraw()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var bg := Color("#171331")
		if is_hovered():
			bg = Color("#221a44")
		if not phase_ok:
			bg = Color("#15111f")
		var style := ui_style.panel_style(bg, Color(_accent, 0.5 if affordable else 0.18), 8, 2 if _required else 1, 0.0)
		draw_style_box(style, rect)
		draw_rect(Rect2(Vector2(0, 0), Vector2(4, size.y)), Color(_accent, 0.9 if affordable else 0.25))
		if has_focus():
			draw_rect(rect.grow(2.0), Color(_accent, 0.9), false, 2.0)
