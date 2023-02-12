extends Node2D

export(float) var max_x_velocity: float = Utils.DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND + 50

export(float) var kp: float = 25

var player: Player = null

var velocity_multiplier: float = 1.0

var velocity: float = 0

onready var boat := $Boat


func _ready():
	$Boat/AnimationPlayer.play("rowing")


func _physics_process(delta: float) -> void:
	if player != null:
		# Global position ?
		_control_x_position(delta, player.target_x, global_position.x)
		
		position.x += velocity * delta


func _start_control(_player: Player) -> void:
	set_physics_process(true)
	
	# tween velocity var
	
	player = _player


func _get_controller_output(error: float) -> float:
	return kp * error


func _control_x_position(delta: float, target_x: float, position_x: float) -> void:
	var error: float = target_x - position_x
	
	var max_velocity = max_x_velocity * velocity_multiplier
	
	velocity = clamp(_get_controller_output(error), -max_velocity, max_velocity)


func _on_PlayerDetectionArea2D_body_entered(body: Node):
	if body.is_in_group("player"):
		_start_control(body)
		
		Utils.disable_object($PlayerDetectionArea2D/CollisionShape2D)
		$PlayerDetectionArea2D.set_deferred("monitoring", false)
