extends Position2D

const MINIMUM_FRAMES_PER_SECONDS_FOR_SKIP_DETECTION: int = 58

const DISPLACEMENT_THRESHOLD: float = Utils.VELOCITY_PIXELS_PER_FRAME * 2.0 * 0.96

const DISPLACEMENT_THRESHOLD_DURING_SPEED_BOOST: float = DISPLACEMENT_THRESHOLD * 2.0

export(float) var velocity_multiplier: float = 1.0

export(bool) var can_round_position: bool = false

var velocity: float = Utils.DEFAULT_PLAYER_VELOCITY * Utils.TILE_SIZE

var previous_velocity_multiplier: float = 1.0

var speed_boost_multiplier: float = 1.0
var previous_speed_boost_multiplier: float = 1.0

var saved_position := Vector2.ZERO

onready var tween := $Tween
onready var animation_player := $AnimationPlayer
onready var camera := $Camera2D

onready var control_position_x: float = position.x

onready var previous_camera_position_x: float = position.x


func _process(_delta: float) -> void:
	# TODO: Join and simplify these two ifs
	var displacement: float = position.x - previous_camera_position_x
	
	if position.x > 0 and \
			Engine.get_frames_per_second() > MINIMUM_FRAMES_PER_SECONDS_FOR_SKIP_DETECTION and \
			is_moving_at_default_speed() and \
			abs(displacement) > DISPLACEMENT_THRESHOLD and \
			displacement < 10.0:
		
		print("Skipped %f " % [position.x - previous_camera_position_x])
		print("Previous position: %f" % [previous_camera_position_x])
		print("Camera position: %s" % [position])
		
		position.x -= (position.x - previous_camera_position_x) / 2.0
		control_position_x = position.x
		
		Events.emit_signal("target_jumped", speed_boost_multiplier)
	elif position.x > 0 and \
			Engine.get_frames_per_second() > MINIMUM_FRAMES_PER_SECONDS_FOR_SKIP_DETECTION and \
			is_equal_approx(velocity_multiplier, 1.0) and \
			is_equal_approx(previous_velocity_multiplier, 1.0) and \
			is_equal_approx(speed_boost_multiplier, 2.0) and \
			is_equal_approx(previous_speed_boost_multiplier, 2.0) and \
			abs(displacement) > DISPLACEMENT_THRESHOLD_DURING_SPEED_BOOST:
		
		print("Skipped during speed boost: %f " % [position.x - previous_camera_position_x])
		
		position.x -= (position.x - previous_camera_position_x) / 2.0
		control_position_x = position.x
		
		Events.emit_signal("target_jumped", speed_boost_multiplier)
	
	previous_camera_position_x = position.x
	previous_speed_boost_multiplier = speed_boost_multiplier
	previous_velocity_multiplier = velocity_multiplier


func _physics_process(delta: float) -> void:
	var displacement = delta * (velocity * velocity_multiplier * speed_boost_multiplier)
	control_position_x += displacement
	
	# Removes decimal part so that position goes ##.3333 -> ##.6666 -> ##.00000
	if abs(control_position_x - round(control_position_x)) < 0.001000:
		control_position_x = round(control_position_x)
	
	position.x = control_position_x
	
	if can_round_position:
		camera.global_position.x = round(camera.global_position.x)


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


func is_moving_at_default_speed() -> bool:
	return is_equal_approx(velocity_multiplier, 1.0) and \
			is_equal_approx(previous_velocity_multiplier, 1.0) and \
			is_equal_approx(speed_boost_multiplier, 1.0) and \
			is_equal_approx(previous_speed_boost_multiplier, 1.0)


func round_position() -> void:
	if can_round_position:
		position.x = round(position.x)
		control_position_x = position.x
		
		# Reset camera position
		camera.position.x = -75.0
