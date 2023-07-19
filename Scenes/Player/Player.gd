extends KinematicBody2D

class_name Player

# https://github.com/ChrisTutorials/ChrisTutorials-2D-Godot-Platformer/blob/main/Characters/Player.gd
# https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html
# https://godotengine.org/qa/25897/2d-platformer-how-to-control-jump-height-mario-like-jumps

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
	DEAD = 6,
	
	# Player just picked up all Pride Time letters
	PRIDE_TIME = 7
}

# When applying the speed boost, the controller's offset or droop changes. This
# adjustment is applied to the offset variable (which in turn is applied to the target
# position) so that the player's position remains the same
# offset_adjustment = stationary error during speed boost - stationary error without speed boost
# +/- some trial and error
# 17 - 6.8
# Velocity 4.3125: 15.595 - 7.797
# Velocity 4.375: 11.2 - 5.6
const SPEED_BOOST_OFFSET_ADJUSTMENT: float = 7.5

## Exported parameters
# Jump speed
# See https://www.youtube.com/watch?v=hG9SzQxaCm8 for how to define jump speed and gravity,
# given a desired jump height and jump time
# vo = 2 * h / t_h
export(float) var jump_speed: float = -268 * Utils.SCALE

# Gravity
# g = -2 * h / t_h^2
# h -> jump height
# t_h -> time to jump peak
export(float) var gravity: float = 813 * Utils.SCALE

# Max number of jumps
export(int) var max_jumps: int = 2

# Max number of jumps when checking if it's safe to drop the player
export(int) var max_jumps_when_checking_for_safe_drop: int = 5

# Terminal velocity (Y direction)
export(float) var terminal_velocity: float = 1000 * 3

# Target X coordinate (for the position control system)
export(float) var target_x: float = 100 setget set_target_x

# Max X velocity when controlling the X position
export(float) var max_x_velocity: float = (Utils.DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND + 50) * Utils.SCALE

# Controller proportional gain
export(float) var kp: float = 25.0 * Utils.SCALE

# Max HP/energy
export(float, 0, 300, 1) var max_hp: int = 100

# Amount of HP lost every hp_loss_frequency_seconds
export(float, 0, 10, 1) var hp_loss_rate: float = 2

# Damage when falling or being left behind
export(float, 0, 40, 1) var fall_damage: float = 20

# Number of times that the flicker animation will play. The player is invulnerable
# to obstacles while this animation is playing
export(int) var max_flicker_count: int = 5

export(float) var velocity_multiplier := 1.0

# Player should be around 2.5 tiles from the left edge of the screen
export(float) var offset: float = 7.0

## Private members

# Player velocity
var velocity := Vector2(0, 0)

var speed_boost_velocity_multiplier := 1.0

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

var can_raise_dust_after_falling_to_ground := false

# https://godotengine.org/article/godot-31-will-get-many-improvements-kinematicbody/
# Flag used to disable snapping when the player jumps
var is_jumping := false

## Onready

onready var sprite: Sprite = $Sprite

onready var standing_collision_shape_2d := $CollisionShape2D
onready var sliding_collision_shape_2d := $SlidingCollisionShape2D

onready var animation_player := $AnimationPlayer
onready var slide_sound := $AnimationPlayer/SlideSound

onready var flicker_animation_player := $FlickerAnimationPlayer
onready var velocity_animation_player := $VelocityAnimationPlayer

onready var slide_dust_animated_sprite := $Sprite/SlideDustAnimatedSprite

onready var item_pick_up_area := $ItemPickUpArea
onready var hitbox_area_2d := $HitboxArea2D

onready var position_label := $Sprite/PositionLabel

onready var tween := $Tween

onready var hp_timer := $HpTimer

onready var landing_sound := $LandingSound

onready var default_max_x_velocity := max_x_velocity

onready var default_offset: float = offset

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

signal raise_dust(dust_type, current_global_position)

## Functions

