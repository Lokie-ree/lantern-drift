@tool
extends Area2D
## A patrolling shadow. It chases the orb only while the orb is moving too fast nearby.

@export_group("Patrol")
## Second patrol point, relative to where the shadow starts. Shown as a purple line in the editor.
@export var patrol_offset: Vector2 = Vector2(250, 0):
	set(value):
		patrol_offset = value
		queue_redraw()
## Speed while patrolling (pixels per second).
@export var patrol_speed: float = 80.0

@export_group("Chase")
## Speed while chasing (pixels per second).
@export var chase_speed: float = 210.0
## How close a fast orb must be to be noticed. Shown as a red circle in the editor.
@export var detect_radius: float = 300.0:
	set(value):
		detect_radius = value
		queue_redraw()
## The shadow won't chase an orb farther than this from its home point.
@export var leash_radius: float = 475.0
## Seconds the shadow keeps chasing after you slow down or break line of sight.
@export var forget_delay: float = 0.7
## If on, walls block the shadow's view: it can't notice an orb it can't see.
@export var needs_line_of_sight: bool = true
## Physics layers that block sight (walls are on layer 1).
@export_flags_2d_physics var sight_mask: int = 1

@export_group("Look")
## Body radius and hitbox size.
@export var size: float = 22.0:
	set(value):
		size = value
		queue_redraw()
## Body color.
@export var body_color: Color = Color(0.14, 0.06, 0.22)
## Eye color while patrolling.
@export var eye_color: Color = Color(0.8, 0.5, 1.0)
## Eye color while chasing.
@export var alert_eye_color: Color = Color(1.0, 0.25, 0.25)

var chasing: bool = false

var _home: Vector2
var _going_out: bool = true
var _forget_timer: float = 0.0
var _player: Node2D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# Unshaded = always visible, so its glowing eyes can be spotted in the dark.
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded

	_home = global_position
	var shape := CircleShape2D.new()
	shape.radius = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node2D
		if _player == null:
			return

	var was_chasing: bool = chasing
	if _player_is_noticeable():
		chasing = true
		_forget_timer = forget_delay
	else:
		_forget_timer -= delta
		if _forget_timer <= 0.0:
			chasing = false

	var target: Vector2
	var speed: float
	if chasing:
		target = _player.global_position
		speed = chase_speed
	else:
		target = _home + patrol_offset if _going_out else _home
		speed = patrol_speed
		if global_position.distance_to(target) < 4.0:
			_going_out = not _going_out
	global_position = global_position.move_toward(target, speed * delta)

	if was_chasing != chasing:
		queue_redraw()

	for body in get_overlapping_bodies():
		if body.has_method("take_hit"):
			body.take_hit(global_position)


func _player_is_noticeable() -> bool:
	if not _player.is_moving_fast():
		return false
	var distance: float = global_position.distance_to(_player.global_position)
	var distance_from_home: float = _home.distance_to(_player.global_position)
	if distance > detect_radius or distance_from_home > leash_radius:
		return false
	return _can_see_player()


func _can_see_player() -> bool:
	if not needs_line_of_sight:
		return true
	var query := PhysicsRayQueryParameters2D.create(global_position, _player.global_position, sight_mask)
	var player_body := _player as CollisionObject2D
	if player_body:
		query.exclude = [player_body.get_rid()]
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	return hit.is_empty()


func _draw() -> void:
	draw_circle(Vector2.ZERO, size, body_color)
	draw_arc(Vector2.ZERO, size, 0.0, TAU, 32, Color(0.45, 0.25, 0.6, 0.8), 2.0)
	var eyes: Color = alert_eye_color if chasing else eye_color
	draw_circle(Vector2(-size * 0.35, -size * 0.15), size * 0.14, eyes)
	draw_circle(Vector2(size * 0.35, -size * 0.15), size * 0.14, eyes)
	if Engine.is_editor_hint():
		draw_line(Vector2.ZERO, patrol_offset, Color(0.8, 0.5, 1.0, 0.7), 2.0)
		draw_circle(patrol_offset, 5.0, Color(0.8, 0.5, 1.0, 0.7))
		draw_arc(Vector2.ZERO, detect_radius, 0.0, TAU, 48, Color(1.0, 0.3, 0.3, 0.35), 1.0)
