extends Node2D

export(int) var damage = 100


func _on_Area2D_body_entered(body):
	if body.is_in_group("player"):
		(body as Player).on_obstacle_hit(damage)
