extends KinematicBody2D

class_name Player

# https://github.com/ChrisTutorials/ChrisTutorials-2D-Godot-Platformer/blob/main/Characters/Player.gd
# https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html
# https://godotengine.org/qa/25897/2d-platformer-how-to-control-jump-height-mario-like-jumps

## Constants
# const MY_CONSTANT = 0

# Player movement states
enum STATE {
	# Idle
	IDLE = 0,
	
	# Jumping
	JUMP = 1,
	
	# Double jump
	DOUBLE_JUMP = 2,
	
	# Sliding
	SLIDE = 3,
	
	# Recovery after falling
	RECOVERY = 4,
	
	# Checking if the player is not colliding with anything before letting them
	# go after a recovery
	CHECK_FOR_SAFE_DROP = 5,
	
	# Player is dead (ran out of energy/HP)
	DEAD = 6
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

# Max number of jumps when checking if it's safe to drop the player
export(int) var max_jumps_when_checking_for_safe_drop: int = 5

# Terminal velocity (Y direction)
export(float) var terminal_velocity: float = 1000

# Target X coordinate (for the position control system)
export(int) var target_x: int = 100

# Max X velocity when controlling the X position
export(float) var max_x_velocity: float = Utils.DEFAULT_PLAYER_VELOCITY * Utils.TILE_SIZE + 50

# Controller proportional gain
export(float) var kp: float = 1
export(float) var ki: float = 1
export(float) var kd: float = 1

var integral_term = 0
var previous_error = 0

# Max HP/energy
export(float, 0, 300, 1) var max_hp: int = 100

# Amount of HP lost every hp_loss_frequency_seconds
export(float, 0, 10, 1) var hp_loss_rate: float = 2

# Damage when falling or being left behind
export(float, 0, 40, 1) var fall_damage: float = 5

# Number of times that the flicker animation will play. The player is invulnerable
# to obstacles while this animation is playing
export(int) var max_flicker_count: int = 5

## Private members

# Player velocity
var velocity := Vector2(0, 0)

# Current movement state
var current_state = STATE.IDLE setget set_current_state

# Current number of jumps
var jumps: int = 0

# Current number of max jumps. May change depending on the state or item effects
var current_max_jumps: int = 0

# Number of extra jumps. TODO: Check if this can replace the use of current_max_jumps
var extra_jumps: int = 0

# Current HP
var current_hp: float = 0

# Amount of times that the flicker animation has played. Reset after reaching
# max_flicker_count
var flicker_count: int = 0

var previous_is_on_floor := false

var in_water := false

## Onready

# Default position to take the player to when they fall
onready var default_position := position

onready var standing_collision_shape_2d := $CollisionShape2D
onready var sliding_collision_shape_2d := $SlidingCollisionShape2D

onready var animation_player := $AnimationPlayer
onready var slide_sound := $AnimationPlayer/SlideSound

onready var flicker_animation_player := $FlickerAnimationPlayer

onready var slide_dust_animated_sprite := $SlideDustAnimatedSprite

onready var item_pick_up_area := $ItemPickUpArea
onready var hitbox_area_2d := $HitboxArea2D

onready var position_label := $PositionLabel

onready var tween := $Tween

onready var hp_timer := $HpTimer


## Signals

# Signal emitted when the player picks up an item with a given score
signal item_picked_up(item_score)

# Signal emitted when the player loses all energy
signal lost_all_energy

# Signal emitted when the player hits an obstacle
# is_player_dead: true if player ran out of HP because of this hit
signal hit(is_player_dead)

# Emitted when the player picks up all the pride time letters
signal picked_up_all_pride_time_letters

signal speed_boost_power_up_picked_up(speed_multiplier)

signal speed_boost_power_up_ended

## Functions

# Called when the node enters the scene tree for the first time.
func _ready():
	current_hp = max_hp
	current_max_jumps = max_jumps
	
	activate_standing_collisions()
	animation_player.play_run_animation()


func _physics_process(delta: float) -> void:
	if position_label.visible:
		#position_label.text = "(%.2f, %.2f)" % [position.x, position.y]
		position_label.text = "%.3f" % [target_x - position.x]
	
