extends Node

var amplitude: int = 0

onready var camera = get_parent()

var priority: int = 0


# https://www.codingkaiju.com/tutorials/screen-shake-in-godot-the-best-way/
# https://www.youtube.com/watch?v=_DAvzzJMko8
# TODO: Use OpenSimplexNoise?
func start(duration_seconds: float = 0.2, frequency_hz: float = 15.0, shake_amplitude: int = 3, shake_priority: int = 0) -> void:
	if shake_priority >= priority:
		amplitude = shake_amplitude
		
		$Duration.wait_time = duration_seconds
		$Frequency.wait_time = 1.0 / frequency_hz
		
		$Duration.start()
		$Frequency.start()
		
		_new_shake()


func _new_shake() -> void:
	var rand := Vector2()
	
	rand.x = round(rand_range(-amplitude, amplitude))
	rand.y = round(rand_range(-amplitude, amplitude))
	
	$ShakeTween.interpolate_property(camera,
		"offset", camera.offset,
		rand, $Frequency.wait_time,
		Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	
	$ShakeTween.start()


func _reset() -> void:
	$ShakeTween.interpolate_property(camera,
		"offset", camera.offset,
		Vector2.ZERO, $Frequency.wait_time,
		Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	
	$ShakeTween.start()
	
	priority = 0


func _on_Frequency_timeout() -> void:
	_new_shake()


func _on_Duration_timeout() -> void:
	_reset()
	
	$Frequency.stop()
