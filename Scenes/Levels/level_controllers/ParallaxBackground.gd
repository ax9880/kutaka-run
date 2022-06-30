extends ParallaxBackground

export(float) var velocity: float = 32

onready var tween := $Tween

var parallax_offset :=  Vector2(0, 0)

var velocity_multiplier: float = 1


func _process(delta):
	parallax_offset.x += -velocity * velocity_multiplier * delta
	
	scroll_offset = parallax_offset


func resume() -> void:
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 1,
			0.5,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
	tween.start()


func stop() -> void:
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 0,
			0.5,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
	tween.start()
