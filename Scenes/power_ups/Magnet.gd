extends AttachablePowerUp

# Magnet speed or force in the horizontal direction (how fast it approaches the player)
export(float) var magnet_speed_x: float = 30

# Magnet speed in the vertical direction (how fast it reaches the player's level)
export(float) var magnet_speed_y: float = 400

# True if the magnet effect disables item collisions and checks if the item can
# be picked up using a simpler distance check
export(bool) var can_disable_item_collisions: bool = true

export(float) var distance_to_pick_up_area_squared: float = 64

# Array of Coin objects. Array of detected and controlled items. This array is not purged,
# so it may contain invalid instances or object queued for deletion
var controlled_items := []

var is_queued_to_stop := false


func _ready():
	set_physics_process(false)


func _physics_process(delta):
	var items_controlled_this_frame := []
	
	for item in controlled_items:
		if _is_item_valid(item):
			items_controlled_this_frame.append(item)
	
	# Only stop until there are no more items to control (so that the pwoer up doesn't
	# leave items floating mid-way when it ends)
	if items_controlled_this_frame.empty() and is_queued_to_stop:
		stop()
	else:
		var magnet_speed_x_delta = magnet_speed_x * delta
		var magnet_speed_y_delta = magnet_speed_y * delta
		
		for item in items_controlled_this_frame:
			var error: Vector2 = global_position - item.global_position
			var error_normalized := error.normalized() # Use sign instead of normalizing every frame?
			
			var correction := Vector2(error_normalized.x * magnet_speed_x_delta, error_normalized.y * magnet_speed_y_delta)
			
			item.position += correction
			
			if can_disable_item_collisions:
				if global_position.distance_squared_to(item.global_position) < distance_to_pick_up_area_squared:
					get_parent().pick_up_item(item)
		
		controlled_items = items_controlled_this_frame


func _is_item_valid(item: Coin) -> bool:
	return is_instance_valid(item) and item.is_inside_tree() and not item.is_queued_for_deletion() and not item.is_item_picked_up()


func start_effect(_item_pick_up_area: ItemPickUpArea) -> void:
	Utils.enable_object($DetectionArea/CollisionShape2D)
	
	set_physics_process(true)
	
	$Timer.start()


func stop() -> void:
	set_physics_process(false)
	
	.stop()


func _on_DetectionArea_area_entered(area: Area2D) -> void:
	if area is Coin:
		controlled_items.push_back(area)
		
		if can_disable_item_collisions:
			area.disable_shape()


func _on_Timer_timeout() -> void:
	is_queued_to_stop = true
	
	Utils.disable_object($DetectionArea/CollisionShape2D)
