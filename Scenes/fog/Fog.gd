extends Sprite

export(float) var velocity_tiles_per_second: float = -1.5

onready var velocity: float = velocity_tiles_per_second * Utils.TILE_SIZE

var random: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	random.randomize()
	
	frame = random.randi_range(0, (hframes * vframes) - 1)


func _physics_process(delta: float) -> void:
	position.x += velocity * delta


func _on_VisibilityNotifier2D_screen_entered() -> void:
	show()
	
	set_physics_process(true)


func _on_VisibilityNotifier2D_screen_exited() -> void:
	hide()
	
	set_physics_process(false)
