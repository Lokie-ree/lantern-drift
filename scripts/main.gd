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

@export_group("HUD")
## Seconds for the level name to fade in at the start.
@export var title_fade_in: float = 0.8
## Seconds the level name stays fully visible.
@export var title_hold: float = 2.0
## Seconds for the level name to fade out.
@export var title_fade_out: float = 1.2
## Seconds for a win or lose message to fade in.
@export var message_fade_in: float = 0.6
## Level name text size.
@export var title_font_size: int = 30
## Win and lose message text size.
@export var message_font_size: int = 26
## Color of all HUD text. Pale and cool, so it doesn't compete with your warm light.
@export var hud_color: Color = Color(0.82, 0.86, 0.95)

@export_group("Fades")
## Seconds to fade in from black when a level starts.
@export var fade_in_time: float = 0.6
## Seconds to fade to black before a restart or the next level.
@export var fade_out_time: float = 0.4
## How dark the cavern gets behind the end-screen summary (0 = not at all, 1 = black).
@export_range(0.0, 1.0, 0.05) var end_screen_dim: float = 0.7

## Which level is being played. Static, so it survives reloading the scene.
static var level_index: int = 0
## Run stats for the end screen, one entry per level. Static, so they survive reloads.
## They last one play session (no saving); the title screen resets them.
static var level_times: Array[float] = []
static var lights_out: Array[int] = []


static func reset_stats() -> void:
	level_times.clear()
	lights_out.clear()

# Untyped on purpose: these call methods from our own scripts.
@onready var player = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var hud_label: Label = $HUD/Label

var level
var level_count: int = 0
var _state: String = "playing"
var _shake_ends_ms: int = 0
var _title_label: Label
var _fade: ColorRect
var _leaving: bool = false
var _tap_started: bool = false
var _level_names: PackedStringArray = []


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
	_setup_hud()
	_setup_fade()
	# Touch is an autoload, so it outlives this scene. Connecting here is safe on every
	# reload: when this scene is freed, Godot drops the connection to it automatically.
	Touch.steering = true
	Touch.restart_tapped.connect(_restart)


func _pick_level() -> void:
	var levels: Array[Node] = $Levels.get_children()
	level_count = levels.size()
	level_index = clampi(level_index, 0, level_count - 1)
	level = levels[level_index]
	if level_times.size() != level_count:
		level_times.resize(level_count)
		level_times.fill(0.0)
		lights_out.resize(level_count)
		lights_out.fill(0)
	for each in levels:
		_level_names.append(each.level_name)  # kept for the end screen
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


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_shake()
	# Every attempt counts toward a level's time, so dying costs time too.
	if _state == "playing" and not _leaving:
		level_times[level_index] += delta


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
	# A tap counts only if the finger landed after the message appeared, so a finger that was
	# already on the glass (steering when you died) doesn't skip the message by lifting.
	var touch := event as InputEventScreenTouch
	if touch and _state != "playing":
		if touch.pressed:
			_tap_started = true
		elif _tap_started:
			if _state == "won":
				_next_level()
			else:
				_restart()


func _restart() -> void:
	if _state == "won" and _is_last_level():
		_next_level()  # from the end screen, every button goes back to the title
		return
	_fade_out_and_reload()


func _next_level() -> void:
	if _is_last_level():
		level_index = 0
		_fade_out_and_reload("res://title.tscn")  # play again starts from the title
		return
	level_index += 1
	_fade_out_and_reload()


## A full-screen black rectangle on its own CanvasLayer, above the HUD. Fading its alpha
## to 0 reveals the level; fading it back to 1 hides the reload.
func _setup_fade() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10  # higher layers draw on top
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	create_tween().tween_property(_fade, "color:a", 0.0, fade_in_time)


## Fades to black, then reloads this level, or switches to another scene if one is given.
func _fade_out_and_reload(scene_path: String = "") -> void:
	if _leaving:
		return  # ignore extra presses while the screen is already fading out
	_leaving = true
	Touch.steering = false
	# Real seconds, so a restart pressed during hit-stop doesn't crawl at 5% speed.
	var tween: Tween = create_tween().set_ignore_time_scale(true)
	tween.tween_property(_fade, "color:a", 1.0, fade_out_time)
	# await pauses this function until the tween's "finished" signal fires.
	await tween.finished
	if scene_path.is_empty():
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file(scene_path)


func _is_last_level() -> bool:
	return level_index >= level_count - 1


func _on_player_died() -> void:
	if _state == "playing":
		_state = "lost"
		Touch.steering = false
		lights_out[level_index] += 1
		_show_message("Your light went out.\n\n" + ("Tap to try again" if Touch.is_touch() else "R / A: try again"))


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
		Touch.steering = false
		player.stop()
		if _is_last_level():
			_show_end_screen()
		else:
			if Touch.is_touch():
				_show_message("Level cleared.\n\nTap for the next level")
			else:
				_show_message("Level cleared.\n\nEnter / A: next level      R / Start: replay this one")


## Builds the HUD's three labels. There's no light number: your light circle is the meter.
func _setup_hud() -> void:
	# The scene's Label becomes the centered win/lose message.
	_style_label(hud_label, message_font_size, VERTICAL_ALIGNMENT_CENTER)
	hud_label.text = ""
	_title_label = Label.new()
	$HUD.add_child(_title_label)
	_style_label(_title_label, title_font_size, VERTICAL_ALIGNMENT_TOP)
	_title_label.offset_top = 60.0
	_title_label.text = "%s\nlevel %d of %d" % [level.level_name, level_index + 1, level_count]
	# A Tween can also chain steps: fade in, wait, fade out. modulate.a is the label's opacity.
	_title_label.modulate.a = 0.0
	var title_tween: Tween = create_tween()
	title_tween.tween_property(_title_label, "modulate:a", 1.0, title_fade_in)
	title_tween.tween_interval(title_hold)
	title_tween.tween_property(_title_label, "modulate:a", 0.0, title_fade_out)


## Stretches a label over the whole screen and centers its text, so it works at any window size.
func _style_label(label: Label, font_size: int, valign: VerticalAlignment) -> void:
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = valign
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", hud_color)


## The victory summary: time and lights out for each level, then totals.
func _show_end_screen() -> void:
	var lines: PackedStringArray = ["You escaped the caverns!", ""]
	var total_time: float = 0.0
	var total_out: int = 0
	for i in level_count:
		total_time += level_times[i]
		total_out += lights_out[i]
		lines.append("%s     %s     lights out: %d" % [_level_name(i), _format_time(level_times[i]), lights_out[i]])
	lines.append("")
	lines.append("Total     %s     lights out: %d" % [_format_time(total_time), total_out])
	lines.append("")
	lines.append("Tap to play again" if Touch.is_touch() else "Enter / A: play again")
	_show_message("\n".join(lines))
	# Dim the cavern behind the summary so it's easy to read. The dimmer goes first in the
	# HUD layer: children draw in order, so the text draws on top of it.
	_title_label.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE  # let "tap to play again" through
	$HUD.add_child(dim)
	$HUD.move_child(dim, 0)
	create_tween().tween_property(dim, "color:a", end_screen_dim, message_fade_in)


func _level_name(index: int) -> String:
	return _level_names[index]


## Seconds as m:ss, e.g. 83.4 -> "1:23".
func _format_time(seconds: float) -> String:
	var whole: int = int(seconds)
	return "%d:%02d" % [whole / 60, whole % 60]


func _show_message(text: String) -> void:
	hud_label.text = text
	hud_label.modulate.a = 0.0
	create_tween().tween_property(hud_label, "modulate:a", 1.0, message_fade_in)
