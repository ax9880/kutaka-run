extends KinematicBody2D

# https://github.com/ChrisTutorials/ChrisTutorials-2D-Godot-Platformer/blob/main/Characters/Player.gd
# https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html
# https://godotengine.org/qa/25897/2d-platformer-how-to-control-jump-height-mario-like-jumps

# Up direction so that the move_and_slide() method can set is_on_floor()
const UP_DIRECTION : Vector2 = Vector2(0, -1)

# Jump speed
export(float) var jump_speed: float = -400

# Gravity
export(float) var gravity: float = 40

# Max number of jumps
export(int) var max_jumps: int = 2

# Terminal velocity (Y direction)
export(float) var terminal_velocity: float = 1000

# Target X coordinate (for the position control system)
export(int) var target_x: int = 100


export(float) var kp: float = 1
export(float) var ki: float = 0
export(float) var kd: float = 0

var previous_error = 0
var integral_term = 0

enum STATE {
	IDLE = 0,
	JUMP = 1,
	DOUBLE_JUMP = 2,
	SLIDE = 3
}

var velocity : Vector2 = Vector2(0, 0)
var jumping = false

var current_state = STATE.IDLE setget set_current_state
var jumps = 0


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	$PositionLabel.text = "(%.2f, %.2f)" % [position.x, position.y]


func _physics_process(delta):
	# Alternative to make the player NOT move along with the platform:
	# -> set X velocity to the negative of the velocity of the platforms.
	#	but then you have to set velocity.x to 0 when jumping or when falling
	#	but it may be more accurate
	#var current_x = position.x
	
	velocity = move_and_slide(velocity, Vector2.UP)
	
	#position.x = current_x
	
	# Update
	match(current_state):
		STATE.IDLE, STATE.JUMP, STATE.DOUBLE_JUMP:
			_apply_gravity(delta)
			_control_x_position(delta)
			
			_pick_next_state()
		STATE.SLIDE:
			continue


func _get_controller_output(error: float, delta: float) -> float:
	integral_term += error * delta
	var derivative = (error - previous_error) / delta
	
	previous_error = error
	
	return kp * error + ki * integral_term + kd * derivative


func _control_x_position(delta: float) -> void:
	var error = target_x - position.x
	#velocity.x = min(_get_controller_output(error, delta), 50)
	velocity.x = clamp(_get_controller_output(error, delta), -50, 50)


# Applies gravity to the velocity.
func _apply_gravity(delta: float) -> void:
	velocity.y += min(gravity * delta, terminal_velocity)


# Chooses the next state depending on player input and the state of the kinematic body.
func _pick_next_state():
	if is_on_floor():
		jumps = 0
		
		if Input.is_action_just_pressed("ui_select"):
			self.current_state = STATE.JUMP
		else:
			self.current_state = STATE.IDLE
	elif Input.is_action_just_pressed("ui_select") and jumps < max_jumps:
		self.current_state = STATE.DOUBLE_JUMP


# Sets velocity to the jump speed and increment the number of jumps
func _jump():
	velocity.y = jump_speed
	jumps += 1


# Setter function for current_state
func set_current_state(new_state):
	match(new_state):
		STATE.JUMP:
			_jump()
		STATE.DOUBLE_JUMP:
			_jump()
	
	current_state = new_state
