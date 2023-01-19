extends Area2D

class_name Coin

## Constants
const PICK_UP_ITEM_METHOD_NAME : String = "pick_up_item"

# Transparent color.
const TRANSPARENT_MODULATE_COLOR := Color(1, 1, 1, 0)

## Exported members

# Amoun of points that this item grants when picked up.
export(int) var score: int = 10

# If this item can transform into other items
export(bool) var can_transform := true

export(float) var fade_out_time_seconds: float = 1

## Onready
onready var tween := $Tween

onready var animated_sprite := $AnimatedSprite

## Private members

# Item to transform when transform() is called
var item_to_transform_to: PackedScene

var is_picked_up := false


func _ready() -> void:
	_disable_object()
	
	play_appear_animation()


func play_default_animation() -> void:
	animated_sprite.play("default")


func play_appear_animation() -> void:
	animated_sprite.play("appear")


# Get the extents of the collision shape
func get_extents() -> Vector2:
	var shape = ($CollisionShape2D.shape as RectangleShape2D)
	
	return shape.extents


func transform_into(scene: PackedScene) -> void:
	if can_transform:
		animated_sprite.play("transform")
		item_to_transform_to = scene


func is_item_picked_up() -> bool:
	return is_picked_up


# Free the object after the fade out is complete
func _on_Tween_tween_completed(_object, key):
	if key == ":modulate":
		queue_free()


func _on_AnimatedSprite_animation_finished():
	if animated_sprite.animation == "appear":
		play_default_animation()
	elif animated_sprite.animation == "transform":
		hide()
		Utils.disable_object($CollisionShape2D)
		
		# Add the new scene to the parent
		var scene = item_to_transform_to.instance() as Node2D
		get_parent().add_child(scene)
		
		scene.position = position
		
		queue_free()


func _on_Coin_area_entered(area: Area2D):
	if area.is_in_group("player"):
		if area.has_method(PICK_UP_ITEM_METHOD_NAME):
			area.call(PICK_UP_ITEM_METHOD_NAME, score)
			
			is_picked_up = true
			
			animated_sprite.play("pick up")
			$PickUpSound.play()
			
			# Fade out the sprite
			tween.interpolate_property(self, "modulate",
				modulate, TRANSPARENT_MODULATE_COLOR,
				fade_out_time_seconds,
				Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
			
			tween.start()


func _on_VisibilityEnabler2D_screen_entered():
	Utils.enable_object($CollisionShape2D)
	
	play_appear_animation()
	
	monitoring = true
	monitorable = true


func _on_VisibilityEnabler2D_screen_exited():
	_disable_object()


func _disable_object() -> void:
	Utils.disable_object($CollisionShape2D)
	
	$AnimatedSprite.stop()
	
	monitoring = false
	monitorable = false
