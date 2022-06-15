extends PowerUp

onready var search_shape = $SearchArea/SearchShape

#export(PackedScene) var test_path: PackedScene

class MyCustomSorter:
	static func sort_by_position(a: Node2D, b: Node2D):
		return a.position < b.position


func activate_effect(_area: Node2D) -> void:
	var areas = $SearchArea.get_overlapping_areas()
	
	print("\n")
	print("Areas:")
	
	areas.sort_custom(MyCustomSorter, "sort_by_position")
	for a in areas:
		print("Position: " + str(a.get_parent().position))
		
