extends Area2D

onready var dust_pool := $DustPool

onready var tilemap := $TileMap

onready var tilemap_chunk_generator := $TilemapChunkGenerator


func _ready() -> void:
	tilemap_chunk_generator.partition_tilemap_into_chunks(tilemap)


func update_chunks(position_x: float) -> void:
	tilemap_chunk_generator.update_chunks(tilemap, position_x)


func _splash(node: Node) -> void:
	var node_global_position: Vector2 = node.global_position
	var node_local_position: Vector2 = tilemap.to_local(node.global_position)
	var cell_coordinates: Vector2 = tilemap.world_to_map(node_local_position)
	
	var water_cell_coordinates = Vector2(cell_coordinates.x, cell_coordinates.y + 1)
	
	# Only splash if the cell above is invalid (it's air) and the cell below is
	# not invalid (it's water)
	if tilemap.get_cellv(cell_coordinates) == TileMap.INVALID_CELL and \
		tilemap.get_cellv(water_cell_coordinates) != TileMap.INVALID_CELL:
		
		var water_cell_local_position: Vector2 = tilemap.map_to_world(water_cell_coordinates)
		var water_cell_global_position: Vector2 = tilemap.to_global(water_cell_local_position)
		
		dust_pool.splash(Vector2(node_global_position.x, water_cell_global_position.y))


func _on_Area2D_body_entered(body: Node) -> void:
	_splash(body)
	
	if body.is_in_group("player"):
		body.on_enter_water()


func _on_Area2D_body_exited(body: Node) -> void:
	_splash(body)
	
	if body.is_in_group("player"):
		body.on_exit_water()


func _on_Water_area_entered(area: Area2D) -> void:
	if area.is_in_group("splashing"):
		_splash(area)


func _on_Water_area_exited(area: Area2D) -> void:
	if area.is_in_group("splashing"):
		_splash(area)

