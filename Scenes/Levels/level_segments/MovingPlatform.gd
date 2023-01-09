#tool
extends StaticBody2D

enum CONTROL_MODE {
	# Distance-based. Platform start position is set according to the expected
	# time of distance so that it reaches the position where it is placed in the
	# editor at the same time that the player reaches the desired position, and
	# keeps moving
	DISTANCE_BASED = 0,
	
	# Proportional control. The platform will stop moving after reaching the position
	# in which it is placed in the editor, starting from a given start position.
	PROPORTIONAL = 1,
}

export(CONTROL_MODE) var control_mode := CONTROL_MODE.DISTANCE_BASED

export(float, -10, 10, 0.5) var velocity_tiles_per_second: float = 2

export(float) var player_velocity_tiles_per_second: float = Utils.DEFAULT_PLAYER_VELOCITY

export var play = true

# Controller proportional gain
export(float) var kp := 10.0

## Onready

onready var desired_player_global_position: Vector2 = $DesiredPlayerPosition.global_position

# Original platform position. The position at which it is placed in the editor
onready var original_position = position

## Private members

var player_detected := false

var is_enabled = true

var platform_children := []

var max_velocity = velocity_tiles_per_second * Utils.TILE_SIZE


func _ready():
	match(control_mode):
		CONTROL_MODE.DISTANCE_BASED:
			if $StartPosition.position.y > 0:
				max_velocity = -max_velocity
			
			constant_linear_velocity = Vector2(0, max_velocity * Utils.TILE_SIZE)
			
			var player_velocity = player_velocity_tiles_per_second * Utils.TILE_SIZE
			
			var time_to_encounter = ($DesiredPlayerPosition.position.x - $PlayerDetectionArea2D.position.x) / player_velocity
			
			var initial_obstacle_position = position - (constant_linear_velocity * time_to_encounter)
			
			position = initial_obstacle_position
			
		CONTROL_MODE.PROPORTIONAL:
			global_position = $StartPosition.global_position
	
	# Move detection area to y = 0 so that it is not moved to point where it
	# cannot detect the player
	$PlayerDetectionArea2D.global_position.y = 0
	
	# Disable children so that they move with this platform
	for child in get_children():
		if child.is_in_group("moving_platforms"):
			child.is_enabled = false
			
			child.position = child.original_position
			
			platform_children.append(child)
	
	_set_children_velocity()


func _physics_process(delta):
	if Engine.editor_hint:
		pass
	else:
		if !player_detected or !is_enabled:
			return
		
		match(control_mode):
			CONTROL_MODE.DISTANCE_BASED:
				position.y += constant_linear_velocity.y * delta
			CONTROL_MODE.PROPORTIONAL:
				var error: Vector2 = desired_player_global_position - global_position
				
				var current_velocity = constant_linear_velocity.y
				
				var velocity = clamp(error.y * kp, -abs(max_velocity), abs(max_velocity))
				
				constant_linear_velocity.y = velocity
				
				position.y += constant_linear_velocity.y * delta
				
				_set_children_velocity()


func _set_children_velocity() -> void:
	for platform in platform_children:
		platform.constant_linear_velocity = constant_linear_velocity


func _on_PlayerDetectionArea2D_body_entered(body):
	if body.is_in_group("player"):
		player_detected = true
		
		$PlayerDetectionArea2D.set_deferred("monitoring", false)


func _on_PlayerDetectionArea2D_area_entered(area):
	if area.is_in_group("player"):
		player_detected = true
		
		$PlayerDetectionArea2D.set_deferred("monitoring", false)
