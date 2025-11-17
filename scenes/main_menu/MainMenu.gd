extends Control

var screens := []


func _ready() -> void:
	screens.push_back($TitleScreen)


func _on_TitleScreen_navigate(scene_path: String) -> void:
	remove_child(screens.back())
	
	var scene = load(scene_path)
	
	var instanced_scene: Node = scene.instance()
	
	add_child(instanced_scene)
	screens.push_back(instanced_scene)
	
	var _error = instanced_scene.connect("go_back", self, "_on_MenuScreen_go_back")


func _on_MenuScreen_go_back() -> void:
	var current_scene: Node = screens.pop_back()
	
	remove_child(current_scene)
	current_scene.queue_free()
	
	add_child(screens.back())