var previous_sprite_position := Vector2.ZERO


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_hp = max_hp
	current_max_jumps = max_jumps
	
	activate_standing_collisions()
	animation_player.play_run_animation()
	
	flicker_animation_player.play("RESET")
	
	slide_dust_animated_sprite.playing = true


func _physics_process(delta: float) -> void:
	previous_sprite_position = $Sprite.global_position
	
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
			# Y position is handled by the tween, but we must control for the
			# X position because it's moving constantly. Don't apply gravity
			# here
			_move_player(delta)
			_control_x_position(delta)
		STATE.CHECK_FOR_SAFE_DROP:
			# Note: Colliders must remain disabled while in this state
			if not _is_colliding_with_any_shape():
				_move_player(delta)
				_control_x_position(delta)
			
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
			previous_is_on_floor = is_on_floor()
			
			# Move the player but don't allow any input. Let them fall to the
			# ground like normal
			_control_x_position(delta)
			
			_move_player(delta)
			
			_apply_gravity(delta)
		STATE.PRIDE_TIME:
			_control_x_position(delta)
			
			_move_player(delta)
	
	if position_label.visible:
		#position_label.text = "(%.2f, %.2f)" % [position.x, position.y]
		position_label.text = "%.3f" % [target_x - position.x]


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


func _get_controller_output(error: float, _delta: float) -> float:
	return kp * error


func _control_x_position(delta: float) -> void:
	var error: float = target_x - position.x
	
	var velocity_x := 0.0
	
	if in_water:
		velocity_x = (Utils.DEFAULT_PLAYER_VELOCITY_PIXELS_PER_SECOND - 32.0) * speed_boost_velocity_multiplier * Utils.SCALE
	else:
		var max_velocity: float = max_x_velocity * speed_boost_velocity_multiplier
		
		velocity_x = clamp(_get_controller_output(error, delta), -max_velocity , max_velocity)
	
	velocity.x = velocity_x * velocity_multiplier


# Move and slide player.
func _move_player(delta: float) -> void:
	if is_jumping and velocity.y > 0:
		is_jumping = false
	
	var previous_position_x: float = position.x
	var previous_velocity: Vector2 = velocity
	
	velocity = move_and_slide_with_snap(velocity, _get_snap_vector(), Vector2.UP)
	
	var displacement: float = position.x - previous_position_x
	
	# Sometimes the velocity ends up as 0 even though there is nothing blocking
	# the player and it those cases it will look like the player moves a few pixels
	# back and then resumes its normal position. When that happens the following
	# conditions are all true and we can use that to detect that and adjust the
	# player's position directly
	# This can be seen in Sanzu River Waterfront level:
	#  - After jumping the first two rocks, if running
	#  - Right below the stalactite at position 2752, if sliding
	# Shrine Grounds:
	#  - When sliding and falling down the stairs
	# It seems to not happen with speed boost
	if displacement < 0.256 and displacement > 0 and is_zero_approx(velocity.x) and previous_velocity.x > 0:
		# TODO: Move this to a constant
		position.x += 2.33333333333 - (position.x - previous_position_x)
		
		print("Unwanted zero displacement detected! Adjusted player position")
		
		print("Previous_velocity: %f" % [previous_velocity.x])
		print("Velocity: %f" % [velocity.x])
	
	_sway_boat()


func _get_snap_vector() -> Vector2:
	if is_jumping:
		return Vector2.ZERO
	else:
		return Vector2(0, 4)


# Applies gravity to the vertical velocity
func _apply_gravity(delta: float) -> void:
	velocity.y += min(gravity * delta, terminal_velocity)


# Sets velocity to the jump speed and increments the number of jumps.
func _jump() -> void:
	velocity.y = jump_speed
	is_jumping = true
	
	if extra_jumps > 0:
		# Use up an extra jump
		extra_jumps -= 1
		
		if extra_jumps == 0:
			item_pick_up_area.remove_extra_jump_power_up()
	else:
		jumps += 1


