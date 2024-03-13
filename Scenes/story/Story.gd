extends Control

# Key of the entry in the localization .CSV file that has the story text
# separated by newlines.
export(String) var story_key := "STORY_TEXT"

export(bool) var is_ending := false

## Private members

var story_sections := []

var current_story_section: int = 0

var is_text_fully_visible := false

var ratio: float = 4

var can_skip_dialogue: bool = false

## Onready

onready var label := $Label


func _ready() -> void:
	$Timer.start($AudioStreamPlayer.stream.get_length() * 2)
	
	var story_text: String = tr(story_key)
	story_sections = story_text.split("\n", false)
	
	_reset_label()


func _process(delta: float) -> void:
	_slowly_make_text_visible(delta)


func _slowly_make_text_visible(delta: float) -> void:
	if is_text_fully_visible:
		return
	
	label.percent_visible += delta * ratio
	
	if label.percent_visible >= 1:
		is_text_fully_visible = true


func _input(event: InputEvent) -> void:
	call_deferred("_evaluate_input", event)


func _evaluate_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_select"):
		on_press_ui_select()
	elif event.is_action_pressed("ui_cancel"):
		skip_dialogue()
	elif event is InputEventScreenTouch:
		if event.pressed:
			on_press_ui_select()


func on_press_ui_select() -> void:
	if can_skip_dialogue:
		return
	
	if is_text_fully_visible:
		advance_to_next_story_section()
	else:
		label.percent_visible = 1
		is_text_fully_visible = true


func advance_to_next_story_section() -> void:
	current_story_section += 1
	
	if current_story_section >= story_sections.size():
		skip_dialogue()
	else:
		_reset_label()


func _reset_label() -> void:
	label.percent_visible = 0
	label.text = tr(story_sections[current_story_section])
	
	ratio = 50.0/label.text.length()
	
	is_text_fully_visible = false
	
	_update_count_label()


func skip_dialogue() -> void:
	if can_skip_dialogue:
		return
	
	can_skip_dialogue = true
	
	var next_scene: String = ""
	
	# If at the last level, go back to the main menu
	if is_ending:
		next_scene = "res://scenes/main_menu/MainMenu.tscn"
		
		Configs.update_high_score(Configs.current_level_data.current_score)
		Configs.update_low_score(Configs.current_level_data.current_score)
		
		Configs.reset_current_level()
	else:
		Configs.update_current_level()
		
		next_scene = Configs.get_current_level()
	
	if Loader.change_scene(next_scene) == OK:
		Configs.reset_current_player_score()
		
		Configs.save_configs()
	else:
		printerr("Failed to load scene!")
		Configs.reset_current_level()


func _update_count_label() -> void:
	$CountLabel.text = "%02d/%02d" % [current_story_section + 1, story_sections.size()]


func _on_Timer_timeout() -> void:
	$Tween.interpolate_property($AudioStreamPlayer, "volume_db",
			0, -80,
			5,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	
	$Tween.start()


func _on_Tween_tween_completed(_object: Object, _key: NodePath) -> void:
	$AudioStreamPlayer.stop()
	$AudioStreamPlayer.volume_db = 0


func _on_SkipButton_pressed() -> void:
	skip_dialogue()
