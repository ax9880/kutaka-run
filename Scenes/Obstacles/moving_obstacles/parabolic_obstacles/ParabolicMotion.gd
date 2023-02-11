extends Node2D

## Export

export var player_detection_area_2d_path: NodePath

export(float) var start_x: float = 96;
export(float) var start_y: float = 300.0;

export(float) var gravity: float = 813

## onready

onready var parent := get_parent()

onready var player_detection_area: Area2D = get_node(player_detection_area_2d_path)

## var

var velocity_y: float = 0


# https://pressbooks.bccampus.ca/universityphysicssandbox/chapter/projectile-motion/
# vy = v0y + a t
# y = y0 + v0y t + 1/2 a t^2
# Note that the Y axis is flipped in Godot
func initialize(velocity_pixels_per_second: float) -> void:
	# xh (origin) - x0
	var distance_to_mid_point: float = -start_x
	
	var time_to_mid_point: float = distance_to_mid_point / velocity_pixels_per_second
	
	# yh (origin) - y0
	var height = parent.position.y - start_y
	
	# Override gravity, or the problem is overconstrained
	gravity = -2 * height / (pow(time_to_mid_point, 2))
	
	velocity_y = -gravity * time_to_mid_point
	
	parent.position.x += start_x
	
	# Use local instead of global position because remember that the level
	# segments are offset in the Level scene
	parent.position.y = start_y
	
	# Besides moving the area the required distance so that you meet the player 
	# at the desired point, you have to move the area according to how much you
	# moved to the right. You have to account for the offset you include when
	# you move to the start position
	player_detection_area.position.x = -time_to_mid_point * Utils.DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND - start_x
	player_detection_area.global_position.y = 0


func update_position(delta: float, velocity_pixels_per_second: float) -> void:
	parent.position.x += velocity_pixels_per_second * delta
	
	velocity_y += gravity * delta
	
	parent.position.y += velocity_y * delta
