@tool
extends CharacterBody3D
class_name BasicNPC3D

enum State { IDLE, WANDER }
@export var footstep_distance := 2.0
@export var step_audio_streams: Array[AudioStream] = []


@export var max_walk_speed := 4.0:
	set(value):
		max_walk_speed = value
		if not is_node_ready():
			await ready
		_nav_agent.max_speed = max_walk_speed


@export var walk_acceleration := 25.0
@export var update_nav_target_cooldown := 0.1
@export var rotate_speed := 8.0
@export var wander_cooldown := 3.0
@export var state := State.IDLE
var nav_target := Vector3.ZERO
var _safe_velocity := Vector3.ZERO
var _footstep_accumulator := 0.0
var _update_nav_target_cooldown_remaining := 0.0
var _wander_cooldown_remaining := 0.0
@onready var _nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var _step_asp: AudioStreamPlayer3D = $StepASP


func _ready() -> void:
	max_walk_speed = max_walk_speed
	if Engine.is_editor_hint():
		return
	_nav_agent.velocity_computed.connect(_on_velocity_computed)


func _physics_process(delta: float) -> void:
	if not _is_nav_map_ready():
		return
	if Engine.is_editor_hint():
		return
	match state:
		State.IDLE:
			pass
		State.WANDER:
			_wander_cooldown_remaining -= delta
			if _wander_cooldown_remaining <= 0.0:
				_wander_cooldown_remaining = wander_cooldown
				var rand_vec := Vector3()
				var radius := 10.0
				rand_vec.x = randf_range(-radius, radius)
				rand_vec.y = randf_range(-radius, radius)
				rand_vec.z = randf_range(-radius, radius)
				nav_target = global_position + rand_vec
	_update_nav_target_cooldown_remaining -= delta
	if _update_nav_target_cooldown_remaining <= 0.0:
		_update_nav_target_cooldown_remaining = update_nav_target_cooldown
		_nav_agent.target_position = nav_target
	if is_on_floor():
		var velocity_xz := velocity * Vector3(1.0, 0.0, 1.0)
		var safe_velocity_xz := _safe_velocity * Vector3(1.0, 0.0, 1.0)
		var new_velocity_xz := velocity_xz.move_toward(
			safe_velocity_xz, walk_acceleration * delta
		)
		velocity.x = new_velocity_xz.x
		velocity.z = new_velocity_xz.z
		velocity.y = 0.0
	else:
		velocity.y -= Util.get_default_gravity() * delta
	scale = Vector3.ONE
	var last_position := global_position
	move_and_slide()
	if is_on_floor():
		_footstep_accumulator -= last_position.distance_to(
			global_position
		)
		if _footstep_accumulator <= 0.0:
			_footstep_accumulator += footstep_distance
			_step_asp.stream = step_audio_streams.pick_random()
			_step_asp.play()
	if velocity.length() > 0.0:
		var target_yaw := atan2(velocity.x, velocity.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, rotate_speed * delta)
	_update_nav_agent_velocity(delta)


func _on_velocity_computed(safe_velocity: Vector3) -> void:
	_safe_velocity = safe_velocity


func _update_nav_agent_velocity(delta: float) -> void:
	var target_velocity_xz: Vector3
	if _nav_agent.is_navigation_finished():
		target_velocity_xz = Vector3.ZERO
	else:
		var next := _nav_agent.get_next_path_position()
		var dir_xz := (
			global_position.direction_to(next)
			* Vector3(1.0, 0.0, 1.0)
		).normalized()
		target_velocity_xz = max_walk_speed * dir_xz
	var velocity_xz := velocity * Vector3(1.0, 0.0, 1.0)
	var next_desired_velocity_xz := velocity_xz.move_toward(
		target_velocity_xz, walk_acceleration * delta
	)
	_nav_agent.velocity = (
		next_desired_velocity_xz + velocity.y * Vector3(0.0, 1.0, 0.0)
	)


func _is_nav_map_ready() -> bool:
	var map_iteration_id := NavigationServer3D.map_get_iteration_id(
		_nav_agent.get_navigation_map()
	)
	return map_iteration_id > 0
