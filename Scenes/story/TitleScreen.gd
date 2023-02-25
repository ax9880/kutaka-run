extends MenuScreen

export(String, FILE, "*.tscn") var settings_scene: String
export(String, FILE, "*.tscn") var credits_scene: String
export(String, FILE, "*.tscn") var scores_scene: String

export(String, FILE, "*.tscn") var next_scene: String


func _ready():
	Global.load_configs_into_globals()
	
	$StartButton.grab_focus()


func _update_labels() -> void:
	#$HiScore.text = "%s: %d" % [tr("HIGH_SCORE"), Global.high_score]
	pass


func _on_StartButton_pressed():
	var error = null
	
	var current_level: String = Global.current_level
	
	if current_level == null or current_level.empty() or current_level == filename:
		# Load default next scene, which should be the story scene
		error = Loader.change_scene(next_scene)
	else:
		error = Loader.change_scene(current_level)
	
	if error != OK:
		print("Failed to load level")
		
		Global.update_current_level(next_scene)
		
		error = Loader.change_scene(filename)


func _on_QuitButton_pressed():
	get_tree().quit()


func _on_SettingsButton_pressed():
	navigate(settings_scene)

func _on_ScoresButton_pressed():
	navigate(scores_scene)


func _on_CreditsButton_pressed():
	navigate(credits_scene)

