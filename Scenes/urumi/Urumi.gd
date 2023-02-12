extends Node2D

enum STATE {
	# Waiting
	WAITING = 0,
	
	# Rowing
	ROWING = 1,
	
	# Stopping
	STOPPING = 2
}

export(float) var max_x_velocity: float = Utils.DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND
export(float) var min_x_velocity: float = 100

export(float) var kp: float = 25

export(float) var start_time_seconds: float = 1
export(float) var stop_time_seconds: float = 1

var player: Player = null

var velocity_multiplier: float = 0

var state = STATE.WAITING

onready var tween := $Tween

onready var target_position: Vector2 = $TargetPosition2D.global_position


func _ready():
	$Boat/AnimationPlayer.play("blink")


func _physics_process(delta: float) -> void:
	match(state):
		STATE.WAITING:
			pass
		STATE.ROWING:
			_move(delta)
			
			if global_position.x > target_position.x:
				_stop()
		STATE.STOPPING:
			_move(delta)


func _start(_player: Player) -> void:
	player = _player
	
	state = STATE.ROWING
	
	$Boat/AnimationPlayer.play("rowing")
	$Boat/AnimationPlayer.seek(0.4)
	
	set_physics_process(true)
	
	tween.interpolate_property(self, "velocity_multiplier",
				0, 1.0,
				start_time_seconds,
				Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	
	tween.start()


func _move(delta: float) -> void:
	var velocity = _get_velocity(player.target_x, global_position.x)
	
	position.x += velocity * delta


# Calculates the velocity required to reach the desired X position
func _get_velocity(target_x: float, position_x: float) -> float:
	var error: float = target_x - position_x
	
	return clamp(_get_controller_output(error), min_x_velocity, max_x_velocity) * velocity_multiplier


func _get_controller_output(error: float) -> float:
	return kp * error


func _stop() -> void:
	state = STATE.STOPPING
	
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 0,
			stop_time_seconds,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
	tween.start()


func _on_PlayerDetectionArea2D_body_entered(body: Node):
	if body.is_in_group("player"):
		_start(body)
		
		Utils.disable_object($PlayerDetectionArea2D/CollisionShape2D)
		$PlayerDetectionArea2D.set_deferred("monitoring", false)


func _on_Tween_tween_completed(_object: Object, _key: NodePath) -> void:
	match(state):
		STATE.STOPPING:
			state = STATE.WAITING
			
			player = null
			
			$Boat/AnimationPlayer.play("blink")
