extends Node2D

export(PackedScene) var pride_time_level: PackedScene = null

export(String, FILE, "*.tscn") var title_screen: String

export(float) var camera_offset: float = 75

export(float) var time_to_resume_movement_after_pride_time_seconds: float = 0.3

export(bool) var can_show_fps: bool = false

export(float) var level_start_offset: float = 0

export(float) var reset_threshold: float = 1024

export(NodePath) var parallax_background_node_path

## Private members

var score = 0

var is_pride_time_active = false

var pride_time_level_controller: LevelController = null

var has_player_finished_level := false

var accumulated_player_offset: float = 0.0

## Onready

onready var animation_player := $CanvasLayer/UI/ColorRect/AnimationPlayer

onready var level_controller := $LevelController

onready var active_level_controller := $LevelController

onready var player := $Player

onready var score_label := $CanvasLayer/UI/ScoreLabel

onready var hp_bar := $CanvasLayer/UI/HpBar

# TODO: Resetting world position to zero might help with blurry items at
# positions > 10000 or so, or even before 
onready var camera := $TargetPosition2D/Camera2D
onready var screen_shake := $TargetPosition2D/Camera2D/ScreenShake

onready var touch_controls: Control = $CanvasLayer/UI/TouchControls

onready var target_position_2d := $TargetPosition2D

onready var parallax_background: ParallaxBackground = get_node(parallax_background_node_path)

# Timestamps of frames rendered in the last second
var times := []

# Frames per second
var fps := 0


func _ready() -> void:
	$CanvasLayer/UI/HpBar.max_value = player.max_hp
	
	$CanvasLayer/UI/DeadMenu.hide()
	$CanvasLayer/UI/FinishMenu.hide()
	
	$CanvasLayer/UI/ColorRect.hide()
	
	$LevelMusic.volume_db = 0
	$LevelMusic.play()
	
	_show_touch_controls()
	
	active_level_controller = level_controller
	pride_time_level_controller = pride_time_level.instance() as LevelController
	
	if level_start_offset > 0:
		target_position_2d.position.x += level_start_offset
		target_position_2d.control_position_x = target_position_2d.position.x
		
		player.position.x += level_start_offset
		
		update_chunks()
		
		#active_level_controller.update_segment_chunks(player.position.x - 512)


func _process(_delta: float) -> void:
	if can_show_fps:
		_show_fps(_delta)
	
	hp_bar.value = player.current_hp
	
	if Input.is_action_just_pressed("ui_home"):
		_reload_scene()


func _physics_process(_delta: float) -> void:
	update_player_target_position()
	
	if not has_player_finished_level:
		update_chunks()


func update_chunks() -> void:
	active_level_controller.update_segment_chunks(player.position.x + accumulated_player_offset)


func game_over() -> void:
	target_position_2d.stop()
	
	show_menu_on_death()


func show_menu_on_death() -> void:
	$AnimationPlayer.play("fade out music")
	
	yield(get_tree().create_timer(1), "timeout")
	
	$CanvasLayer/UI/DeadMenu/DeadPanel/ScoreLabel.text = "%s: %d" % [tr("SCORE"), score]
	
	$CanvasLayer/UI/DeadMenu/DeadPanel/TryAgain.grab_focus()
	
	$CanvasLayer/UI/DeadMenu.show()
	_show_menu_background()
	
	touch_controls.hide()


func show_finish_menu() -> void:
	$AnimationPlayer.play("fade out music")
	
	player.propagate_call("set_physics_process", [false])
	
	$CanvasLayer/UI/FinishMenu/FinishPanel/ScoreLabel.text = "%s: %d" % [tr("SCORE"), score]
	
	var current_level_data: LevelData = Configs.current_level_data
	
	# To prevent error when playing the level scene independently
	if current_level_data != null:
		$CanvasLayer/UI/FinishMenu/FinishPanel/RunningTotalScoreLabel.text = "%s: %d" % [tr("RUNNING_TOTAL_SCORE"), score + Configs.current_level_data.current_score]
	else:
		$CanvasLayer/UI/FinishMenu/FinishPanel/RunningTotalScoreLabel.hide()
	
	$CanvasLayer/UI/FinishMenu/FinishPanel/ContinueButton.grab_focus()
	
	$CanvasLayer/UI/FinishMenu.show()
	
	_show_menu_background()
	
	touch_controls.hide()


