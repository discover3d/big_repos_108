extends Node
class_name StateMachine

@export var initial_state : State

var current_state : State
var states : Dictionary = {}

# Changes the current state to a new state
func change_state(new_state: State) -> void:
	if current_state == new_state:
		return

	if current_state:
		current_state.exit()

	current_state = new_state
	current_state.enter()

# Get all child state nodes and connect transition signal
func get_child_states() -> Dictionary:
	var child_states: Dictionary = {}
	
	for child in get_children():
		if child is State:
			child_states[child.name] = child
			child.Transitioned.connect(_on_child_transition)
	
	return child_states

func _ready():
	states = get_child_states()
	change_state(initial_state)

func _process(delta):
	if not current_state:
		return
	
	current_state.update(delta)

func _physics_process(delta):
	if not current_state:
		return
	
	current_state.physics_update(delta)

func _input(event):
	if not current_state:
		return
	
	current_state.input(event)

func _on_child_transition(state: State, new_state: State):
	if state != current_state:
		return
	
	if !states.has(new_state.name):
		return
	
	change_state(new_state)
