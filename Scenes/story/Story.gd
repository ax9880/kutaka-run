extends Control

export(Array, String) var story_sections = []

export(PackedScene) var next_scene: PackedScene

var current_story_section: int = 0

var is_text_fully_visible = false

var ratio: float = 4


func _ready():
	_reset_label()


func _process(delta):
	_slowly_make_text_visible(delta)


func _slowly_make_text_visible(delta: float) -> void:
	if is_text_fully_visible:
		return
	
	$Label.percent_visible += delta * ratio
	
	if $Label.percent_visible >= 1:
		is_text_fully_visible = true


func _input(event: InputEvent):
	if event.is_action_pressed("ui_select"):
		if is_text_fully_visible:
			advance_to_next_story_section()
		else:
			$Label.percent_visible = 1
			is_text_fully_visible = true
	elif event.is_action_pressed("ui_cancel"):
		skip_dialogue()


func advance_to_next_story_section() -> void:
	current_story_section += 1
	
	if current_story_section >= story_sections.size():
		skip_dialogue()
	else:
		_reset_label()


func _reset_label() -> void:
	$Label.percent_visible = 0
	$Label.text = tr(story_sections[current_story_section])
	
	ratio = 50.0/$Label.text.length()
	print(ratio) 
	
	is_text_fully_visible = false


func skip_dialogue() -> void:
	if get_tree().change_scene_to(next_scene) != OK:
		print("Failed to load scene!")
		# TODO: reset current level
	else:
		Global.update_current_level(next_scene.resource_path)
		Global.save_configs()
