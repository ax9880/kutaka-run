extends VisibilityNotifier2D

class_name EnhancedVisibilityNotifier2D


var current_frame: int = 0


func _process(_delta: float) -> void:
	if current_frame >= 1:
		if not is_on_screen():
			emit_signal("screen_exited")
		
		set_process(false)
	
	current_frame += 1
