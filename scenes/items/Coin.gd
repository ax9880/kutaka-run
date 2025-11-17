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

# True if this object should be freed after being picked up
# or after transforming into another object
export(bool) var can_free := false

## Onready
onready var tween := $Tween

onready var animated_sprite: AnimatedSprite = $AnimatedSprite

onready var shape := $CollisionShape2D

onready var pick_up_sound: AudioStreamPlayer = $PickUpSound

## Private members

# Item to transform when transform() is called
var item_to_transform_to: PackedScene

var is_picked_up := false

# This flag is used so that the shape is not freed when the item is removed
# from the tree during level chunking
var is_shape_removed := false


func _ready() -> void:
	_disable_object()
	
	play_default_animation()
	
	animated_sprite.frame = 0


func play_default_animation() -> void:
	animated_sprite.play("default")


func play_appear_animation() -> void:
	_connect_animation_finished_signal()
	
	animated_sprite.play("appear")


func pick_up() -> void:
	is_picked_up = true
	
	animated_sprite.play("pick up")
	pick_up_sound.play()
	
	# Fade out the sprite
	tween.interpolate_property(self, "modulate",
		modulate, TRANSPARENT_MODULATE_COLOR,
		fade_out_time_seconds,
		Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	
	tween.start()


# Get the extents of the collision shape
func get_extents() -> Vector2:
	var rectangle_shape = (shape.shape as RectangleShape2D)
	
	return rectangle_shape.extents


func transform_into(scene: PackedScene) -> void:
	if can_transform:
		can_transform = false
		
		animated_sprite.play("transform")
		item_to_transform_to = scene
		
		_connect_animation_finished_signal()


func remove_shape() -> void:
	call_deferred("remove_child", shape)
	
	is_shape_removed = true


func _connect_animation_finished_signal() -> void:
	if not animated_sprite.is_connected("animation_finished", self, "_on_AnimatedSprite_animation_finished"):
		var _error = animated_sprite.connect("animation_finished", self, "_on_AnimatedSprite_animation_finished")


# Free the object after the fade out is complete
func _on_Tween_tween_completed(_object, key):
	if key == ":modulate":
		_disable_object()
		
		_free()


func _on_AnimatedSprite_animation_finished():
	if animated_sprite.animation == "appear":
		play_default_animation()
	elif animated_sprite.animation == "transform":
		_disable_object()
		
		# Add the new scene to the parent
		var scene = item_to_transform_to.instance() as Node2D
		get_parent().add_child(scene)
		
		scene.position = position
		scene.play_appear_animation()
		
		animated_sprite.stop()
		
		_free()
	
	animated_sprite.disconnect("animation_finished", self, "_on_AnimatedSprite_animation_finished")


func _disable_object() -> void:
	hide()
	
	Utils.disable_object(shape)
	
	monitorable = false
	
	if tween.is_active():
		tween.stop(self)


func _free() -> void:
	if can_free:
		queue_free()


func _on_VisibilityNotifier2D_screen_entered() -> void:
	Utils.enable_object(shape)
	
	monitorable = true
	
	show()
	
	animated_sprite.play()


func _on_VisibilityNotifier2D_screen_exited() -> void:
	_disable_object()


func disable_shape() -> void:
	Utils.disable_object(shape)
	
	set_deferred("monitorable", false)


func _on_Coin_tree_exiting() -> void:
	if is_shape_removed and is_instance_valid(shape):
		shape.free()
