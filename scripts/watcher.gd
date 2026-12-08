@tool
extends Node2D
## A watcher: a still, half-buried thing with one cold eye. Its gaze is a beam of real light
## that sweeps back and forth. While you're inside the beam (and it can see you), it burns
## your light away. It never moves and never chases: the skill is timing, not speed.

const Tone = preload("res://scripts/tone.gd")
const BEAM_TEXTURE_SIZE: int = 256

@export_group("Sweep")
## Center of the sweep, in degrees. 0 = right, 90 = down, 180 = left, 270 = up.
@export_range(0.0, 360.0, 1.0) var facing_deg: float = 180.0:
	set(value):
		facing_deg = value
		queue_redraw()
## Total width of the sweep, in degrees. The beam swings this far, edge to edge.
@export_range(0.0, 180.0, 1.0) var sweep_deg: float = 70.0:
	set(value):
		sweep_deg = value
		queue_redraw()
## Seconds for one pass from one side to the other.
@export var sweep_time: float = 3.0
## Seconds the beam rests at each end before swinging back. This is your window.
@export var sweep_pause: float = 0.6
## Where in the sweep it starts (0 = one end, 1 = the other). Offsets neighbors so they don't sync.
@export_range(0.0, 1.0, 0.05) var sweep_start: float = 0.0

@export_group("Gaze")
## How far the beam reaches (pixels). Shown in the editor as the wedge.
@export var beam_length: float = 520.0:
	set(value):
		beam_length = value
		queue_redraw()
## Half the beam's width, in degrees (14 = a 28-degree cone).
@export_range(1.0, 45.0, 1.0) var beam_half_angle_deg: float = 14.0:
	set(value):
		beam_half_angle_deg = value
		queue_redraw()
## Light burned per second while you're in the beam. The level's normal drain is about 12/s.
@export var burn_per_second: float = 40.0
## Physics layers that block the gaze (walls are on layer 1).
@export_flags_2d_physics var sight_mask: int = 1

@export_group("Look")
## Body radius (pixels). It's decoration only: the watcher has no hitbox.
@export var body_radius: float = 16.0:
	set(value):
		body_radius = value
		queue_redraw()
## Body color. Drawn unshaded, so a faint outline shows even in the dark.
@export var body_color: Color = Color(0.06, 0.08, 0.14)
## Beam color. Cold, so it never reads as your own warm light.
@export var beam_color: Color = Color(0.55, 0.75, 1.0)
## Beam brightness.
@export var beam_energy: float = 0.9
## Eye color while it hasn't found you.
@export var eye_color: Color = Color(0.55, 0.8, 1.0)
## Eye color while its gaze is burning you.
@export var flare_color: Color = Color(0.95, 0.98, 1.0)
## Beam brightness while burning you (it flares).
@export var flare_energy: float = 1.6

@export_group("Sound")
## Drone pitch (Hz). 22050 / Hz should be a whole number (70 → 315) for a click-free loop.
@export var drone_hz: float = 70.0
## Drone loudness when the beam is right on you (0..1).
@export_range(0.0, 1.0, 0.01) var drone_loud: float = 0.5
## The drone starts rising when the beam is within this many beam-widths of you.
@export var drone_warn_widths: float = 3.0
## How far past the beam's reach you can still hear the drone (pixels).
@export var hearing_range: float = 250.0

var burning: bool = false
## Where the beam points right now, in degrees. The sweep tween animates this.
var beam_angle_deg: float = 0.0

var _player: Node2D
var _beam: PointLight2D
var _drone: AudioStreamPlayer2D
var _sweep_tween: Tween


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unshaded

	_beam = PointLight2D.new()
	_beam.texture = _make_beam_texture()
	_beam.texture_scale = beam_length / (BEAM_TEXTURE_SIZE * 0.5)
	_beam.color = beam_color
	_beam.energy = beam_energy
	# Shadows on: walls (LightOccluder2D) stop the beam, so it can't light through rock.
	_beam.shadow_enabled = true
	add_child(_beam)

	_drone = AudioStreamPlayer2D.new()
	_drone.stream = Tone.hum(drone_hz, 40)
	_drone.volume_db = -80.0
	_drone.max_distance = beam_length + hearing_range
	add_child(_drone)
	if AudioServer.get_driver_name() != "Dummy":
		_drone.play()

	_start_sweep()


