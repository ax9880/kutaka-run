extends Node2D

const PICK_UP_ITEM_METHOD_NAME : String = "pick_up_item"

export(int) var score: int = 10

func _on_Area2D_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		# Collect/play animation
		
		# Send signal / Add score to player/stage by calling method directly?
		if body.has_method(PICK_UP_ITEM_METHOD_NAME):
			body.call(PICK_UP_ITEM_METHOD_NAME, score)
		
		# Free
		queue_free()
