extends MenuScreen


const LANGUAGE_EN_INDEX: int = 0
const LANGUAGE_ES_INDEX: int = 1


func _ready() -> void:
	$MusicVolumeSlider.grab_focus()
	
	var locale = TranslationServer.get_locale()
	
	if locale == "en":
		$LanguageOptionButton.select(LANGUAGE_EN_INDEX)
	elif locale == "es":
		$LanguageOptionButton.select(LANGUAGE_ES_INDEX)



func _on_ReturnButton_pressed() -> void:
	go_back()



func _on_LanguageOptionButton_item_selected(index: int) -> void:
	match(index):
		LANGUAGE_EN_INDEX:
			TranslationServer.set_locale("en")
		LANGUAGE_ES_INDEX:
			TranslationServer.set_locale("es")
