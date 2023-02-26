extends MenuScreen


# $HiScore.text = "%s: %d" % [tr("HIGH_SCORE"), Configs.high_score]


func _ready() -> void:
	$ReturnButton.grab_focus()


func _on_ReturnButton_pressed() -> void:
	go_back()
