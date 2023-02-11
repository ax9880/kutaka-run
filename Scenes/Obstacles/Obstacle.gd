extends Node2D

class_name Obstacle

export(int) var damage = 40

export(bool) var can_transform_into_coins := true

onready var coins = $Coins
onready var obstacle := $Obstacle

var transformed_into_coins := false


func _ready():
	$Obstacle/CollisionArea2D.monitoring = false
	
	if can_transform_into_coins:
		remove_child(coins)


func transform_into_coins():
	if !can_transform_into_coins:
		return
	
	transformed_into_coins = true
	
	obstacle.hide()
	call_deferred("remove_child", obstacle)
	
	coins.show()
	call_deferred("add_child", coins)


func _on_Obstacle_tree_exiting():
	if can_transform_into_coins:
		if transformed_into_coins:
			# Free the objects that were removed from the tree
			obstacle.free()
		else:
			coins.free()


func _on_CollisionArea2D_area_entered(area):
	if area.is_in_group("hitbox"):
		area.on_obstacle_hit(damage)


func _on_VisibilityNotifier2D_screen_entered():
	$Obstacle/CollisionArea2D.monitoring = true
	
	for shape in $Obstacle/CollisionArea2D.get_children():
		Utils.enable_object(shape)
	
	show()


func _on_VisibilityNotifier2D_screen_exited():
	if not transformed_into_coins:
		$Obstacle/CollisionArea2D.monitoring = false
		
		for shape in $Obstacle/CollisionArea2D.get_children():
			Utils.disable_object(shape)
		
		hide()
