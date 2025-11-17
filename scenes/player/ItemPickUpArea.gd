extends Area2D

class_name ItemPickUpArea

const DEFAULT_PRIDE_TIME_WORD: String = "*********"

## Export

export(String) var pride_time_word: String = "PRIDETIME"

# Path to the parent of the attachable sprites. This parent should snap to pixels
# so that the attached sprite does not jitter
export(NodePath) var attachable_sprites_parent_node_path

## Private members

var current_pride_time_word: String = DEFAULT_PRIDE_TIME_WORD

# Dictionary of string - object pairs. The string is the power up type. The
# object is the power up scene itself
var attached_power_ups := {}

## Onready

onready var standing_shape_2d: CollisionShape2D = $StandingShape2D
onready var sliding_shape_2d: CollisionShape2D = $SlidingShape2D

onready var attachable_sprites_parent: Node2D = get_node(attachable_sprites_parent_node_path)

## Signals

# Signal emitted when the player picks up an item with a given score
signal item_picked_up(item_score)

# Emitted when the player picks up a potion to restore their HP
signal potion_picked_up(hp)

# Emitted when the player picks up an extra jump power up
signal extra_jump_power_up_picked_up()

# Emitted when the player picks up a speed boost power up
signal speed_boost_power_up_picked_up(speed_multiplier)

# Emitted when the speed boost power up is detached from this object
signal speed_boost_power_up_detached

# Emitted when the player picks a Pride Time letter
signal letter_picked_up(index)

# Emitted when the player picks up all the pride time letters
signal picked_up_all_pride_time_letters


func pick_up_item(item: Area2D) -> void:
	if item.is_in_group("items"):
		# Watch out, not checking if area has method. Area must have method
		# or it will raise an error
		item.pick_up()
		
		emit_signal("item_picked_up", item.score)
		
		if item.is_in_group("letters"):
			pick_up_letter(item.letter, item.index)


func pick_up_letter(letter: String, index: int) -> void:
	current_pride_time_word[index] = letter
	
	emit_signal("letter_picked_up", index)
	
	if current_pride_time_word == pride_time_word:
		current_pride_time_word = DEFAULT_PRIDE_TIME_WORD
		
		emit_signal("picked_up_all_pride_time_letters")
		
		stop_all_power_ups()


func reset_pride_time_letters() -> void:
	current_pride_time_word = DEFAULT_PRIDE_TIME_WORD


func pick_up_potion(hp: int) -> void:
	emit_signal("potion_picked_up", hp)


func pick_up_extra_jump_power_up() -> void:
	emit_signal("extra_jump_power_up_picked_up")


func pick_up_speed_boost_power_up(speed_multiplier: float) -> void:
	emit_signal("speed_boost_power_up_picked_up", speed_multiplier)


func remove_extra_jump_power_up() -> void:
	var extra_jump_power_up = attached_power_ups.get("ExtraJump", null)
	
	if extra_jump_power_up != null:
		extra_jump_power_up.stop()


func set_standing() -> void:
	if standing_shape_2d.disabled:
		Utils.enable_object(standing_shape_2d)
		Utils.disable_object(sliding_shape_2d)


func set_sliding() -> void:
	if sliding_shape_2d.disabled:
		Utils.disable_object(standing_shape_2d)
		Utils.enable_object(sliding_shape_2d)


func disable_pick_up_area() -> void:
	Utils.disable_object(standing_shape_2d)
	Utils.disable_object(sliding_shape_2d)


# Attach a power up to this object and reparent it. This object will keep a reference to that 
# power up. Returns false if the given power up type was already attached.
func attach_power_up(power_up: PowerUp, power_up_type: String) -> bool:
	if power_up_type in attached_power_ups:
		return false
	
	power_up.get_parent().remove_child(power_up)
	power_up.position = Vector2.ZERO
	attachable_sprites_parent.add_child(power_up)
	
	attached_power_ups[power_up_type] = power_up
	
	return true


# This method is invoked when an AttachablePowerUp emits the "detached" signal
# in its stop() method
func detach_power_up(power_up: PowerUp, power_up_type: String) -> void:
	var is_present: bool = attached_power_ups.erase(power_up_type)
	
	if is_present:
		attachable_sprites_parent.remove_child(power_up)
		
		if power_up_type == "SpeedBoost":
			on_detach_speed_boost_power_up()


func on_detach_speed_boost_power_up() -> void:
	emit_signal("speed_boost_power_up_detached")


func stop_all_power_ups() -> void:
	for power_up_type in attached_power_ups:
		# Set auto-detach to false because stop() calls a method to detach
		# the power up from this area and it will mess up the loop
		attached_power_ups[power_up_type].stop(false)
		
		if power_up_type == "SpeedBoost":
			on_detach_speed_boost_power_up()
	
	attached_power_ups.clear()


# While normally each node contains the logic it should execute when the player
# enters, in this case, we can move the logic into this area so that items
# can be only monitorable and they don't have to be monitoring
func _on_ItemPickUpArea_area_entered(area: Area2D) -> void:
	pick_up_item(area)


func _on_AttachablePowerUp_detached(power_up: PowerUp, power_up_type: String) -> void:
	detach_power_up(power_up, power_up_type)
