extends Control

const LANGUAGE_EN_INDEX: int = 0
const LANGUAGE_ES_INDEX: int = 1

export(String, FILE, "*.tscn") var next_scene: String

func _ready():
	Global.load_configs_into_globals()
	
	_update_labels()
	
	var locale = TranslationServer.get_locale()
	
	if locale == "en":
		$LanguageOptionButton.select(LANGUAGE_EN_INDEX)
	elif locale == "es":
		$LanguageOptionButton.select(LANGUAGE_ES_INDEX)
	
	$StartButton.grab_focus()


func _update_labels() -> void:
	$HiScore.text = "%s: %d" % [tr("HIGH_SCORE"), Global.high_score]


func _on_StartButton_pressed():
	var error = null
	
	var current_level: String = Global.current_level
	
	if current_level == null or current_level.empty() or current_level == get_tree().current_scene.filename:
		# Load default next scene, which should be the story scene
		error = get_tree().change_scene(next_scene)
	else:
		error = get_tree().change_scene(current_level)
	
	if error != OK:
		print("Failed to load level")
		
		Global.update_current_level(next_scene)
		error = get_tree().reload_current_scene()


func _on_QuitButton_pressed():
	get_tree().quit()


func _on_LanguageOptionButton_item_selected(index: int) -> void:
	match(index):
		LANGUAGE_EN_INDEX:
			TranslationServer.set_locale("en")
		LANGUAGE_ES_INDEX:
			TranslationServer.set_locale("es")
	
	_update_labels()
