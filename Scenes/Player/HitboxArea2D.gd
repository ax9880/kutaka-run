extends Area2D

## Onready

onready var standing_shape_2d := $StandingShape
onready var sliding_shape_2d := $SlidingShape

func _ready():
	pass


func on_obstacle_hit(damage: int) -> void:
	get_parent().on_obstacle_hit(damage)


func set_standing() -> void:
	if standing_shape_2d.disabled:
		Utils.enable_object(standing_shape_2d)
		Utils.disable_object(sliding_shape_2d)


func set_sliding() -> void:
	if sliding_shape_2d.disabled:
		Utils.disable_object(standing_shape_2d)
		Utils.enable_object(sliding_shape_2d)


func disable_hitbox() -> void:
	set_collision_layer_bit(0, false)
	set_collision_mask_bit(3, false)
	
	Utils.disable_object(standing_shape_2d)
	Utils.disable_object(sliding_shape_2d)


func enable_hitbox() -> void:
	set_collision_layer_bit(0, true)
	set_collision_mask_bit(3, true)
