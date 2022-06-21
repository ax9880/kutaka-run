extends Coin

export(String) var letter := "P"

export(int) var index: int = 0


func play_default_animation() -> void:
	$AnimatedSprite.play("default")
	$AnimatedSprite.stop()
	$AnimatedSprite.frame = index


func _on_Coin_area_entered(area: Area2D):
	if area.is_in_group("player"):
		if area.has_method(PICK_UP_ITEM_METHOD_NAME):
			area.call("pick_up_letter", letter, index)
			
			._on_Coin_area_entered(area)
