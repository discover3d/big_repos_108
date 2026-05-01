class_name SettingControl
extends HBoxContainer

var reset_visible: bool = false:
	set(value):
		reset_visible = value
		if reset_button: reset_button.visible = reset_visible
		if reset_spacer: reset_spacer.visible = !reset_visible
	get:
		return reset_visible

var setting_prop: SettingMeta

@onready var name_label: Label = %NameLabel
@onready var reset_button: BaseButton = %ResetButton
@onready var reset_spacer = %ResetSpacer

signal value_changed(value, prop: SettingMeta)

func reset_value():
	pass

func format_label_text(
	value: float, 
	leading_zeros: int = 1, 
	round_label := true,
	multiplier := 1
	) -> String:
	var format_string = "%0" + str(leading_zeros) + "d"
	var label_num = value * multiplier
	if round_label: roundi(label_num)
	
	return format_string % label_num
