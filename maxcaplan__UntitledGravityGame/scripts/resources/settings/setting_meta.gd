# Meta data for setting property on settings resource
class_name SettingMeta
extends Object

# Name of the settings property
var name : StringName

var prop_type : PropType

# Range for value of setting
var range_min : float = 0.
var range_max : float = 1.

# If greater than 0, value of property will be rounded to nearest step increment 
var step : float = 0.

# Setting label settings
var label_multiplier : float = 1.
var label_round : bool = false
var label_leading_zeros : int = 1

enum PropType {
	INT,
	FLOAT,
	BOOL,
}

#
# BUILT IN FUNCTIONS
#

func _init(
	name: StringName, 
	prop_type: PropType,
	range_min : float = 0.,
	range_max : float = 1.,
	step : float = 0.,
	label_multiplier : float = 1.,
	label_round : bool = false,
	label_leading_zeros : int = 1
	):
	
	self.name = name
	self.prop_type = prop_type
	self.range_min = range_min
	self.range_max = range_max
	self.step = step
	self.label_multiplier = label_multiplier
	self.label_leading_zeros = label_leading_zeros

#
# METHODS
#

func format_prop_name(name: String) -> String:
	return name.replace("_", " ").to_pascal_case()

