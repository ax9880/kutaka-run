extends Control

export(Color) var gray_color

var activated_color := Color.white


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	restart()


func on_letter_picked_up(letter_index: int):
	var letters := get_children()
	
	if letter_index > letters.size():
		return
	
	var letter: Sprite = letters[letter_index]
	
	letter.modulate = activated_color

func restart() -> void:
	for letter in get_children():
		letter.modulate = gray_color
