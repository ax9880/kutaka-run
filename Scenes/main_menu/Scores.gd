extends MenuScreen


# $HiScore.text = "%s: %d" % [tr("HIGH_SCORE"), Configs.high_score]


func _ready() -> void:
	$ReturnButton.grab_focus()
	
	_update_score($StoryModeHiScore, Configs.STORY_MODE_LEVEL_GROUP)
	_update_score($SanzuRiverDateHiScore, Configs.SANZU_RIVER_DATE_LEVEL_GROUP)


func _on_ReturnButton_pressed() -> void:
	go_back()


func _update_score(label: Label, level_group: String) -> void:
	var level_data: LevelData = Configs.levels.get(level_group, null)
	
	if level_data != null:
		label.text = String(level_data.high_score)
	else:
		label.text = "--"
