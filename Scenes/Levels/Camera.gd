extends Camera2D


var target_position: float = 0.0


func _physics_process(_delta: float) -> void:
	position.x = target_position
	pass