## A looping Tween: swing to one end, rest, swing back, rest, forever.
## TRANS_SINE eases in and out, so the beam slows near each end like a turning head.
func _start_sweep() -> void:
	var a: float = facing_deg - sweep_deg * 0.5
	var b: float = facing_deg + sweep_deg * 0.5
	beam_angle_deg = lerpf(a, b, sweep_start)
	_sweep_tween = create_tween().set_loops()
	_sweep_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_sweep_tween.tween_property(self, "beam_angle_deg", b, sweep_time * (1.0 - sweep_start))
	_sweep_tween.tween_interval(sweep_pause)
	_sweep_tween.tween_property(self, "beam_angle_deg", a, sweep_time)
	_sweep_tween.tween_interval(sweep_pause)
	if sweep_start > 0.0:
		_sweep_tween.tween_property(self, "beam_angle_deg", lerpf(a, b, sweep_start),
			sweep_time * sweep_start)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_beam.rotation = deg_to_rad(beam_angle_deg)
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node2D
		if _player == null:
			return

	var off_angle: float = _angle_off_beam()
	var was_burning: bool = burning
	burning = _player.is_alive() and off_angle <= beam_half_angle_deg and _can_see_player()
	if burning:
		_player.burn_light(burn_per_second * delta)
	_beam.energy = flare_energy if burning else beam_energy
	_update_drone(off_angle)
	if was_burning != burning:
		queue_redraw()


## How many degrees the player is from the beam's center line. 999 if out of reach.
## angle_difference() gives the shortest turn between two angles, so 350° vs 10° is 20°, not 340°.
func _angle_off_beam() -> float:
	var to_player: Vector2 = _player.global_position - global_position
	if to_player.length() > beam_length:
		return 999.0
	return absf(rad_to_deg(angle_difference(deg_to_rad(beam_angle_deg), to_player.angle())))


func _can_see_player() -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, _player.global_position, sight_mask)
	var player_body := _player as CollisionObject2D
	if player_body:
		query.exclude = [player_body.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


## The drone swells as the beam swings toward you, so you can hear it coming in the dark.
func _update_drone(off_angle: float) -> void:
	var warn_angle: float = beam_half_angle_deg * drone_warn_widths
	var k: float = 1.0 if burning else clampf(1.0 - off_angle / warn_angle, 0.0, 1.0)
	_drone.volume_db = linear_to_db(maxf(drone_loud * k * k, 0.0001))


## Builds a cone of light in code: bright near the eye, fading toward the tip, soft at the sides.
## PointLight2D centers its texture on the node, so the cone points right (+x) from the middle.
func _make_beam_texture() -> ImageTexture:
	var image := Image.create(BEAM_TEXTURE_SIZE, BEAM_TEXTURE_SIZE, false, Image.FORMAT_RGBA8)
	var center: float = BEAM_TEXTURE_SIZE * 0.5
	var half: float = deg_to_rad(beam_half_angle_deg)
	for y in BEAM_TEXTURE_SIZE:
		for x in BEAM_TEXTURE_SIZE:
			var p := Vector2(x + 0.5 - center, y + 0.5 - center)
			var r: float = p.length() / center
			var a: float = 0.0
			if r < 1.0 and p.x > 0.0:
				var side: float = absf(p.angle()) / half  # 0 at the center line, 1 at the edge
				var across: float = clampf((1.15 - side) / 0.3, 0.0, 1.0)
				a = across * pow(1.0 - r, 0.5)
			image.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(image)


func _draw() -> void:
	draw_circle(Vector2.ZERO, body_radius, body_color)
	draw_arc(Vector2.ZERO, body_radius, 0.0, TAU, 32, Color(eye_color, 0.25), 1.5)
	# One eye, looking where the beam points.
	var look: Vector2 = Vector2.from_angle(deg_to_rad(beam_angle_deg if not Engine.is_editor_hint() else facing_deg))
	var eye: Color = flare_color if burning else eye_color
	draw_circle(look * body_radius * 0.35, body_radius * (0.38 if burning else 0.28), eye)
	if Engine.is_editor_hint():
		# Editor-only guides: the sweep's two edges and the beam's reach.
		var half: float = deg_to_rad(beam_half_angle_deg)
		var a: float = deg_to_rad(facing_deg - sweep_deg * 0.5) - half
		var b: float = deg_to_rad(facing_deg + sweep_deg * 0.5) + half
		var guide := Color(beam_color, 0.5)
		draw_line(Vector2.ZERO, Vector2.from_angle(a) * beam_length, guide, 2.0)
		draw_line(Vector2.ZERO, Vector2.from_angle(b) * beam_length, guide, 2.0)
		draw_arc(Vector2.ZERO, beam_length, a, b, 32, guide, 2.0)


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		queue_redraw()  # the eye follows the beam