	match(current_state):
		STATE.IDLE, STATE.JUMP, STATE.DOUBLE_JUMP, STATE.SLIDE:
			previous_is_on_floor = is_on_floor()
			
			_move_player(delta)
			
			_apply_gravity(delta)
			_control_x_position(delta)
			
			if current_state == STATE.SLIDE and is_on_floor():
				slide_dust_animated_sprite.show()
			else:
				slide_dust_animated_sprite.hide()
			
			_pick_next_state()
		STATE.RECOVERY:
			# State is handled by tween. Simply wait until the tween is over
			# Don't apply gravity or any state changes here
			pass
		STATE.CHECK_FOR_SAFE_DROP:
			# Note: Colliders must remain disabled while in this state
			if not _is_colliding_with_any_shape():
				# TODO: Set 1 jump because starting from zero it feels like the player
				# gets a triple jump instead, but only if the player hasn't collided with
				# anything while in this state
				jumps = 0
				
				# Reset the number of max jumps
				current_max_jumps = max_jumps
				
				self.current_state = STATE.IDLE
			else:
				# Allow the player to jump while recovering
				# FIXME: Feels hacky because it duplicates the code from above,
				# will have to revise later
				
				_move_player(delta)
				_apply_gravity(delta)
				_control_x_position(delta)
				
				if Input.is_action_just_pressed("ui_select") and jumps < current_max_jumps:
					_jump()
		STATE.DEAD:
			# Move the player but don't allow any input. Let them fall to the
			# ground like normal
			_move_player(delta)
			
			_apply_gravity(delta)


func _is_colliding_with_any_shape() -> bool:
	# https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html
	# https://www.reddit.com/r/godot/comments/lu0flt/how_do_i_use_intersect_shape/gp8u6fi/
	var space_state := get_world_2d().direct_space_state
	
	var query_parameters := Physics2DShapeQueryParameters.new()
	query_parameters.exclude = [sliding_collision_shape_2d.shape.get_rid()]
	query_parameters.shape_rid = standing_collision_shape_2d.shape.get_rid()
	query_parameters.transform = global_transform
	
	var intersections: Array = space_state.intersect_shape(query_parameters, 8)
	
	return intersections.size() > 0


func _get_controller_output(error: float, delta: float) -> float:
	integral_term += error * delta
	var derivative = (error - previous_error) / delta
	
	previous_error = error
	
	print(error)
	
	return kp * error + ki * integral_term + kd * derivative


func _control_x_position(delta: float) -> void:
	var error: float = target_x - position.x
	#var error: float = lerp(position.x, target_x, 0.1)
	
	if in_water:
		velocity.x = -max_x_velocity
	else:
		velocity.x = clamp(_get_controller_output(error, delta), -max_x_velocity, max_x_velocity)
		
		#velocity.x = clamp((target_x - position.x) * max_x_velocity, -max_x_velocity, max_x_velocity)
		#velocity.x = Utils.TILE_SIZE * Utils.DEFAULT_PLAYER_VELOCITY


# Move and slide player.
func _move_player(delta):
	for i in get_slide_count():
		var collision: KinematicCollision2D = get_slide_collision(i)
		
		var collider = collision.collider
		
		if collider != null and collider.is_in_group("right_limit"):
			pass
		
		# Add the Y velocity of a vertically moving platform
		if collider != null and collider.is_in_group("moving_platforms") and is_on_floor():
			# TODO: Check if the platform is actually below the player
			# This doesn't work because the y velocity is not applied correctly
			# for some reason:
			#	collider.global_position.y < (global_position.y - 24):
			
			velocity.y += collision.collider_velocity.y
			
			# Do it only once
			break
	
	var last_collision: KinematicCollision2D = get_last_slide_collision()
	
	#velocity = move_and_slide_with_snap(velocity, Vector2(0, 32), Vector2.UP)
	#velocity = move_and_slide_with_snap(velocity, Vector2.DOWN, Vector2.UP, false, 4, 0.25)
	velocity = move_and_slide(velocity, Vector2.UP)
	
	if not is_on_floor():
		print("Velocity: ", velocity)


# Applies gravity to the vertical velocity
func _apply_gravity(delta: float) -> void:
	velocity.y += min(gravity * delta, terminal_velocity)


# Sets velocity to the jump speed and increments the number of jumps.
func _jump():
	velocity.y = jump_speed
	
