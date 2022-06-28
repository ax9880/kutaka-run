extends AttachablePowerUp


func start_effect(item_pick_up_area: ItemPickUpArea) -> void:
	item_pick_up_area.pick_up_extra_jump_power_up()
