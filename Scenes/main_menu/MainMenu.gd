extends Control

onready var active_screen = $TitleScreen

var screens := []

func _ready() -> void:
	screens.push_back(active_screen)


func _on_TitleScreen_navigate(scene_path: String) -> void:
	remove_child(screens.back())
	
	var scene = load(scene_path)
	
	var instanced_scene: Node = scene.instance()
	
	add_child(instanced_scene)
	
	screens.push_back(instanced_scene)
	
	instanced_scene.connect("go_back", self, "_on_MenuScreen_go_back")


func _on_MenuScreen_go_back() -> void:
	remove_child(screens.back())
	
	screens.back().queue_free()
	
	screens.pop_back()
	
	add_child(screens.back())
