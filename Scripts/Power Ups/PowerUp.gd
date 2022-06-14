extends Node2D

class_name PowerUp


func _on_Area2D_body_entered(body):
	activate_effect(body)


func activate_effect(_body: Node2D) -> void: 
	pass
