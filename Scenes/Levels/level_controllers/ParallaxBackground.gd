extends ParallaxBackground

export(float) var velocity: float = 32

onready var tween := $Tween

var velocity_multiplier: float = 1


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
