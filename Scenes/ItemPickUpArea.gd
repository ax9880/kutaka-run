extends Area2D

# Signal emitted when the player picks up an item with a given score
signal item_picked_up(item_score)


func pick_up_item(score: int) -> void:
	emit_signal("item_picked_up", score)
