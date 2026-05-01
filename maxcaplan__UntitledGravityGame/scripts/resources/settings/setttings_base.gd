class_name Settings
extends Resource

var in_game_settings: Array[SettingMeta]

#
# BUILT IN FUNCTIONS
#

func _get_class():
	return "Settings"

func update_in_game_settings_from_resource(settings: Settings):
	if !(self._get_class() == settings._get_class()):
		printerr("Can't update settings class %s with settings of class %s" % [self._get_class(), settings._get_class()])
		return
	
	for prop in settings.in_game_settings:
		self[prop.name] = settings[prop.name]
