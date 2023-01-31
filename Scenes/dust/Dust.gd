extends AnimatedSprite

class_name Dust


enum DUST {
	JUMP = 0,
	
	DOUBLE_JUMP = 1,
	
	VERTICAL_JUMP = 2,
	
	LANDING = 3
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
	
	frame = 0


func play_jump() -> void:
	play("jump")
	

func play_double_jump() -> void:
	play("double jump")


func play_landing() -> void:
	play("landing")
