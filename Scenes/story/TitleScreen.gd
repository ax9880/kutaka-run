extends Control

const LANGUAGE_EN_INDEX: int = 0
const LANGUAGE_ES_INDEX: int = 1

export(PackedScene) var next_scene: PackedScene = null


func _ready():
	Global.load_configs_into_globals()
	
	var locale = TranslationServer.get_locale()
	
	if locale == "en":
		$LanguageOptionButton.select(LANGUAGE_EN_INDEX)
	elif locale == "es":
		$LanguageOptionButton.select(LANGUAGE_ES_INDEX)


func _on_StartButton_pressed():
	var error = null
	
	var current_level: String = Global.current_level
	
	if current_level == null or current_level.empty():
		error = get_tree().change_scene_to(next_scene)
	else:
		error = get_tree().change_scene(current_level)
	
	if error != OK:
		print("Failed to load level")
		
		Global.current_level = next_scene.resource_path
		get_tree().reload_current_scene()


func _on_QuitButton_pressed():
	get_tree().quit()


func _on_LanguageOptionButton_item_selected(index: int) -> void:
	match(index):
		LANGUAGE_EN_INDEX:
			TranslationServer.set_locale("en")
		LANGUAGE_ES_INDEX:
			TranslationServer.set_locale("es")
