@tool
extends Area2D
## A light shard. It glimmers in the dark; touching it grows the orb's light.

## Light radius restored on pickup (pixels).
@export var light_amount: float = 48.0
## Visual size of the shard. The pickup radius is a bit larger.
@export var size: float = 9.0:
	set(value):
		size = value
		queue_redraw()
## Shard color.
@export var color: Color = Color(0.55, 0.9, 1.0)
## Spin speed (radians per second).
@export var spin_speed: float = 1.5


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded

	var shape := CircleShape2D.new()
	shape.radius = size * 1.8
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	rotation += spin_speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("add_light"):
		body.add_light(light_amount)
		queue_free()


func _draw() -> void:
	var diamond := PackedVector2Array([
		Vector2(0, -size * 1.4), Vector2(size, 0), Vector2(0, size * 1.4), Vector2(-size, 0)
	])
	draw_colored_polygon(diamond, color)
	draw_arc(Vector2.ZERO, size * 1.9, 0.0, TAU, 24, Color(color, 0.25), 1.5)
