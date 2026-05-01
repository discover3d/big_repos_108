extends CanvasLayer

@onready var menus : StateMachine = %Menus

func show_menu():
	visible = true
	if menus: menus.change_state(menus.initial_state)

func hide_menu():
	visible = false
