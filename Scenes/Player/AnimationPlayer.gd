extends AnimationPlayer

const DEFAULT_PLAYBACK_SPEED_MULTIPLIER: float = 1.0

const WATER_PLAYBACK_SPEED_MULTIPLIER: float = 0.75
const SPEED_BOOST_PLAYBACK_SPEED_MULTIPLIER: float = 1.5

# Possible run animations. "Run" appears more times so that it is more likely
# to happen
var run_animations = ["run", "run", "run with blink", "run with bird jump"]

# Random number generator
var random: RandomNumberGenerator = RandomNumberGenerator.new()

var water_playback_speed_multiplier: float = DEFAULT_PLAYBACK_SPEED_MULTIPLIER
var speed_boost_playback_speed_multiplier: float = DEFAULT_PLAYBACK_SPEED_MULTIPLIER

## On ready
onready var jump_sound: AudioStreamPlayer = $JumpSound

onready var hit_sound: AudioStreamPlayer = $HitSound

onready var default_playback_speed = playback_speed


func _ready():
	random.randomize()


func play_run_animation() -> void:
	if assigned_animation == "hit" \
		or assigned_animation == "landing" \
		or assigned_animation == "simple landing":
		queue("run")
	else:
		if not assigned_animation in run_animations:
			play("run")


func play_slide_animation() -> void:
	if assigned_animation == "slide hit" \
		or assigned_animation == "slide landing":
		queue("slide")
	else:
		play("slide")


func play_jump_animation() -> void:
	jump_sound.play()
	
	if assigned_animation == "jump start":
		seek(0)
	else:
		play("jump start")


func play_double_jump_animation() -> void:
	jump_sound.play()
	
	if assigned_animation == "double jump":
		# TODO: Check if it feels/looks okay
		# Disable double jump while it plays the animation? Make the animation faster?
		seek(0)
	else:
		play("double jump")


func play_jumping_animation() -> void:
	play("jumping")


func play_recovery_animation() -> void:
	play("recovery")


func play_slide_hit_animation() -> void:
	hit_sound.play()
	
	play("slide hit")


func play_hit_animation() -> void:
	hit_sound.play()
	
	play("hit")
	

func play_dead_animation() -> void:
	# Apparently it can play twice but I'm not sure under which circumstances
	if assigned_animation != "dead":
		play("dead")


func play_falling_animation() -> void:
	play("falling")


func play_pride_time_animation() -> void:
	play("pride time")


func play_landing_animation() -> void:
	play("landing")


func play_simple_landing_animation() -> void:
	play("simple landing")


func play_slide_landing_animation() -> void:
	play("slide landing")


func play_hit_sound() -> void:
	hit_sound.play()


func on_jump_start_animation_finished() -> void:
	play("jumping")


func on_double_jump_animation_finished() -> void:
	play("falling")


func on_run_animation_finished() -> void:
	var next = random.randi_range(0, run_animations.size() - 1)
	
	play(run_animations[next])


func on_run_with_blink_animation_finished() -> void:
	play("run")


func on_slide_landing_animation_finished() -> void:
	
	pass


func on_water_enter() -> void:
	water_playback_speed_multiplier = WATER_PLAYBACK_SPEED_MULTIPLIER
	
	update_playback_speed()


func on_water_exit() -> void:
	water_playback_speed_multiplier = DEFAULT_PLAYBACK_SPEED_MULTIPLIER
	
	update_playback_speed()


func on_speed_boost_start() -> void:
	speed_boost_playback_speed_multiplier = SPEED_BOOST_PLAYBACK_SPEED_MULTIPLIER
	
	update_playback_speed()


func on_speed_boost_end() -> void:
	speed_boost_playback_speed_multiplier = DEFAULT_PLAYBACK_SPEED_MULTIPLIER
	
	update_playback_speed()


# Sets the speed for all the animations because, while using play() can set
# the speed for specific animations, queue() does not support this feature,
# so queued animations will run at normal speed
func update_playback_speed() -> void:
	playback_speed = default_playback_speed * water_playback_speed_multiplier * speed_boost_playback_speed_multiplier
