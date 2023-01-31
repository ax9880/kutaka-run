extends AnimatedSprite

class_name Dust

# Possible dust types / animations
enum DUST {
	# Dust raised when jumping forwards
	JUMP = 0,
	
	# Dust raised when double jumping
	DOUBLE_JUMP = 1,
	
	# Dust raised when landing
	LANDING = 2
	
	# TODO: Dust raised during a vertical jump (X velocity near zero?)
	# Not sure if I can detect that
}


func initialize(dust_type, current_global_position: Vector2) -> void:
	global_position = current_global_position
	
	match dust_type:
		DUST.JUMP:
			play_jump()
		DUST.DOUBLE_JUMP:
			play_double_jump()
		DUST.LANDING:
			play_landing()
	
	# Reset the frame number because the animations are non-looping so they
	# remain in the last frame if you play them again
	frame = 0


func play_jump() -> void:
	play("jump")


func play_double_jump() -> void:
	play("double jump")


func play_landing() -> void:
	play("landing")
