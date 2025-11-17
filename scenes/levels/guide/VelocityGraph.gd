extends Node2D

# Level horizontal velocity. 3.5 tiles per second
export(float, 0, 10, 0.5) var velocity_tiles_per_second: float = Utils.DEFAULT_PLAYER_VELOCITY

export(float) var velocity_multiplier: float = 1

onready var velocity = velocity_tiles_per_second * Utils.TILE_SIZE

var sample_dots := []

func _physics_process(delta):
	for dot in sample_dots:
		dot.position.x += -velocity * velocity_multiplier * delta



func _on_Timer_timeout():
	var collider_sprite_copy = $ColliderSprite.duplicate()
	var sprite_copy := $Sprite.duplicate()
	var slide_sprite_copy = $SlideSprite.duplicate()
	
	add_child(collider_sprite_copy)
	add_child(sprite_copy)
	add_child(slide_sprite_copy)
	
	collider_sprite_copy.position = $Player.global_position
	
	sprite_copy.position = $Player/ItemPickUpArea/StandingShape2D.global_position
	slide_sprite_copy.position = $Player/ItemPickUpArea/SlidingShape2D.global_position
	slide_sprite_copy.position.y -= 8
	
	sample_dots.append(collider_sprite_copy)
	sample_dots.append(sprite_copy)
	sample_dots.append(slide_sprite_copy)
	
