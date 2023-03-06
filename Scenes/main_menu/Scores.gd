extends MenuScreen


const NO_SCORE: String = "--"


func _ready() -> void:
	$ReturnButton.grab_focus()
	
	_update_score($StoryModeHiScore, Configs.STORY_MODE_LEVEL_GROUP)
	_update_score($SanzuRiverDateHiScore, Configs.SANZU_RIVER_DATE_LEVEL_GROUP)
	
	_update_low_score($StoryModeLowScore, Configs.STORY_MODE_LEVEL_GROUP)
	_update_low_score($SanzuRiverDateLowScore, Configs.SANZU_RIVER_DATE_LEVEL_GROUP)


func _on_ReturnButton_pressed() -> void:
	go_back()


func _update_score(label: Label, level_group: String) -> void:
	var level_data: LevelData = Configs.levels.get(level_group, null)
	
	if level_data != null:
		_update_label(label, level_data.high_score)
	else:
		_update_label(label)


func _update_low_score(label: Label, level_group: String) -> void:
	var level_data: LevelData = Configs.levels.get(level_group, null)
	
	if level_data != null:
		_update_label(label, level_data.low_score)
	else:
		_update_label(label)


func _update_label(label: Label, score: int = LevelData.DEFAULT_SCORE) -> void:
	if score == LevelData.DEFAULT_SCORE:
		label.text = NO_SCORE
	else:
		label.text = String(score)
	
