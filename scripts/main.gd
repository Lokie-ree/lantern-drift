@tool
extends Node2D
## Picks the active level, adds darkness, wires up win/lose and level flow, and runs the HUD.

## How dark the cavern is outside your light. Black = pitch dark.
@export var darkness: Color = Color(0.03, 0.03, 0.06)
## How far the camera may look past the cavern edge (pixels).
@export var camera_margin: float = 40.0

@export_group("Hit Impact")
## How far the camera jolts when a shadow hits you (pixels). It fades to 0 over shake_time.
@export var shake_strength: float = 12.0
## How long the camera shake lasts (real seconds).
@export var shake_time: float = 0.3
## How long the game nearly freezes on a hit (real seconds). 0 turns hit-stop off.
@export var hitstop_time: float = 0.07
## Game speed during hit-stop (0.05 = 5% speed).
@export_range(0.0, 1.0, 0.01) var hitstop_scale: float = 0.05

## Which level is being played. Static, so it survives reloading the scene.
static var level_index: int = 0

# Untyped on purpose: these call methods from our own scripts.
@onready var player = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var hud_label: Label = $HUD/Label

var level
var level_count: int = 0
var _state: String = "playing"
var _shake_ends_ms: int = 0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# Safety net: if R reloaded the scene mid hit-stop, put game speed back to normal.
	Engine.time_scale = 1.0
	# Darkness is added at runtime so the editor view stays bright and easy to edit.
	var dark := CanvasModulate.new()
	dark.color = darkness
	add_child(dark)

	_pick_level()
	player.died.connect(_on_player_died)
	player.hurt.connect(_on_player_hurt)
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
	_update_shake()
	_update_hud()


## Camera2D.offset nudges the view without moving the camera node. We pick a random
## nudge each frame and shrink it to 0 as the shake runs out. Uses real time (not delta),
## so it keeps going during hit-stop.
func _update_shake() -> void:
	var left_ms: int = _shake_ends_ms - Time.get_ticks_msec()
	if left_ms <= 0:
		camera.offset = Vector2.ZERO
		return
	var strength: float = shake_strength * (left_ms / (shake_time * 1000.0))
	camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	var key := event as InputEventKey
	if key and key.pressed and not key.echo:
		match key.physical_keycode:
			KEY_R:
				_restart()
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				if _state == "won":
					_next_level()
	# Controllers send InputEventJoypadButton. JOY_BUTTON_A is the bottom face button
	# (A on Xbox, Cross on PlayStation); JOY_BUTTON_START is Start / Options / Menu.
	var button := event as InputEventJoypadButton
	if button and button.pressed:
		match button.button_index:
			JOY_BUTTON_START:
				_restart()
			JOY_BUTTON_A:
				if _state == "won":
					_next_level()
				elif _state == "lost":
					_restart()


func _restart() -> void:
	if _state == "won" and _is_last_level():
		level_index = 0
	get_tree().reload_current_scene()


func _next_level() -> void:
	level_index = 0 if _is_last_level() else level_index + 1
	get_tree().reload_current_scene()


func _is_last_level() -> bool:
	return level_index >= level_count - 1


func _on_player_died() -> void:
	if _state == "playing":
		_state = "lost"


func _on_player_hurt() -> void:
	_shake_ends_ms = Time.get_ticks_msec() + int(shake_time * 1000.0)
	if hitstop_time <= 0.0:
		return
	# Hit-stop: Engine.time_scale slows the whole game. The timer ignores time_scale
	# (last argument), so it waits real seconds, then we restore normal speed.
	Engine.time_scale = hitstop_scale
	await get_tree().create_timer(hitstop_time, true, false, true).timeout
	Engine.time_scale = 1.0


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
				text += "\n\nYou escaped the caverns!  Enter / A: play again from level 1"
			else:
				text += "\n\nLevel cleared!  Enter / A: next level      R / Start: replay this one"
		"lost":
			text += "\n\nYour light went out.  R / A: try again."
	text += "\n\nWASD / Arrows / Stick: drift      R / Start: restart level"
	hud_label.text = text
