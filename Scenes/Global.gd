extends Node

const _CONFIGS_FILE_PATH: String = "./configs.cfg"

var current_level: String = ""

var current_player_score: int = 0

var high_score: int= 0

var config_file := ConfigFile.new()


func load_configs_into_globals() -> void:
	var error = config_file.load(get_configs_file_path())

	if error != OK:
		return
	
	for section in config_file.get_sections():
		current_level = config_file.get_value(section, "current_level", "")
		
		current_player_score = config_file.get_value(section, "current_player_score", 0)
		high_score = config_file.get_value(section, "high_score", 0)


func update_current_level(level_path: String) -> void:
	current_level = level_path
	config_file.set_value("", "current_level", current_level)


func update_score(score: int) -> void:
	current_player_score += score
	config_file.set_value("", "current_player_score", current_player_score)


func update_high_score(achieved_score: int ) -> void:
	if achieved_score > high_score:
		high_score = achieved_score
		config_file.set_value("", "high_score", high_score)


func reset_current_player_score() -> void:
	config_file.set_value("", "current_player_score", 0)


func save_configs() -> void:
	if config_file.save(get_configs_file_path()) != OK:
		push_warning("Could not save configs file")


func get_configs_file_path() -> String:
	if OS.get_name() == "HTML5":
		return "user://configs.cfg"
	else:
		return _CONFIGS_FILE_PATH
