class_name StudioBackground
extends Control
## Painted jam-room backdrop: neon city window, desk, monitors, posters,
## string lights, plant and a judgmental cat. Pure procedural drawing.

var time := 0.0
var compact := false
var reduced := false
var final_stretch := false
var accent := Color("#39e6ff")
var accent2 := Color("#ff4d9d")
var high_contrast := false
var _dust: Array[Dictionary] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)
	for i in 26:
		_dust.append({
			"p": Vector2(randf(), randf()),
			"v": randf_range(0.005, 0.02),
			"s": randf_range(1.0, 2.6),
			"a": randf_range(0.08, 0.3),
		})


func _process(delta: float) -> void:
	time += delta
	if reduced:
		return
	for mote: Dictionary in _dust:
		mote.p.y -= float(mote.v) * delta
		mote.p.x += sin(time * 0.3 + float(mote.p.y) * 10.0) * 0.0008
		if float(mote.p.y) < -0.05:
			mote.p.y = 1.05
			mote.p.x = randf()
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 1.0 or h <= 1.0:
		return
	var base := Color("#070614") if not high_contrast else Color("#000000")
	draw_rect(Rect2(Vector2.ZERO, size), base)
	# Big neon glow blooms behind everything.
	draw_circle(Vector2(w * 0.18, h * 0.18), h * 0.5, Color(accent, 0.06))
	draw_circle(Vector2(w * 0.82, h * 0.22), h * 0.45, Color(accent2, 0.05))
	draw_circle(Vector2(w * 0.55, h * 0.9), h * 0.55, Color("#9b7bff", 0.05))
	# Window with neon city skyline (desktop only; compact keeps the studio readable).
	if not compact:
		_draw_window(Rect2(Vector2(w * 0.03, h * 0.07), Vector2(w * 0.3, h * 0.48)))
	# Floor grid.
	_draw_grid(w, h)
	# Desk surface.
	var desk_y := h * 0.78
	draw_rect(Rect2(Vector2(0, desk_y), Vector2(w, h - desk_y)), Color("#120d25"))
	draw_line(Vector2(0, desk_y), Vector2(w, desk_y), Color(accent, 0.35), 2.0)
	draw_line(Vector2(0, desk_y + 4), Vector2(w, desk_y + 4), Color(accent2, 0.18), 1.0)
	# Monitor on the desk.
	if not compact:
		_draw_monitor(Rect2(Vector2(w * 0.5, h * 0.44), Vector2(w * 0.28, h * 0.26)))
	# Posters.
	if not compact:
		_draw_poster(Rect2(Vector2(w * 0.82, h * 0.1), Vector2(w * 0.11, h * 0.18)), "SHIP IT", accent2)
		_draw_poster(Rect2(Vector2(w * 0.67, h * 0.09), Vector2(w * 0.1, h * 0.14)), "SCOPE", accent)
	# String lights.
	_draw_lights(w, h)
	# Desk props.
	_draw_mug(Vector2(w * 0.36, desk_y + h * 0.04), h * 0.055)
	_draw_can(Vector2(w * 0.43, desk_y + h * 0.04), h * 0.05, accent2)
	_draw_pizza_box(Vector2(w * 0.72, desk_y + h * 0.05), h * 0.08)
	_draw_plant(Vector2(w * 0.94, desk_y + h * 0.02), h * 0.16)
	_draw_cat(Vector2(w * 0.58, desk_y + h * 0.025), h * 0.07)
	_draw_sticky_notes(Vector2(w * 0.6, h * 0.38), h * 0.05)
	# Dust motes.
	for mote: Dictionary in _dust:
		var p: Vector2 = mote.p
		draw_circle(Vector2(p.x * w, p.y * h), float(mote.s), Color(1.0, 1.0, 1.0, float(mote.a)))
	# Deadline vignette.
	if final_stretch:
		var pulse := 0.5 + 0.5 * sin(time * 6.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.1, 0.1, 0.035 + 0.035 * pulse), false, 8.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.0, 0.0, 0.06 + 0.03 * pulse))


