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

var item_pick_up_area: ItemPickUpArea = null


func _ready() -> void:
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	var items_controlled_this_frame := []
	
	var magnet_speed_x_delta: float = magnet_speed_x * delta
	var magnet_speed_y_delta: float = magnet_speed_y * delta
	
	for item in controlled_items:
		if _is_item_valid(item):
			items_controlled_this_frame.append(item)
			
			# Use sign instead of normalizing every frame?
			var error_normalized: Vector2 = (global_position - item.global_position).normalized()
			
			# Apply correction
			item.position += Vector2(error_normalized.x * magnet_speed_x_delta, error_normalized.y * magnet_speed_y_delta)
			
			if can_disable_item_collisions:
				if global_position.distance_squared_to(item.global_position) < distance_to_pick_up_area_squared:
					item_pick_up_area.pick_up_item(item)
	
	controlled_items = items_controlled_this_frame
	
	# Only stop until there are no more items to control (so that the power up doesn't
	# leave items floating mid-way when it ends)
	if items_controlled_this_frame.empty() and is_queued_to_stop:
		stop()


func _is_item_valid(item: Coin) -> bool:
	return is_instance_valid(item) and item.is_inside_tree() and not item.is_queued_for_deletion() and not item.is_picked_up


func start_effect(_item_pick_up_area: ItemPickUpArea) -> void:
	Utils.enable_object($DetectionArea/CollisionShape2D)
	
	set_physics_process(true)
	
	$Timer.start()
	
	item_pick_up_area = _item_pick_up_area


func stop(var can_auto_detach: bool = true) -> void:
	set_physics_process(false)
	
	.stop(can_auto_detach)


func _on_DetectionArea_area_entered(area: Area2D) -> void:
	if area is Coin:
		controlled_items.push_back(area)
		
		if can_disable_item_collisions:
			area.disable_shape()
			
			area.remove_shape()


func _on_Timer_timeout() -> void:
	is_queued_to_stop = true
	
	Utils.disable_object($DetectionArea/CollisionShape2D)
