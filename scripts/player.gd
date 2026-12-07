@tool
extends CharacterBody2D
## The glowing orb: floaty inertia movement, a shrinking light radius, and "too fast" detection.

signal died

const LIGHT_TEXTURE_SIZE: int = 256

@export_group("Movement")
## How hard input pushes the orb (pixels per second squared).
@export var thrust: float = 600.0
## Absolute top speed (pixels per second).
@export var max_speed: float = 340.0
## How quickly the orb glides to a stop. Higher = less floaty.
@export var drag: float = 1.6
## Above this speed, nearby shadows notice you and chase.
@export var fast_threshold: float = 230.0

@export_group("Light")
## Light radius at the start of a run (pixels).
@export var start_radius: float = 240.0
## Shards can't push the light above this radius.
@export var max_radius: float = 340.0
## Light lost every second, no matter what.
@export var drain_per_second: float = 9.0
## The run ends when the light shrinks to this radius.
@export var lose_radius: float = 24.0
## Light lost when a shadow touches you.
@export var hit_drain: float = 70.0
## Seconds of safety after being hit.
@export var hit_cooldown: float = 1.0
## Push-back speed when a shadow hits you.
@export var knockback: float = 380.0

@export_group("Look")
## Size of the orb body and its hitbox.
@export var orb_radius: float = 12.0:
	set(value):
		orb_radius = value
		queue_redraw()
## Orb and light color while moving safely.
@export var orb_color: Color = Color(1.0, 0.85, 0.45)
## Orb color while moving too fast.
@export var fast_color: Color = Color(1.0, 0.35, 0.3)

var light_radius: float = 0.0
var is_fast: bool = false
var alive: bool = true

var _hit_timer: float = 0.0
var _light: PointLight2D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	add_to_group("player")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded

	var shape := CircleShape2D.new()
	shape.radius = orb_radius
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

	_light = PointLight2D.new()
	_light.texture = _make_light_texture()
	_light.color = orb_color
	_light.energy = 1.3
	add_child(_light)

	set_light(start_radius)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or not alive:
		return

	var input_dir: Vector2 = _read_input()
	velocity += input_dir * thrust * delta
	velocity = velocity.lerp(Vector2.ZERO, 1.0 - exp(-drag * delta))
	velocity = velocity.limit_length(max_speed)
	move_and_slide()

	_hit_timer = maxf(_hit_timer - delta, 0.0)
	# Knockback is involuntary, so it never counts as "too fast" (prevents chain hits).
	is_fast = velocity.length() > fast_threshold and _hit_timer <= 0.0
	set_light(light_radius - drain_per_second * delta)
	queue_redraw()


func is_moving_fast() -> bool:
	return alive and is_fast


func is_alive() -> bool:
	return alive


func add_light(amount: float) -> void:
	set_light(light_radius + amount)


func take_hit(from_position: Vector2) -> void:
	if not alive or _hit_timer > 0.0:
		return
	_hit_timer = hit_cooldown
	velocity = (global_position - from_position).normalized() * knockback
	set_light(light_radius - hit_drain)


## Freezes the orb in place (used when the player wins).
func stop() -> void:
	alive = false
	is_fast = false
	velocity = Vector2.ZERO
	queue_redraw()


func set_light(value: float) -> void:
	light_radius = clampf(value, 0.0, max_radius)
	if _light:
		_light.texture_scale = light_radius / (LIGHT_TEXTURE_SIZE * 0.5)
	if alive and light_radius <= lose_radius:
		stop()
		if _light:
			_light.energy = 0.4
		died.emit()


func _read_input() -> Vector2:
	var arrows: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var wasd := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	)
	return (arrows + wasd).limit_length(1.0)


func _make_light_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = LIGHT_TEXTURE_SIZE
	texture.height = LIGHT_TEXTURE_SIZE
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture


func _draw() -> void:
	var body_color: Color = fast_color if is_fast else orb_color
	if _hit_timer > 0.0 and int(_hit_timer * 12.0) % 2 == 0:
		body_color.a = 0.3
	# Faint ring showing the edge of your light (your "health").
	var ring_radius: float = start_radius if Engine.is_editor_hint() else light_radius
	draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, 64, Color(orb_color, 0.18), 2.0)
	draw_circle(Vector2.ZERO, orb_radius, body_color)
	draw_circle(Vector2.ZERO, orb_radius * 0.45, Color(1, 1, 1, body_color.a))
