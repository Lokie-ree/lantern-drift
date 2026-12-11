extends CanvasLayer
## Autoload "Touch": phone-only helpers that sit above every scene.
## - A floating thumbstick: put a thumb down anywhere and drag. It presses the same ui_ actions
##   the arrow keys and controller stick use, so the player never asks where input came from.
## - A small restart icon in the corner while you play.
## - A web page can't turn a phone sideways for you, so an upright phone pauses the game and
##   shows a picture asking you to turn it.

## Sent when the restart icon is tapped. main.gd listens and restarts the level.
signal restart_tapped

@export_group("Thumbstick")
## How far the thumb drags for full speed (game pixels). Less than that gives gentle drifting.
@export var stick_radius: float = 90.0
## Size of the knob under your thumb (game pixels).
@export var knob_radius: float = 30.0
## Color of the ring and knob. Faint, so it doesn't light up the dark.
@export var stick_color: Color = Color(0.82, 0.86, 0.95, 0.18)

@export_group("Restart icon")
## Center of the restart icon (game pixels, from the top left).
@export var restart_at: Vector2 = Vector2(1230, 50)
## Size of the icon.
@export var restart_radius: float = 18.0
## How close a tap has to land. Bigger than the icon, because thumbs are.
@export var restart_touch_radius: float = 60.0
## Color of the icon.
@export var restart_color: Color = Color(0.82, 0.86, 0.95, 0.3)

@export_group("Turn your phone")
## Color behind the picture. Black, to match the bars above and below the game on an upright phone.
@export var backdrop_color: Color = Color.BLACK
## Color of the phone outline. The same pale blue as the HUD text.
@export var phone_color: Color = Color(0.82, 0.86, 0.95)
## Size of the phone outline (game pixels). Big, because an upright phone shrinks the whole game.
@export var phone_size: Vector2 = Vector2(300, 540)
## Thickness of the phone outline (game pixels).
@export var phone_line: float = 18.0
## Seconds for one full turn-and-return of the phone picture.
@export var turn_cycle: float = 2.0

## True only while a level is being played. main.gd turns it on and off.
var steering: bool = false:
	set(value):
		steering = value
		if not value:
			_let_go()

var _canvas: Node2D
var _time: float = 0.0
var _was_upright: bool = false
var _stick_finger: int = -1  # which finger is steering; -1 = none
var _stick_home: Vector2 = Vector2.ZERO
var _stick_now: Vector2 = Vector2.ZERO


func _ready() -> void:
	layer = 20  # above the HUD (1) and the fades (10)
	# PROCESS_MODE_ALWAYS keeps this node running while the rest of the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw_controls)
	add_child(_canvas)


func _process(delta: float) -> void:
	_time += delta
	var upright: bool = is_upright()
	if upright != _was_upright:
		_was_upright = upright
		# Pausing freezes every node that isn't PROCESS_MODE_ALWAYS: the player, shadows,
		# the level timer. Turning the phone back unpauses right where you left off.
		get_tree().paused = upright
		_let_go()
	_canvas.queue_redraw()


## True on a phone held upright. Only on the web: the desktop .exe never pauses for this.
func is_upright() -> bool:
	var window: Vector2i = DisplayServer.window_get_size()
	return OS.has_feature("web") and window.y > window.x


## True when the game should talk in taps instead of keys (phones and tablets).
func is_touch() -> bool:
	return DisplayServer.is_touchscreen_available()


## _input sees every event first, before the scenes' _unhandled_input. Each finger has its
## own index, so a second finger can tap restart while the first one keeps steering.
func _input(event: InputEvent) -> void:
	if not steering or is_upright():
		return
	var touch := event as InputEventScreenTouch
	if touch:
		if touch.pressed:
			_finger_down(touch.index, touch.position)
		elif touch.index == _stick_finger:
			_let_go()
		return
	var drag := event as InputEventScreenDrag
	if drag and drag.index == _stick_finger:
		_stick_now = drag.position
		_steer()


func _finger_down(finger: int, at: Vector2) -> void:
	if at.distance_to(restart_at) < restart_touch_radius:
		get_viewport().set_input_as_handled()  # this tap is used up; nothing else sees it
		restart_tapped.emit()
	elif _stick_finger == -1:
		_stick_finger = finger
		_stick_home = at
		_stick_now = at


## How far the thumb is from where it landed, as -1..1 on each axis, pressed into the actions.
## action_press() takes a strength, so half a drag is half a tilt, like the controller stick.
func _steer() -> void:
	var push: Vector2 = ((_stick_now - _stick_home) / stick_radius).limit_length(1.0)
	_set_strength("ui_left", -push.x)
	_set_strength("ui_right", push.x)
	_set_strength("ui_up", -push.y)
	_set_strength("ui_down", push.y)


func _set_strength(action: String, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _let_go() -> void:
	if _stick_finger == -1:
		return
	_stick_finger = -1
	for action in ["ui_left", "ui_right", "ui_up", "ui_down"]:
		Input.action_release(action)


func _draw_controls() -> void:
	if is_upright():
		_draw_turn_phone()
		return
	if not steering or not is_touch():
		return
	_draw_restart()
	if _stick_finger != -1:
		var knob: Vector2 = _stick_home + (_stick_now - _stick_home).limit_length(stick_radius)
		_canvas.draw_arc(_stick_home, stick_radius, 0.0, TAU, 48, stick_color, 3.0, true)
		_canvas.draw_circle(knob, knob_radius, stick_color)


## A circular arrow, the usual "start over" sign.
func _draw_restart() -> void:
	_canvas.draw_arc(restart_at, restart_radius, 0.6, TAU - 0.3, 24, restart_color, 4.0, true)
	var tip: Vector2 = restart_at + Vector2.from_angle(0.6) * restart_radius
	_canvas.draw_colored_polygon([tip + Vector2(-11, 0), tip + Vector2(8, 4), tip + Vector2(3, -14)], restart_color)


func _draw_turn_phone() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	_canvas.draw_rect(Rect2(Vector2.ZERO, view), backdrop_color)
	# Turn a quarter circle over the middle of each cycle, then snap back and start again.
	var turn: float = smoothstep(0.3, 0.7, fposmod(_time, turn_cycle) / turn_cycle) * PI / 2.0
	_canvas.draw_set_transform(view / 2.0, turn)
	_canvas.draw_rect(Rect2(-phone_size / 2.0, phone_size), phone_color, false, phone_line)
	_canvas.draw_circle(Vector2(0, phone_size.y * 0.4), phone_line, phone_color)
	_canvas.draw_set_transform(Vector2.ZERO)
