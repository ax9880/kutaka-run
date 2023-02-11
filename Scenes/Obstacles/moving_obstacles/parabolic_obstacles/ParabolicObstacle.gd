extends MovingObstacle


func initialize() -> void:
	$ParabolicMotion.initialize(velocity_pixels_per_second)


func update_position(delta: float) -> void:
	$ParabolicMotion.update_position(delta, velocity_pixels_per_second)


func on_screen_enter() -> void:
	.on_screen_enter()
	
	$CollisionArea2D.monitorable = true


func on_screen_exit() -> void:
	.on_screen_exit()
	
	$CollisionArea2D.monitorable = false
