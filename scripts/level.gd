@tool
extends Node2D
## One cavern level: draws its floor and holds its walls, shards, shadows, exit, and PlayerStart.
## Main keeps only the active level and frees the others.

## Name shown in the HUD.
@export var level_name: String = "Cavern"
## Size of the cavern floor (pixels). Keep it matched to the boundary walls.
@export var cavern_size: Vector2 = Vector2(2400, 1400):
	set(value):
		cavern_size = value
		queue_redraw()
## Floor color (as seen in full light).
@export var floor_color: Color = Color(0.2, 0.21, 0.27)
## Light the orb loses every second in this level (overrides the player's default).
@export var drain_per_second: float = 11.0


## Where the orb starts, in global coordinates.
func get_start_position() -> Vector2:
	var marker := get_node_or_null("PlayerStart") as Node2D
	return marker.global_position if marker else global_position + Vector2(200, 200)


## The level's exit portal.
func get_exit() -> Node:
	return get_node("Exit")


## The playable area in global coordinates, for camera limits.
func get_bounds() -> Rect2:
	return Rect2(global_position, cavern_size)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, cavern_size), floor_color)
