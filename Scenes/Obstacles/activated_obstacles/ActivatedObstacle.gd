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
