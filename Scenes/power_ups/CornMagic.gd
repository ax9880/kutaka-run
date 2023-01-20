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

# Time between chaining effects.
export(float, 1) var time_between_chainings: float = 0.13

## Onready
onready var search_area: Area2D = $SearchArea

onready var tween: Tween = $Tween

onready var timer: Timer = $Timer

var timeout: bool = false


# Inherited from PowerUp. Activates the transform effect on all the items
# found within the search area.
func activate(_area: Area2D) -> void:
	if is_chained:
		_apply_chain_transform()
		
		timer.start()
	else:
		_transform_all_items_in_search_area()


func _transform_all_items_in_search_area() -> void:
	var found_areas: Array = search_area.get_overlapping_areas()
	
	found_areas.sort_custom(PositionSorter, "sort_by_position")
	
	for found_area in found_areas:
		var node = found_area as Area2D
		
		if node is Coin:
			node.transform_into(item_to_transform_to)


func _apply_chain_transform() -> void:
	if timeout:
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
	
	# TODO: Find and use extents of the largest found item
	var extents: Vector2 = first_item_to_transform.get_extents()
	
	# Move the search area to the next search start position
	#
	# Don't move the power up. While the power up is hidden, the pick up animation is not,
	# so you should leave the power up where it is or the pick up animation will
	# move along with the power up as it searches for items to transform
	# 
	# Use the global position, because if the search finds an item from the next level
	# segment, the latter's 'position' (relative to its parent) would actually place the search area
	# behind the player
	search_area.global_position.x = first_item_to_transform.global_position.x + extents.x + AREA_OFFSET
	search_area.global_position.y = first_item_to_transform.global_position.y
	
	for item_to_transform in items_to_transform:
		item_to_transform.transform_into(item_to_transform_to)
	
	if not tween.interpolate_callback(self, time_between_chainings, "_apply_chain_transform"):
		print("Failed to interpolate callback to chain transformations")
	
	if not tween.start():
		print("Failed to start tween to chain transformations")


func on_screen_enter():
	.on_screen_enter()
	
	Utils.enable_object($SearchArea/SearchShape)


func _on_Timer_timeout():
	timeout = true
	
	Utils.disable_object($SearchArea/SearchShape)
