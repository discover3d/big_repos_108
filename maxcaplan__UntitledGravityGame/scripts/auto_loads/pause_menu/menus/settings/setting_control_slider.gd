class_name SettingControlSlider
extends SettingControl

@export var control_name: String = "name":
	set(value):
		control_name = value
		if name_label: 
			name_label.text = value + ":"

@export var slider_initial_value: float = 0:
	set(value):
		slider_initial_value = value
		
		reset_visible = is_step_dif(
			slider_initial_value, 
			slider_value, 
			slider_step)

@export var slider_value: float = 0:
	set(value):
		slider_value = value 
		if slider: 
			slider.value = value
		
		reset_visible = is_step_dif(
			slider_initial_value, 
			slider_value, 
			slider_step)

@export var slider_range : Vector2 = Vector2(0, 100):
	set(value):
		slider_range = value
		if slider: 
			slider.min_value = value.x
			slider.max_value = value.y

@export var slider_step : float = 1:
	set(value):
		slider_step = value
		if slider: slider.step = value

@export var value_label_multiplier := 1
@export var value_label_round := true
@export var leading_zeros_num := 1 

@onready var value_label: Label = %ValueLabel
@onready var slider: Slider = %Slider

#
# BUILT IN FUNCTIONS
#

func _ready():
	init_slider()
	_connect_signals()

func _exit_tree():
	_disconnect_signals()

func reset_value():
	slider_value = slider_initial_value

#
# METHODS
#

func init_slider():
	name_label.text = control_name + ":"
	
	slider.min_value = slider_range.x
	slider.max_value = slider_range.y
	slider.step = slider_step
	slider.value = slider_value
	
	value_label.text = format_label_text(
		slider_value, 
		leading_zeros_num, 
		value_label_round,
		value_label_multiplier
		)

# checks if two values are within a step value of eachother
func is_step_dif(a, b, step) -> bool:
	return abs(a - b) >= abs(step)

#
# SIGNAL FUNCTIONS
#

func _connect_signals() -> void:
	slider.value_changed.connect(_on_slider_value_changed)
	reset_button.pressed.connect(_on_reset_pressed)

func _disconnect_signals() -> void:
	if slider.value_changed.is_connected(_on_slider_value_changed):
		slider.value_changed.disconnect(_on_slider_value_changed)
	if reset_button.pressed.is_connected(_on_reset_pressed):
		reset_button.pressed.disconnect(_on_reset_pressed)

func _on_slider_value_changed(value: float) -> void:
	slider_value = value
	value_label.text = format_label_text(
		slider_value, 
		leading_zeros_num, 
		value_label_round,
		value_label_multiplier
		)
	
	value_changed.emit(value, setting_prop)

func _on_reset_pressed() -> void:
	slider_value = slider_initial_value
	


