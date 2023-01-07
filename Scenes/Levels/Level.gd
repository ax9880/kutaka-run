extends Node2D

export(PackedScene) var pride_time_level: PackedScene = null

export(String, FILE, "*.tscn") var next_scene: String

export(String, FILE, "*.tscn") var title_screen: String

onready var animation_player := $CanvasLayer/UI/ColorRect/AnimationPlayer

var score = 0

var is_pride_time_active = false

var pride_time_level_controller: LevelController = null


func _ready() -> void:
	$CanvasLayer/UI/HpBar.max_value = $Player.max_hp
	
	$CanvasLayer/UI/DeadMenu.hide()
	
	$LevelMusic.volume_db = 0
	$LevelMusic.play()


func _process(_delta) -> void:
	$CanvasLayer/UI/ScoreLabel.text = str(score)
	$CanvasLayer/UI/HpBar.value = $Player.current_hp
	
	if Input.is_action_just_pressed("ui_home"):
		if get_tree().reload_current_scene() != OK:
			print("Failed to reload scene")


func game_over() -> void:
	$LevelController.stop()
	$Player.target_x = $Player.position.x
	
	show_menu_on_death()


func show_menu_on_death() -> void:
	$AnimationPlayer.play("fade out music")
	
	yield(get_tree().create_timer(1), "timeout")
	
	$CanvasLayer/UI/DeadMenu/DeadPanel/ScoreLabel.text = "%s: %d" % [tr("SCORE"), score]
	
	$CanvasLayer/UI/DeadMenu.show()


func _on_Player_item_picked_up(item_score: int) -> void:
	score += item_score


func _on_LowerBound_body_entered(body: Node) -> void:
	_on_body_touched_bounds(body)


func _on_LeftBound_body_entered(body: Node) -> void:
	_on_body_touched_bounds(body)


func _on_RightBound_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		$AnimationPlayer.play("fade out music")
		
		$Player.propagate_call("set_physics_process", [false])
		
		$CanvasLayer/UI/FinishMenu/FinishPanel/ScoreLabel.text = "%s: %d" % [tr("SCORE"), score]
		
		$CanvasLayer/UI/FinishMenu.show()


func _on_body_touched_bounds(body: Node) -> void:
	if is_pride_time_active:
		call_deferred("end_pride_time")
	else:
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


func _on_Player_picked_up_all_pride_time_letters():
	call_deferred("initialize_pride_time")
	
	# Placed here so that the pride time animation won't be overriden by
	# the run animation. Although there is probably a better way to do that
	$Player.propagate_call("set_physics_process", [false])


func initialize_pride_time() -> void:
	is_pride_time_active = true
	
	$LevelMusic.stop()
	$PrideTimeMusic.play()
	
	$LevelController.stop()

	# https://www.gdquest.com/tutorial/godot/2d/scene-transition-rect/
	animation_player.play("fade in")
	yield(animation_player, "animation_finished")
	
	# Move the level out of the way. There is no easy way to disable collisions
	# for all the objects in the level
	$LevelController.position.y = 1000.0
	$LevelController.propagate_call("set_physics_process", [false])
	
	$LevelController.hide()
	$LevelController.hide_background()
	
	pride_time_level_controller = pride_time_level.instance() as LevelController
	
	add_child_below_node($LevelController, pride_time_level_controller)
	
	$Player.position = $PlayerPositionWhenPrideTimeStarts.position
	$Player.propagate_call("set_physics_process", [true])
	
	animation_player.play("fade out")
	
	yield(animation_player, "animation_finished")


func end_pride_time() -> void:
	is_pride_time_active = false
	
	$PrideTimeMusic.stop()
	
	$Player.propagate_call("set_physics_process", [false])
	
	pride_time_level_controller.stop()

	animation_player.play("fade in")
	yield(animation_player, "animation_finished")
	
	$LevelController.position.y = 0
	
	# TODO: Advance level by a certain amount?
	$LevelController.show()
	$LevelController.show_background()
	
	$LevelController.resume()
	$LevelController.propagate_call("set_physics_process", [true])
	
	remove_child(pride_time_level_controller)
	pride_time_level_controller.queue_free()
	
	$Player.position = $PlayerPositionAfterPrideTime.position
	$Player.on_pride_time_ended()
	
	$Player.propagate_call("set_physics_process", [true])
	
	$CanvasLayer/UI/PrideTimeUi.restart()
	
	$LevelMusic.play()
	
	animation_player.play("fade out")
	yield(animation_player, "animation_finished")


func _on_ItemPickUpArea_letter_picked_up(index: int):
	$CanvasLayer/UI/PrideTimeUi.on_letter_picked_up(index)


func _on_BackToMainMenu_pressed():
	get_tree().change_scene(title_screen)


func _on_TryAgain_pressed():
	if get_tree().reload_current_scene() != OK:
			print("Failed to reload scene")


func _on_LevelController_on_player_finished_level():
	if $Player.is_dead():
		return
	
	$LevelController.stop(2) # stop in the given number of seconds
	
	$Player.stop_hp_timer()
	$Player.target_x = $PlayerPositionAfterLevelFinish.position.x
	$Player.max_x_velocity = Utils.TILE_SIZE * $LevelController.velocity_tiles_per_second


func _on_ContinueButton_pressed():
	if get_tree().change_scene(next_scene) != OK:
		print("Failed to load scene!")
		var _error = get_tree().change_scene("res://scenes/story/TitleScreen.tscn")
	else:
		Global.update_score(score)
		Global.update_current_level(next_scene)
		
		Global.save_configs()


func _on_Player_speed_boost_power_up_picked_up(speed_multiplier):
	if is_pride_time_active:
		pride_time_level_controller.velocity_boost_multiplier = speed_multiplier
	else:
		$LevelController.velocity_boost_multiplier = speed_multiplier


func _on_Player_speed_boost_power_up_ended():
	if is_pride_time_active:
		pride_time_level_controller.velocity_boost_multiplier = 1
	else:
		$LevelController.velocity_boost_multiplier = 1


