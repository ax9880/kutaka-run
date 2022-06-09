extends Node2D

var score = 0


func _ready() -> void:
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
		(body as Player).on_exit_level_bounds()
		#$Area2D/CollisionShape2D.set_deferred("disabled", false)
