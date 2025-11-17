extends MenuScreen


func _ready() -> void:
	$ReturnButton.grab_focus()
	
	$TouchControlsCheckButton.set_pressed_no_signal(Configs.has_touch_controls)


func _update_volume(bus_name: String, volume: float) -> void:
	Configs.set_volume(bus_name, volume)


func _on_MusicVolumeSlider_on_changed(bus_name: String, volume: float) -> void:
	_update_volume(bus_name, volume)


func _on_SoundEffectsVolumeSlider2_on_changed(bus_name: String, volume: float) -> void:
	_update_volume(bus_name, volume)


func _on_TouchControlsCheckButton_pressed() -> void:
	Configs.set_touch_controls($TouchControlsCheckButton.pressed)


func _on_ReturnButton_pressed() -> void:
	Configs.save_configs()
	
	go_back()
