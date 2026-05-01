@tool
class_name DebugMenuSetting
extends HBoxContainer

@export var label_text := "Setting":
	set(value):
		if label:
			label.text = value
		label_text = value

@export var button_pressed := false:
	set(value):
		if button:
			button.button_pressed = value
		button_pressed = value

@onready var label: Label = %Label
@onready var button: CheckButton = %CheckButton

signal button_toggled(button_pressed: bool)

func _ready():
	if label:
		label.text = label_text
	if button:
		button.button_pressed = button_pressed
	
	_connect_signals()

func _exit_tree():
	_disconnect_signals()

func _connect_signals():
	button.toggled.connect(_on_button_toggled)

func _disconnect_signals():
	if button.toggled.is_connected(_on_button_toggled):
		button.toggled.disconnect(_on_button_toggled)

func _on_button_toggled(button_pressed: bool):
	button_toggled.emit(button_pressed)
