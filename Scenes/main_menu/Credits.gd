extends MenuScreen


func _ready():
	$ReturnButton.grab_focus()


func _on_ReturnButton_pressed():
	go_back()
