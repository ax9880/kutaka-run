extends Node2D

class_name LevelController

# Tile size in pixels
const TILE_SIZE_PIXELS: int = 32

## Exported members

# Level horizontal velocity. 3.5 tiles per second (in tutorial)
export(float, 0, 10, 0.5) var velocity_tiles_per_second: float = 4.1 # 4

export(float) var velocity_multiplier: float = 1

# Amount of scenes to load when the level is instantiated
export(int) var segments_to_load: int = 1

# Level segments
export(Array, String, FILE, "*.tscn") var segments := []

# Level start offset. Only tested with single segments
export(int) var offset: int = 0

## Onready

onready var tween = $Tween

# Velocity in pixels per second
onready var velocity = velocity_tiles_per_second * TILE_SIZE_PIXELS

## Private members

# Currently loaded segments or scenes
var loaded_segments : Array = []

# Index of the last node to be loaded from the segments array
var current_index: int = 0

# Width of the front segment, to avoid getting its width every frame
var front_segment_width: float = 0

# Speed boost power up multiplier
var velocity_boost_multiplier: float = 1

# Emitted when the player finishes the level, if any of the segments has an active 
# level finish marker
signal on_player_finished_level

## Functions


func _ready() -> void:
	for i in range(segments_to_load):
		current_index = i % segments.size() # Wrap around if it goes beyond the array
		_load_next_segment(segments[current_index])
	
	front_segment_width = (loaded_segments.front() as LevelSegment).get_scene_width()
	
	for segment in loaded_segments:
		segment.position.x += -offset
	
	if loaded_segments.back().position.x < 0:
		# FIXME: load more segments until they are all within the screen + extra segments
		pass


func _physics_process(delta):
	for segment in loaded_segments:
		segment.position.x += -velocity * velocity_multiplier * velocity_boost_multiplier * delta
	
	var front_segment = loaded_segments.front() as LevelSegment
	
	# If node is beyond the screen
	if (front_segment.position.x + front_segment_width) < 0:
		# Remove and delete old scene
		loaded_segments.pop_front()
		
		remove_child(front_segment)
		front_segment.queue_free()
		
		# Load the next scene
		current_index = (current_index + 1) % segments.size()
		_load_next_segment(segments[current_index])
		
		front_segment_width = (loaded_segments.front() as LevelSegment).get_scene_width()


func resume() -> void:
	$ParallaxBackground.resume()
	Utils.enable_object($ItemActivationArea2D/CollisionShape2D)
	
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 1,
			0.5,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
	tween.start()


# Stops moving the level
func stop(stop_time_seconds: float = 0.5) -> void:
	$ParallaxBackground.stop()
	
	tween.interpolate_property(self, "velocity_multiplier",
			velocity_multiplier, 0,
			stop_time_seconds,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		
	tween.start()
	
	Utils.disable_object($ItemActivationArea2D/CollisionShape2D)


func show_background() -> void:
	$ParallaxBackground.scale = Vector2.ONE


func hide_background() -> void:
	$ParallaxBackground.scale = Vector2.ZERO


## Private methods

func _load_next_segment(scene_name: String) -> void:
	# Load and instance the scene
	var scene = load(scene_name) as PackedScene
	var level_segment = scene.instance() as LevelSegment
	
	# Position the scene
	level_segment.position.y = -16
	
	if loaded_segments.size() > 0:
		var last_segment = loaded_segments.back() as LevelSegment
		
		level_segment.position.x = last_segment.position.x + last_segment.get_scene_width()
	else:
		level_segment.position.x = 0
	
	# Add it as a child and append it to the list of scenes
	add_child(level_segment)
	
	loaded_segments.append(level_segment)
	
	level_segment.connect("on_player_entered_level_finish_area", self, "on_player_finished_level")


# Decreases the velocity of the level and then increases it again to its original value.
func lower_speed(is_player_dead: bool) -> void:
	if is_player_dead:
		# Stop right away
		stop()
	else:
		if not tween.is_active():
			$AnimationPlayer.play("Decrease then increase level speed")


func on_player_finished_level() -> void:
	emit_signal("on_player_finished_level")


func _on_ItemActivationArea2D_area_entered(area: Area2D):
	if not area.is_in_group("player"):
		area.set_deferred("monitoring", true)
		area.set_deferred("monitorable", true)


func _on_ItemActivationArea2D_area_exited(area: Area2D):
	if not area.is_in_group("player"):
		area.set_deferred("monitoring", false)