func _draw_window(rect: Rect2) -> void:
	draw_rect(rect, Color("#0b0a1d"))
	draw_rect(rect, Color("#2a2150"), false, 2.0)
	var sky := rect
	var horizon := sky.position.y + sky.size.y * 0.72
	# Sky gradient bands.
	for i in 6:
		var band := Rect2(sky.position + Vector2(0, sky.size.y * float(i) / 6.0), Vector2(sky.size.x, sky.size.y / 6.0 + 1.0))
		draw_rect(band, Color("#1a1240").lerp(Color("#0a0718"), float(i) / 5.0))
	# Moon.
	draw_circle(Vector2(sky.position.x + sky.size.x * 0.72, sky.position.y + sky.size.y * 0.2), sky.size.y * 0.08, Color("#ffe9b0"))
	draw_circle(Vector2(sky.position.x + sky.size.x * 0.75, sky.position.y + sky.size.y * 0.18), sky.size.y * 0.07, Color("#1a1240"))
	# City blocks.
	var blocks := [
		[0.02, 0.44, 0.12, "#171034"], [0.15, 0.35, 0.1, "#221347"], [0.27, 0.5, 0.09, "#171034"],
		[0.38, 0.3, 0.13, "#24164a"], [0.53, 0.42, 0.11, "#171034"], [0.66, 0.36, 0.1, "#2a1852"],
		[0.78, 0.48, 0.14, "#171034"], [0.9, 0.4, 0.08, "#221347"],
	]
	for block: Array in blocks:
		var bx: float = sky.position.x + sky.size.x * float(block[0])
		var bw: float = sky.size.x * float(block[2])
		var bh: float = sky.size.y * float(block[1])
		draw_rect(Rect2(Vector2(bx, horizon - bh), Vector2(bw, bh + 2)), Color(str(block[3])))
		# Windows.
		var cols := maxi(2, int(bw / 8.0))
		var rows := maxi(2, int(bh / 10.0))
		for cx in cols:
			for cy in rows:
				if (cx + cy + int(block[0] * 100.0)) % 3 == 0:
					var p := Vector2(bx + 4 + cx * (bw - 8) / float(cols), horizon - bh + 4 + cy * (bh - 8) / float(rows))
					draw_rect(Rect2(p, Vector2(2, 2)), Color(accent, 0.55) if cy % 2 == 0 else Color(accent2, 0.45))
	# Neon signs.
	draw_line(Vector2(sky.position.x + sky.size.x * 0.2, sky.position.y + sky.size.y * 0.6), Vector2(sky.position.x + sky.size.x * 0.2, horizon), Color(accent, 0.4), 2.0)
	draw_circle(Vector2(sky.position.x + sky.size.x * 0.2, sky.position.y + sky.size.y * 0.58), 3.0, accent)
	draw_line(Vector2(sky.position.x + sky.size.x * 0.82, sky.position.y + sky.size.y * 0.55), Vector2(sky.position.x + sky.size.x * 0.82, horizon), Color(accent2, 0.4), 2.0)
	draw_circle(Vector2(sky.position.x + sky.size.x * 0.82, sky.position.y + sky.size.y * 0.53), 3.0, accent2)
	# Rain streaks.
	for i in 18:
		var x := sky.position.x + fmod(float(i) * 23.0 + time * 18.0, sky.size.x)
		var y := sky.position.y + fmod(float(i) * 37.0 + time * 60.0, sky.size.y * 0.8)
		draw_line(Vector2(x, y), Vector2(x - 2.0, y + 8.0), Color(0.7, 0.85, 1.0, 0.12), 1.0)


func _draw_grid(w: float, h: float) -> void:
	var horizon := h * 0.62
	for i in 9:
		var t := float(i) / 8.0
		var y := horizon + (h - horizon) * t * t
		draw_line(Vector2(0, y), Vector2(w, y), Color(accent, 0.035 + 0.02 * t), 1.0)
	for i in 13:
		var x := w * 0.5 + (float(i) - 6.0) * w * 0.14
		draw_line(Vector2(w * 0.5, horizon), Vector2(x, h), Color(accent2, 0.04), 1.0)


