#tool
extends StaticBody2D

export(float, -10, 10, 0.5) var velocity_tiles_per_second: float = 2

export(float) var player_velocity_tiles_per_second: float = Utils.DEFAULT_PLAYER_VELOCITY

export var play = true

onready var desired_player_position: Vector2 = $DesiredPlayerPosition.position

onready var original_position = position

var player_detected := false

var is_enabled = true


func _ready():
	constant_linear_velocity = Vector2(0, velocity_tiles_per_second * Utils.TILE_SIZE)
	
	var player_velocity = player_velocity_tiles_per_second * Utils.TILE_SIZE
	
	var time_to_encounter = ($DesiredPlayerPosition.position.x - $PlayerDetectionArea2D.position.x) / player_velocity
	
	var initial_obstacle_position = position - (constant_linear_velocity * time_to_encounter)
	
	var detection_area_global_position = $PlayerDetectionArea2D.global_position
	
	position = initial_obstacle_position
	
	$PlayerDetectionArea2D.global_position = detection_area_global_position
	
	for child in get_children():
		if child.is_in_group("moving_platforms"):
			child.is_enabled = false
			
			child.position = child.original_position


func _physics_process(delta):
	if Engine.editor_hint:
		pass
	else:
		if !player_detected or !is_enabled:
			return
		
		position.y += constant_linear_velocity.y * delta


func _on_PlayerDetectionArea2D_body_entered(body):
	if body.is_in_group("player"):
		player_detected = true
		
		$PlayerDetectionArea2D.set_deferred("monitoring", false)


func _on_PlayerDetectionArea2D_area_entered(area):
	if area.is_in_group("player"):
		player_detected = true
		
		$PlayerDetectionArea2D.set_deferred("monitoring", false)
