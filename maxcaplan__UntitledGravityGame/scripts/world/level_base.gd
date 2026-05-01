extends Node3D
class_name Level

@export var player_spawns: Array[PlayerSpawner]

# Sets a player to the position and rotation of a spawn point and sets the 
# camera to current
func spawn_player(player: Player, spawn : PlayerSpawner) -> Player:
	player.move_controller.global_transform = spawn.global_transform
	
	player.camera_controller.camera.make_current()
	
	return player

# Returns the closest spawn to a player
func get_closest_spawn(
	player: Player, 
	spawns: Array[PlayerSpawner]
	) -> PlayerSpawner:
	var closest = {
		"spawn": spawns[0],
		"dist": spawns[0].global_position.distance_to(player.move_controller.global_position)
	}
	
	for i in spawns.size():
		if i == 0: continue
		var dist = spawns[i].global_position.distance_to(player.move_controller.global_position)
		if dist < closest.dist:
			closest.spawn = spawns[i]
			closest.dist = dist
	
	return closest.spawn



