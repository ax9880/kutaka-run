extends Node2D

class_name LevelSegment

class Cell:
	extends Reference
	
	var position: Vector2 = Vector2.ZERO
	var tile: int = -1
	var flip_x: bool = false
	var flip_y: bool = false
	var transpose: bool = false
	var autotile_coord: Vector2 = Vector2.ZERO 

## Export

export(float) var chunk_size: float = 512

export(float) var activation_distance: float = 640

export var water_path: NodePath

## Onready

onready var water: Area2D = get_node(water_path)

onready var tilemap : TileMap = $TileMap

## Var
# Objects grouped into chunks
# {key: int, value: Node2D}
var chunks: Dictionary = {}

# Tilemap chunks
# {key: int, value: Array of Cell objects}
var tile_chunks: Dictionary = {}

## Signals
signal on_player_entered_level_finish_area


func _ready():
	$EditorGuide.hide()
	
	$EditorGuide.queue_free()
	
	if $LevelFinishMarker/DetectionArea2D/CollisionShape2D.disabled:
		$LevelFinishMarker.hide()
	
	_partition_items_into_chunks()
	_partition_tilemap_into_chunks()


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
	
	for i in tile_chunks.keys():
		var cells: Array = tile_chunks[i]
		var chunk_start_x: float = i * chunk_size
		
		var distance: float = chunk_start_x - player_position_x
		
		var tile_id = tilemap.get_cellv(cells.front().position)
		
		if distance >= 0 and distance < activation_distance and tile_id == -1:
			add_cells(i)
		elif distance < 0 and distance < -activation_distance and tile_id != -1:
			remove_cells(i)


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


func _partition_tilemap_into_chunks() -> void:
	var tile_positions: Array = tilemap.get_used_cells()
	
	# Vector2
	for tile_position in tile_positions:
		var chunk_index = (tile_position.x * tilemap.cell_size.x) / chunk_size
		
		var cell: Cell = _build_cell(tile_position)
		
		var cells: Array = _get_cells(chunk_index)
		
		cells.append(cell)
		
		tilemap.set_cellv(tile_position, -1)
	
	for chunk_index in tile_chunks.keys():
		remove_cells(chunk_index)
	
	# Add the first chunk, if it exists
	if tile_chunks.has(0):
		add_cells(0)


func _build_cell(tile_position: Vector2) -> Cell:
	var cell: Cell = Cell.new()
	
	cell.position = tile_position
	cell.tile = tilemap.get_cellv(tile_position)
	cell.flip_x = tilemap.is_cell_x_flipped(int(tile_position.x), int(tile_position.y))
	cell.flip_y = tilemap.is_cell_y_flipped(int(tile_position.x), int(tile_position.y))
	cell.transpose = tilemap.is_cell_transposed(int(tile_position.x), int(tile_position.y))
	cell.autotile_coord = tilemap.get_cell_autotile_coord(int(tile_position.x), int(tile_position.y))
	
	return cell


func _get_cells(chunk_index: int) -> Array:
	var chunk = tile_chunks.get(chunk_index, null)
	
	if chunk == null:
		chunk = []
		tile_chunks[chunk_index] = chunk
		
	return chunk


func add_cells(chunk_index: int) -> void:
	var cells: Array = tile_chunks[chunk_index]
	
	for cell in cells:
		tilemap.set_cellv(cell.position, cell.tile, cell.flip_x, cell.flip_y, cell.transpose, cell.autotile_coord)


func remove_cells(chunk_index: int) -> void:
	var cells: Array = tile_chunks[chunk_index]
	
	for cell in cells:
		tilemap.set_cellv(cell.position, -1)


# Gets the width of the scene in pixels.
func get_scene_width() -> float:
	return tilemap.get_used_rect().size.x * tilemap.cell_size.x


func _on_LevelFinishMarker_on_player_entered_level_finish_area():
	emit_signal("on_player_entered_level_finish_area")

