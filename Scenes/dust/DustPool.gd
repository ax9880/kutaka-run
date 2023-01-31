extends Node2D

export(int) var instance_amount: int = 10

export(PackedScene) var dust: PackedScene

var dust_instances := []

var current_index = 0


func _ready():
	for i in instance_amount:
		var dust_instance: Dust = dust.instance()
		
		add_child(dust_instance)
		
		dust_instance.hide()
		
		dust_instances.append(dust_instance)


func raise_dust(dust_type, current_global_position: Vector2) -> void:
	var dust_instance: Dust = dust_instances[current_index]
	#var dust_instance: Dust = dust.instance()
	#add_child(dust_instance)
	
	dust_instance.show()
	dust_instance.initialize(dust_type, current_global_position)
	
	current_index = posmod(current_index + 1, dust_instances.size())

