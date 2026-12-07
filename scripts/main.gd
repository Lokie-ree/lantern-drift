@tool
extends Node2D
## Picks the active level, adds darkness, wires up win/lose and level flow, and runs the HUD.

## How dark the cavern is outside your light. Black = pitch dark.
@export var darkness: Color = Color(0.03, 0.03, 0.06)
## How far the camera may look past the cavern edge (pixels).
@export var camera_margin: float = 40.0

## Which level is being played. Static, so it survives reloading the scene.
static var level_index: int = 0

# Untyped on purpose: these call methods from our own scripts.
@onready var player = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var hud_label: Label = $HUD/Label

var level
var level_count: int = 0
var _state: String = "playing"


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# Darkness is added at runtime so the editor view stays bright and easy to edit.
	var dark := CanvasModulate.new()
	dark.color = darkness
	add_child(dark)

	_pick_level()
	player.died.connect(_on_player_died)
	level.get_exit().reached.connect(_on_exit_reached)


func _pick_level() -> void:
	var levels: Array[Node] = $Levels.get_children()
	level_count = levels.size()
	level_index = clampi(level_index, 0, level_count - 1)
	level = levels[level_index]
	# Free the other levels so their walls, shards, and shadows don't exist this run.
	for other in levels:
		if other != level:
			$Levels.remove_child(other)
			other.free()

	player.drain_per_second = level.drain_per_second
	player.global_position = level.get_start_position()
	var bounds: Rect2 = level.get_bounds()
	camera.limit_left = int(bounds.position.x - camera_margin)
	camera.limit_top = int(bounds.position.y - camera_margin)
	camera.limit_right = int(bounds.end.x + camera_margin)
	camera.limit_bottom = int(bounds.end.y + camera_margin)
	camera.reset_smoothing()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	var key := event as InputEventKey
	if not key or not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_R:
			if _state == "won" and _is_last_level():
				level_index = 0
			get_tree().reload_current_scene()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if _state == "won":
				level_index = 0 if _is_last_level() else level_index + 1
				get_tree().reload_current_scene()


func _is_last_level() -> bool:
	return level_index >= level_count - 1


func _on_player_died() -> void:
	if _state == "playing":
		_state = "lost"


func _on_exit_reached() -> void:
	if _state == "playing":
		_state = "won"
		player.stop()


func _update_hud() -> void:
	var text: String = "Level %d/%d: %s\nLight: %d" % [
		level_index + 1, level_count, level.level_name, int(player.light_radius)
	]
	match _state:
		"playing":
			if player.is_moving_fast():
				text += "\nTOO FAST - the shadows can sense you"
		"won":
			if _is_last_level():
				text += "\n\nYou escaped the caverns!  Enter: play again from level 1"
			else:
				text += "\n\nLevel cleared!  Enter: next level      R: replay this one"
		"lost":
			text += "\n\nYour light went out.  Press R to try again."
	text += "\n\nWASD / Arrows: drift      R: restart level"
	hud_label.text = text
