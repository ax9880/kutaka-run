extends Node2D

class_name Obstacle

export(int) var damage: int = 40

# False by default. If you want an obstacle to be able to transform into coins,
# mark it as such in the parent scene
export(bool) var can_transform_into_coins := false

onready var coins = $Coins
onready var obstacle := $Obstacle

var transformed_into_coins := false


func _ready() -> void:
	if can_transform_into_coins:
		remove_child(coins)
	else:
		coins.queue_free()


func transform_into_coins() -> void:
	if !can_transform_into_coins:
		return
	
	transformed_into_coins = true
	
	obstacle.hide()
	call_deferred("remove_child", obstacle)
	
	coins.show()
	call_deferred("add_child", coins)


func _on_Obstacle_tree_exiting() -> void:
	if can_transform_into_coins:
		if transformed_into_coins:
			if obstacle != null:
				# Free the objects that were removed from the tree
				obstacle.free()
				obstacle = null
		else:
			coins.free()


func _on_CollisionArea2D_area_entered(area: Area2D) -> void:
	if area.is_in_group("hitbox"):
		area.on_obstacle_hit(damage)


func _on_VisibilityNotifier2D_screen_entered() -> void:
	$Obstacle/CollisionArea2D.monitoring = true
	
	for shape in $Obstacle/CollisionArea2D.get_children():
		Utils.enable_object(shape)
	
	show()


func _on_VisibilityNotifier2D_screen_exited() -> void:
	if not transformed_into_coins:
		_disable_collision()
		
		hide()


func _disable_collision() -> void:
	$Obstacle/CollisionArea2D.monitoring = false
	
	for shape in $Obstacle/CollisionArea2D.get_children():
		Utils.disable_object(shape)
