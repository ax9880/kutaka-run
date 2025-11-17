extends PowerUp

# How much HP this potion heals.
export(int) var hp: int = 40


func activate(area: Area2D) -> void: 
	(area as ItemPickUpArea).pick_up_potion(hp)
