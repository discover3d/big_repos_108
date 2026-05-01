class_name PlayerCameraSettings
extends Settings

@export var sensitivity : float = 50.0:
	set(value):
		sensitivity = value
		emit_changed()
	
@export var fov : float = 90.0:
	set(value):
		fov = value
		emit_changed()

#
# BUILT IN FUNCTIONS
#

func _get_class():
	return "PlayerCameraSettings"

func _init():
	in_game_settings = [
		SettingMeta.new(&"sensitivity", SettingMeta.PropType.FLOAT, 1., 100., 1., 1., true, 3),
		SettingMeta.new(&"fov", SettingMeta.PropType.FLOAT, 30., 110., 1., 1., true, 3)
	]
