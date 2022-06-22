extends Node2D

var score = 0

var parallax_offset :=  Vector2(0, 0)


func _ready() -> void:
	pass


func _process(delta) -> void:
	$UI/ScoreLabel.text = "%s: %d" % [tr("SCORE"), score]
	$UI/HpLabel.text = "%s: %d" % [tr("HP"), $Player.current_hp]
	
	if Input.is_action_just_pressed("ui_home"):
		get_tree().reload_current_scene()
	
	parallax_offset.x += -32 * delta
	
	# TODO: Limit parallax offset
	$ParallaxBackground.scroll_offset = parallax_offset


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
		var player = body as Player
		player.on_exit_level_bounds()
		
		# If player is dead then the level will stop when they emit the signal,
		# and _on_Player_lost_all_energy() is called
		if not player.is_dead():
			$LevelController.lower_speed(false)


func _on_Player_lost_all_energy():
	game_over()


func _on_Player_hit(is_player_dead: bool) -> void:
	$LevelController.lower_speed(is_player_dead)
