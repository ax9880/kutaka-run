extends Node2D

onready var animation_player := $UI/ColorRect/AnimationPlayer

var score = 0

var parallax_offset :=  Vector2(0, 0)

var is_pride_time_active = false

var pride_time_level_controller: LevelController = null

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
	
	$LevelController.stop()

	# https://www.gdquest.com/tutorial/godot/2d/scene-transition-rect/
	animation_player.play("fade in")
	yield(animation_player, "animation_finished")
	
	# Move the level out of the way. There is no easy way to disable collisions
	# for all the objects in the level
	$LevelController.position.y = 1000.0
	$LevelController.propagate_call("set_physics_process", [false])
	
	var scene = load("res://scenes/PrideTimeLevelController.tscn") as PackedScene
	pride_time_level_controller = scene.instance() as LevelController
	
	add_child_below_node($LevelController, pride_time_level_controller)
	
	$Player.propagate_call("set_physics_process", [true])
	
	animation_player.play("fade out")
	yield(animation_player, "animation_finished")
	
	# TODO: Change ParallaxBackground
	# Make it part of the level controller?


func end_pride_time() -> void:
	is_pride_time_active = false
	
	$Player.propagate_call("set_physics_process", [false])
	
	pride_time_level_controller.stop()

	animation_player.play("fade in")
	yield(animation_player, "animation_finished")
	
	$LevelController.position.y = 0
	
	# TODO: Advance level by a certain amount?
	$LevelController.resume()
	$LevelController.propagate_call("set_physics_process", [true])
	
	remove_child(pride_time_level_controller)
	pride_time_level_controller.queue_free()
	
	$Player.position = Vector2(75, 96) # TODO: Make this a parameter
	$Player.activate_invulnerability()
	
	$Player.propagate_call("set_physics_process", [true])
	
	animation_player.play("fade out")
	yield(animation_player, "animation_finished")
