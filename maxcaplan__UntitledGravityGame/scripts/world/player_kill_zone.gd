extends Area3D

@export var invert := false

func _ready():
	_connect_signals()

func _exit_tree():
	_disconnect_signals()

func kill_player():
	if GameManager.level_manager.current_level:
		var spawn = GameManager.level_manager.current_level.get_closest_spawn(
			GameManager.player,
			GameManager.level_manager.current_level.player_spawns
			)
		
		GameManager.level_manager.current_level.spawn_player(
			GameManager.player,
			spawn
			)

func _connect_signals():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _disconnect_signals():
	if body_entered.is_connected(_on_body_entered):
		body_entered.disconnect(_on_body_entered)
	
	if body_exited.is_connected(_on_body_exited):
		body_exited.disconnect(_on_body_exited)

func _on_body_entered(body: Node3D):
	print("body entered")
	if invert: return
	if !(body is PlayerMovementController): return
	
	kill_player()

func _on_body_exited(body: Node3D):
	print("body exited")
	if !invert: return
	if !(body is PlayerMovementController): return
	
	kill_player()
