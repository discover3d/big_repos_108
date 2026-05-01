class_name GraphicsSettings
extends Settings

@export var fullscreen := false:
	set(value):
		fullscreen = value
		emit_changed()

#
# BUILT IN FUNCTIONS
#

func _get_class():
	return "GraphicsSettings"

func _init():
	in_game_settings = [
		SettingMeta.new(&"fullscreen", SettingMeta.PropType.BOOL)
	]
