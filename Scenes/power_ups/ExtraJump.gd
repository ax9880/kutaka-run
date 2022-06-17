extends PowerUp


func activate(area: Area2D) -> void: 
	(area as ItemPickUpArea).pick_up_extra_jump_power_up()
