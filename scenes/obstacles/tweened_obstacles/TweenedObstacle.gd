extends Obstacle

class_name TweenedObstacle

export(bool) var is_tweened := false
export(float) var tween_duration_seconds: float = 1

onready var tween := $Tween

var target_position: Vector2


func _ready() -> void:
	if is_tweened:
		target_position = position
		
		self.position += $StartPosition2D.position
		
		# Move it back to its original position
		$DetectionArea2D.position -= $StartPosition2D.position
		$DetectionArea2D.position.x -= tween_duration_seconds * Utils.DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND


func _on_DetectionArea2D_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		activate()


func activate() -> void:
	if is_tweened:
		tween.interpolate_property(self, "position",
				position, target_position,
				tween_duration_seconds,
				Tween.TRANS_BACK, Tween.EASE_OUT)
			
		tween.start()
