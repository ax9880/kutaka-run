extends Node2D

# 3.5 tiles per second
export(int) var velocity: int = 112

var loaded_nodes : Array = []

func _load_next(node_name: String) -> void:
	# Load and instance the scene
	var scene = load(node_name) as PackedScene
	var node = scene.instance() as Node2D
	
	# Position the scene
	node.position.y = 148
	
	if loaded_nodes.size() > 0:
		# Position of last node + width of that node + width of all current nodes added together
		node.position.x = (loaded_nodes.back() as Node2D).position.x + 320 * loaded_nodes.size()
	else:
		node.position.x = 0
	
	# Add it as a child and append it to the list of nodes
	add_child(node)
	
	loaded_nodes.append(node)


func _ready():
	_load_next("res://Scenes/Floor.tscn")
	_load_next("res://Scenes/Floor.tscn")
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	for node in loaded_nodes:
		node.position.x += -velocity * delta
	
	var first_node = loaded_nodes.front()
	var node_width = 320 # TODO: Load width from node
	
	# If node is beyond the screen
	if (first_node.position.x + node_width) < 0:
		# Remove and delete old scene
		var old_node : Node2D = loaded_nodes.pop_front()
		
		remove_child(old_node)
		old_node.queue_free()
		
		_load_next("res://Scenes/Floor.tscn")
