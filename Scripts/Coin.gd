extends Node2D

class_name Coin

## Constants
const PICK_UP_ITEM_METHOD_NAME : String = "pick_up_item"

# Transparent color.
const TRANSPARENT_MODULATE_COLOR := Color(1, 1, 1, 0)

## Exported members

# Amoun of points that this item grants when picked up.
export(int) var score: int = 10

## Private members
onready var tween := $Tween


func _ready():
	play_appear_animation()


func play_appear_animation():
	$AnimatedSprite.play("appear")


# Free the object after the fade out is complete
func _on_Tween_tween_completed(_object, key):
	if key == ":modulate":
		queue_free()


func _on_AnimatedSprite_animation_finished():
	if $AnimatedSprite.animation == "appear":
		$AnimatedSprite.play("default")


func _on_Hitbox_area_entered(area: Area2D):
	if area.is_in_group("player"):
		if area.has_method(PICK_UP_ITEM_METHOD_NAME):
			area.call(PICK_UP_ITEM_METHOD_NAME, score)
			
			$AnimatedSprite.play("pick up")
			
			# Fade out the sprite
			tween.interpolate_property(self, "modulate",
				modulate, TRANSPARENT_MODULATE_COLOR,
				1,
				Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
			
			tween.start()
