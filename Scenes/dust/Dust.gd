extends AnimatedSprite

class_name Dust

# Possible dust types / animations
enum DUST {
	# Dust raised when jumping forwards
	JUMP = 0,
	
	# Dust raised when double jumping
	DOUBLE_JUMP = 1,
	
	# Dust raised when landing
	LANDING = 2,
	
	# Dust raised when landing while sliding
	SLIDE_LANDING = 3,
	
	# Dust raised when landing at the end of the death animation
	DEAD = 4
	
	# TODO: Dust raised during a vertical jump (X velocity near zero?)
	# Not sure if I can detect that
}

enum DIRECTION {
	LEFT = 0,
	RIGHT = 1
}


func initialize(dust_type, current_global_position: Vector2, direction = DIRECTION.LEFT) -> void:
	global_position = current_global_position
	
	match dust_type:
		DUST.JUMP:
			play_jump()
		DUST.DOUBLE_JUMP:
			play_double_jump()
		DUST.LANDING:
			play_landing(direction)
		DUST.SLIDE_LANDING:
			play_landing(direction)
	
	# Reset the frame number because the animations are non-looping so they
	# remain in the last frame if you play them again
	frame = 0


func play_jump() -> void:
	play("jump")


func play_double_jump() -> void:
	play("double jump")


func play_landing(direction) -> void:
	match direction:
		DIRECTION.LEFT:
			play("landing left")
		_:
			play("landing right")


func _on_Dust_animation_finished():
	hide()
