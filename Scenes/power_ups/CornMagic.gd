extends PowerUp

class PositionSorter:
	# Note: Return true if a is less than b
	
	# A position A is considered to the less than a position B if A.x is less
	# than B.x. If both have the same x position, then A is less than B if its
	# y coordinate is lower.
	static func sort_by_position(a: Node2D, b: Node2D):
		if is_equal_approx(a.global_position.x, b.global_position.x):
			return a.global_position.y < b.global_position.y
		else:
			return a.global_position.x < b.global_position.x

## Constants

const AREA_OFFSET: int = 1

## Exported members
export(PackedScene) var item_to_transform_to: PackedScene

# True if it should transform items one by one. False if it should transform
# all items within the search area at once.
# FIXME: With the new search area, transforming all items at once would only
# transform a few items
export(bool) var is_chained := false

# Max distance the chained effect will work on.
export(int) var max_chainings: int = 30

# Time between chaining effects.
export(float, 1) var time_between_chainings: float = 0.13

## Onready
onready var search_area: Area2D = $SearchArea

onready var tween: Tween = $Tween

# Current number of chainings.
var current_chainings: int = 0


# Inherited from PowerUp. Activates the transform effect on all the items
# found within the search area.
func activate_effect(_area: Node2D) -> void:
	if is_chained:
		_apply_chain_transform()
	else:
		_transform_all_items_in_search_area()


func _transform_all_items_in_search_area() -> void:
	var found_areas: Array = search_area.get_overlapping_areas()
	
	found_areas.sort_custom(PositionSorter, "sort_by_position")
	
	for found_area in found_areas:
		var node = found_area as Area2D
		
		if node is Coin:
			node.transform_item(item_to_transform_to)


func _apply_chain_transform() -> void:
	if current_chainings >= max_chainings:
		return
	
	var found_areas: Array = search_area.get_overlapping_areas()
	
	found_areas.sort_custom(PositionSorter, "sort_by_position")
	
	var first_item_to_transform: Area2D = null
	
	for found_area in found_areas:
		if found_area is Coin and found_area.can_transform:
			first_item_to_transform = found_area
			break
	
	if first_item_to_transform == null:
		# Nothing to transform
		return
	
	var items_to_transform := [first_item_to_transform]
	
	# Transform all items with a similar X position at once
	for found_area in found_areas:
		if is_equal_approx(first_item_to_transform.position.x, found_area.position.x):
			items_to_transform.append(found_area)
	
	# Move the search area to the origin (relative to the parent)
	# The power up will be moved with every chain transform, but its collision
	# shape will be disabled after this call, so it doesn't matter if they overlap
	search_area.position = Vector2.ZERO
	
	# TODO: Find and use extents of the largest found item
	var extents: Vector2 = first_item_to_transform.get_extents()
	
	# Use the global position, because if the search finds an item from the next level
	# segment, the latter's 'position' (relative to its parent) would actually place the search area
	# behind the player
	global_position.x = first_item_to_transform.global_position.x + extents.x + AREA_OFFSET
	global_position.y = first_item_to_transform.global_position.y
	
	for item_to_transform in items_to_transform:
		item_to_transform.transform_item(item_to_transform_to)
	
	current_chainings += 1
	
	if not tween.interpolate_callback(self, time_between_chainings, "_apply_chain_transform"):
		print("Failed to interpolate callback to chain transformations")
	
	if not tween.start():
		print("Failed to start tween to chain transformations")
