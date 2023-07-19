extends Node

# Event bus
# https://www.gdquest.com/tutorial/godot/design-patterns/event-bus-singleton/

# Emitted when the player loses all energy. This signal is triggered when the player's
# death animation finishes, whether that happens mid-air or on the floor
signal player_lost_all_energy()

# Emitted when the scene is changed.
# 
# This is used so that segments can free the chunks that are outside of the tree
# when reloading the level, or changing the level or current scene.
signal scene_changed()

# Emitted when it is detected that the rendering has skipped over a physics update
# and the target position has moved more pixels than it should normally move
# in a single frame
signal target_jumped(speed_boost_multiplier)
