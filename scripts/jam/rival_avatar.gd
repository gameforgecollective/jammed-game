class_name RivalAvatar
extends Control
## Small procedural portrait for each rival team.

var rival_id := "pixel"
var team_color := Color("#b6ff5c")
var accent := Color("#39e6ff")
var reduced := false
var _time := 0.0
var _blink_timer := 2.0
var _blink := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	if reduced:
		return
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink = true
		_blink_timer = randf_range(2.4, 5.5)
		get_tree().create_timer(0.1).timeout.connect(func() -> void:
			_blink = false
			queue_redraw()
		)
	queue_redraw()


func _draw() -> void:
	var bob := sin(_time * 1.7 + 1.2) * 1.5 if not reduced else 0.0
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5
	draw_circle(center, radius * 0.94, Color("#100c22"))
	draw_circle(center, radius * 0.94, Color(team_color, 0.5), false, 2.0)
	var inner := Rect2(Vector2.ZERO, size).grow(-radius * 0.15)
	JamArt.draw_rival(self, inner, rival_id, team_color, accent, _blink, bob, reduced)
