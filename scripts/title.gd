extends Node2D
## The title screen. Pitch dark, one breathing orb, and the title written on the cavern floor,
## so you can only read it where the orb's light reaches.

const Main = preload("res://scripts/main.gd")
const LIGHT_TEXTURE_SIZE: int = 256

@export_group("Look")
## How dark everything outside the orb's light is.
@export var darkness: Color = Color(0.03, 0.03, 0.06)
## Orb and light color (matches the player's orb).
@export var orb_color: Color = Color(1.0, 0.85, 0.45)
## Orb body radius (pixels).
@export var orb_radius: float = 12.0
## Text color. The text is lit like the walls, so it only shows inside the light.
@export var text_color: Color = Color(0.85, 0.88, 0.95)
## Color of the line that tells iPhone players how to get full screen.
@export var note_color: Color = Color(0.4, 0.44, 0.52)
## Title text size.
@export var title_font_size: int = 64
## "Enter / A to begin" text size.
@export var prompt_font_size: int = 22
## Controls line text size.
@export var hint_font_size: int = 18

@export_group("Breathing")
## Light radius at its smallest (pixels).
@export var light_radius_low: float = 260.0
## Light radius at its largest (pixels).
@export var light_radius_high: float = 320.0
## Seconds for one breath in (and again for one breath out).
@export var breath_time: float = 2.2
## Light brightness.
@export var light_energy: float = 1.3

@export_group("Fades")
## Seconds to fade in from black.
@export var fade_in_time: float = 1.5
## Seconds to fade to black before the game starts.
@export var fade_out_time: float = 0.6

var _fade: ColorRect
var _leaving: bool = false


func _ready() -> void:
	var dark := CanvasModulate.new()
	dark.color = darkness
	add_child(dark)

	# Unshaded = the orb itself always glows. Its children keep the default (lit) material.
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded

	var center: Vector2 = get_viewport_rect().size * 0.5
	position = center
	var light := PointLight2D.new()
	light.texture = _make_light_texture()
	light.color = orb_color
	light.energy = light_energy
	add_child(light)
	_breathe(light)

	_add_text("Lantern Drift", title_font_size, Vector2(0, -150))
	Touch.steering = false
	if Touch.is_touch():
		_add_text("Tap to begin", prompt_font_size, Vector2(0, 90))
		_add_text("Drag anywhere to drift", hint_font_size, Vector2(0, 130))
		if _in_iphone_browser():
			_add_note("For full screen: menu beside the address, Share, Add to Home Screen", hint_font_size, Vector2(0, 170))
	else:
		_add_text("Enter / A to begin", prompt_font_size, Vector2(0, 90))
		_add_text("WASD / Arrows / Stick: drift      R / Start: restart", hint_font_size, Vector2(0, 130))

	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Controls catch touches and clicks by default (MOUSE_FILTER_STOP), and a caught tap
	# never reaches _unhandled_input. The fade covers the whole screen, so it must let taps through.
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	create_tween().tween_property(_fade, "color:a", 0.0, fade_in_time)


## True on an iPhone, unless the game was opened from the home screen. No web page can go full screen in an
## iPhone's browser, but a copy on the home screen opens without the address bar.
func _in_iphone_browser() -> bool:
	return OS.has_feature("web") and bool(JavaScriptBridge.eval("/iPhone|iPod/.test(navigator.userAgent) && !navigator.standalone", true))


## A looping tween that grows and shrinks the light, like slow breathing.
func _breathe(light: PointLight2D) -> void:
	var low: float = light_radius_low / (LIGHT_TEXTURE_SIZE * 0.5)
	var high: float = light_radius_high / (LIGHT_TEXTURE_SIZE * 0.5)
	light.texture_scale = low
	var tween: Tween = create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(light, "texture_scale", high, breath_time)
	tween.tween_property(light, "texture_scale", low, breath_time)


## A Label placed in the world (not on a CanvasLayer), so the light and darkness apply to it.
func _add_text(text: String, font_size: int, offset: Vector2) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", text_color)
	label.size = Vector2(900, font_size * 1.5)
	label.position = offset - Vector2(450, font_size * 0.75)
	add_child(label)
	return label


## A quiet line that doesn't need the light. It's an instruction, so it has to stay readable between breaths.
func _add_note(text: String, font_size: int, offset: Vector2) -> void:
	var note: Label = _add_text(text, font_size, offset)
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	note.material = unshaded
	note.add_theme_color_override("font_color", note_color)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo:
		if key.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_start_game()
	var button := event as InputEventJoypadButton
	if button and button.pressed:
		if button.button_index in [JOY_BUTTON_A, JOY_BUTTON_START]:
			_start_game()
	# A finger arrives as InputEventScreenTouch: pressed when it lands, not pressed when it
	# lifts. We act on the lift, so the same tap the page uses to wake sound starts the game.
	var touch := event as InputEventScreenTouch
	if touch and not touch.pressed:
		_start_game()


## change_scene_to_file() swaps the whole running scene for another one, like
## teleporting to a new place. main.gd's static level_index decides which level loads.
func _start_game() -> void:
	if _leaving:
		return
	_leaving = true
	Main.level_index = 0
	Main.reset_stats()  # a fresh run starts from zero
	var tween: Tween = create_tween()
	tween.tween_property(_fade, "color:a", 1.0, fade_out_time)
	await tween.finished
	get_tree().change_scene_to_file("res://main.tscn")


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
	draw_circle(Vector2.ZERO, orb_radius, orb_color)
	draw_circle(Vector2.ZERO, orb_radius * 0.45, Color.WHITE)
