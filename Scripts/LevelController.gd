extends Node2D

# 3.5 tiles per second
export(int) var velocity: int = 112

# Amount of scenes to load when the level is instantiated
export(int) var scenes_to_load: int = 5

# Level segments
export(Array, String) var segments = []

# Currently loaded nodes or scenes
var loaded_nodes : Array = []

# Index of the last node to be loaded from the segments array
var current_index: int = 0

func _load_next(node_name: String) -> void:
	# Load and instance the scene
	var scene = load(node_name) as PackedScene
	var node = scene.instance() as Node2D
	
	# Position the scene
	node.position.y = 148
	
	if loaded_nodes.size() > 0:
		# Position of last node + width of that node
		node.position.x = (loaded_nodes.back() as Node2D).position.x + 320
	else:
		node.position.x = 0
	
	# Add it as a child and append it to the list of nodes
	add_child(node)
	
	loaded_nodes.append(node)


func _ready() -> void:
	var scenes_to_load = segments.size()
	
	for i in range(scenes_to_load):
		current_index = i % segments.size()
		_load_next(_get_segment_path(current_index))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for node in loaded_nodes:
		node.position.x += -velocity * delta
	
	var first_node = loaded_nodes.front() as Node2D
	var node_width = 320 # TODO: Load width from node
	
	# If node is beyond the screen
	if (first_node.position.x + node_width) < 0:
		# Remove and delete old scene
		var old_node = loaded_nodes.pop_front() as Node2D
		
		remove_child(old_node)
		old_node.queue_free()
		
		# Load the next scene
		current_index = (current_index + 1) % segments.size()
		_load_next(_get_segment_path(current_index))


# Gets the path to the scene file given by the segment name
func _get_segment_path(index: int) -> String:
	return "res://Scenes/" + segments[current_index] + ".tscn"
