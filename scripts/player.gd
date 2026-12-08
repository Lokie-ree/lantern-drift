@tool
extends CharacterBody2D
## The glowing orb: floaty inertia movement, a shrinking light radius, and "too fast" detection.

signal died
## Emitted when a shadow hits the orb. Main listens to it for camera shake and hit-stop.
signal hurt

const LIGHT_TEXTURE_SIZE: int = 256
## preload() loads a resource when this script loads. Here it's our sound-building helper.
const Tone = preload("res://scripts/tone.gd")

@export_group("Movement")
## How hard input pushes the orb (pixels per second squared).
@export var thrust: float = 600.0
## Absolute top speed (pixels per second).
@export var max_speed: float = 340.0
## How quickly the orb glides to a stop. Higher = less floaty.
@export var drag: float = 1.6
## Above this speed, nearby shadows notice you and chase.
@export var fast_threshold: float = 230.0
## Controller stick tilt (0..1) ignored as noise. Past it, thrust grows with the tilt.
@export_range(0.0, 0.9, 0.05) var stick_deadzone: float = 0.2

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
## Normal brightness of the orb's light.
@export var light_energy: float = 1.3

@export_group("Pickup Feedback")
## Seconds for the light to swell out to its new size after a shard. Gameplay light is added instantly.
@export var swell_time: float = 0.4
## Brightness of the flash when you grab a shard.
@export var flash_energy: float = 2.2
## Seconds for the flash to fade back to normal brightness.
@export var flash_time: float = 0.3

@export_group("Sound")
## Hum pitch (Hz) at playback speed 1. Pick one where 22050 / Hz is a whole number (e.g. 105) for a click-free loop.
@export var hum_hz: float = 105.0
## Hum loudness when still (0 = silent, 1 = full).
@export_range(0.0, 1.0, 0.01) var hum_quiet: float = 0.0
## Hum loudness at top speed (0 = silent, 1 = full).
@export_range(0.0, 1.0, 0.01) var hum_loud: float = 0.35
## Hum pitch multiplier when still.
@export var hum_pitch_low: float = 0.8
## Hum pitch multiplier at top speed. It rises with speed, so you can hear the limit coming.
@export var hum_pitch_high: float = 2.0
## Pickup chime start and end pitch (Hz). It slides up for a bright "ding".
@export var chime_hz: Vector2 = Vector2(880.0, 1320.0)
## Pickup chime loudness (decibels; 0 = full, -6 = about half).
@export var chime_volume_db: float = -8.0
## Pickup chime length (seconds). It fades out over this time.
@export var chime_length: float = 0.35
## Hit thud start and end pitch (Hz). It slides down for a heavy "thump".
@export var thud_hz: Vector2 = Vector2(160.0, 50.0)
## Hit thud loudness (decibels).
@export var thud_volume_db: float = -2.0
## Hit thud length (seconds). It fades out over this time.
@export var thud_length: float = 0.3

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

@export_group("Speed Warning")
## The warning starts at this fraction of fast_threshold (0.7 = 70%). Below it, no warning.
@export_range(0.0, 1.0, 0.05) var warn_start_fraction: float = 0.7
## Warning ring radius when the warning starts (pixels). It shrinks toward the orb as you near the limit.
@export var ring_start_radius: float = 34.0
## Warning ring radius right at the speed limit (pixels).
@export var ring_end_radius: float = 18.0
## Warning ring line width (pixels).
@export var ring_width: float = 2.5
## Ring opacity when the warning starts. It fades up to fully opaque at the limit.
@export_range(0.0, 1.0, 0.05) var ring_start_alpha: float = 0.15
## How fast the ring pulses while you're over the limit (radians per second).
@export var over_pulse_speed: float = 14.0
## How far the ring swells while pulsing over the limit (pixels).
@export var over_pulse_size: float = 4.0

var light_radius: float = 0.0
var is_fast: bool = false
var alive: bool = true
## 0 = safe, 1 = at the speed limit. Drives the orb color and warning ring.
var warning: float = 0.0

var _hit_timer: float = 0.0
var _time: float = 0.0
## Visual-only lag behind light_radius, tweened back to 0 so the light swells instead of snapping.
var _swell_offset: float = 0.0
var _pickup_tween: Tween
var _hum: AudioStreamPlayer
var _chime: AudioStreamPlayer
var _thud: AudioStreamPlayer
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
	_light.energy = light_energy
	add_child(_light)

	# AudioStreamPlayer plays a sound with no position (same volume anywhere on screen).
	_hum = _add_sound(Tone.hum(hum_hz, 20), -80.0)
	# Loops forever; we change its volume and pitch every frame. Skipped on the "Dummy" audio
	# driver (headless CLI checks), which never releases a looping sound and warns at exit.
	if AudioServer.get_driver_name() != "Dummy":
		_hum.play()
	_chime = _add_sound(Tone.blip(chime_hz.x, chime_hz.y, chime_length), chime_volume_db)
	_thud = _add_sound(Tone.blip(thud_hz.x, thud_hz.y, thud_length), thud_volume_db)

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
	_time += delta
	# remap() turns speed into 0..1 across the warning band; clampf keeps it there.
	var warn_from: float = fast_threshold * warn_start_fraction
	warning = 0.0 if _hit_timer > 0.0 else clampf(
		remap(velocity.length(), warn_from, fast_threshold, 0.0, 1.0), 0.0, 1.0)
	_update_hum()
	set_light(light_radius - drain_per_second * delta)
	queue_redraw()


