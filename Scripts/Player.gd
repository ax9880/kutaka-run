extends KinematicBody2D

class_name Player

# https://github.com/ChrisTutorials/ChrisTutorials-2D-Godot-Platformer/blob/main/Characters/Player.gd
# https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html
# https://godotengine.org/qa/25897/2d-platformer-how-to-control-jump-height-mario-like-jumps

## Constants
# Up direction so that the move_and_slide() method can set is_on_floor()
const UP_DIRECTION : Vector2 = Vector2(0, -1)

# Player movement states
enum STATE {
	IDLE = 0, # Idle
	JUMP = 1, # Jumping
	DOUBLE_JUMP = 2, # Double jump
	SLIDE = 3 # Sliding
	RECOVERY = 4, # Recovery after falling
}

## Exported parameters
# Jump speed
# See https://www.youtube.com/watch?v=hG9SzQxaCm8 for how to define jump speed and gravity,
# given a desired jump height and jump time
# vo = 2 * h / t_h
export(float) var jump_speed: float = -268

# Gravity
# g = -2 * h / t_h^2
# h -> jump height
# t_h -> time to jump peak
export(float) var gravity: float = 813

# Max number of jumps
export(int) var max_jumps: int = 2

# Terminal velocity (Y direction)
export(float) var terminal_velocity: float = 1000

# Target X coordinate (for the position control system)
export(int) var target_x: int = 100

# Controller proportional gain
export(float) var kp: float = 1

# Integral gain
export(float) var ki: float = 0

# Derivative gain
export(float) var kd: float = 0

## Private members

# Player velocity
var velocity := Vector2(0, 0)

# Current movement state
var current_state = STATE.IDLE setget set_current_state

# Current number of jumps
var jumps = 0

# Previous error for the PID controller
var previous_error = 0

# Cumulative integral term for the PID controller
var integral_term = 0

# Default position to take the player to when they fall
var default_position: Vector2 = position

## Onready

onready var tween := $Tween

## Signals

signal item_picked_up(item_score)

## Functions

# Called when the node enters the scene tree for the first time.
func _ready():
	show_running_sprite()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	$PositionLabel.text = "(%.2f, %.2f)" % [position.x, position.y]


func _physics_process(delta):
	# Update
	match(current_state):
		STATE.IDLE, STATE.JUMP, STATE.DOUBLE_JUMP:
			_move_player()
			
			_apply_gravity(delta)
			_control_x_position(delta)
			
			_pick_next_state()
		STATE.SLIDE:
			_move_player()
			
			_apply_gravity(delta)
			_control_x_position(delta)
			
			_pick_next_state()
		STATE.RECOVERY:
			# State is handled by tween
			# Don't apply gravity or any state changes here
			pass


func _get_controller_output(error: float, delta: float) -> float:
	integral_term += error * delta
	var derivative = (error - previous_error) / delta
	
	previous_error = error
	
	return kp * error + ki * integral_term + kd * derivative


func _move_player():
	velocity = move_and_slide(velocity, Vector2.UP)


func _control_x_position(delta: float) -> void:
	var error = target_x - position.x
	velocity.x = clamp(_get_controller_output(error, delta), -50, 50)


# Applies gravity to the vertical velocitym
func _apply_gravity(delta: float) -> void:
	velocity.y += min(gravity * delta, terminal_velocity)


# Chooses the next state depending on player input and the state of the kinematic body.
func _pick_next_state():
	if is_on_floor():
		jumps = 0
		
		if Input.is_action_just_pressed("ui_select"):
			self.current_state = STATE.JUMP
		elif Input.is_action_pressed("ui_down"):
			self.current_state = STATE.SLIDE
		else:
			self.current_state = STATE.IDLE
	elif Input.is_action_just_pressed("ui_select") and jumps < max_jumps:
		self.current_state = STATE.DOUBLE_JUMP	
	elif not Input.is_action_pressed("ui_down"):
		# If falling and sliding, keep sliding, unless the player lets go of the slide button
		self.current_state = STATE.IDLE


# Sets velocity to the jump speed and increment the number of jumps
func _jump():
	velocity.y = jump_speed
	jumps += 1


func pick_up_item(score: int) -> void:
	emit_signal("item_picked_up", score)


func on_exit_level_bounds():
	velocity = Vector2.ZERO
	
	self.current_state = STATE.RECOVERY
	
	tween.interpolate_property(self, "position",
		position, default_position,
		1,
		Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	
	tween.start()


func show_running_sprite() -> void:
	# Note: when falling, keep the same running or sliding animation
	$Sprite.region_rect = Rect2(0, 0, 32, 48)
	
	$CollisionShape2D.set_deferred("disabled", false)
	$SlidingCollisionShape2D.set_deferred("disabled", true)


func show_sliding_sprite() -> void:
	$Sprite.region_rect = Rect2(32, 0, 32, 48)
	
	$CollisionShape2D.set_deferred("disabled", true)
	$SlidingCollisionShape2D.set_deferred("disabled", false)


func _disable_collisions() -> void:
	$CollisionShape2D.set_deferred("disabled", true)
	$SlidingCollisionShape2D.set_deferred("disabled", true)


# Setter function for current_state
func set_current_state(new_state):
	match(new_state):
		STATE.IDLE:
			show_running_sprite()
		STATE.JUMP, STATE.DOUBLE_JUMP:
			# TODO: On jump, play jump animation
			# On double jump, play double jump animation
			show_running_sprite()
			
			_jump()
		STATE.SLIDE:
			show_sliding_sprite()
		STATE.RECOVERY:
			# TODO: show recovery sprite
			_disable_collisions()
	
	current_state = new_state


func _on_Tween_tween_completed(object: Object, key: NodePath):
	if key == ":position":
		self.current_state = STATE.IDLE
