extends Coin

export(String) var letter := "P"

export(int) var index: int = 0


func play_default_animation() -> void:
	animated_sprite.play("default")
	
	animated_sprite.stop()
	animated_sprite.frame = index


func _on_VisibilityNotifier2D_screen_entered():
	._on_VisibilityNotifier2D_screen_entered()
	
	play_default_animation()
