extends Position2D

export(float) var velocity_multiplier: float = 1.0

export(bool) var can_round_position: bool = false

var velocity: float = Utils.DEFAULT_PLAYER_VELOCITY * Utils.TILE_SIZE / 3.0

var speed_boost_multiplier: float = 1.0

var saved_position := Vector2.ZERO

onready var tween := $Tween
onready var animation_player := $AnimationPlayer

onready var control_position_x: float = position.x

onready var covered_distance = control_position_x

var elapsed_time = 0
onready var initial_position = position.x

func _physics_process(delta: float) -> void:
	var displacement = delta * (velocity * velocity_multiplier * speed_boost_multiplier)
	control_position_x += displacement
	
	covered_distance += displacement
	
	elapsed_time += delta
	var expected_position = initial_position + elapsed_time * velocity
	
	if not is_equal_approx(2.3, displacement):
		print("bad displacement")
		
	#if not is_zero_approx(expected_position - control_position_x):
	#	print("expected position mismatch")
	
	#if not is_zero_approx(control_position_x - covered_distance):
	#	print("difference!")
		
	if not is_equal_approx(delta, 1.0/60.0):
		print("bad delta!")
	
	if can_round_position:
		position.x = round(control_position_x)
	else:
		position.x = control_position_x


func lower_speed(is_player_dead: bool = false) -> void:
	if not is_player_dead and not tween.is_active():
		animation_player.play("Decrease then increase velocity")


func resume(resume_time_seconds: float = 1) -> void:
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 1.0,
			resume_time_seconds,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
	tween.start()


func stop(stop_time_seconds: float = 0.5) -> void:
	animation_player.stop()
	
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 0.0,
			stop_time_seconds,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	
	tween.start()


func save_position() -> void:
	saved_position = position


func return_to_saved_position() -> void:
	position = saved_position
	control_position_x = position.x
