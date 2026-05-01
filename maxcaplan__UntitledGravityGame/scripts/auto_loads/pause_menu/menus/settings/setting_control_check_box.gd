class_name SettingControlCheckBox
extends SettingControl

@export var control_name: String = "name":
	set(value):
		if name_label: name_label.text = value + ":"
		control_name = value

@export var control_initial_value: bool = false:
	set(value):
		control_initial_value = value
		reset_visible = control_initial_value != control_value

@export var control_value: bool = false:
	set(value):
		control_value = value
		if check_box:
			check_box.button_pressed = value
		
		reset_visible = control_initial_value != control_value

@onready var check_box : CheckBox = %CheckBox

#
# BUILT IN FUNCTIONS
#

func _ready():
	_init_check_box()
	_connect_signals()

func _exit_tree():
	_disconnect_signals()

func reset_value():
	control_value = control_initial_value

#
# METHODS
#

func _init_check_box():
	name_label.text = control_name + ":"
	check_box.button_pressed = control_value

#
# SIGNAL FUNCTIONS
#

func _connect_signals() -> void:
	reset_button.pressed.connect(_on_reset_pressed)
	check_box.toggled.connect(_on_check_box_toggled)

func _disconnect_signals() -> void:
	if reset_button.pressed.is_connected(_on_reset_pressed):
		reset_button.pressed.disconnect(_on_reset_pressed)
	
	if check_box.toggled.is_connected(_on_check_box_toggled):
		check_box.toggled.disconnect(_on_check_box_toggled)

func _on_reset_pressed() -> void:
	control_value = control_initial_value

func _on_check_box_toggled(value: bool) -> void:
	control_value = value
	value_changed.emit(value, setting_prop)



