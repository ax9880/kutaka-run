extends StaticBody2D

onready var tween: Tween = $Tween

export var max_offset: float = 2
export var sink_duration_seconds: float = 0.5
export var recover_duration_seconds: float = 0.1

var current_position_y: float = 0

var offset = 0

var is_done = true

func _ready():
	set_physics_process(false)


func _physics_process(delta):
	position.y = current_position_y + offset


func sway() -> void:
	if not tween.is_active():
		set_physics_process(true)
		
		current_position_y = position.y
		
		tween.interpolate_property(self, "offset",
				offset, max_offset,
				sink_duration_seconds,
				Tween.TRANS_ELASTIC, Tween.EASE_OUT)
			
		tween.start()
		
		is_done = false


func sway_back() -> void:
	set_physics_process(true)
	
	tween.interpolate_property(self, "offset",
			offset, 0,
			recover_duration_seconds,
			Tween.TRANS_LINEAR, Tween.EASE_OUT)
		
	tween.start()
	
	is_done = true


func _on_Tween_tween_completed(object, key):
	if not is_done:
		sway_back()
