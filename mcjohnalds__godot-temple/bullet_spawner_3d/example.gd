extends Node3D

const _TARGET_COLOR_LERP_SPEED := 5.0
const _RAY_MAX_DISTANCE := 10000.0
@onready var _bullet_spawner: BulletSpawner3D = %BulletSpawner3D
@onready var _gun: Node3D = %Gun
@onready var _targets: Node3D = %Targets
@onready var _camera: Camera3D = %Camera3D


func _ready() -> void:
	_bullet_spawner.bullet_fired.connect(_on_bullet_fired)


func _process(delta: float) -> void:
	_bullet_spawner.is_shooting = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	for target: BulletSpawner3DExampleTarget in _targets.get_children():
		target.material.albedo_color.s = lerpf(
			target.material.albedo_color.s, 0.0, _TARGET_COLOR_LERP_SPEED * delta
		)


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
	_gun.look_at(pos, Vector3.UP, true)


func _on_bullet_fired(
	tracer: Node3D, impact_effect: Node3D, collision: Dictionary
) -> void:
	add_child(tracer)
	if impact_effect:
		add_child(impact_effect)
	if collision and collision.collider is BulletSpawner3DExampleTarget:
		var target: BulletSpawner3DExampleTarget = collision.collider
		target.material.albedo_color.s = 1.0
