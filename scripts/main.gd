@tool
extends Node2D
## Draws the cavern floor, adds darkness, wires up win/lose, and runs the HUD.

## Size of the cavern floor (pixels). Keep it matched to the boundary walls.
@export var cavern_size: Vector2 = Vector2(2400, 1400):
	set(value):
		cavern_size = value
		queue_redraw()
## Floor color (as seen in full light).
@export var floor_color: Color = Color(0.2, 0.21, 0.27)
## How dark the cavern is outside your light. Black = pitch dark.
@export var darkness: Color = Color(0.03, 0.03, 0.06)

# Untyped on purpose: these call methods from our own scripts.
@onready var player = $Player
@onready var exit_portal = $Exit
@onready var hud_label: Label = $HUD/Label

var _state: String = "playing"


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# Darkness is added at runtime so the editor view stays bright and easy to edit.
	var dark := CanvasModulate.new()
	dark.color = darkness
	add_child(dark)

	player.died.connect(_on_player_died)
	exit_portal.reached.connect(_on_exit_reached)


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.physical_keycode == KEY_R:
		get_tree().reload_current_scene()


func _on_player_died() -> void:
	if _state == "playing":
		_state = "lost"


func _on_exit_reached() -> void:
	if _state == "playing":
		_state = "won"
		player.stop()


func _update_hud() -> void:
	var text: String = "Light: %d" % int(player.light_radius)
	match _state:
		"playing":
			if player.is_moving_fast():
				text += "\nTOO FAST - the shadows can sense you"
		"won":
			text += "\n\nYou found the way out!  Press R to drift again."
		"lost":
			text += "\n\nYour light went out.  Press R to try again."
	text += "\n\nWASD / Arrows: drift      R: restart"
	hud_label.text = text


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, cavern_size), floor_color)
