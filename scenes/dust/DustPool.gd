extends Node2D

export(int) var instance_amount: int = 10

export(PackedScene) var dust: PackedScene

onready var slide_landing_dust_left_offset: Vector2 = $SlideLandingDustLeftPosition2D.position
onready var slide_landing_dust_right_offset: Vector2 = $SlideLandingDustRightPosition2D.position
onready var landing_dust_left_offset: Vector2 = $LandingDustLeftPosition2D2.position
onready var landing_dust_right_offset: Vector2 = $LandingDustRightPosition2D2.position
onready var splash_offset: Vector2 = $SplashPosition2D.position
onready var bubbles_offset: Vector2 = $BubblesPosition2D.position

var dust_instances := []

var current_index = 0


func _ready() -> void:
	splash_offset *= Utils.SCALE
	bubbles_offset *= Utils.SCALE
	
	for i in instance_amount:
		var dust_instance: Dust = dust.instance()
		
		add_child(dust_instance)
		
		dust_instance.hide()
		
		dust_instances.append(dust_instance)


func splash(current_global_position: Vector2) -> void:
	raise_dust(Dust.DUST.SPLASH, current_global_position)


func raise_dust(dust_type, current_global_position: Vector2) -> void:
	match dust_type:
		Dust.DUST.LANDING:
			raise_dust_with_offset(dust_type, current_global_position, landing_dust_left_offset, Dust.DIRECTION.LEFT)
			raise_dust_with_offset(dust_type, current_global_position, landing_dust_right_offset, Dust.DIRECTION.RIGHT)
		Dust.DUST.SLIDE_LANDING:
			raise_dust_with_offset(dust_type, current_global_position, slide_landing_dust_left_offset, Dust.DIRECTION.LEFT)
			raise_dust_with_offset(dust_type, current_global_position, slide_landing_dust_right_offset, Dust.DIRECTION.RIGHT)
		Dust.DUST.SPLASH:
			raise_dust_with_offset(dust_type, current_global_position, splash_offset)
			raise_dust_with_offset(Dust.DUST.BUBBLES, current_global_position, bubbles_offset)
		_:
			raise_dust_with_offset(dust_type, current_global_position, Vector2.ZERO)


func raise_dust_with_offset(dust_type, current_global_position: Vector2, offset: Vector2, direction = Dust.DIRECTION.LEFT) -> void:
	var dust_instance: Dust = dust_instances[current_index]
	
	dust_instance.show()
	
	dust_instance.initialize(dust_type, current_global_position + offset, direction)
	
	current_index = posmod(current_index + 1, dust_instances.size())
