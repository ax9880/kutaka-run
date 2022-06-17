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

var active = false


func _physics_process(delta):
	if !active:
		return
	
	var items_controlled_this_frame := controlled_items.duplicate()
	
	for item in items_controlled_this_frame:
		if is_instance_valid(item) and not item.is_queued_for_deletion() and not item.is_item_picked_up():
			var error: Vector2 = global_position - item.global_position
			var error_normalized := error.normalized()
			
			var correction := Vector2(error_normalized.x * magnet_speed_x * delta, error_normalized.y * magnet_speed_y * delta)
			
			item.position += correction


func activate_effect(area: Area2D) -> void: 
	call_deferred("_attach_and_start_effect", area)


func stop_effect() -> void:
	active = false
	
	# Parent is an ItemPickUpArea
	get_parent().detach_effect(POWER_UP_TYPE)
	
	queue_free()


func _attach_and_start_effect(area: Area2D) -> void:
	if (area as ItemPickUpArea).attach_power_up(self, POWER_UP_TYPE):
		$DetectionArea/CollisionShape2D.set_deferred("disabled", false)
		
		$Timer.start()
		
		active = true


## Signals

func _on_DetectionArea_area_entered(area: Area2D):
	if area is Coin:
		controlled_items.push_back(area)


func _on_Timer_timeout():
	stop_effect()