	if extra_jumps > 0:
		# Use up an extra jump
		extra_jumps -= 1
		
		if extra_jumps == 0:
			item_pick_up_area.remove_extra_jump_power_up()
	else:
		jumps += 1


## Items and power ups

func reduce_hp(damage: float) -> void:
	current_hp = max(0, current_hp - damage)
	
	# Restart the timer
	stop_hp_timer()
	hp_timer.start()


func is_dead() -> bool:
	return current_hp <= 0


func stop_hp_timer() -> void:
	hp_timer.stop()


func on_obstacle_hit(damage: float) -> void:
	if is_dead():
		return
	
	reduce_hp(damage)
	
	var is_dead = is_dead()
	
	if is_dead:
		# Don't allow more jumps
		jumps = current_max_jumps
		
		animation_player.play_hit_sound()
		
		animation_player.play_dead_animation()
		
		_disable_obstacle_collisions()
		
		hitbox_area_2d.disable_hitbox()
	else:
		if current_state == STATE.SLIDE:
			animation_player.play_slide_hit_animation()
		else:
			animation_player.play_hit_animation()
		
		# Only if player has energy left:
		_disable_obstacle_collisions()
		
		flicker_animation_player.play("Flicker")
	
	emit_signal("hit", is_dead)


func on_exit_level_bounds():
	velocity = Vector2.ZERO
	
	reduce_hp(fall_damage)
	
	if is_dead():
		self.current_state = STATE.DEAD
	else:
		self.current_state = STATE.RECOVERY
		
