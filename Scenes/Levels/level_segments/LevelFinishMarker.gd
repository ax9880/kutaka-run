extends Sprite


# Emitted when the player enters detection area
signal on_player_entered_level_finish_area


func _on_DetectionArea2D_area_entered(area: Area2D):
	if area.is_in_group("player"):
		emit_signal("on_player_entered_level_finish_area")
