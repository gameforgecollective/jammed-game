class_name MikaAvatar
extends Control
## Mika, the overworked buddy. Procedural portrait with blink, bob and reactions.

var expression := "happy"
var base_expression := "happy"
var reduced := false
var accent := Color("#ff4d9d")
var _time := 0.0
var _blink_timer := 2.0
var _blink := false
var _reaction_timer := 0.0
var _pop := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	if reduced:
		queue_redraw()
		return
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink = true
		_blink_timer = randf_range(2.2, 5.0)
		get_tree().create_timer(0.12).timeout.connect(func() -> void:
			_blink = false
			queue_redraw()
		)
	if _reaction_timer > 0.0:
		_reaction_timer -= delta
		if _reaction_timer <= 0.0:
			expression = base_expression
	if _pop > 0.0:
		_pop = maxf(0.0, _pop - delta * 3.0)
	queue_redraw()


func set_base(new_expression: String) -> void:
	base_expression = new_expression
	if _reaction_timer <= 0.0:
		expression = new_expression
	queue_redraw()


func react(new_expression: String, duration: float = 1.0) -> void:
	expression = new_expression
	_reaction_timer = duration
	_pop = 1.0
	queue_redraw()


func _draw() -> void:
	var bob := sin(_time * 2.0) * 2.0 if not reduced else 0.0
	var scale_bump := 1.0 + _pop * 0.06
	var rect := Rect2(Vector2.ZERO, size)
	# Badge background and ring.
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5
	draw_circle(center, radius * 0.96, Color("#100c22"))
	draw_circle(center, radius * 0.96, Color(accent, 0.45), false, 2.0)
	draw_arc(center, radius * 0.88, _time * 0.5, _time * 0.5 + PI * 1.4, 32, Color(accent, 0.55), 2.0)
	# Draw Mika inside a slightly padded rect, centered on the badge.
	draw_set_transform(center, 0.0, Vector2.ONE * scale_bump)
	var art_rect := Rect2(-size * 0.44, size * 0.88)
	JamArt.draw_mika(self, art_rect, expression, _blink, bob, accent, reduced)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
