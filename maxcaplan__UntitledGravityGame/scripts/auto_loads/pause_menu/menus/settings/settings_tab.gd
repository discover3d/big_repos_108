class_name SettingsTab
extends MarginContainer

var settings_resource: Settings
var default_settings_resource: Settings

@onready var settings_container = %Settings

const setting_slider = preload("res://scenes/auto_loads/pause_menu/menu_slider.tscn")
const setting_check_box = preload("res://scenes/auto_loads/pause_menu/menu_checkbox.tscn")

@onready var reset_button = %ResetButton

#
# BUILT IN FUNCTIONS
# 

func _ready():
	_connect_signals()

func _exit_tree():
	remove_setting_controls()
	_disconnect_signals()

#
# METHODS
#

# Creates controls for each in game setting in a setting resource
func add_setting_controls(settings: Settings, default_settings: Settings):
	self.settings_resource = settings
	self.default_settings_resource = default_settings
	
	for prop in settings.in_game_settings:
		var control : SettingControl
		if prop.prop_type == SettingMeta.PropType.FLOAT:
			control = _create_slider(prop, settings, default_settings)
		
		elif prop.prop_type == SettingMeta.PropType.BOOL:
			control = _create_check_box(prop, settings, default_settings)
		
		else:
			return
		
		settings_container.add_child(control)
		control.value_changed.connect(_on_control_value_changed)

func remove_setting_controls():
	for child in settings_container.get_children():
		if !(child is SettingControl): continue
		
		if child.value_changed.is_connected(_on_control_value_changed):
			child.value_changed.disconnect(_on_control_value_changed)
		
		settings_container.remove_child(child)
		child.queue_free()
	
	settings_resource = null
	default_settings_resource = null

# Returns a new setting slider given a setting prop a settings resource and a 
# default settings resource
func _create_slider(
	prop: SettingMeta, 
	settings: Settings, 
	default_settings: Settings
	) -> SettingControlSlider:
	
	var slider = setting_slider.instantiate()
	
	slider.setting_prop = prop
	slider.control_name = prop.format_prop_name(prop.name)
	slider.slider_initial_value = default_settings[prop.name]
	slider.slider_value = settings[prop.name]
	slider.slider_range.x = prop.range_min
	slider.slider_range.y = prop.range_max
	slider.slider_step = prop.step
	slider.value_label_multiplier = prop.label_multiplier
	slider.value_label_round = prop.label_round
	slider.leading_zeros_num = prop.label_leading_zeros
	
	return slider

func _create_check_box(
	prop: SettingMeta, 
	settings: Settings, 
	default_settings: Settings
	) -> SettingControlCheckBox:
	
	var check_box = setting_check_box.instantiate()
	
	check_box.setting_prop = prop
	check_box.control_name = prop.format_prop_name(prop.name)
	check_box.control_initial_value = default_settings[prop.name]
	check_box.control_value = settings[prop.name]
	
	return check_box

#
# SIGNAL FUNCTIONS
#

func _connect_signals():
	reset_button.pressed.connect(_on_reset_pressed)

func _disconnect_signals():
	if reset_button.pressed.is_connected(_on_reset_pressed):
		reset_button.pressed.disconnect(_on_reset_pressed)

func _on_reset_pressed():
	for child in settings_container.get_children():
		if !(child is SettingControl): continue
		child.reset_value()

func _on_control_value_changed(value, prop: SettingMeta):
	if !settings_resource: return
	settings_resource[prop.name] = value



