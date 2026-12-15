class_name JamArt
extends RefCounted
## Original flat-vector drawing helpers. Every icon is drawn from primitives,
## so the game ships with no third-party art.

const SKIN := Color("#c98a63")
const SKIN_DARK := Color("#9d5f3f")
const HAIR := Color("#2b1d3d")
const HOODIE := Color("#a8f05a")
const HOODIE_DARK := Color("#6cae2f")
const BEANIE := Color("#b28cff")
const BEANIE_DARK := Color("#7d5bd6")
const GLASS := Color("#39e6ff")


static func draw_icon(canvas: CanvasItem, key: String, rect: Rect2, color: Color, line_width: float = 2.0) -> void:
	var c := rect.get_center()
	var s := minf(rect.size.x, rect.size.y)
	var r := s * 0.5
	match key:
		"rocket":
			var body := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.55, r * 0.2), c + Vector2(r * 0.3, r * 0.7), c + Vector2(-r * 0.3, r * 0.7), c + Vector2(-r * 0.55, r * 0.2)])
			canvas.draw_colored_polygon(body, color)
			canvas.draw_circle(c + Vector2(0, -r * 0.15), r * 0.2, Color("#0c0a1c"))
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.28, r * 0.68), c + Vector2(0, r), c + Vector2(r * 0.28, r * 0.68)]), Color("#ffb03a"))
		"pizza":
			canvas.draw_circle(c, r * 0.82, Color("#ffb03a"))
			canvas.draw_circle(c, r * 0.7, Color("#ffe066"))
			for p: Vector2 in [Vector2(-0.25, -0.15), Vector2(0.2, -0.25), Vector2(0.1, 0.2), Vector2(-0.3, 0.25)]:
				canvas.draw_circle(c + p * r, r * 0.12, Color("#ff5a5a"))
			canvas.draw_arc(c, r * 0.82, 0.0, TAU, 24, color, line_width)
		"dog":
			canvas.draw_circle(c + Vector2(0, r * 0.1), r * 0.6, Color("#d9a066"))
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.55, -r * 0.1), c + Vector2(-r * 0.7, -r * 0.65), c + Vector2(-r * 0.2, -r * 0.45)]), Color("#8a5a2b"))
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.55, -r * 0.1), c + Vector2(r * 0.7, -r * 0.65), c + Vector2(r * 0.2, -r * 0.45)]), Color("#8a5a2b"))
			canvas.draw_circle(c + Vector2(-r * 0.2, -r * 0.05), r * 0.07, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(r * 0.2, -r * 0.05), r * 0.07, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(0, r * 0.2), r * 0.1, Color("#0c0a1c"))
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.12, r * 0.3), Vector2(r * 0.24, r * 0.12)), Color("#ff4d9d"))
		"radio":
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.65, -r * 0.35), Vector2(r * 1.3, r * 0.9)), color, true)
			canvas.draw_line(c + Vector2(r * 0.2, -r * 0.35), c + Vector2(r * 0.55, -r * 0.8), color, line_width)
			canvas.draw_circle(c + Vector2(-r * 0.3, r * 0.1), r * 0.22, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(r * 0.35, r * 0.1), r * 0.1, Color("#ff4d9d"))
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.35, r * 0.3), Vector2(r * 0.7, r * 0.08)), Color("#0c0a1c"))
		"ghost":
			canvas.draw_circle(c + Vector2(0, -r * 0.1), r * 0.55, color)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.1), Vector2(r * 1.1, r * 0.55)), color)
			canvas.draw_circle(c + Vector2(-r * 0.34, r * 0.42), r * 0.2, color)
			canvas.draw_circle(c + Vector2(0, r * 0.46), r * 0.2, color)
			canvas.draw_circle(c + Vector2(r * 0.34, r * 0.42), r * 0.2, color)
			canvas.draw_circle(c + Vector2(-r * 0.2, -r * 0.15), r * 0.08, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(r * 0.2, -r * 0.15), r * 0.08, Color("#0c0a1c"))
		"vacuum":
			canvas.draw_circle(c + Vector2(-r * 0.2, r * 0.15), r * 0.42, color)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.3, r * 0.3), Vector2(r * 0.8, r * 0.16)), color)
			canvas.draw_line(c + Vector2(r * 0.15, r * 0.3), c + Vector2(r * 0.55, -r * 0.55), color, line_width * 2.0)
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.45, -r * 0.65), c + Vector2(r * 0.75, -r * 0.3), c + Vector2(r * 0.35, -r * 0.25)]), color)
		"sock":
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.3, -r * 0.7), c + Vector2(r * 0.15, -r * 0.7), c + Vector2(r * 0.15, r * 0.25), c + Vector2(r * 0.6, r * 0.25), c + Vector2(r * 0.6, r * 0.65), c + Vector2(-r * 0.3, r * 0.65)]), color)
			canvas.draw_line(c + Vector2(-r * 0.3, -r * 0.5), c + Vector2(r * 0.15, -r * 0.5), Color("#0c0a1c"), line_width)
		"dryer":
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.7, -r * 0.7), Vector2(r * 1.4, r * 1.4)), color, true)
			canvas.draw_circle(c + Vector2(0, r * 0.05), r * 0.42, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(0, r * 0.05), r * 0.32, Color(color, 0.7))
			canvas.draw_circle(c + Vector2(-r * 0.45, -r * 0.5), r * 0.08, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(-r * 0.2, -r * 0.5), r * 0.08, Color("#0c0a1c"))
		"fish":
			canvas.draw_circle(c + Vector2(-r * 0.1, 0), r * 0.55, color)
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.4, 0), c + Vector2(r * 0.85, -r * 0.45), c + Vector2(r * 0.85, r * 0.45)]), color)
			canvas.draw_circle(c + Vector2(-r * 0.3, -r * 0.1), r * 0.08, Color("#0c0a1c"))
		"rod":
			canvas.draw_line(c + Vector2(-r * 0.6, r * 0.6), c + Vector2(r * 0.55, -r * 0.65), color, line_width * 1.5)
			canvas.draw_arc(c + Vector2(-r * 0.15, -r * 0.15), r * 0.22, 0.0, TAU, 18, Color("#ffb03a"), line_width)
			canvas.draw_line(c + Vector2(r * 0.55, -r * 0.65), c + Vector2(r * 0.55, r * 0.2), Color("#ffb03a"), line_width)
			canvas.draw_arc(c + Vector2(r * 0.45, r * 0.35), r * 0.16, -1.2, 1.6, 12, Color("#ffb03a"), line_width)
		"mech":
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.55, -r * 0.55), Vector2(r * 1.1, r * 1.1)), color, true)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.4, -r * 0.3), Vector2(r * 0.8, r * 0.25)), Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(-r * 0.2, -r * 0.17), r * 0.06, Color("#39e6ff"))
			canvas.draw_circle(c + Vector2(r * 0.2, -r * 0.17), r * 0.06, Color("#39e6ff"))
			canvas.draw_line(c + Vector2(0, -r * 0.55), c + Vector2(0, -r * 0.85), color, line_width)
			canvas.draw_circle(c + Vector2(0, -r * 0.88), r * 0.08, Color("#ff4d9d"))
		"sun":
			canvas.draw_circle(c, r * 0.48, color)
			for i in 10:
				var angle := TAU * float(i) / 10.0
				canvas.draw_line(c + Vector2(cos(angle), sin(angle)) * r * 0.6, c + Vector2(cos(angle), sin(angle)) * r * 0.9, color, line_width)
			canvas.draw_circle(c + Vector2(-r * 0.15, -r * 0.1), r * 0.06, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(r * 0.15, -r * 0.1), r * 0.06, Color("#0c0a1c"))
			canvas.draw_arc(c, r * 0.2, 0.2, PI - 0.2, 12, Color("#0c0a1c"), line_width)
		"camera":
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.7, -r * 0.4), Vector2(r * 1.4, r * 0.95)), color, true)
			canvas.draw_circle(c + Vector2(0, r * 0.08), r * 0.3, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(0, r * 0.08), r * 0.2, Color("#39e6ff"))
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.2, -r * 0.6), Vector2(r * 0.4, r * 0.2)), color, true)
		"music":
			canvas.draw_circle(c + Vector2(-r * 0.3, r * 0.3), r * 0.2, color)
			canvas.draw_line(c + Vector2(-r * 0.12, r * 0.25), c + Vector2(-r * 0.12, -r * 0.55), color, line_width)
			canvas.draw_line(c + Vector2(-r * 0.12, -r * 0.55), c + Vector2(r * 0.4, -r * 0.4), color, line_width)
			canvas.draw_circle(c + Vector2(r * 0.3, r * 0.38), r * 0.18, color)
		"trophy":
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.45, -r * 0.6), c + Vector2(r * 0.45, -r * 0.6), c + Vector2(r * 0.3, r * 0.05), c + Vector2(-r * 0.3, r * 0.05)]), color)
			canvas.draw_arc(c + Vector2(-r * 0.45, -r * 0.3), r * 0.18, -1.4, 1.4, 12, color, line_width)
			canvas.draw_arc(c + Vector2(r * 0.45, -r * 0.3), r * 0.18, 1.7, 4.5, 12, color, line_width)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.12, r * 0.05), Vector2(r * 0.24, r * 0.3)), color)
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.4, r * 0.35), Vector2(r * 0.8, r * 0.16)), color)
		"wrench":
			canvas.draw_line(c + Vector2(-r * 0.5, r * 0.5), c + Vector2(r * 0.35, -r * 0.35), color, line_width * 2.2)
			canvas.draw_arc(c + Vector2(r * 0.45, -r * 0.45), r * 0.25, 0.8, 4.6, 12, color, line_width * 1.6)
		"bug":
			canvas.draw_circle(c, r * 0.42, color)
			canvas.draw_line(c + Vector2(0, -r * 0.4), c + Vector2(-r * 0.2, -r * 0.75), color, line_width)
			canvas.draw_line(c + Vector2(0, -r * 0.4), c + Vector2(r * 0.2, -r * 0.75), color, line_width)
			for side: float in [-1.0, 1.0]:
				for i in 3:
					var y := -r * 0.1 + float(i) * r * 0.22
					canvas.draw_line(c + Vector2(side * r * 0.35, y), c + Vector2(side * r * 0.7, y - r * 0.12), color, line_width)
			canvas.draw_circle(c + Vector2(-r * 0.13, -r * 0.08), r * 0.06, Color("#0c0a1c"))
			canvas.draw_circle(c + Vector2(r * 0.13, -r * 0.08), r * 0.06, Color("#0c0a1c"))
		"stack":
			canvas.draw_line(c + Vector2(-r * 0.5, -r * 0.5), c + Vector2(-r * 0.2, -r * 0.5), color, line_width)
			canvas.draw_line(c + Vector2(-r * 0.5, -r * 0.5), c + Vector2(-r * 0.5, r * 0.5), color, line_width)
			canvas.draw_line(c + Vector2(r * 0.5, -r * 0.5), c + Vector2(r * 0.2, -r * 0.5), color, line_width)
			canvas.draw_line(c + Vector2(r * 0.5, -r * 0.5), c + Vector2(r * 0.5, r * 0.5), color, line_width)
			canvas.draw_line(c + Vector2(-r * 0.5, r * 0.5), c + Vector2(-r * 0.2, r * 0.5), color, line_width)
			canvas.draw_line(c + Vector2(r * 0.5, r * 0.5), c + Vector2(r * 0.2, r * 0.5), color, line_width)
		"frame":
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.6, -r * 0.45), Vector2(r * 1.2, r * 0.9)), Color.TRANSPARENT, false, line_width)
			canvas.draw_line(c + Vector2(-r * 0.6, -r * 0.45), c + Vector2(-r * 0.25, -r * 0.45), color, line_width * 1.5)
			canvas.draw_line(c + Vector2(r * 0.6, r * 0.45), c + Vector2(r * 0.25, r * 0.45), color, line_width * 1.5)
			canvas.draw_circle(c, r * 0.15, color)
		"mute":
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.5, -r * 0.2), c + Vector2(-r * 0.2, -r * 0.2), c + Vector2(r * 0.15, -r * 0.55), c + Vector2(r * 0.15, r * 0.55), c + Vector2(-r * 0.2, r * 0.2), c + Vector2(-r * 0.5, r * 0.2)]), color)
			canvas.draw_line(c + Vector2(-r * 0.6, -r * 0.6), c + Vector2(r * 0.6, r * 0.6), Color("#ff5a5a"), line_width * 1.5)
		"helmet":
			canvas.draw_arc(c + Vector2(0, r * 0.1), r * 0.55, PI, TAU, 18, color, line_width * 2.0)
			canvas.draw_line(c + Vector2(-r * 0.55, r * 0.1), c + Vector2(-r * 0.55, r * 0.35), color, line_width)
			canvas.draw_line(c + Vector2(r * 0.55, r * 0.1), c + Vector2(r * 0.55, r * 0.35), color, line_width)
			canvas.draw_line(c + Vector2(-r * 0.3, r * 0.1), c + Vector2(-r * 0.3, r * 0.45), color, line_width)
		"duck":
			canvas.draw_circle(c + Vector2(-r * 0.1, r * 0.15), r * 0.42, color)
			canvas.draw_circle(c + Vector2(r * 0.2, -r * 0.25), r * 0.28, color)
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.4, -r * 0.25), c + Vector2(r * 0.7, -r * 0.15), c + Vector2(r * 0.4, -r * 0.05)]), Color("#ffb03a"))
			canvas.draw_circle(c + Vector2(r * 0.25, -r * 0.32), r * 0.05, Color("#0c0a1c"))
		"clock":
			canvas.draw_circle(c, r * 0.7, Color.TRANSPARENT, false, line_width)
			canvas.draw_circle(c, r * 0.7, color)
			canvas.draw_line(c, c + Vector2(0, -r * 0.45), Color("#0c0a1c"), line_width)
			canvas.draw_line(c, c + Vector2(r * 0.3, 0), Color("#0c0a1c"), line_width)
		"heart":
			canvas.draw_circle(c + Vector2(-r * 0.25, -r * 0.2), r * 0.32, color)
			canvas.draw_circle(c + Vector2(r * 0.25, -r * 0.2), r * 0.32, color)
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.55, -r * 0.05), c + Vector2(r * 0.55, -r * 0.05), c + Vector2(0, r * 0.6)]), color)
		"star":
			var points := PackedVector2Array()
			for i in 10:
				var angle := -PI * 0.5 + TAU * float(i) / 10.0
				var radius := r * (0.7 if i % 2 == 0 else 0.3)
				points.append(c + Vector2(cos(angle), sin(angle)) * radius)
			canvas.draw_colored_polygon(points, color)
		"coffee":
			canvas.draw_rect(Rect2(c + Vector2(-r * 0.45, -r * 0.3), Vector2(r * 0.8, r * 0.7)), color, true)
			canvas.draw_arc(c + Vector2(r * 0.35, r * 0.0), r * 0.22, -1.3, 1.3, 10, color, line_width)
			for i in 3:
				canvas.draw_line(c + Vector2(-r * 0.2 + float(i) * r * 0.18, -r * 0.45), c + Vector2(-r * 0.1 + float(i) * r * 0.18, -r * 0.7), Color("#ffffff"), 1.5)
		"bolt":
			canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.15, -r * 0.8), c + Vector2(r * 0.45, -r * 0.15), c + Vector2(r * 0.05, -r * 0.1), c + Vector2(r * 0.25, r * 0.8), c + Vector2(-r * 0.45, r * 0.0), c + Vector2(-r * 0.05, -r * 0.05)]), color)
		_:
			canvas.draw_circle(c, r * 0.45, color)
			canvas.draw_circle(c, r * 0.2, Color("#0c0a1c"))


