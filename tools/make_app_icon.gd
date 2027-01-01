extends SceneTree
## Draws the icon you tap on a home screen: the glowing orb in the dark, inside the faint ring that marks
## the edge of its light.
##
## Android may trim it to a circle, so everything that matters stays well inside the middle.
##
## To change the look, edit this file, then run it, import, and rebuild the web version:
## godot --headless --path . --script res://tools/make_app_icon.gd
## godot --headless --path . --import

## Godot makes the browser tab's icon and the iPhone's from this one (Project Settings > Config > Icon).
const ICON: String = "res://art/app_icon.png"
## Android reads these two through web/manifest.webmanifest.
const FOR_ANDROID: Dictionary[int, String] = {192: "res://web/app-icon-192.png", 512: "res://web/app-icon-512.png"}
## The picture on the loading screen (Project Settings > Boot Splash, where the background color is DARK, below).
## It shows 192 wide, about the size Android draws the icon as the game opens, but phones pack up to 3 real
## pixels into each of those, so it's drawn bigger to stay sharp.
const LOADING: String = "res://art/boot_splash.png"
const LOADING_SIZE: int = 576

const DARK := Color("080a12")
## The orb's own color, from scripts/player.gd.
const LIGHT := Color(1.0, 0.85, 0.45)
## Every size below is a share of the icon's width, measured from the center.
const ORB_RADIUS: float = 0.15
const CORE_RADIUS: float = 0.0675
const RING_RADIUS: float = 0.34
const RING_WIDTH: float = 0.012
const RING_STRENGTH: float = 0.4
const GLOW_RADIUS: float = 0.48
const GLOW_STRENGTH: float = 0.6


func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://art")
	_draw_icon(512).save_png(ICON)
	for size: int in FOR_ANDROID:
		_draw_icon(size).save_png(FOR_ANDROID[size])
	_draw_icon(LOADING_SIZE).save_png(LOADING)
	quit()


## Asks one question of every pixel: how far are you from the center?
func _draw_icon(size: int) -> Image:
	var picture: Image = Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2.ONE * size / 2.0
	for y: int in size:
		for x: int in size:
			var away: float = (Vector2(x + 0.5, y + 0.5) - center).length() / size
			var glow: float = pow(maxf(1.0 - away / GLOW_RADIUS, 0.0), 1.5) * GLOW_STRENGTH
			var color: Color = DARK.lerp(LIGHT, glow)
			color = color.lerp(LIGHT, _inside(absf(away - RING_RADIUS), RING_WIDTH / 2.0, size) * RING_STRENGTH)
			color = color.lerp(LIGHT, _inside(away, ORB_RADIUS, size))
			color = color.lerp(Color.WHITE, _inside(away, CORE_RADIUS, size))
			picture.set_pixel(x, y, color)
	return picture


## 1 inside the radius, 0 outside, and in between on the one pixel at the edge, so edges come out smooth.
func _inside(away: float, radius: float, size: int) -> float:
	return clampf((radius - away) * size + 0.5, 0.0, 1.0)
