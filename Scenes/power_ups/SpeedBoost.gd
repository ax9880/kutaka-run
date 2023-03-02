extends AttachablePowerUp


export(float) var speed_multiplier: float = 1.5


func start_effect(item_pick_up_area: ItemPickUpArea) -> void:
	$Timer.start()
	
	item_pick_up_area.pick_up_speed_boost_power_up(speed_multiplier)


func stop() -> void:
	$Timer.stop()
	
	(get_parent() as ItemPickUpArea).on_detach_speed_boost_power_up()
	
	.stop()


func _on_Timer_timeout() -> void:
	stop()
