extends StateMachine

func change_state(new_state: State):
	super(new_state)

func _input(_event):
	pass

func _unhandled_input(event):
	if not current_state:
		return
	
	current_state.input(event)
