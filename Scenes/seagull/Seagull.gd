extends AnimatedSprite

class_name Seagull

export(float) var target_x: float = 180
export(float) var target_y: float = -320

export(float) var flip_h_chance: float = 0.7

var random: RandomNumberGenerator = RandomNumberGenerator.new()

var animations = ["default", "move head", "move head all the way", "move legs"]

onready var tween: Tween = $Tween

# TODO: Lower volume of sounds when the seagull exits the screen
onready var idle_sound: AudioStreamPlayer = $IdleSound
onready var flying_sound: AudioStreamPlayer = $FlyingSound


func _ready() -> void:
	random.randomize()
	
	_pick_random_idle_animation()
	
	if random.randf() < flip_h_chance:
		flip_h = true


func _fly_away() -> void:
	# Apparently this method can be triggered more than once
	if is_connected("animation_finished", self, "_on_Seagull_animation_finished"):
		disconnect("animation_finished", self, "_on_Seagull_animation_finished")
	
	play("fly")
	flying_sound.play()
	
	Utils.disable_object($Area2D/CollisionShape2D)
	
	var position_offset: float = random.randf_range(target_x - 40, target_x + 40)
	
	if not flip_h:
		position_offset = -position_offset
		
	var flight_time_seconds: float = random.randf_range(2.5, 4.5)
	
	if not tween.is_active():
		var _error = tween.interpolate_property(self, "position",
						position, Vector2(position.x + position_offset, target_y),
						flight_time_seconds,
						Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
		_error = tween.start()


func _pick_random_idle_animation() -> void:
	play(animations[random.randi_range(0, animations.size() - 1)])


func _on_Area2D_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_fly_away()


func _on_VisibilityNotifier2D_screen_entered() -> void:
	show()
	
	Utils.enable_object($Area2D/CollisionShape2D)
	$Area2D.monitoring = true
	
	if animation != "fly":
		idle_sound.play()


func _on_VisibilityNotifier2D_screen_exited() -> void:
	hide()
	stop()
	
	Utils.disable_object($Area2D/CollisionShape2D)
	$Area2D.monitoring = false


func _on_Seagull_animation_finished() -> void:
	_pick_random_idle_animation()