static func draw_bug(canvas: CanvasItem, rect: Rect2, color: Color, glyph: String) -> void:
	draw_icon(canvas, "bug", rect, color)
	var font := JamStyle.FONT_BOLD
	var size := int(rect.size.y * 0.22)
	canvas.draw_string(font, rect.position + Vector2(rect.size.x * 0.5, rect.size.y * 0.62), glyph, HORIZONTAL_ALIGNMENT_CENTER, 0.0, size, Color("#0c0a1c"))


static func draw_mika(canvas: CanvasItem, rect: Rect2, expression: String, blink: bool, bob: float, accent: Color, reduced: bool) -> void:
	var center := rect.get_center() + Vector2(0, bob * (0.0 if reduced else 1.0))
	var r := minf(rect.size.x, rect.size.y) * 0.44
	# hoodie shoulders
	var shoulder := PackedVector2Array([
		center + Vector2(-r * 0.95, r * 1.05),
		center + Vector2(-r * 0.7, r * 0.4),
		center + Vector2(0, r * 0.22),
		center + Vector2(r * 0.7, r * 0.4),
		center + Vector2(r * 0.95, r * 1.05),
	])
	canvas.draw_colored_polygon(shoulder, HOODIE)
	canvas.draw_line(center + Vector2(-r * 0.25, r * 0.45), center + Vector2(-r * 0.32, r * 0.9), HOODIE_DARK, 3.0)
	canvas.draw_line(center + Vector2(r * 0.25, r * 0.45), center + Vector2(r * 0.32, r * 0.9), HOODIE_DARK, 3.0)
	# neck
	canvas.draw_rect(Rect2(center + Vector2(-r * 0.18, r * 0.12), Vector2(r * 0.36, r * 0.3)), SKIN_DARK)
	# head
	canvas.draw_circle(center + Vector2(0, -r * 0.18), r * 0.58, SKIN)
	# ears
	canvas.draw_circle(center + Vector2(-r * 0.56, -r * 0.14), r * 0.1, SKIN)
	canvas.draw_circle(center + Vector2(r * 0.56, -r * 0.14), r * 0.1, SKIN)
	# hair under beanie
	canvas.draw_circle(center + Vector2(0, -r * 0.3), r * 0.6, HAIR)
	canvas.draw_circle(center + Vector2(0, -r * 0.02), r * 0.55, SKIN)
	# beanie
	canvas.draw_arc(center + Vector2(0, -r * 0.28), r * 0.6, PI, TAU, 24, BEANIE, r * 0.36)
	canvas.draw_rect(Rect2(center + Vector2(-r * 0.6, -r * 0.38), Vector2(r * 1.2, r * 0.16)), BEANIE_DARK)
	canvas.draw_circle(center + Vector2(0, -r * 0.88), r * 0.12, Color("#ffe066"))
	# glasses
	var lens := Color(0.2, 0.9, 1.0, 0.22)
	canvas.draw_circle(center + Vector2(-r * 0.22, -r * 0.12), r * 0.21, lens)
	canvas.draw_circle(center + Vector2(r * 0.22, -r * 0.12), r * 0.21, lens)
	canvas.draw_arc(center + Vector2(-r * 0.22, -r * 0.12), r * 0.21, 0.0, TAU, 20, GLASS, 2.0)
	canvas.draw_arc(center + Vector2(r * 0.22, -r * 0.12), r * 0.21, 0.0, TAU, 20, GLASS, 2.0)
	canvas.draw_line(center + Vector2(-r * 0.01, -r * 0.12), center + Vector2(r * 0.01, -r * 0.12), GLASS, 2.0)
	# eyes
	var eye_color := Color("#1a1026")
	if blink or expression == "sleepy":
		canvas.draw_line(center + Vector2(-r * 0.32, -r * 0.12), center + Vector2(-r * 0.12, -r * 0.12), eye_color, 2.0)
		canvas.draw_line(center + Vector2(r * 0.12, -r * 0.12), center + Vector2(r * 0.32, -r * 0.12), eye_color, 2.0)
	else:
		canvas.draw_circle(center + Vector2(-r * 0.22, -r * 0.14), r * 0.07, eye_color)
		canvas.draw_circle(center + Vector2(r * 0.22, -r * 0.14), r * 0.07, eye_color)
		canvas.draw_circle(center + Vector2(-r * 0.2, -r * 0.16), r * 0.025, Color.WHITE)
		canvas.draw_circle(center + Vector2(r * 0.24, -r * 0.16), r * 0.025, Color.WHITE)
	# brows
	var brow_y := -r * 0.4
	if expression in ["worried", "sleepy"]:
		canvas.draw_line(center + Vector2(-r * 0.38, brow_y + r * 0.05), center + Vector2(-r * 0.1, brow_y - r * 0.03), HAIR, 2.5)
		canvas.draw_line(center + Vector2(r * 0.38, brow_y + r * 0.05), center + Vector2(r * 0.1, brow_y - r * 0.03), HAIR, 2.5)
	elif expression == "shock":
		canvas.draw_line(center + Vector2(-r * 0.38, brow_y - r * 0.05), center + Vector2(-r * 0.1, brow_y + r * 0.02), HAIR, 2.5)
		canvas.draw_line(center + Vector2(r * 0.38, brow_y - r * 0.05), center + Vector2(r * 0.1, brow_y + r * 0.02), HAIR, 2.5)
	else:
		canvas.draw_line(center + Vector2(-r * 0.36, brow_y), center + Vector2(-r * 0.1, brow_y), HAIR, 2.5)
		canvas.draw_line(center + Vector2(r * 0.36, brow_y), center + Vector2(r * 0.1, brow_y), HAIR, 2.5)
	# mouth
	var mouth_y := r * 0.16
	if expression == "excited":
		canvas.draw_arc(center + Vector2(0, mouth_y - r * 0.05), r * 0.16, 0.2, PI - 0.2, 14, Color("#5c2237"), 3.0)
	elif expression == "worried":
		canvas.draw_arc(center + Vector2(0, mouth_y + r * 0.1), r * 0.12, PI + 0.3, TAU - 0.3, 12, Color("#5c2237"), 2.5)
	elif expression == "sleepy":
		canvas.draw_line(center + Vector2(-r * 0.1, mouth_y), center + Vector2(r * 0.1, mouth_y), Color("#5c2237"), 2.0)
	elif expression == "shock":
		canvas.draw_circle(center + Vector2(0, mouth_y), r * 0.08, Color("#5c2237"))
	else:
		canvas.draw_arc(center + Vector2(0, mouth_y - r * 0.03), r * 0.1, 0.3, PI - 0.3, 12, Color("#5c2237"), 2.5)
	# freckles
	canvas.draw_circle(center + Vector2(-r * 0.36, r * 0.05), r * 0.018, SKIN_DARK)
	canvas.draw_circle(center + Vector2(-r * 0.3, r * 0.08), r * 0.014, SKIN_DARK)
	canvas.draw_circle(center + Vector2(r * 0.36, r * 0.05), r * 0.018, SKIN_DARK)
	canvas.draw_circle(center + Vector2(r * 0.3, r * 0.08), r * 0.014, SKIN_DARK)
	# headset
	canvas.draw_arc(center + Vector2(0, -r * 0.2), r * 0.62, PI + 0.2, TAU - 0.2, 20, Color("#3a2f55"), 3.0)
	canvas.draw_rect(Rect2(center + Vector2(-r * 0.72, -r * 0.32), Vector2(r * 0.16, r * 0.35)), Color("#3a2f55"), true)
	canvas.draw_rect(Rect2(center + Vector2(r * 0.56, -r * 0.32), Vector2(r * 0.16, r * 0.35)), Color("#3a2f55"), true)
	canvas.draw_line(center + Vector2(r * 0.2, r * 0.25), center + Vector2(r * 0.35, r * 0.38), Color("#3a2f55"), 2.0)
	# mood extras
	match expression:
		"worried":
			canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(r * 0.55, -r * 0.45), center + Vector2(r * 0.62, -r * 0.25), center + Vector2(r * 0.48, -r * 0.25)]), Color("#39e6ff"))
		"sleepy":
			canvas.draw_string(JamStyle.FONT_TITLE, center + Vector2(r * 0.45, -r * 0.5), "z", HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(r * 0.22), Color("#b9aed6"))
			canvas.draw_string(JamStyle.FONT_TITLE, center + Vector2(r * 0.65, -r * 0.72), "Z", HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(r * 0.28), Color("#b9aed6"))
		"excited":
			draw_icon(canvas, "heart", Rect2(center + Vector2(r * 0.55, -r * 0.7), Vector2(r * 0.3, r * 0.3)), Color("#ff4d9d"))
			draw_icon(canvas, "star", Rect2(center + Vector2(-r * 0.85, -r * 0.6), Vector2(r * 0.25, r * 0.25)), Color("#ffe066"))
		"shock":
			canvas.draw_circle(center + Vector2(-r * 0.7, -r * 0.55), r * 0.05, Color("#ffe066"))
			canvas.draw_circle(center + Vector2(r * 0.78, -r * 0.2), r * 0.04, Color("#ffe066"))


