tool
extends Node2D

export var rebuild: bool = false setget rebuild_curves

export var time_interval_s: float = 0.05
export var gravity_pixels_per_second: float = 813.0
export var jump_speed_pixels_per_second: float = -268.0

export var velocity_multiplier: float = 1.0

export var duration_seconds: float = 2.0

export var jump_point_seconds: float = 0.5
export var double_jump_point_seconds: float = 0.8

export var can_fall := false


func _ready() -> void:
	if Engine.editor_hint:
		rebuild_curves()


func rebuild_curves(_rebuild = false) -> void:
	for path in $Paths.get_children():
		path.curve.clear_points()
		
		var points = duration_seconds / time_interval_s
		var jump_point = jump_point_seconds / time_interval_s
		var double_jump_point = double_jump_point_seconds / time_interval_s
		
		var last_jump_y = 0
		var last_y_before_first_jump = 0
		
		for i in points:
			var time_elapsed = i * time_interval_s
			var x = time_elapsed * Utils.DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND * velocity_multiplier
			
			var y = 0
			
			if i >= double_jump_point:
				var time_elapsed_after_jump = (i - double_jump_point) * time_interval_s
				
				y = last_jump_y + jump_speed_pixels_per_second * time_elapsed_after_jump + 0.5 * gravity_pixels_per_second * pow(time_elapsed_after_jump, 2)
			elif i >= jump_point:
				var time_elapsed_after_jump = (i - jump_point) * time_interval_s
				
				y = last_y_before_first_jump + jump_speed_pixels_per_second * time_elapsed_after_jump + 0.5 * gravity_pixels_per_second * pow(time_elapsed_after_jump, 2)
				
				last_jump_y = y
			else:
				y = 0.5 * gravity_pixels_per_second * pow(time_elapsed, 2)
				
				last_y_before_first_jump = y
			
			if not can_fall and y > 0:
				y = 0
				last_y_before_first_jump = 0
				last_jump_y = 0
		
			path.curve.add_point(Vector2(x, y))
