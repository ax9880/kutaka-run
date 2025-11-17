extends Coin

export(float) var velocity_tiles_per_second: float = -3.5

onready var velocity_pixels_per_second: float = velocity_tiles_per_second * Utils.TILE_SIZE

onready var parabolic_motion := $ParabolicMotion


var player_detected := false


func _ready():
	parabolic_motion.initialize(velocity_pixels_per_second)


func _physics_process(delta: float) -> void:
	if !player_detected:
		return
	
	parabolic_motion.update_position(delta, velocity_pixels_per_second)


func pick_up() -> void:
	.pick_up()
	
	set_physics_process(false)


func _on_player_detected() -> void:
	player_detected = true
	Utils.disable_object($PlayerDetectionArea2D/CollisionShape2D)
	
	set_physics_process(true)


func _on_PlayerDetectionArea2D_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_on_player_detected()


func _on_PlayerDetectionArea2D_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		_on_player_detected()

