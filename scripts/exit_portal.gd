@tool
extends Area2D
## The exit. Touching it wins the run.

signal reached

## Portal radius.
@export var size: float = 40.0:
	set(value):
		size = value
		queue_redraw()
## Portal color.
@export var color: Color = Color(0.55, 1.0, 0.7)

var _time: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded

	var shape := CircleShape2D.new()
	shape.radius = size * 0.8
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_time += delta
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		reached.emit()


func _draw() -> void:
	var pulse: float = 0.5 + 0.5 * sin(_time * 3.0)
	draw_circle(Vector2.ZERO, size * 0.35, Color(color, 0.6))
	draw_arc(Vector2.ZERO, size * (0.6 + 0.1 * pulse), 0.0, TAU, 40, color, 3.0)
	draw_arc(Vector2.ZERO, size, 0.0, TAU, 48, Color(color, 0.3 + 0.3 * pulse), 2.0)
