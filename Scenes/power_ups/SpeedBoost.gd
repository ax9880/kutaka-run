extends AttachablePowerUp

# Speed boost length in tiles = player speed in tiles per second * multiplier * duration

export(float) var speed_multiplier: float = 2


func start_effect(item_pick_up_area: ItemPickUpArea) -> void:
	$Timer.start()
	
	$SpeedBoostSoundEffect.play()
	
	item_pick_up_area.pick_up_speed_boost_power_up(speed_multiplier)


func stop(can_auto_detach: bool = true) -> void:
	$Timer.stop()
	
	(get_parent() as ItemPickUpArea).on_detach_speed_boost_power_up()
	
	.stop(can_auto_detach)


func _on_Timer_timeout() -> void:
	stop()