func _draw_monitor(rect: Rect2) -> void:
	draw_rect(rect.grow(4.0), Color("#0b0918"))
	draw_rect(rect.grow(4.0), Color(accent, 0.35), false, 2.0)
	draw_rect(rect, Color("#0e1b26"))
	# Mini game preview: a tiny pizza ship on a star field.
	draw_rect(rect, Color("#0a1420"))
	for i in 12:
		var p := Vector2(rect.position.x + fmod(float(i) * 31.0, rect.size.x), rect.position.y + fmod(float(i) * 19.0, rect.size.y * 0.7))
		draw_circle(p, 1.0, Color(1, 1, 1, 0.5))
	var ship := rect.position + Vector2(rect.size.x * 0.5 + sin(time * 1.4) * rect.size.x * 0.18, rect.size.y * 0.38)
	draw_colored_polygon(PackedVector2Array([ship + Vector2(0, -8), ship + Vector2(7, 6), ship + Vector2(-7, 6)]), accent)
	draw_circle(ship + Vector2(0, -1), 2.0, Color("#0c0a1c"))
	draw_line(ship + Vector2(0, 7), ship + Vector2(0, 14), Color(accent2, 0.8), 2.0)
	# Code lines.
	for i in 7:
		var y := rect.position.y + rect.size.y * 0.66 + float(i) * 7.0
		if y > rect.end.y - 4:
			break
		var line_w := rect.size.x * (0.25 + 0.5 * absf(sin(float(i) * 2.7 + 1.3)))
		var c := accent if i % 3 == 0 else (accent2 if i % 3 == 1 else Color("#b6ff5c"))
		draw_rect(Rect2(Vector2(rect.position.x + 10, y), Vector2(line_w, 2)), Color(c, 0.45))
	# Stand.
	draw_rect(Rect2(Vector2(rect.get_center().x - 10, rect.end.y + 4), Vector2(20, 10)), Color("#0b0918"))
	draw_rect(Rect2(Vector2(rect.get_center().x - 30, rect.end.y + 13), Vector2(60, 3)), Color("#0b0918"))


func _draw_poster(rect: Rect2, text: String, color: Color) -> void:
	draw_rect(rect, Color(color, 0.08))
	draw_rect(rect, Color(color, 0.45), false, 1.0)
	draw_string(JamStyle.FONT_TITLE, rect.position + Vector2(6, rect.size.y * 0.55), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 12, int(maxf(8.0, rect.size.y * 0.22)), Color(color, 0.85))
	draw_line(rect.position + Vector2(6, rect.size.y * 0.68), rect.end - Vector2(6, rect.size.y * 0.3), Color(color, 0.3), 1.0)


func _draw_lights(w: float, h: float) -> void:
	var points: Array[Vector2] = []
	for i in 9:
		var t := float(i) / 8.0
		points.append(Vector2(w * t, h * 0.04 + sin(t * PI) * h * 0.07))
	for i in points.size() - 1:
		draw_line(points[i], points[i + 1], Color("#2a2150"), 1.0)
	for i in points.size():
		var pulse := 0.55 + 0.45 * sin(time * 2.0 + float(i) * 0.9)
		var c := accent if i % 2 == 0 else accent2
		draw_circle(points[i] + Vector2(0, 5), 2.0 + pulse * 1.2, Color(c, 0.9))
		draw_circle(points[i] + Vector2(0, 5), 7.0, Color(c, 0.08))


func _draw_mug(pos: Vector2, s: float) -> void:
	draw_rect(Rect2(pos - Vector2(s * 0.5, s * 0.6), Vector2(s, s * 0.8)), Color("#2a2150"))
	draw_arc(pos + Vector2(s * 0.5, -s * 0.15), s * 0.28, -1.2, 1.2, 10, Color("#2a2150"), 3.0)
	for i in 3:
		var t := time * 1.5 + float(i) * 1.7
		draw_circle(pos + Vector2(sin(t) * 4.0, -s * 0.9 - float(i) * 6.0), 3.0, Color(1, 1, 1, 0.08))