func _show_menu_background() -> void:
	$CanvasLayer/UI/ColorRect.show()


func _show_touch_controls() -> void:
	touch_controls.visible = Configs.has_touch_controls


func _on_Player_picked_up_all_pride_time_letters():
	call_deferred("initialize_pride_time")
	
	# Placed here so that the pride time animation won't be overriden by
	# the run animation. Although there is probably a better way to do that
	#player.propagate_call("set_physics_process", [false])


func initialize_pride_time() -> void:
	is_pride_time_active = true
	
	$LevelMusic.stop()
	$PrideTimeMusic.play()
	
	player.stop(0.40)
	target_position_2d.stop()

	# https://www.gdquest.com/tutorial/godot/2d/scene-transition-rect/
	animation_player.play("fade in")
	yield(animation_player, "animation_finished")
	
	# Move the level out of the way. There is no easy way to disable collisions
	# for all the objects in the level or to move the parallax background as well
	add_child_below_node(level_controller, pride_time_level_controller)
	remove_child(level_controller)
	
	active_level_controller = pride_time_level_controller
	
	target_position_2d.save_position()
	target_position_2d.position = Vector2(75, 0) # Original position
	target_position_2d.control_position_x = target_position_2d.position.x
	
	player.global_position = $TargetPosition2D/PlayerPositionWhenPrideTimeStarts.global_position
	player.reset_state()
	
	update_player_target_position()
	player.propagate_call("set_physics_process", [true])
	
	target_position_2d.resume(time_to_resume_movement_after_pride_time_seconds)
	player.resume(0.2)
	
	animation_player.play("fade out")


func end_pride_time() -> void:
	is_pride_time_active = false
	
	$PrideTimeMusic.stop()
	
	player.propagate_call("set_physics_process", [false])
	
	target_position_2d.stop()
	player.stop(0)

	animation_player.play("fade in")
	yield(animation_player, "animation_finished")
	
	# Level
	add_child_below_node(pride_time_level_controller, level_controller)
	remove_child(pride_time_level_controller)
	
	# Target position
	target_position_2d.return_to_saved_position()
	target_position_2d.resume(time_to_resume_movement_after_pride_time_seconds)
	
	# Player
	update_player_target_position()
	
	player.global_position = $TargetPosition2D/PlayerPositionAfterPrideTime.global_position
	player.on_pride_time_ended()
	player.resume(0.2)
	
	player.propagate_call("set_physics_process", [true])
	
	active_level_controller = level_controller
	
	update_chunks()
	
	# UI
	$CanvasLayer/UI/PrideTimeUi.restart()
	
	$LevelMusic.play()
	
	animation_player.play("fade out")


func update_player_target_position() -> void:
	if has_player_finished_level:
		player.target_x = $TargetPosition2D/PlayerPositionAfterLevelFinish.global_position.x
	else:
		if target_position_2d.control_position_x > reset_threshold and player.current_state == Player.STATE.JUMP:
			_reset_world_to_zero()
		
		player.target_x = target_position_2d.control_position_x


func _reset_world_to_zero() -> void:
	var offset: float = target_position_2d.control_position_x
	accumulated_player_offset += offset
	
	parallax_background.scroll_base_offset.x -= offset * parallax_background.scroll_base_scale.x
	
	active_level_controller.position.x -= offset
	
	player.position.x -= offset
	
	target_position_2d.control_position_x -= offset
	target_position_2d.position.x -= offset


