extends Node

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

## Var

# Tilemap chunks
# {key: int, value: Array of Cell objects}
var tile_chunks: Dictionary = {}


func update_chunks(tilemap: TileMap, position_x: float) -> void:
	for i in tile_chunks.keys():
		var cells: Array = tile_chunks[i]
		var chunk_start_x: float = i * chunk_size
		
		var distance: float = chunk_start_x - position_x
		
		var tile_id = tilemap.get_cellv(cells.front().position)
		
		if distance >= 0 and distance < activation_distance and tile_id == -1:
			add_cells(tilemap, i)
		elif distance < 0 and distance < -activation_distance and tile_id != -1:
			remove_cells(tilemap, i)
			print("removed cells")


func partition_tilemap_into_chunks(tilemap: TileMap) -> void:
	var tile_positions: Array = tilemap.get_used_cells()
	
	# Vector2
	for tile_position in tile_positions:
		var chunk_index = (tile_position.x * tilemap.cell_size.x) / chunk_size
		
		var cell: Cell = _build_cell(tilemap, tile_position)
		
		var cells: Array = _get_cells(chunk_index)
		
		cells.append(cell)
		
		tilemap.set_cellv(tile_position, -1)
	
	for chunk_index in tile_chunks.keys():
		remove_cells(tilemap, chunk_index)
	
	# Add the first chunk, if it exists
	if tile_chunks.has(0):
		add_cells(tilemap, 0)


func _build_cell(tilemap: TileMap, tile_position: Vector2) -> Cell:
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


func add_cells(tilemap: TileMap, chunk_index: int) -> void:
	var cells: Array = tile_chunks[chunk_index]
	
	for cell in cells:
		tilemap.set_cellv(cell.position, cell.tile, cell.flip_x, cell.flip_y, cell.transpose, cell.autotile_coord)


func remove_cells(tilemap: TileMap, chunk_index: int) -> void:
	var cells: Array = tile_chunks[chunk_index]
	
	for cell in cells:
		tilemap.set_cellv(cell.position, -1)
