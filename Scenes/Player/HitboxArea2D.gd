extends Area2D


func on_obstacle_hit(damage: int) -> void:
	get_parent().on_obstacle_hit(damage)


func set_standing() -> void:
	if $StandingShape.disabled:
		Utils.enable_object($StandingShape)
		Utils.disable_object($SlidingShape)


func set_sliding() -> void:
	if $SlidingShape.disabled:
		Utils.disable_object($StandingShape)
		Utils.enable_object($SlidingShape)


func disable_hitbox() -> void:
	set_collision_layer_bit(0, false)
	set_collision_mask_bit(3, false)
	
	Utils.disable_object($StandingShape)
	Utils.disable_object($SlidingShape)


func enable_hitbox() -> void:
	set_collision_layer_bit(0, true)
	set_collision_mask_bit(3, true)