static func draw_rival(canvas: CanvasItem, rect: Rect2, rival_id: String, color: Color, accent: Color, blink: bool, bob: float, reduced: bool) -> void:
	var center := rect.get_center() + Vector2(0, bob * (0.0 if reduced else 1.0))
	var r := minf(rect.size.x, rect.size.y) * 0.42
	match rival_id:
		"pixel":
			# shark hoodie speedrunner
			canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-r * 0.9, r * 0.8), center + Vector2(-r * 0.55, -r * 0.55), center + Vector2(0, -r * 0.9), center + Vector2(r * 0.55, -r * 0.55), center + Vector2(r * 0.9, r * 0.8)]), color.darkened(0.35))
			canvas.draw_circle(center + Vector2(0, -r * 0.05), r * 0.48, color)
			canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-r * 0.5, -r * 0.1), center + Vector2(0, -r * 0.35), center + Vector2(r * 0.5, -r * 0.1), center + Vector2(0, r * 0.05)]), Color("#0c0a1c"))
			for i in 4:
				canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-r * 0.35 + float(i) * r * 0.22, r * 0.02), center + Vector2(-r * 0.25 + float(i) * r * 0.22, r * 0.2), center + Vector2(-r * 0.15 + float(i) * r * 0.22, r * 0.02)]), Color.WHITE)
			canvas.draw_circle(center + Vector2(-r * 0.18, -r * 0.08), r * 0.06, accent)
			canvas.draw_circle(center + Vector2(r * 0.18, -r * 0.08), r * 0.06, accent)
			canvas.draw_rect(Rect2(center + Vector2(-r * 0.6, -r * 0.35), Vector2(r * 1.2, r * 0.12)), Color("#0c0a1c"))
			canvas.draw_line(center + Vector2(0, r * 0.3), center + Vector2(r * 0.25, r * 0.42), Color("#0c0a1c"), 2.0)
		"noodle":
			# art-school kid with a beret and paint splatter
			canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-r * 0.9, r * 0.85), center + Vector2(-r * 0.6, r * 0.1), center + Vector2(0, -r * 0.1), center + Vector2(r * 0.6, r * 0.1), center + Vector2(r * 0.9, r * 0.85)]), color.darkened(0.4))
			canvas.draw_circle(center + Vector2(0, -r * 0.1), r * 0.5, SKIN)
			canvas.draw_circle(center + Vector2(0, -r * 0.38), r * 0.55, color)
			canvas.draw_circle(center + Vector2(-r * 0.4, -r * 0.55), r * 0.28, color)
			canvas.draw_circle(center + Vector2(r * 0.45, -r * 0.6), r * 0.22, color.lightened(0.2))
			canvas.draw_rect(Rect2(center + Vector2(-r * 0.45, -r * 0.72), Vector2(r * 0.9, r * 0.18)), accent.darkened(0.2))
			canvas.draw_circle(center + Vector2(-r * 0.18, -r * 0.08), r * 0.07, Color("#1a1026"))
			canvas.draw_circle(center + Vector2(r * 0.18, -r * 0.08), r * 0.07, Color("#1a1026"))
			canvas.draw_arc(center + Vector2(0, r * 0.12), r * 0.13, 0.2, PI - 0.2, 12, Color("#5c2237"), 2.5)
			canvas.draw_circle(center + Vector2(-r * 0.5, r * 0.25), r * 0.1, accent)
			canvas.draw_circle(center + Vector2(-r * 0.35, r * 0.1), r * 0.06, Color("#39e6ff"))
		"baron":
			# chaos gremlin with antennae and cape
			canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-r * 0.95, r * 0.8), center + Vector2(-r * 0.5, -r * 0.3), center + Vector2(0, -r * 0.15), center + Vector2(r * 0.5, -r * 0.3), center + Vector2(r * 0.95, r * 0.8)]), color.darkened(0.35))
			canvas.draw_circle(center + Vector2(0, -r * 0.05), r * 0.46, color)
			canvas.draw_line(center + Vector2(-r * 0.2, -r * 0.45), center + Vector2(-r * 0.35, -r * 0.85), Color("#0c0a1c"), 2.0)
			canvas.draw_line(center + Vector2(r * 0.2, -r * 0.45), center + Vector2(r * 0.35, -r * 0.85), Color("#0c0a1c"), 2.0)
			canvas.draw_circle(center + Vector2(-r * 0.35, -r * 0.88), r * 0.09, accent)
			canvas.draw_circle(center + Vector2(r * 0.35, -r * 0.88), r * 0.09, accent)
			canvas.draw_circle(center + Vector2(-r * 0.17, -r * 0.08), r * 0.1, Color("#0c0a1c"))
			canvas.draw_circle(center + Vector2(r * 0.17, -r * 0.08), r * 0.1, Color("#0c0a1c"))
			canvas.draw_circle(center + Vector2(-r * 0.17, -r * 0.08), r * 0.04, accent)
			canvas.draw_circle(center + Vector2(r * 0.17, -r * 0.08), r * 0.04, accent)
			canvas.draw_arc(center + Vector2(0, r * 0.1), r * 0.18, 0.15, PI - 0.15, 12, Color("#0c0a1c"), 2.5)
			canvas.draw_rect(Rect2(center + Vector2(-r * 0.12, r * 0.18), Vector2(r * 0.24, r * 0.1)), Color.WHITE)
		_:
			canvas.draw_circle(center, r * 0.7, color)
	if blink:
		canvas.draw_line(center + Vector2(-r * 0.25, -r * 0.08), center + Vector2(-r * 0.08, -r * 0.08), Color("#0c0a1c"), 2.0)
		canvas.draw_line(center + Vector2(r * 0.08, -r * 0.08), center + Vector2(r * 0.25, -r * 0.08), Color("#0c0a1c"), 2.0)
