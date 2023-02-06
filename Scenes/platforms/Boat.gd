extends KinematicBody2D

onready var tween: Tween = $Tween

# Offset can be max 2 pixels before it affects the player's movement
export var max_offset: float = 2
export var sink_duration_seconds: float = 0.1
export var recover_duration_seconds: float = 0.2

var current_position_y: float = 0

var offset = 0

var is_done = true

func _ready():
	set_physics_process(false)


func _physics_process(_delta: float):
	position.y = current_position_y + offset


func sway() -> void:
	if not tween.is_active():
		set_physics_process(true)
		
		current_position_y = position.y
		
		var _error = tween.interpolate_property(self, "offset",
				offset, max_offset,
				sink_duration_seconds,
				Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
			
		_error = tween.start()
		
		is_done = false


func sway_back() -> void:
	set_physics_process(true)
	
	var _error = tween.interpolate_property(self, "offset",
			offset, 0,
			recover_duration_seconds,
			Tween.TRANS_LINEAR, Tween.EASE_OUT)
		
	_error = tween.start()
	
	is_done = true


func _on_Tween_tween_completed(_object: Object, _key: String):
	if not is_done:
		sway_back()
