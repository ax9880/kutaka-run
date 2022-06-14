extends Node2D

export(int) var damage = 100

onready var coins = $Coins
onready var obstacle = $Object

func _ready():
	remove_child(coins)


func _on_Area2D_body_entered(body):
	if body.is_in_group("player"):
		(body as Player).on_obstacle_hit(damage)


func transform_into_coins():
	# TODO: Play pick up animation
	obstacle.hide()
	call_deferred("remove_child", obstacle)
	
	coins.show()
	call_deferred("add_child", coins)
