extends Sprite


export(float) var velocity_tiles_per_second: float = -1.5

onready var velocity: float = velocity_tiles_per_second * Utils.TILE_SIZE


func _physics_process(delta: float) -> void:
	position.x += velocity * delta


func _on_VisibilityNotifier2D_screen_entered():
	show()
	
	set_physics_process(true)


func _on_VisibilityNotifier2D_screen_exited():
	hide()
	
	set_physics_process(false)
