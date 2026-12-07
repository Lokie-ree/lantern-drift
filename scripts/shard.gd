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

@export_group("Pickup Burst")
## Number of sparks in the pickup burst.
@export var burst_amount: int = 24
## Slowest spark speed (pixels per second).
@export var burst_speed_min: float = 60.0
## Fastest spark speed (pixels per second).
@export var burst_speed_max: float = 230.0
## How long each spark lives (seconds).
@export var burst_lifetime: float = 0.5
## Spark size at the start (pixels). Sparks shrink to nothing as they fade.
@export var burst_spark_size: float = 6.0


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
		_spawn_burst()
		queue_free()


## A one-shot spray of sparks. It's added to our parent, not to us, so it outlives the shard.
func _spawn_burst() -> void:
	var sparks := CPUParticles2D.new()
	sparks.one_shot = true
	sparks.explosiveness = 1.0  # emit every spark at once
	sparks.amount = burst_amount
	sparks.lifetime = burst_lifetime
	sparks.spread = 180.0  # all directions
	sparks.gravity = Vector2.ZERO
	sparks.initial_velocity_min = burst_speed_min
	sparks.initial_velocity_max = burst_speed_max
	sparks.damping_min = burst_speed_min  # slow down as they fly
	sparks.damping_max = burst_speed_max
	sparks.scale_amount_min = burst_spark_size
	sparks.scale_amount_max = burst_spark_size
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(1.0, 0.0))
	sparks.scale_amount_curve = shrink
	var fade := Gradient.new()
	fade.set_color(0, color)
	fade.set_color(1, Color(color, 0.0))
	sparks.color_ramp = fade
	sparks.material = material  # unshaded, so sparks glow in the dark
	sparks.finished.connect(sparks.queue_free)
	get_parent().add_child(sparks)
	sparks.global_position = global_position  # set after add_child so the level's offset is respected
	sparks.emitting = true


func _draw() -> void:
	var diamond := PackedVector2Array([
		Vector2(0, -size * 1.4), Vector2(size, 0), Vector2(0, size * 1.4), Vector2(-size, 0)
	])
	draw_colored_polygon(diamond, color)
	draw_arc(Vector2.ZERO, size * 1.9, 0.0, TAU, 24, Color(color, 0.25), 1.5)
