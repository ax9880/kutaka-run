extends PowerUp

class_name Magnet

const POWER_UP_TYPE := "Magnet"

# Magnet speed or force in the horizontal direction (how fast it approaches the player)
export(float) var magnet_speed_x: float = 30

# Magnet speed in the vertical direction (how fast it reaches the player's level)
export(float) var magnet_speed_y: float = 400

# Array of detected and controlled items. This array is not purged, so it may contain
# invalid instances or object queued for deletion
var controlled_items := []

var active := false

var is_queued_to_stop := false


func _physics_process(delta):
	if !active:
		return
	
	var items_controlled_this_frame := []
	
	for item in controlled_items:
		if is_instance_valid(item) and not item.is_queued_for_deletion() and not item.is_item_picked_up():
			items_controlled_this_frame.append(item)
	
	# Only stop until there are no more items to control (so that the pwoer up doesn't
	# leave items floating mid-way when it ends)
	if items_controlled_this_frame.empty() and is_queued_to_stop:
		stop()
	else:
		for item in items_controlled_this_frame:
			var error: Vector2 = global_position - item.global_position
			var error_normalized := error.normalized()
			
			var correction := Vector2(error_normalized.x * magnet_speed_x * delta, error_normalized.y * magnet_speed_y * delta)
			
			item.position += correction


func activate(area: Area2D) -> void: 
	call_deferred("_attach_and_start_effect", area)


func stop() -> void:
	active = false
	
	# Parent is an ItemPickUpArea
	(get_parent() as ItemPickUpArea).detach_power_up(POWER_UP_TYPE)
	
	queue_free()


func _attach_and_start_effect(area: Area2D) -> void:
	if (area as ItemPickUpArea).attach_power_up(self, POWER_UP_TYPE):
		Utils.enable_object($DetectionArea/CollisionShape2D)
		
		$Timer.start()
		
		active = true


## Signals

func _on_DetectionArea_area_entered(area: Area2D):
	if area is Coin:
		controlled_items.push_back(area)


func _on_Timer_timeout():
	is_queued_to_stop = true
	
	Utils.disable_object($DetectionArea/CollisionShape2D)
