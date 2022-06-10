extends Node2D

var score = 0


func _ready() -> void:
	pass


func _process(_delta) -> void:
	$UI/ScoreLabel.text = "Score: %d" % [score]
	
	if Input.is_action_just_pressed("ui_home"):
		get_tree().reload_current_scene()


func game_over() -> void:
	$LevelController.stop()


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
		$LevelController.lower_speed()


func _on_Player_lost_all_energy():
	game_over()


func _on_Player_hit():
	$LevelController.lower_speed()
