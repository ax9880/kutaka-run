extends Area2D

class_name PowerUp


var has_activated := false

onready var pick_up_animated_sprite := $PickUpAnimatedSprite


# Activate the power up's effect. This method must be implemented in
# inheriting classes.
func activate(_area: Area2D) -> void:
	pass


func _on_Area2D_area_entered(area: Area2D) -> void:
	if area.is_in_group("player") and not has_activated:
		activate(area)
		
		has_activated = true
		
		$PickUpSound.play()
		
		$PickUpAnimatedSprite.show()
		
		# Note: Can't queue_free() nodes with children (e.g. when transforming obstacles into coins)
		$AnimatedSprite.hide()
		
		Utils.disable_object($CollisionShape2D)
		
		_play_pick_up_animation()


func _play_pick_up_animation() -> void:
	$PickUpAnimatedSprite/AnimationPlayer.play("fade to transparent")
		
	remove_child(pick_up_animated_sprite)
	get_parent().add_child_below_node(self, pick_up_animated_sprite)
	
	pick_up_animated_sprite.position = position
	pick_up_animated_sprite.show()
	pick_up_animated_sprite.play("default")


func on_screen_enter() -> void:
	Utils.enable_object($CollisionShape2D)
	
	$AnimatedSprite.play()
	
	show()


func on_screen_exit() -> void:
	Utils.disable_object($CollisionShape2D)
	
	$AnimatedSprite.stop()
	
	hide()


func _on_VisibilityNotifier2D_screen_entered() -> void:
	on_screen_enter()


func _on_VisibilityNotifier2D_screen_exited() -> void:
	on_screen_exit()
