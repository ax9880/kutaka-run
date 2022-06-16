extends Area2D

class_name ItemPickUpArea

# Signal emitted when the player picks up an item with a given score
signal item_picked_up(item_score)

# Emitted when the player picks up a potion to restore their HP
signal potion_picked_up(hp)


func pick_up_item(score: int) -> void:
	emit_signal("item_picked_up", score)


func pick_up_potion(hp: int) -> void:
	emit_signal("potion_picked_up", hp)


func set_standing() -> void:
	enable_object($StandingShape2D)
	disable_object($SlidingShape2D)


func set_sliding() -> void:
	disable_object($StandingShape2D)
	enable_object($SlidingShape2D)


# TODO: Move to global utility functions
func disable_object(node: Object) -> void:
		node.set_deferred("disabled", true)


func enable_object(node: Object) -> void:
	node.set_deferred("disabled", false)
