@tool
extends Area2D
## A current: a rectangle of moving water/air that pushes the orb along `flow`.
## Drift with it and you'll be carried past the speed limit; thrust against it to stay quiet.

## Width and height of the current zone, centered on the node. The hitbox matches.
@export var size: Vector2 = Vector2(400, 300):
	set(value):
		size = value
		queue_redraw()
## Direction the current flows. It's normalized, so only the direction matters.
@export var flow: Vector2 = Vector2.RIGHT:
	set(value):
		flow = value
		queue_redraw()
## How hard the current pushes (pixels per second squared). The orb's thrust is 600.
## With no input, the orb settles at about strength / drag (400 / 1.6 = 250 px/s, just over the limit).
@export var strength: float = 400.0

@export_group("Look")
## Zone tint (keep it faint).
@export var tint: Color = Color(0.35, 0.65, 1.0, 0.06)
## Streak color. Streaks glow in the dark so you can read the current outside your light.
@export var streak_color: Color = Color(0.5, 0.8, 1.0, 0.35)
## Number of moving streaks.
@export var streak_count: int = 26
## Streak length (pixels).
@export var streak_length: float = 34.0
## How fast the streaks travel (pixels per second). Visual only.
@export var streak_speed: float = 160.0

var _time: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded

	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	# get_overlapping_bodies() lists every physics body inside this Area2D right now.
	for body in get_overlapping_bodies():
		if body.has_method("apply_push"):
			body.apply_push(flow.normalized() * strength * delta)


func _draw() -> void:
	var rect := Rect2(-size * 0.5, size)
	draw_rect(rect, tint)
	var dir: Vector2 = flow.normalized() if flow != Vector2.ZERO else Vector2.RIGHT
	var side := Vector2(-dir.y, dir.x)
	# Length of the zone along the flow and across it.
	var along: float = absf(dir.x) * size.x + absf(dir.y) * size.y
	var across: float = absf(side.x) * size.x + absf(side.y) * size.y
	for i in streak_count:
		# Fixed pseudo-random lane and phase per streak, so the pattern is stable.
		var lane: float = fposmod(i * 0.618034, 1.0) - 0.5
		var offset: float = fposmod(sin(i * 12.9898) * 43758.5453, 1.0)  # unrelated to lane
		var phase: float = fposmod(offset + _time * streak_speed / along, 1.0)
		var center: Vector2 = dir * (phase - 0.5) * along + side * lane * across * 0.9
		var tail: Vector2 = center - dir * streak_length
		var fade: float = sin(phase * PI)  # fade in at the start, out at the end
		if rect.has_point(center) and rect.has_point(tail):
			draw_line(tail, center, Color(streak_color, streak_color.a * fade), 2.0)
	if Engine.is_editor_hint():
		draw_rect(rect, Color(streak_color, 0.6), false, 2.0)
		draw_line(Vector2.ZERO, dir * 60.0, Color(streak_color, 0.9), 4.0)
