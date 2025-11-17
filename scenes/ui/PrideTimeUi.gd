extends Control

export(Color) var gray_color: Color

var activated_color := Color.white


func _ready() -> void:
	restart()


func on_letter_picked_up(letter_index: int) -> void:
	var letters := get_children()
	
	if letter_index > letters.size():
		return
	
	var letter: Sprite = letters[letter_index]
	
	letter.modulate = activated_color


func restart() -> void:
	for letter in get_children():
		letter.modulate = gray_color
