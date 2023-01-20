extends Node2D

class_name ActivatedObstacle


export(int) var damage = 50


func _on_CollisionArea2D_area_entered(area):
	if area.is_in_group("hitbox"):
		area.on_obstacle_hit(damage)


func _on_DetectionArea2D_area_entered(area):
	if area.is_in_group("player"):
		activate()


func activate() -> void:
	$AnimatedSprite.play("activation")


func _on_VisibilityNotifier2D_screen_entered() -> void:
	on_screen_enter()


func _on_VisibilityNotifier2D_screen_exited() -> void:
	on_screen_exit()


func on_screen_enter() -> void:
	$AnimatedSprite.play("default")
	
	$CollisionArea2D.monitoring = true
	$DetectionArea2D.monitoring = true
	
	set_physics_process(true)
	
	show()


func on_screen_exit() -> void:
	$AnimatedSprite.stop()
	
	$CollisionArea2D.monitoring = false
	$DetectionArea2D.monitoring = false
	
	set_physics_process(false)
	
	hide()
