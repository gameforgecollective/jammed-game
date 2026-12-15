class_name JamFX
extends Control
## Lightweight procedural particle layer for confetti, sparks, hearts and crashes.

var reduced := false
var screen_shake := true
var _particles: Array[Dictionary] = []
var _flash := 0.0
var _flash_color := Color.WHITE


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func burst(kind: String, at: Vector2, strength: float = 1.0, color: Color = Color.WHITE) -> void:
	if reduced and kind not in ["warning", "crash"]:
		return
	var count := 0
	var palette: Array[Color] = [color]
	match kind:
		"confetti":
			count = 34
			palette = [Color("#ff4d9d"), Color("#39e6ff"), Color("#b6ff5c"), Color("#ffb03a"), Color("#ffe066")]
		"sparkle":
			count = 14
			palette = [Color("#39e6ff"), Color("#ffffff"), Color("#b6ff5c")]
		"build":
			count = 20
			palette = [Color("#39e6ff"), Color("#ffffff"), Color("#b6ff5c")]
		"bug":
			count = 12
			palette = [Color("#b6ff5c"), Color("#9b7bff"), Color("#ff5a5a")]
		"fix":
			count = 18
			palette = [Color("#b6ff5c"), Color("#39e6ff")]
		"wrong":
			count = 16
			palette = [Color("#ff5a5a"), Color("#ffb03a")]
		"crash":
			count = 28
			palette = [Color("#ff5a5a"), Color("#ffb03a"), Color("#ffffff")]
			_flash = 0.35
			_flash_color = Color("#ff5a5a")
		"phase":
			count = 26
			palette = [Color("#ffb03a"), Color("#39e6ff"), Color("#ff4d9d")]
		"hearts":
			count = 10
			palette = [Color("#ff4d9d"), Color("#ff9ecb")]
		"coffee":
			count = 10
			palette = [Color("#ffb03a"), Color("#ffffff")]
		"warning":
			count = 8
			palette = [Color("#ff5a5a")]
			_flash = 0.18
			_flash_color = Color("#ff5a5a")
	if reduced:
		count = mini(count, 8)
	for i in count:
		var angle := randf() * TAU
		var speed := randf_range(40.0, 190.0) * strength
		var life := randf_range(0.4, 1.2)
		var particle := {
			"p": at,
			"v": Vector2(cos(angle), sin(angle)) * speed + Vector2(0, -30.0),
			"life": life,
			"max_life": life,
			"color": palette[randi() % palette.size()],
			"size": randf_range(2.0, 6.0) * (1.0 + strength * 0.3),
			"rot": randf() * TAU,
			"spin": randf_range(-8.0, 8.0),
			"kind": kind,
			"shape": randi() % 3,
		}
		_particles.append(particle)
	queue_redraw()


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 1.8)
	var alive: Array[Dictionary] = []
	for particle: Dictionary in _particles:
		particle.life = float(particle.life) - delta
		if float(particle.life) <= 0.0:
			continue
		particle.p = (particle.p as Vector2) + (particle.v as Vector2) * delta
		particle.v = (particle.v as Vector2) + Vector2(0, 280.0) * delta
		particle.rot = float(particle.rot) + float(particle.spin) * delta
		if particle.kind == "hearts":
			particle.v = (particle.v as Vector2) * 0.98
		alive.append(particle)
	_particles = alive
	queue_redraw()


func _draw() -> void:
	for particle: Dictionary in _particles:
		var alpha := clampf(float(particle.life) / maxf(0.01, float(particle.max_life)), 0.0, 1.0)
		var c: Color = particle.color
		c.a = alpha
		var p: Vector2 = particle.p
		var s: float = particle.size
		match str(particle.kind):
			"hearts":
				JamArt.draw_icon(self, "heart", Rect2(p - Vector2(s, s), Vector2(s * 2.0, s * 2.0)), c)
			"confetti", "phase":
				draw_set_transform(p, float(particle.rot), Vector2.ONE)
				draw_rect(Rect2(Vector2(-s * 0.5, -s * 0.25), Vector2(s, s * 0.5)), c)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"sparkle", "build", "fix":
				JamArt.draw_icon(self, "star", Rect2(p - Vector2(s, s), Vector2(s * 2.0, s * 2.0)), c)
			"bug":
				draw_circle(p, s * 0.7, c)
				draw_line(p + Vector2(-s, -s), p + Vector2(s, s), Color(0, 0, 0, alpha * 0.4), 1.0)
			"coffee":
				draw_circle(p, s * (1.0 + (1.0 - alpha)), Color(c, alpha * 0.5))
			_:
				draw_circle(p, s * 0.8, c)
	if _flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(_flash_color, _flash * 0.25))
