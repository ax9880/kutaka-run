extends Node2D

class_name ActivatedObstacle

export(bool) var is_activated: bool = true

export(int) var damage = 50

onready var animated_sprite: AnimatedSprite = $AnimatedSprite


func _on_CollisionArea2D_area_entered(area: Area2D) -> void:
	if area.is_in_group("hitbox"):
		area.on_obstacle_hit(damage)


func _on_DetectionArea2D_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		activate()


func activate() -> void:
	animated_sprite.play("activation")


func _on_VisibilityNotifier2D_screen_entered() -> void:
	on_screen_enter()


func _on_VisibilityNotifier2D_screen_exited() -> void:
	on_screen_exit()


func on_screen_enter() -> void:
	animated_sprite.play("default")
	
	Utils.enable_object($CollisionArea2D/CollisionShape2D)
	$CollisionArea2D.monitoring = true
	
	if is_activated:
		Utils.enable_object($DetectionArea2D/CollisionShape2D)
		$DetectionArea2D.monitoring = true
	
	set_physics_process(true)
	
	show()


func on_screen_exit() -> void:
	animated_sprite.stop()
	
	Utils.disable_object($CollisionArea2D/CollisionShape2D)
	Utils.disable_object($DetectionArea2D/CollisionShape2D)
	
	$CollisionArea2D.monitoring = false
	$DetectionArea2D.monitoring = false
	
	set_physics_process(false)
	
	hide()
