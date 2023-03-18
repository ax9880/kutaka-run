extends MenuScreen

export(String, FILE, "*.tscn") var settings_scene: String
export(String, FILE, "*.tscn") var credits_scene: String
export(String, FILE, "*.tscn") var scores_scene: String

export(String, FILE, "*.tscn") var next_scene: String


var last_active_button: Button = null


func _ready() -> void:
	Configs.load_configs_into_globals()
	
	_set_focus()
	
	_set_volumes()
	
	if OS.get_name() == "HTML5":
		$QuitButton.hide()


func _set_focus() -> void:
	if last_active_button != null:
		last_active_button.grab_focus()
	else:
		$StartButton.grab_focus()


func _set_volumes() -> void:
	for bus_name in Configs.audio_bus_volumes:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus_name), linear2db(Configs.audio_bus_volumes[bus_name]))


# Call this only after loading level data from Configs file.
func _load_level() -> void:
	var error = null
	
	var current_level: String = Configs.get_current_level()
	
	if current_level == null or current_level.empty():
		# Load default next scene, which should be the story scene
		error = Loader.change_scene(next_scene)
	else:
		error = Loader.change_scene(current_level)
	
	# FIXME: Necessary?
	if error != OK:
		error = Loader.change_scene(next_scene)


func _on_StartButton_pressed() -> void:
	Configs.load_level_data(Configs.STORY_MODE_LEVEL_GROUP)
	
	_load_level()


func _on_ExtraStageStartButton_pressed() -> void:
	Configs.load_level_data(Configs.SANZU_RIVER_DATE_LEVEL_GROUP)
	
	_load_level()


func _on_ScoresButton_pressed() -> void:
	last_active_button = $ScoresButton
	
	navigate(scores_scene)


func _on_SettingsButton_pressed() -> void:
	last_active_button = $SettingsButton
	
	navigate(settings_scene)


func _on_CreditsButton_pressed() -> void:
	last_active_button = $CreditsButton
	
	navigate(credits_scene)


func _on_QuitButton_pressed() -> void:
	get_tree().quit()


func _on_TitleScreen_tree_entered() -> void:
	call_deferred("_set_focus")
	
	TranslationServer.set_locale(TranslationServer.get_locale())
