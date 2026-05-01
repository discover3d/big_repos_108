extends Node3D

@onready var _npc_1: BasicNPC3D = $NPC1


func _ready() -> void:
	for child in get_children():
		if child is StaticBody3D:
			var body: StaticBody3D = child
			body.input_event.connect(_on_static_body_input_event)


func _on_static_body_input_event(
	camera: Node,
	event: InputEvent,
	pos: Vector3,
	normal: Vector3,
	shape_idx: int,
) -> void:
	if event is not InputEventMouseButton:
		return
	var mouse_event: InputEventMouseButton = event
	if (
		not mouse_event.pressed
		or not mouse_event.button_index == MOUSE_BUTTON_LEFT
	):
		return
	_npc_1.nav_target = pos
