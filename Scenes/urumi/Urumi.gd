extends Node2D

enum STATE {
	# Waiting
	WAITING = 0,
	
	# Rowing
	ROWING = 1,
	
	# Stopping
	STOPPING = 2
}

const DEFAULT_VELOCITY_MULTIPLIER: float = 1.0

## Export

export(float) var max_x_velocity: float = Utils.DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND
export(float) var min_x_velocity: float = 100

export(float) var kp: float = 25

export(float) var start_time_seconds: float = 1.0
export(float) var default_stop_time_seconds: float = 1.0

export(float) var target_position: float = 0

## Var

var player: Player = null

var velocity_multiplier: float = 0

var state = STATE.WAITING

## Onready
onready var tween := $Tween


func _ready() -> void:
	if Events.connect("target_jumped", self, "_on_Events_target_jumped") != OK:
		printerr("Failed to connect target_jumped signal")
	
	$Boat/AnimationPlayer.play("blink")
	
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	match(state):
		STATE.WAITING:
			pass
		STATE.ROWING:
			_move(delta)
			
			if global_position.x / Utils.SCALE > target_position:
				_stop()
		STATE.STOPPING:
			_move(delta)


func _start(_player: Player) -> void:
	player = _player
	
	state = STATE.ROWING
	
	# Start the rowing animation at the frame where Urumi is about to introduce
	# the paddle into the water
	$Boat/AnimationPlayer.play("rowing")
	$Boat/AnimationPlayer.seek(0.4)
	
	Utils.disable_object($PlayerDetectionArea2D/CollisionShape2D)
	$PlayerDetectionArea2D.set_deferred("monitoring", false)
	
	set_physics_process(true)
	
	tween.interpolate_property(self, "velocity_multiplier",
				0, DEFAULT_VELOCITY_MULTIPLIER,
				start_time_seconds,
				Tween.TRANS_SINE, Tween.EASE_IN)
	
	tween.start()
	
	if Events.connect("player_lost_all_energy", self, "_on_Events_player_lost_all_energy") != OK:
		printerr("Failed to connect signal")


func _move(delta: float) -> void:
	var velocity = _get_velocity(player.target_x, global_position.x / Utils.SCALE)
	
	position.x += velocity * delta


# Calculates the velocity required to reach the desired X position
func _get_velocity(target_x: float, position_x: float) -> float:
	var error: float = target_x - position_x
	
	return clamp(_get_controller_output(error), min_x_velocity, max_x_velocity) * velocity_multiplier


func _get_controller_output(error: float) -> float:
	return kp * error


func _stop(stop_time_seconds: float = default_stop_time_seconds) -> void:
	state = STATE.STOPPING
	
	Utils.enable_object($Boat/ExitRampShape)
	
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 0,
			stop_time_seconds,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
	tween.start()


# TODO: On player death play "shock" animation
# Get the signal... good time to implement the signal manager/mediator


func _on_PlayerDetectionArea2D_area_entered(area: Area2D) -> void:
	# Hitbox area or item collision area
	if area.is_in_group("player"):
		_start(area.get_parent())


func _on_Events_player_lost_all_energy() -> void:
	_stop(default_stop_time_seconds / 1.5)
	
	$Boat/AnimationPlayer.play("shocked")


func _on_Tween_tween_completed(_object: Object, _key: NodePath) -> void:
	match(state):
		STATE.STOPPING:
			state = STATE.WAITING
			
			Events.disconnect("player_lost_all_energy", self, "_on_Events_player_lost_all_energy")
			
			if not player.is_dead():
				$Boat/AnimationPlayer.play("blink")
			
			player = null


func _on_VisibilityNotifier2D_screen_entered() -> void:
	show()
	
	set_physics_process(true)


func _on_VisibilityNotifier2D_screen_exited() -> void:
	hide()
	
	set_physics_process(false)
	
	Utils.disable_object($Boat/ExitRampShape)


func _on_Events_target_jumped(_multiplier: float) -> void:
	if state == STATE.ROWING:
		position.x -= Utils.VELOCITY_PIXELS_PER_FRAME
