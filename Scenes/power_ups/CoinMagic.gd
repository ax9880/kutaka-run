extends PowerUp


func activate(_area: Area2D) -> void: 
	var children = get_children()
	
	for child in children:
		if child.has_method("transform_into_coins"):
			child.call("transform_into_coins")
			
		# TODO: Play pick up animation with effect text/name
		# Can't queue_free() nodes with children -- reparent children?
