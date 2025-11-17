extends Control

class_name MenuScreen

signal navigate(scene_path)
signal go_back()


func navigate(scene_path: String) -> void:
	emit_signal("navigate", scene_path)


func go_back() -> void:
	emit_signal("go_back")
