extends AnimationPlayer


func play_run_animation() -> void:
	if assigned_animation == "hit":
		queue("run")
	else:
		play("run")


func play_slide_animation() -> void:
	if assigned_animation == "slide hit":
		queue("slide")
	else:
		play("slide")


func play_jump_animation() -> void:
	if assigned_animation == "jump start":
		seek(0)
	else:
		play("jump start")


func play_double_jump_animation() -> void:
	if assigned_animation == "double jump":
		# TODO: Check if it feels/looks okay
		# Disable double jump while it plays the animation? Make the animation faster?
		seek(0)
	else:
		play("double jump")
	

func play_recovery_animation() -> void:
	play("recovery")


func play_slide_hit_animation() -> void:
	play("slide hit")


func play_hit_animation() -> void:
	play("hit")
	

func play_dead_animation() -> void:
	# Apparently it can play twice but I'm not sure under which circumstances
	if assigned_animation != "dead":
		play("dead")


func play_falling_animation() -> void:
	play("falling")


func on_jump_start_animation_finished() -> void:
	play("jumping")


func on_double_jump_animation_finished() -> void:
	play("falling")