		tween.interpolate_property(self, "position",
			position, default_position,
			1,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
		tween.start()


func activate_invulnerability() -> void:
	_disable_obstacle_collisions()
	
	# Reset flicker count so that sprite keeps flickering even if the player
	# had already hit an obstacle before falling
	flicker_count = 0
	flicker_animation_player.play("Flicker")


func on_enter_water() -> void:
	in_water = true
	
	# FIXME: This conflicts with speed boost
	animation_player.playback_speed = 0.75


func on_exit_water() -> void:
	in_water = false
	
	animation_player.playback_speed = animation_player.default_playback_speed


func on_pride_time_ended() -> void:
	activate_invulnerability()
	
	velocity.y = 0
	
	jumps = 0
	
	hp_timer.start()
	
	item_pick_up_area.reset_pride_time_letters()
	
	item_pick_up_area.stop_all_power_ups()


## Sprites, collision shapes and animations

func activate_standing_collisions() -> void:
	# Note: when falling, keep the same running or sliding animation
	if standing_collision_shape_2d.disabled:
		Utils.enable_object(standing_collision_shape_2d)
		Utils.disable_object(sliding_collision_shape_2d)
		
	hitbox_area_2d.set_standing()
	
	item_pick_up_area.set_standing()


func activate_slide_collisions() -> void:
	if sliding_collision_shape_2d.disabled:
		Utils.disable_object(standing_collision_shape_2d)
		Utils.enable_object(sliding_collision_shape_2d)
		
	hitbox_area_2d.set_sliding()
	
	item_pick_up_area.set_sliding()


func _disable_physics_collisions() -> void:
	Utils.disable_object(standing_collision_shape_2d)
	Utils.disable_object(sliding_collision_shape_2d)


func _disable_obstacle_collisions() -> void:
	# TODO: Move layer bits to constants
	hitbox_area_2d.disable_hitbox()


func _enable_obstacle_collisions() -> void:
	hitbox_area_2d.enable_hitbox()


## State management

# Chooses the next state depending on player input and the state of the kinematic body.
func _pick_next_state():
	if is_on_floor():
		if is_dead():
			self.current_state = STATE.DEAD
		else:
			jumps = 0
			
			if Input.is_action_just_pressed("ui_select"):
				self.current_state = STATE.JUMP
			elif Input.is_action_pressed("ui_down"):
				if Input.is_action_just_pressed("ui_down"):
					slide_sound.play()
				
				if not previous_is_on_floor:
					animation_player.play_slide_landing_animation()
				else:
					animation_player.play_slide_animation()
				
				self.current_state = STATE.SLIDE
			else:
				# Check if the player just landed
				if not previous_is_on_floor:
					if current_state == STATE.DOUBLE_JUMP:
						animation_player.play_landing_animation()
					else:
						animation_player.play_simple_landing_animation()
				
				self.current_state = STATE.IDLE
	elif Input.is_action_just_pressed("ui_select") and (jumps < current_max_jumps or extra_jumps > 0):
		self.current_state = STATE.DOUBLE_JUMP
	elif not Input.is_action_pressed("ui_down"):
		# If falling and sliding, keep sliding, unless the player lets go of the slide button
		# If you die while jumping and let go of the slide button, the idle state animation will
		# play. So we check that the player is alive before changing the state
		if Input.is_action_just_released("ui_down") and not is_dead():
			self.current_state = STATE.IDLE
	else:
		# Not on floor, down is pressed
		pass


# Setter function for current_state.
func set_current_state(new_state) -> void:
	#if current_state == new_state:
	#	return
	
	match(new_state):
		STATE.IDLE:
			activate_standing_collisions()
			
			# TODO: Might have to move animation changes to other places
			# because state changes to IDLE after every jump. Or add more state variables
			
			# Falling and sliding, and player let go of the slide button
			if not is_on_floor() and Input.is_action_just_released("ui_down"):
				animation_player.play_jumping_animation()
			else:
				animation_player.play_run_animation()
		STATE.JUMP:
			activate_standing_collisions()
			
			animation_player.play_jump_animation()
			
			_jump()
			
			# First jump
		STATE.DOUBLE_JUMP:
			activate_standing_collisions()
			animation_player.play_double_jump_animation()
			
			_jump()
		STATE.SLIDE:
			activate_slide_collisions()
			
			animation_player.play_slide_animation()
		STATE.RECOVERY:
			activate_standing_collisions()
			animation_player.play_recovery_animation()
			
			activate_invulnerability()
			
			_disable_physics_collisions()
		STATE.CHECK_FOR_SAFE_DROP:
			# Reset jumps and change the max
			jumps = 0
			current_max_jumps = max_jumps_when_checking_for_safe_drop
			
			# TODO: Show another sprite?
		STATE.DEAD:
			animation_player.play_dead_animation()
			
			item_pick_up_area.disable_pick_up_area()
			item_pick_up_area.stop_all_power_ups()
			
			hitbox_area_2d.disable_hitbox()
			
			velocity.x = 0
			
			emit_signal("lost_all_energy")
	
	current_state = new_state


## Signals

func _on_Tween_tween_completed(_object: Object, key: NodePath) -> void:
	if key == ":position":
		tween.interpolate_callback(self, 0.5, "set_current_state", STATE.CHECK_FOR_SAFE_DROP)
		tween.start()


func _on_Flicker_animation_completed() -> void:
	if current_state == STATE.RECOVERY:
		# Keep flickering indefinitely
		return
	
	flicker_count += 1
	
	if flicker_count >= max_flicker_count:
		flicker_animation_player.stop()
		flicker_count = 0
		
		_enable_obstacle_collisions()


func _on_ItemPickUpArea_item_picked_up(item_score: int):
	emit_signal("item_picked_up", item_score)


func _on_ItemPickUpArea_potion_picked_up(hp: float) -> void:
	# TODO: add value gradually
	current_hp = min(current_hp + hp, max_hp)


func _on_ItemPickUpArea_extra_jump_power_up_picked_up():
	# Give an extra jump
	extra_jumps += 1


func _on_HpTimer_timeout():
	reduce_hp(hp_loss_rate)


func _on_ItemPickUpArea_picked_up_all_pride_time_letters():
	animation_player.play_pride_time_animation()
	
	stop_hp_timer()
	
	emit_signal("picked_up_all_pride_time_letters")


func _on_ItemPickUpArea_speed_boost_power_up_picked_up(speed_multiplier):
	emit_signal("speed_boost_power_up_picked_up", speed_multiplier)
	
	animation_player.on_speed_boost_start()


func _on_ItemPickUpArea_speed_boost_power_up_detached():
	emit_signal("speed_boost_power_up_ended")
	
	animation_player.on_speed_boost_end()
