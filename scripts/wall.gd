@tool
extends StaticBody2D
## A graybox cavern wall. Set its size in the Inspector; the collision matches automatically.
## Walls are only visible inside your light.

## Width and height of the wall, centered on the node.
@export var size: Vector2 = Vector2(200, 40):
	set(value):
		size = value
		queue_redraw()
## Wall color (as seen in full light).
@export var color: Color = Color(0.4, 0.4, 0.47)


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

	# A LightOccluder2D blocks lights that have shadows turned on (the watchers' beams),
	# so a gaze can't shine through rock. The orb's own light has shadows off, so it's unchanged.
	var polygon := OccluderPolygon2D.new()
	var h: Vector2 = size * 0.5
	polygon.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y),
		Vector2(h.x, h.y), Vector2(-h.x, h.y)])
	var occluder := LightOccluder2D.new()
	occluder.occluder = polygon
	add_child(occluder)


func _draw() -> void:
	draw_rect(Rect2(-size * 0.5, size), color)
