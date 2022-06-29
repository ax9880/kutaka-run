extends Control

const LANGUAGE_EN_INDEX: int = 0
const LANGUAGE_ES_INDEX: int = 1

export(PackedScene) var next_scene: PackedScene = null


func _ready():
	var locale = TranslationServer.get_locale()
	
	if locale == "en":
		$LanguageOptionButton.select(LANGUAGE_EN_INDEX)
	elif locale == "es":
		$LanguageOptionButton.select(LANGUAGE_ES_INDEX)


func _on_StartButton_pressed():
	var error = get_tree().change_scene_to(next_scene)
	
	if error != OK:
		print("Failed to load level")


func _on_QuitButton_pressed():
	get_tree().quit()


func _on_LanguageOptionButton_item_selected(index: int) -> void:
	match(index):
		LANGUAGE_EN_INDEX:
			TranslationServer.set_locale("en")
		LANGUAGE_ES_INDEX:
			TranslationServer.set_locale("es")
