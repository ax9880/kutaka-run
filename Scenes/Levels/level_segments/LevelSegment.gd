extends Node2D

class_name LevelSegment

onready var tilemap : TileMap = $TileMap

signal on_player_entered_level_finish_area

func _ready():
	$EditorGuide.hide()
	
	$EditorGuide.queue_free()
	
	if $LevelFinishMarker/DetectionArea2D/CollisionShape2D.disabled:
		$LevelFinishMarker.hide()


# Gets the width of the scene in pixels.
func get_scene_width() -> float:
	return tilemap.get_used_rect().size.x * tilemap.cell_size.x


func _on_LevelFinishMarker_on_player_entered_level_finish_area():
	emit_signal("on_player_entered_level_finish_area")