func is_moving_fast() -> bool:
	return alive and is_fast


func is_alive() -> bool:
	return alive


func add_light(amount: float) -> void:
	var before: float = light_radius
	set_light(light_radius + amount)
	_play_pickup_feedback(light_radius - before)


## A Tween animates properties over time. This one runs two in parallel:
## the light swells out to its new size, and its brightness flashes and fades back.
func _play_pickup_feedback(gained: float) -> void:
	if _pickup_tween:
		_pickup_tween.kill()  # a second shard mid-swell restarts from where the light is now
	_swell_offset -= gained
	_pickup_tween = create_tween().set_parallel(true)
	_pickup_tween.tween_property(self, "_swell_offset", 0.0, swell_time) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_pickup_tween.tween_property(_light, "energy", light_energy, flash_time).from(flash_energy)
	_chime.play()


## Called by currents every physics frame while the orb is inside them.
func apply_push(delta_velocity: Vector2) -> void:
	if alive:
		velocity += delta_velocity


## Called by watchers every physics frame while their gaze is on you.
func burn_light(amount: float) -> void:
	if alive:
		set_light(light_radius - amount)


func take_hit(from_position: Vector2) -> void:
	if not alive or _hit_timer > 0.0:
		return
	_hit_timer = hit_cooldown
	velocity = (global_position - from_position).normalized() * knockback
	set_light(light_radius - hit_drain)
	_thud.play()
	hurt.emit()


## Freezes the orb in place (used when the player wins).
func stop() -> void:
	alive = false
	is_fast = false
	warning = 0.0
	velocity = Vector2.ZERO
	if _pickup_tween:
		_pickup_tween.kill()
	_swell_offset = 0.0
	if _hum:
		_hum.volume_db = -80.0  # hush the hum once the orb stops for good
	if _light:
		_light.energy = light_energy
	queue_redraw()


func set_light(value: float) -> void:
	light_radius = clampf(value, 0.0, max_radius)
	if _light:
		_light.texture_scale = get_display_radius() / (LIGHT_TEXTURE_SIZE * 0.5)
	if alive and light_radius <= lose_radius:
		stop()
		if _light:
			_light.energy = 0.4
		died.emit()


func _add_sound(stream: AudioStream, volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	return player


## The hum gets louder and higher as you speed up. linear_to_db() converts a 0..1
## loudness into decibels, which is what volume_db expects.
func _update_hum() -> void:
	var k: float = clampf(velocity.length() / max_speed, 0.0, 1.0)
	_hum.volume_db = linear_to_db(maxf(lerpf(hum_quiet, hum_loud, k), 0.0001))
	_hum.pitch_scale = lerpf(hum_pitch_low, hum_pitch_high, k)


## The light size you see: the real light_radius, minus any swell still catching up.
func get_display_radius() -> float:
	return maxf(light_radius + _swell_offset, 0.0)


func _read_input() -> Vector2:
	# The built-in ui_ actions already include the left stick and D-pad. Passing our own
	# deadzone keeps the stick analog: half a tilt gives half thrust, for gentle drifting.
	var arrows: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down", stick_deadzone)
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
	# Color.lerp() blends two colors: 0 = orb_color, 1 = fast_color.
	var body_color: Color = fast_color if is_fast else orb_color.lerp(fast_color, warning)
	if _hit_timer > 0.0 and int(_hit_timer * 12.0) % 2 == 0:
		body_color.a = 0.3
	# Faint ring showing the edge of your light (your "health").
	var ring_radius: float = start_radius if Engine.is_editor_hint() else get_display_radius()
	draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, 64, Color(orb_color, 0.18), 2.0)
	_draw_warning_ring(body_color)
	draw_circle(Vector2.ZERO, orb_radius, body_color)
	draw_circle(Vector2.ZERO, orb_radius * 0.45, Color(1, 1, 1, body_color.a))


## A ring that closes in on the orb as you near the speed limit, then pulses while you're over it.
func _draw_warning_ring(body_color: Color) -> void:
	if is_fast:
		var pulse: float = 0.5 + 0.5 * sin(_time * over_pulse_speed)
		draw_arc(Vector2.ZERO, ring_end_radius + pulse * over_pulse_size, 0.0, TAU, 40,
			Color(fast_color, 0.7 + 0.3 * pulse), ring_width + 1.0)
	elif warning > 0.0:
		var radius: float = lerpf(ring_start_radius, ring_end_radius, warning)
		var alpha: float = lerpf(ring_start_alpha, 1.0, warning)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, Color(body_color, alpha), ring_width)