func _reload_scene() -> void:
	if Loader.change_scene(filename) != OK:
		print("Failed to reload scene")


# https://github.com/Calinou/godot-sponza/blob/master/scripts/fps_counter.gd
func _show_fps(_delta: float) -> void:
	var now := OS.get_ticks_msec()

	# Remove frames older than 1 second in the `times` array
	while times.size() > 0 and times[0] <= now - 1000:
		times.pop_front()

	times.append(now)
	fps = times.size()

	# Display FPS in the label
	score_label.text = str(fps) + " FPS"

## Signals


func _on_Player_item_picked_up(item_score: int) -> void:
	score += item_score
	
	score_label.text = str(score)


func _on_LowerBound_body_entered(body: Node) -> void:
	_on_body_touched_bounds(body)


func _on_LeftBound_body_entered(body: Node) -> void:
	_on_body_touched_bounds(body)


func _on_RightBound_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		if not is_pride_time_active:
			show_finish_menu()


func _on_body_touched_bounds(body: Node) -> void:
	if is_pride_time_active:
		call_deferred("end_pride_time")
	else:
		if body.is_in_group("player"):
			body.on_exit_level_bounds()
			
			# If player is dead then the level will stop when they emit the signal,
			# and _on_Player_lost_all_energy() is called
			if not body.is_dead():
				target_position_2d.lower_speed()


func _on_Player_lost_all_energy():
	game_over()


func _on_Player_hit(is_player_dead: bool) -> void:
	target_position_2d.lower_speed(is_player_dead)
	
	screen_shake.start()


func _on_ItemPickUpArea_letter_picked_up(index: int) -> void:
	$CanvasLayer/UI/PrideTimeUi.on_letter_picked_up(index)


func _on_BackToMainMenu_pressed() -> void:
	var _result = Loader.change_scene(title_screen)


func _on_TryAgain_pressed() -> void:
	_reload_scene()


func _on_LevelController_on_player_finished_level() -> void:
	if player.is_dead():
		return
	
	target_position_2d.stop(2)
	
	player.stop_hp_timer()
	
	has_player_finished_level = true


func _on_ContinueButton_pressed() -> void:
	Configs.update_current_level()
	
	var next_scene: String = ""
	
	if Configs.current_level_data.current_level == 0:
		next_scene = title_screen
	else:
		next_scene = Configs.get_current_level()
	
	# This may behave strangely if the next scene is the title screen
	# But that would only happen if the last scene is a level
	if Loader.change_scene(next_scene) == OK:
		Configs.update_score(score)
		
		Configs.save_configs()
	else:
		printerr("Failed to load scene!")
		
		var _error = Loader.change_scene(title_screen)


func _on_FinishMenu_BackToMainMenu_pressed() -> void:
	Configs.update_current_level()
	Configs.update_score(score)
	
	Configs.save_configs()
	
	_on_BackToMainMenu_pressed()


func _on_Player_speed_boost_power_up_picked_up(speed_multiplier: float) -> void:
	target_position_2d.speed_boost_multiplier = speed_multiplier


func _on_Player_speed_boost_power_up_ended() -> void:
	target_position_2d.speed_boost_multiplier = 1.0


func _on_Player_raise_dust(dust_type, current_global_position: Vector2) -> void:
	active_level_controller.raise_dust(dust_type, current_global_position)


func _on_Level_tree_exiting() -> void:
	if is_pride_time_active:
		level_controller.free()
	else:
		pride_time_level_controller.free()


func _on_QuickRestartButton_pressed() -> void:
	_reload_scene()


func _on_TargetPosition2D_target_jumped(multiplier: float) -> void:
	update_player_target_position()
	print(player.position.x - target_position_2d.position.x)
	
	# When i adjust, difference is 6.480469
	player.position.x -= 2.33333333333333 * multiplier
	#player._control_x_position(get_physics_process_delta_time())
	#player._move_player()
