extends MovingObstacle

export(float) var gravity: float = 813

export(float) var start_y: float = 300.0;

var velocity_y: float = 0

# https://pressbooks.bccampus.ca/universityphysicssandbox/chapter/projectile-motion/
# vy = v0y + a t
# y = y0 + v0y t + 1/2 a t^2
# Note that the Y axis is flipped in Godot
func initialize() -> void:
	# xh (origin) - x0
	var distance_to_mid_point: float = -$StartPosition2D.position.x
	
	var time_to_mid_point: float = distance_to_mid_point / velocity_pixels_per_second
	
	# yh (origin) - y0
	var height = position.y - start_y
	
	# Override gravity, or the problem is overconstrained
	gravity = -2 * height / (pow(time_to_mid_point, 2))
	
	velocity_y = -gravity * time_to_mid_point
	
	var offset = $StartPosition2D.position.x
	position.x += offset
	
	# Use local instead of global position because remember that the level
	# segments are offset in the Level scene
	position.y = start_y
	
	# Besides moving the area the required distance so that you meet the player 
	# at the desired point, you have to move the area according to how much you
	# moved to the right. You have to account for the offset you include when
	# you move to the start position
	$PlayerDetectionArea2D.position.x = -time_to_mid_point * player_velocity_pixels_per_second - offset
	$PlayerDetectionArea2D.position.y = 0


func update_position(delta: float) -> void:
	if !player_detected:
		return
	
	position.x += velocity_pixels_per_second * delta
	
	velocity_y += gravity * delta
	
	position.y += velocity_y * delta
