extends StaticBody2D

class_name Boat

# Offset can be max 2 pixels before it affects the player's movement
export var max_offset: float = 2
export var sink_duration_seconds: float = 0.1
export var recover_duration_seconds: float = 0.2

var current_position_y: float = 0

var offset: float = 0

var is_done := true

var is_active := false

onready var tween: Tween = $Tween
onready var creak_sound: AudioStreamPlayer = $CreakSound


func _physics_process(_delta: float) -> void:
	if is_active:
		position.y = current_position_y + offset


func sway() -> void:
	if not tween.is_active():
		is_active = true
		
		current_position_y = position.y
		
		var _error = tween.interpolate_property(self, "offset",
				offset, max_offset,
				sink_duration_seconds,
				Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
			
		_error = tween.start()
		
		is_done = false
		
		creak_sound.play()


func sway_back() -> void:
	set_physics_process(true)
	
	var _error = tween.interpolate_property(self, "offset",
			offset, 0,
			recover_duration_seconds,
			Tween.TRANS_LINEAR, Tween.EASE_OUT)
		
	_error = tween.start()
	
	is_done = true


func _on_Tween_tween_completed(_object: Object, _key: NodePath) -> void:
	if not is_done:
		sway_back()
	else:
		is_active = false


func _on_VisibilityNotifier2D_screen_entered() -> void:
	Utils.enable_object($CollisionShape2D)
	
	show()
	
	set_physics_process(true)


func _on_VisibilityNotifier2D_screen_exited() -> void:
	Utils.disable_object($CollisionShape2D)
	
	hide()
	
	set_physics_process(false)
