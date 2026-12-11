extends CanvasLayer
## Autoload "Touch": phone-only helpers that sit above every scene.
## For now it covers one thing: a web page can't turn a phone sideways for you, so an upright
## phone pauses the game and shows a picture asking you to turn it.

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

var _canvas: Node2D
var _time: float = 0.0
var _was_upright: bool = false


func _ready() -> void:
	layer = 20  # above the HUD (1) and the fades (10)
	# PROCESS_MODE_ALWAYS keeps this node running while the rest of the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw_picture)
	add_child(_canvas)


func _process(delta: float) -> void:
	_time += delta
	var upright: bool = is_upright()
	if upright != _was_upright:
		_was_upright = upright
		# Pausing freezes every node that isn't PROCESS_MODE_ALWAYS: the player, shadows,
		# the level timer. Turning the phone back unpauses right where you left off.
		get_tree().paused = upright
		_canvas.queue_redraw()  # one last redraw clears the picture when you turn back
	elif upright:
		_canvas.queue_redraw()  # keeps the phone picture turning


## True on a phone held upright. Only on the web: the desktop .exe never pauses for this.
func is_upright() -> bool:
	var window: Vector2i = DisplayServer.window_get_size()
	return OS.has_feature("web") and window.y > window.x


## True when the game should talk in taps instead of keys (phones and tablets).
func is_touch() -> bool:
	return DisplayServer.is_touchscreen_available()


func _draw_picture() -> void:
	if not is_upright():
		return
	var view: Vector2 = get_viewport().get_visible_rect().size
	_canvas.draw_rect(Rect2(Vector2.ZERO, view), backdrop_color)
	# Turn a quarter circle over the middle of each cycle, then snap back and start again.
	var turn: float = smoothstep(0.3, 0.7, fposmod(_time, turn_cycle) / turn_cycle) * PI / 2.0
	_canvas.draw_set_transform(view / 2.0, turn)
	_canvas.draw_rect(Rect2(-phone_size / 2.0, phone_size), phone_color, false, phone_line)
	_canvas.draw_circle(Vector2(0, phone_size.y * 0.4), phone_line, phone_color)
	_canvas.draw_set_transform(Vector2.ZERO)
