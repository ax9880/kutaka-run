extends Node2D

class_name Obstacle

export(int) var damage = 100

export(bool) var can_transform_into_coins := true

onready var coins = $Coins
onready var obstacle = $Obstacle

var transformed_into_coins := false


func _ready():
	if can_transform_into_coins:
		remove_child(coins)


func _on_Area2D_body_entered(body):
	if body.is_in_group("player"):
		(body as Player).on_obstacle_hit(damage)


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
