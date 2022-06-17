extends PowerUp

# How much HP this potion heals.
export(int) var hp: int = 40


func activate_effect(area: Area2D) -> void: 
	area.pick_up_potion(hp)
