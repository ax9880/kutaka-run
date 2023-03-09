extends Node2D

class_name LevelSegment

## Export

export(float) var chunk_size: float = 512

export(float) var activation_distance: float = 640

export var water_path: NodePath


## Onready

onready var water: Area2D = get_node_or_null(water_path)

onready var tilemap: TileMap = $TileMap

onready var tilemap_chunk_generator = $TilemapChunkGenerator


## Var
# Objects grouped into chunks
# {key: int, value: Node2D}
var chunks: Dictionary = {}

## Signals
signal on_player_entered_level_finish_area


func _ready():
	if Events.connect("scene_changed", self, "_on_Events_scene_changed") != OK:
		printerr("Failed to connect scene_changed signal")
	
	$EditorGuide.hide()
	$EditorGuide.queue_free()
	
	if $LevelFinishMarker/DetectionArea2D/CollisionShape2D.disabled:
		$LevelFinishMarker.hide()
	
	_partition_items_into_chunks()
	
	tilemap_chunk_generator.partition_tilemap_into_chunks(tilemap)


func update_chunks(player_position_x: float) -> void:
	for i in chunks.keys():
		var chunk: Node2D = chunks[i]
		var chunk_start_x: float = i * chunk_size
		
		var distance: float = chunk_start_x - player_position_x
		
		if distance >= 0 and distance < activation_distance and chunk.get_parent() == null and not chunk.is_inside_tree():
			add_child(chunk)
		elif distance < 0 and distance < -activation_distance and chunk.is_inside_tree():
			remove_child(chunk)
	
	if water != null:
		water.update_chunks(player_position_x)
	
	tilemap_chunk_generator.update_chunks(tilemap, player_position_x)


func _partition_items_into_chunks() -> void:
	for child in get_children():
		if _can_partition(child):
			var chunk_index: int = int(child.position.x / chunk_size)
			var chunk: Node2D = _get_chunk(chunks, chunk_index)
			
			remove_child(child)
			chunk.add_child(child)
	
	var first_chunk: Node2D = chunks.get(0, null)
	
	if first_chunk != null:
		add_child(first_chunk)


func _can_partition(node: Node2D) -> bool:
	if node is Coin:
		# Don't partition an item that is animated or it will go out of sync
		# with other items
		return not node.animated_sprite.frames.get_animation_loop("default")
	
	if node is Obstacle and not (node is ActivatedObstacle):
		return true
	
	# Seagull, Boat
	# FIXME: Not reliable. Add class_name to those objects, or add them to a chunk
	if node is AnimatedSprite or node is StaticBody2D:
		return true
	
	return false


func _get_chunk(chunks_dict: Dictionary, chunk_index: int) -> Node2D:
	var chunk = chunks_dict.get(chunk_index, null)
	
	if chunk == null:
		var new_chunk = Node2D.new()
		
		chunks_dict[chunk_index] = new_chunk
		
		chunk = new_chunk
	
	return chunk


# Gets the width of the scene in pixels.
func get_scene_width() -> float:
	return tilemap.get_used_rect().size.x * tilemap.cell_size.x


func _on_LevelFinishMarker_on_player_entered_level_finish_area():
	emit_signal("on_player_entered_level_finish_area")


func _on_Events_scene_changed() -> void:
	for chunk in chunks.values():
		if not chunk.is_inside_tree():
			chunk.queue_free()
