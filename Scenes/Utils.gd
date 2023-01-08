extends Node

# Tile size in pixels
const TILE_SIZE = 32

# Velocity in tiles per second
const DEFAULT_PLAYER_VELOCITY = 4.1


static func disable_object(object: Object) -> void:
	object.set_deferred("disabled", true)


static func enable_object(object: Object) -> void:
	object.set_deferred("disabled", false)
