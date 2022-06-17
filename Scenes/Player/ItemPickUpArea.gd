extends Area2D

class_name ItemPickUpArea

var attached_power_ups := {}

## Signals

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


# Attach a power up to this object and reparent it. This object will keep a reference to that 
# power up. Returns false if the given power up type was already attached.
func attach_power_up(power_up: PowerUp, power_up_type: String) -> bool:
	if power_up_type in attached_power_ups:
		return false
	
	power_up.get_parent().remove_child(power_up)
	power_up.position = Vector2.ZERO
	add_child(power_up)
	
	attached_power_ups[power_up_type] = power_up
	
	return true


func detach_effect(power_up_type: String) -> void:
	attached_power_ups.erase(power_up_type)


# TODO: Move to global utility functions
func disable_object(node: Object) -> void:
		node.set_deferred("disabled", true)


func enable_object(node: Object) -> void:
	node.set_deferred("disabled", false)
