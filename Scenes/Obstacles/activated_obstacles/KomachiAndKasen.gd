extends ActivatedObstacle

onready var animated_sprite2: AnimatedSprite = $Boat/AnimatedSprite2


func _on_CollisionArea2D_area_entered(area: Area2D) -> void:
	if area.is_in_group("hitbox"):
		area.on_obstacle_hit(damage)
		
		animated_sprite2.play("player hit")
