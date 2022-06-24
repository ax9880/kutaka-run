extends Area2D

class_name PowerUp


var has_activated := false


# Activate the power up's effect. This method must be implemented in
# inheriting classes.
func activate(_area: Area2D) -> void: 
	pass


func _on_Area2D_area_entered(area: Area2D):
	if area.is_in_group("player") and not has_activated:
		activate(area)
		
		has_activated = true
		
		# TODO: Play pick up animation with effect text/name
		$PickUpSound.play()
		
		# TODO: Change sprite to sparkles or an sparkles animation
		# Note: Can't queue_free() nodes with children (e.g. when transforming obstacles into coins)
		$Sprite.hide()
		Utils.disable_object($CollisionShape2D)
