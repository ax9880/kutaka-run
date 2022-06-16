extends PowerUp

# How much HP this potion heals.
export(int) var hp: int = 40


func activate_effect(area: Node2D) -> void: 
	area.pick_up_potion(hp)