func _sway_boat() -> void:
	if is_just_on_floor():
		var last_collision: KinematicCollision2D  = get_last_slide_collision()
		
		if last_collision != null:
			var collider: Object = last_collision.collider
			
			if collider != null and collider.is_in_group("boats"):
				collider.sway()


func is_just_on_floor() -> bool:
	return is_on_floor() and not previous_is_on_floor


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
	if is_dead() and is_on_floor():
		return
	
	reduce_hp(damage)
	
	var is_dead = is_dead()
	
	if is_dead:
		# Don't allow more jumps
		jumps = current_max_jumps
		
		animation_player.play_hit_sound()
		
		animation_player.play_dead_animation()
		
		_disable_obstacle_collisions()
	else:
		if current_state == STATE.SLIDE:
			animation_player.play_slide_hit_animation()
		else:
			animation_player.play_hit_animation()
		
		# Only if player has energy left:
		_disable_obstacle_collisions()
		
		flicker_animation_player.play("Flicker")
		
		velocity_animation_player.play("Decrease then increase velocity")
	
	emit_signal("hit", is_dead)


func on_exit_level_bounds() -> void:
	velocity = Vector2.ZERO
	
	reduce_hp(fall_damage)
	
	item_pick_up_area.stop_all_power_ups()
	
	if is_dead():
		self.current_state = STATE.DEAD
	else:
		self.current_state = STATE.RECOVERY
		
		velocity = Vector2.ZERO
		
		tween.interpolate_method(self, "control_y_position_during_recovery",
			position.y, 96,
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
	
	animation_player.on_water_enter()


func on_exit_water() -> void:
	in_water = false
	
	animation_player.on_water_exit()


func on_pride_time_ended() -> void:
	activate_invulnerability()
	
	velocity = Vector2.ZERO
	
	jumps = 0
	
	hp_timer.start()
	
	item_pick_up_area.reset_pride_time_letters()
	
	item_pick_up_area.stop_all_power_ups()


func resume(resume_time_seconds: float = 1) -> void:
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 1.0,
			resume_time_seconds,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
	tween.start()


func stop(stop_time_seconds: float = 0.5) -> void:
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 0.0,
			stop_time_seconds,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	
	tween.start()


func reset_state() -> void:
	self.current_state = STATE.IDLE


func _raise_dust(dust_type) -> void:
	if not in_water:
		if dust_type == Dust.DUST.LANDING or dust_type == Dust.DUST.SLIDE_LANDING:
			landing_sound.play()
		
		emit_signal("raise_dust", dust_type, global_position)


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
	hitbox_area_2d.disable_hitbox()


func _enable_obstacle_collisions() -> void:
	hitbox_area_2d.enable_hitbox()

## State management


# Chooses the next state depending on player input and the state of the kinematic body.
func _pick_next_state() -> void:
	if is_on_floor():
		if is_dead():
			self.current_state = STATE.DEAD
			
			if not previous_is_on_floor and can_raise_dust_after_falling_to_ground:
				_raise_dust(Dust.DUST.SLIDE_LANDING)
		else:
			jumps = 0
			
			if Input.is_action_just_pressed("ui_select"):
				self.current_state = STATE.JUMP
			elif Input.is_action_pressed("ui_down"):
				if Input.is_action_just_pressed("ui_down"):
					slide_sound.play()
				
				if not previous_is_on_floor:
					_raise_dust(Dust.DUST.SLIDE_LANDING)
					
					animation_player.play_slide_landing_animation()
					
					if not slide_sound.playing and current_state != STATE.SLIDE:
						slide_sound.play()
				else:
					animation_player.play_slide_animation()
				
				self.current_state = STATE.SLIDE
			else:
				# Check if the player just landed
				if not previous_is_on_floor:
					_raise_dust(Dust.DUST.LANDING)
					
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
			_raise_dust(Dust.DUST.JUMP)
		STATE.DOUBLE_JUMP:
			activate_standing_collisions()
			animation_player.play_double_jump_animation()
			
			_jump()
			
			_raise_dust(Dust.DUST.DOUBLE_JUMP)
		STATE.SLIDE:
			activate_slide_collisions()
			
			animation_player.play_slide_animation()
		STATE.RECOVERY:
			activate_standing_collisions()
			animation_player.play_recovery_animation()
			
			activate_invulnerability()
			
			_disable_physics_collisions()
			
			slide_dust_animated_sprite.hide()
			
			var distance: float = target_x - position.x
			
			# v = distance / time
			# The value was determined during testing
			# The idea was to have the player reach the target position
			# in one second
			max_x_velocity = default_max_x_velocity + distance / 2.0
		STATE.CHECK_FOR_SAFE_DROP:
			# Reset jumps and change the max
			jumps = 0
			current_max_jumps = max_jumps_when_checking_for_safe_drop
			
			max_x_velocity = default_max_x_velocity
		STATE.DEAD:
			animation_player.play_dead_animation()
			
			item_pick_up_area.disable_pick_up_area()
			item_pick_up_area.stop_all_power_ups()
			
			hitbox_area_2d.disable_hitbox()
			
			velocity.x = 0
			
			emit_signal("lost_all_energy")
		STATE.PRIDE_TIME:
			animation_player.play_pride_time_animation()
			
			stop_hp_timer()
			
			velocity = Vector2.ZERO
	
	current_state = new_state


func set_target_x(new_target_x: float) -> void:
	target_x = new_target_x + offset


## Signals

func _on_Tween_tween_completed(_object: Object, key: NodePath) -> void:
	if key == ":control_y_position_during_recovery":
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


func _on_ItemPickUpArea_item_picked_up(item_score: int) -> void:
	emit_signal("item_picked_up", item_score)


func _on_ItemPickUpArea_potion_picked_up(hp: float) -> void:
	# TODO: add value gradually
	current_hp = min(current_hp + hp, max_hp)


func _on_ItemPickUpArea_extra_jump_power_up_picked_up() -> void:
	# Give an extra jump
	extra_jumps += 1


func _on_HpTimer_timeout() -> void:
	reduce_hp(hp_loss_rate)


func _on_ItemPickUpArea_picked_up_all_pride_time_letters() -> void:	
	emit_signal("picked_up_all_pride_time_letters")
	
	self.current_state = STATE.PRIDE_TIME


func _on_ItemPickUpArea_speed_boost_power_up_picked_up(speed_multiplier) -> void:
	emit_signal("speed_boost_power_up_picked_up", speed_multiplier)
	
	speed_boost_velocity_multiplier = speed_multiplier
	
	offset += SPEED_BOOST_OFFSET_ADJUSTMENT
	
	# The value is found by trial and error
	self.target_x = (target_x - offset) + 4.5
	
	# Controls the position so that in the next frame the player moves
	# using the new velocity
	_control_x_position(get_physics_process_delta_time())
	
	animation_player.on_speed_boost_start()
	


func _on_ItemPickUpArea_speed_boost_power_up_detached() -> void:
	emit_signal("speed_boost_power_up_ended")
	
	speed_boost_velocity_multiplier = 1.0
	
	offset = default_offset
	
	# +1 because player seems to fall 1 pixel behind when the speed boost ends
	self.target_x = (target_x - offset) - 5.0
	
	_control_x_position(get_physics_process_delta_time())
	
	animation_player.on_speed_boost_end()


func _on_dead_animation_finished() -> void:
	Events.emit_signal("player_lost_all_energy")
	
	if is_on_floor():
		_raise_dust(Dust.DUST.SLIDE_LANDING)
	else:
		can_raise_dust_after_falling_to_ground = true


func control_y_position_during_recovery(current_y: float) -> void:
	position.y = current_y
