extends Area2D


func _on_Area2D_body_entered(body: Node):
	if body.is_in_group("player"):
		body.on_enter_water()


func _on_Area2D_body_exited(body):
	if body.is_in_group("player"):
		body.on_exit_water()
