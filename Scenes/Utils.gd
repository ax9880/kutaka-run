extends Node

const SCALE: float = 3.0

# Tile size in pixels
const TILE_SIZE: int = 32

# Velocity in tiles per second. By default it's 4.1
const DEFAULT_PLAYER_VELOCITY: float = 4.375

# Velocity in pixels per second
const DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND: float = TILE_SIZE * DEFAULT_PLAYER_VELOCITY

# Not scaled
const VELOCITY_PIXELS_PER_FRAME: float = DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND / 60.0


static func disable_object(object: Object) -> void:
	object.set_deferred("disabled", true)


static func enable_object(object: Object) -> void:
	object.set_deferred("disabled", false)
