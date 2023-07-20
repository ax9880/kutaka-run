extends Node

## Public constants
const STORY_MODE_LEVEL_GROUP: String = "story_mode"
const SANZU_RIVER_DATE_LEVEL_GROUP: String = "sanzu_river_date"

# Private constants
const _CONFIGS_FILE_PATH: String = "./configs.cfg"

const _DEFAULT_SECTION: String = ""

const _AUDIO_BUS_VOLUMES_KEY: String = "audio_bus_volumes"
const _TOUCH_CONTROLS_KEY: String = "has_touch_controls"

const _PASSWORD: String = "#iDg*Wn813aZG0XB$1us13B8QEYrA7gkt1^lu9JXHflJLJBy"

## Exports

export(Array, String, FILE, "*.tscn") var story_mode_levels := []
export(Array, String) var story_mode_levels_names := []

export(Array, String, FILE, "*.tscn") var sanzu_river_date_levels := []
export(Array, String) var sanzu_river_date_level_names := []

# Amount of levels in each group.
# {key: String, value: int}
onready var level_counts := {
	STORY_MODE_LEVEL_GROUP: story_mode_levels.size(),
	SANZU_RIVER_DATE_LEVEL_GROUP: sanzu_river_date_levels.size()
}

# Lists of levels in each group.
# {key: String, value: NodePath}
onready var level_lists := {
	STORY_MODE_LEVEL_GROUP: story_mode_levels,
	SANZU_RIVER_DATE_LEVEL_GROUP: sanzu_river_date_levels
}

## var

var config_file := ConfigFile.new()

# Audio bus volumes.
# {key: String (audio bus name), value: float [0-1]}
var audio_bus_volumes := {}

var has_touch_controls := false

# Save data for each level group. Loaded from the configs file.
# {key: String, value: LevelData}
var levels := {}

# LevelData for the current level group. Set when load_level_data() is called
var current_level_data: LevelData = null


func load_configs_into_globals() -> void:
	var error = null
	
	if OS.is_debug_build():
		error = config_file.load(get_config_file_path())
	else:
		error = config_file.load_encrypted_pass(get_config_file_path(), _PASSWORD)
	
	if error != OK and error != ERR_FILE_NOT_FOUND:
		printerr("Unknown error loading config file: %d" % [error])
		
		return
	
	audio_bus_volumes = config_file.get_value(_DEFAULT_SECTION, _AUDIO_BUS_VOLUMES_KEY, {})
	
	has_touch_controls = config_file.get_value(_DEFAULT_SECTION, _TOUCH_CONTROLS_KEY, OS.get_name() == "HTML5")
	
	levels = config_file.get_value(_DEFAULT_SECTION, "levels", {})


func load_level_data(level_group: String) -> void:
	current_level_data = levels.get(level_group)
	
	if current_level_data == null:
		current_level_data = LevelData.new()
	
	current_level_data.level_group = level_group
	
	if current_level_data.current_level >= level_lists.get(current_level_data.level_group).size():
		current_level_data.current_level = 0
	
	update_level_data(current_level_data)


func get_current_level() -> String:
	return level_lists.get(current_level_data.level_group)[current_level_data.current_level]


func update_current_level() -> void:
	current_level_data.current_level = (current_level_data.current_level + 1) % level_counts[current_level_data.level_group]
	
	update_level_data(current_level_data)


func reset_current_level() -> void:
	current_level_data.current_level = 0
	
	update_level_data(current_level_data)


func update_score(score: int) -> void:
	current_level_data.current_score += score
	
	update_level_data(current_level_data)


func update_high_score(achieved_score: int ) -> void:
	if achieved_score > current_level_data.high_score:
		current_level_data.high_score = achieved_score
		
		update_level_data(current_level_data)


func update_low_score(achieved_score: int ) -> void:
	if current_level_data.low_score <= 0:
		current_level_data.low_score = achieved_score
	elif achieved_score < current_level_data.low_score:
		current_level_data.low_score = achieved_score
	
	update_level_data(current_level_data)


func reset_current_player_score() -> void:
	current_level_data.current_score = 0
	
	update_level_data(current_level_data)


func update_level_data(level_data: LevelData) -> void:
	levels[level_data.level_group] = level_data
	
	config_file.set_value(_DEFAULT_SECTION, "levels", levels)


func save_configs() -> void:
	if OS.is_debug_build():
		if config_file.save(get_config_file_path()) != OK:
			push_warning("Failed to save data")
	else:
		if config_file.save_encrypted_pass(get_config_file_path(), _PASSWORD) != OK:
			push_warning("Failed to save data")


func set_volume(audio_bus_name: String, volume: float) -> void:
	audio_bus_volumes[audio_bus_name] = volume
	
	config_file.set_value(_DEFAULT_SECTION, _AUDIO_BUS_VOLUMES_KEY, audio_bus_volumes)


func set_touch_controls(is_enabled: bool) -> void:
	has_touch_controls = is_enabled
	
	config_file.set_value(_DEFAULT_SECTION, _TOUCH_CONTROLS_KEY, has_touch_controls)


func get_config_file_path() -> String:
	if OS.get_name() == "HTML5":
		return "user://" + _build_config_file_path()
	else:
		return _build_config_file_path()


func _build_config_file_path() -> String:
	if OS.is_debug_build():
		return "kutaka-run-debug.sav"
	else:
		return "kutaka-run.sav"

