extends Node2D

class_name PowerUp


var has_activated = false


# Activate the power up's effect. This method must be implemented in
# inheriting classes.
func activate_effect(_body: Node2D) -> void: 
	pass


func _on_Area2D_area_entered(area: Area2D):
	if area.is_in_group("player") and not has_activated:
		activate_effect(area)
		
		has_activated = true
