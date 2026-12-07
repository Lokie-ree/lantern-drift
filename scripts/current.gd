@tool
extends Area2D
## A current: an invisible zone of moving water/air that pushes the orb along `flow`.
## You hear it before you see it; inside your light, drifting specks show which way it runs.
## Drift with it and you're carried past the speed limit; thrust against it to stay quiet.

const Tone = preload("res://scripts/tone.gd")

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

@export_group("Specks")
## Speck color. Specks are lit by your light like the walls, so they vanish in the dark.
@export var speck_color: Color = Color(0.75, 0.85, 0.95, 0.55)
## Specks per 10,000 square pixels of zone.
@export var speck_density: float = 1.4
## Speck length along the flow (pixels).
@export var speck_length: float = 7.0
## How fast the specks drift (pixels per second). Visual only.
@export var speck_speed: float = 120.0

@export_group("Sound")
## Rush loudness at the center of the current (decibels).
@export var rush_volume_db: float = -14.0
## How far past the zone's edge you can hear it (pixels).
@export var hearing_range: float = 350.0
## Darkness of the rush noise (0..1). Higher = deeper, softer.
@export_range(0.0, 0.99, 0.01) var rush_smoothing: float = 0.93

var _time: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

	# AudioStreamPlayer2D is a sound with a position: it gets quieter with distance
	# from the listener (the camera) and fades out completely past max_distance.
	var rush := AudioStreamPlayer2D.new()
	rush.stream = Tone.rush(2.0, rush_smoothing)
	rush.volume_db = rush_volume_db
	rush.max_distance = maxf(size.x, size.y) * 0.5 + hearing_range
	add_child(rush)
	# Skipped on the headless "Dummy" driver, which never releases a looping sound.
	if AudioServer.get_driver_name() != "Dummy":
		rush.play()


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
	var dir: Vector2 = flow.normalized() if flow != Vector2.ZERO else Vector2.RIGHT
	var side := Vector2(-dir.y, dir.x)
	# Length of the zone along the flow and across it.
	var along: float = absf(dir.x) * size.x + absf(dir.y) * size.y
	var across: float = absf(side.x) * size.x + absf(side.y) * size.y
	var count: int = int(size.x * size.y / 10000.0 * speck_density)
	for i in count:
		# Fixed pseudo-random lane and start point per speck, so the pattern is stable.
		var lane: float = fposmod(i * 0.618034, 1.0) - 0.5
		var offset: float = fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
		var phase: float = fposmod(offset + _time * speck_speed / along, 1.0)
		var head: Vector2 = dir * (phase - 0.5) * along + side * lane * across * 0.95
		var tail: Vector2 = head - dir * speck_length
		var fade: float = sin(phase * PI)  # fade in and out at the zone's ends
		if rect.has_point(head) and rect.has_point(tail):
			draw_line(tail, head, Color(speck_color, speck_color.a * fade), 2.0)
	if Engine.is_editor_hint():
		# Editor-only guides; the game never shows the zone itself.
		draw_rect(rect, Color(speck_color, 0.6), false, 2.0)
		draw_line(Vector2.ZERO, dir * 60.0, Color(speck_color, 0.9), 4.0)
