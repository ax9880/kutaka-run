extends Node2D

class_name LevelSegment

onready var tilemap : TileMap = $TileMap


# Gets the width of the scene in pixels.
func get_scene_width() -> float:
	return tilemap.get_used_rect().size.x * tilemap.cell_size.x
