extends Node3D

@onready var _player: KinematicFpsController = (
	$KinematicFpsController
)


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_player.bullet_fired.connect(_on_bullet_fired)


func _on_bullet_fired(
	tracer: Node3D, impact_effect: Node3D, collision: Dictionary
) -> void:
	add_child(tracer)
	if impact_effect:
		add_child(impact_effect)
