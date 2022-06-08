extends Area2D

onready var shape : Shape2D = $CollisionShape2D.shape


func _physics_process(delta):
	var physics_2d_direct_space_state := get_world_2d().direct_space_state
	
	# https://www.reddit.com/r/godot/comments/lu0flt/how_do_i_use_intersect_shape/gp8u6fi/
	var query_parameters := Physics2DShapeQueryParameters.new()
	query_parameters.shape_rid = shape.get_rid()
	query_parameters.transform = global_transform
	
	# Detect if the area 2D is overlapping with a StaticBody2D
	var intersections: Array = physics_2d_direct_space_state.intersect_shape(query_parameters)
	
	if intersections.size() > 0:
		# Intersection
		pass
	else:
		# No intersection. It's safe to drop the player
		pass
