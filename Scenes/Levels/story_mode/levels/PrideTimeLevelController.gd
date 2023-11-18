extends LevelController

onready var parallax_background := $PrideTimeBackground


func add_offset(offset: float) -> void:
	.add_offset(offset)
	
	parallax_background.scroll_base_offset.x -= offset * parallax_background.scroll_base_scale.x * Utils.SCALE
