extends MovingObstacle

export(float) var gravity: float = 813

export(float) var start_y: float = 300.0;

var velocity_y: float = 0

func initialize() -> void:
	# xh (origin) - x0
	var distance_to_mid_point: float = -$StartPosition2D.position.x
	
	var time_to_mid_point: float = distance_to_mid_point / velocity_pixels_per_second
	
	# yh (origin) - y0
	var height = position.y - start_y
	
	velocity_y = (height - 0.5 * gravity * pow(time_to_mid_point, 2)) / time_to_mid_point
	
	position.x += $StartPosition2D.position.x
	
	# Use local instead of global position because remember that the level
	# segments are offset in the Level scene
	position.y = start_y
	
	# Move the area according to how much you moved to the right
	# You have to account for the offset you include when you move to the start 
	# position
	$PlayerDetectionArea2D.position = Vector2(-time_to_mid_point * player_velocity_pixels_per_second - $StartPosition2D.position.x, 0)


func update_position(delta: float) -> void:
	if !player_detected:
		return
	
	position.x += velocity_pixels_per_second * delta
	
	velocity_y += gravity * delta
	
	position.y += velocity_y * delta
