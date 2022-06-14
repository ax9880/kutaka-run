extends PowerUp


func activate_effect(_body: Node2D) -> void: 
	var children = get_children()
	
	for child in children:
		var node = child as Node2D
		
		if node.has_method("transform_into_coins"):
			node.call("transform_into_coins")
			
		# TODO: Play pick up animation with effect text/name
		# Can't queue_free() nodes with children -- reparent children
		# Or add a variable in the parent to know if the effect has been activated,
		# and only activate effects once (although in theory it shouldn't happen)
		$Sprite.hide()
