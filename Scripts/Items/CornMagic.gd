extends PowerUp

class PositionSorter:
	# Return true if a is less than b
	
	# A position A is considered to the less than a position B if A.x is less
	# than B.x. If both have the same x position, then A is less than B if its
	# y coordinate is lower.
	static func sort_by_position(a: Node2D, b: Node2D):
		if is_equal_approx(a.global_position.x, b.global_position.x):
			return a.global_position.y < b.global_position.y
		else:
			return a.global_position.x < b.global_position.x


## Exported members
export(PackedScene) var item_to_transform_to: PackedScene

## Onready
onready var search_shape = $SearchArea/SearchShape


func activate_effect(_area: Node2D) -> void:
	var areas = $SearchArea.get_overlapping_areas()
	
	areas.sort_custom(PositionSorter, "sort_by_position")
	
	for a in areas:
		var node = a as Area2D
		
		if node.has_method("transform"):
			node.transform(item_to_transform_to)
