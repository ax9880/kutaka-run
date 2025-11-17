extends PowerUp

class_name AttachablePowerUp

export(String, "ExtraJump", "Magnet", "SpeedBoost") var power_up_type: String = "ExtraJump"


# Signal emitted when the power up is detached or when it stops automatically
signal detached(power_up, power_up_type)


func activate(area: Area2D) -> void:
	call_deferred("_attach_and_start_effect", area)


func stop(var can_auto_detach: bool = true) -> void:
	if can_auto_detach:
		emit_signal("detached", self, power_up_type)
	
	$AttachableSprite.hide()
	hide()
	
	queue_free()


func _attach_and_start_effect(area: Area2D) -> void:
	if (area as ItemPickUpArea).attach_power_up(self, power_up_type):
		$AttachableSprite.show()
		
		# This signal should be connected in the area because it's the interested
		# party, but trying to do so induces a cyclic reference and the script can't
		# be loaded. Use event bus?
		if connect("detached", area, "_on_AttachablePowerUp_detached") != OK:
			printerr("Failed to connect detach signal")
			
			stop()
		else:
			start_effect(area as ItemPickUpArea)


func start_effect(_item_pick_up_area: ItemPickUpArea) -> void:
	printerr("Implement me!")
