extends MenuScreen


func _ready() -> void:
	$ReturnButton.grab_focus()


func _on_ReturnButton_pressed() -> void:
	go_back()
