extends PowerUp

class_name AttachablePowerUp

export(String, "ExtraJump", "Magnet", "SpeedBoost") var power_up_type: String = "ExtraJump"


func activate(area: Area2D) -> void:
	call_deferred("_attach_and_start_effect", area)


func stop(var can_auto_detach: bool = true) -> void:
	# After attaching, parent is an ItemPickUpArea
	if can_auto_detach:
		(get_parent() as ItemPickUpArea).detach_power_up(power_up_type)
	
	$AttachableSprite.hide()
	hide()
	
	queue_free()


func _attach_and_start_effect(area: Area2D) -> void:
	if (area as ItemPickUpArea).attach_power_up(self, power_up_type):
		$AttachableSprite.show()
		
		start_effect(area as ItemPickUpArea)


func start_effect(_item_pick_up_area: ItemPickUpArea) -> void:
	printerr("Implement me!")
