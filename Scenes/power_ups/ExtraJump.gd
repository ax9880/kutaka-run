extends PowerUp

const POWER_UP_TYPE := "ExtraJump"


func activate(area: Area2D) -> void:
	call_deferred("_attach_and_start_effect", area)


func stop() -> void:
	# Parent is an ItemPickUpArea
	(get_parent() as ItemPickUpArea).detach_power_up(POWER_UP_TYPE)
	$ExtraJumpEffect.hide()
	queue_free()


func _attach_and_start_effect(area: Area2D) -> void:
	if (area as ItemPickUpArea).attach_power_up(self, POWER_UP_TYPE):
		$ExtraJumpEffect.show()
		(area as ItemPickUpArea).pick_up_extra_jump_power_up()