func _draw_can(pos: Vector2, s: float, color: Color) -> void:
	draw_rect(Rect2(pos - Vector2(s * 0.35, s * 0.7), Vector2(s * 0.7, s)), Color("#1a1438"))
	draw_rect(Rect2(pos - Vector2(s * 0.35, s * 0.7), Vector2(s * 0.7, s * 0.18)), Color(color, 0.8))
	draw_line(pos - Vector2(0, s * 0.5), pos + Vector2(0, s * 0.3), Color(color, 0.5), 1.0)


func _draw_pizza_box(pos: Vector2, s: float) -> void:
	draw_rect(Rect2(pos - Vector2(s * 0.7, s * 0.4), Vector2(s * 1.4, s * 0.8)), Color("#2a1a20"))
	draw_rect(Rect2(pos - Vector2(s * 0.7, s * 0.4), Vector2(s * 1.4, s * 0.8)), Color("#ffb03a", 0.25), false, 1.0)
	draw_string(JamStyle.FONT_TITLE, pos + Vector2(-s * 0.5, s * 0.12), "PIZZA", HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(maxf(7.0, s * 0.28)), Color("#ffb03a", 0.55))


func _draw_plant(pos: Vector2, s: float) -> void:
	draw_rect(Rect2(pos - Vector2(s * 0.35, s * 0.2), Vector2(s * 0.7, s * 0.5)), Color("#2a2150"))
	draw_line(pos + Vector2(0, -s * 0.1), pos + Vector2(0, -s * 0.8), Color("#4f8a3d"), 3.0)
	for i in 4:
		var side := -1.0 if i % 2 == 0 else 1.0
		var y := -s * 0.25 - float(i) * s * 0.14
		draw_colored_polygon(PackedVector2Array([pos + Vector2(0, y), pos + Vector2(side * s * 0.35, y - s * 0.12), pos + Vector2(side * s * 0.15, y + s * 0.08)]), Color("#5aa34a"))


func _draw_cat(pos: Vector2, s: float) -> void:
	var body := Color("#14101f")
	draw_circle(pos, s * 0.38, body)
	draw_colored_polygon(PackedVector2Array([pos + Vector2(-s * 0.3, -s * 0.25), pos + Vector2(-s * 0.18, -s * 0.55), pos + Vector2(-s * 0.02, -s * 0.3)]), body)
	draw_colored_polygon(PackedVector2Array([pos + Vector2(s * 0.3, -s * 0.25), pos + Vector2(s * 0.18, -s * 0.55), pos + Vector2(s * 0.02, -s * 0.3)]), body)
	var eye := 0.55 + 0.45 * sin(time * 1.2)
	draw_circle(pos + Vector2(-s * 0.13, -s * 0.05), 1.6, Color("#b6ff5c", eye))
	draw_circle(pos + Vector2(s * 0.13, -s * 0.05), 1.6, Color("#b6ff5c", eye))
	draw_line(pos + Vector2(s * 0.3, s * 0.1), pos + Vector2(s * 0.7 + sin(time * 1.5) * 6.0, s * 0.02), body, 3.0)


func _draw_sticky_notes(pos: Vector2, s: float) -> void:
	var colors := [Color("#ffe066"), Color("#ff9ecb"), Color("#8ff5ff")]
	for i in 4:
		var p := pos + Vector2(float(i) * s * 0.9, float(i % 2) * s * 0.5)
		var c: Color = colors[i % colors.size()]
		draw_set_transform(p, sin(float(i) * 2.0 + 1.0) * 0.12, Vector2.ONE)
		draw_rect(Rect2(Vector2(-s * 0.35, -s * 0.3), Vector2(s * 0.7, s * 0.6)), Color(c, 0.8))
		draw_line(Vector2(-s * 0.2, 0), Vector2(s * 0.2, 0), Color(0, 0, 0, 0.25), 1.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
