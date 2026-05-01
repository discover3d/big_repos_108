extends Node3D

const _RAY_MAX_DISTANCE := 10000.0
@onready var _turret: Turret3D = %Turret3D
@onready var _camera: Camera3D = %Camera3D


func _ready() -> void:
	_turret.bullet_fired.connect(_on_bullet_fired)


func _process(delta: float) -> void:
	_turret.is_shooting = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


func _input(event: InputEvent) -> void:
	if event is not InputEventMouseMotion:
		return
	var mouse_event: InputEventMouseMotion = event
	var query := PhysicsRayQueryParameters3D.new()
	query.from = _camera.project_ray_origin(mouse_event.position)
	var dir := _camera.project_ray_normal(mouse_event.position)
	query.to = query.from + dir * _RAY_MAX_DISTANCE
	var collision := get_world_3d().direct_space_state.intersect_ray(query)
	var pos: Vector3 = collision.position if collision else query.to
	_turret.target = pos


func _on_bullet_fired(
	tracer: Node3D, impact_effect: Node3D, collision: Dictionary
) -> void:
	add_child(tracer)
	if impact_effect:
		add_child(impact_effect)
