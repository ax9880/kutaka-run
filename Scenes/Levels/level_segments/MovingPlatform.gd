extends StaticBody2D

export(float, -10, 10, 0.5) var velocity_tiles_per_second: float = 2


func _ready():
	self.constant_linear_velocity.y = velocity_tiles_per_second * 32


func _physics_process(delta: float) -> void:
	position.y += constant_linear_velocity.y * delta

