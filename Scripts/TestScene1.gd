extends Node2D

var score = 0


func _ready() -> void:
	#print($Floor/TileMap.get_used_rect().size.x * $Floor/TileMap.cell_size.x)
	pass


func _process(_delta) -> void:
	$UI/ScoreLabel.text = "Score: %d" % [score]


func _on_Player_item_picked_up(item_score: int) -> void:
	score += item_score


func _on_LowerBound_body_entered(body: Node) -> void:
	_on_body_touched_bounds(body)


func _on_LeftBound_body_entered(body: Node) -> void:
	_on_body_touched_bounds(body)


func _on_body_touched_bounds(body: Node) -> void:
	if body.is_in_group("player"):
		print("Game over!")
		$Player.position = Vector2(40, 96)
