class_name DebugManagerSingleton
extends Node

# Player debug values
var draw_player_debug := false:
	set(value):
		draw_player_debug = value
		debug_setting_changed.emit()

# Gravity field debug values
var draw_gravity_fields := false:
	set(value):
		draw_gravity_fields = value
		debug_setting_changed.emit()

var draw_active_gravity_field := false:
	set(value):
		draw_active_gravity_field = value
		debug_setting_changed.emit()

signal debug_setting_changed
