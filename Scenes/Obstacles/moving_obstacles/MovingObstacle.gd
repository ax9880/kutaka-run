extends ActivatedObstacle

class_name MovingObstacle


export(float) var player_velocity_tiles_per_second: float = Utils.DEFAULT_PLAYER_VELOCITY

export(float) var velocity_tiles_per_second: float = -3.5

onready var desired_player_position: Vector2 = $DesiredPlayerPosition.position

onready var velocity_pixels_per_second: float = velocity_tiles_per_second * Utils.TILE_SIZE

onready var player_velocity_pixels_per_second: float = player_velocity_tiles_per_second * Utils.TILE_SIZE

var player_detected := false


func _ready():
	initialize()


func _physics_process(delta: float) -> void:
	if !player_detected:
		return
	
	update_position(delta)


func initialize() -> void:
	# Only considering the horizontal (X) axis
	# To compare distances with children node, assume self.position.x = 0
	# Otherwise you'll be comparing a global position with a relative position and
	# getting wrong results
	var detection_distance: float = -$PlayerDetectionArea2D.position.x
	
	var player_position_on_detection: float = -detection_distance
	
	var desired_distance_to_player_on_encounter: float = -desired_player_position.x
	
	var player_position_on_encounter: float = -desired_distance_to_player_on_encounter
	
	var time_to_encounter: float = (player_position_on_encounter - player_position_on_detection) / (player_velocity_pixels_per_second)
	
	var obstacle_offset = velocity_pixels_per_second * time_to_encounter
	
	position.x -= obstacle_offset
	
	$PlayerDetectionArea2D.position.x += obstacle_offset
	$PlayerDetectionArea2D.global_position.y = 0


func update_position(delta: float) -> void:
	position.x += velocity_pixels_per_second * delta


# Inherited from ActivatedObstacle
func activate() -> void:
	pass


func _on_player_detected() -> void:
	player_detected = true
	Utils.disable_object($PlayerDetectionArea2D/CollisionShape2D)


func _on_PlayerDetectionArea2D_body_entered(body) -> void:
	if body.is_in_group("player"):
		_on_player_detected()


func _on_PlayerDetectionArea2D_area_entered(area) -> void:
	if area.is_in_group("player"):
		_on_player_detected()


func on_screen_enter() -> void:
	.on_screen_enter()
	
	Utils.enable_object($PlayerDetectionArea2D/CollisionShape2D)
	
	$PlayerDetectionArea2D.monitoring = true


func on_screen_exit() -> void:
	.on_screen_exit()
	
	Utils.disable_object($PlayerDetectionArea2D/CollisionShape2D)
	
	$PlayerDetectionArea2D.monitoring = false
