extends Area3D
class_name PlayerGravityController

@export var entered_fields: Array[GravityField]
@export var active_field: GravityField:
	set(value):
		if active_field:
			active_field.debug_draw_color = GravityField.DEFAULT_DEBUG_DRAW_COLOR
		
		active_field = value

@export var active_field_name: String = "N/A":
	set(_value): 
		return
	get:
		if active_field:
			return active_field.name
		else:
			return "N/A"
		

@export var active_priority: int = -1
@export var active_group: int = -1

@export var heighest_field_priority_index := -1

var grav_dir := Vector3.DOWN

#
# BUILT IN FUNCTIONS
#

func _ready():
	_connect_signals()

func _physics_process(_delta):
	# If in gravity field(s) update gravity field and active field
	if entered_fields:
		active_field = get_active_field(
			entered_fields, 
			global_position, 
			heighest_field_priority_index
			) 
		
		if !active_field.disabled:
			grav_dir = active_field.get_gravity_dir_global(global_position)

func _process(_delta):
	# Draw active gravity field in active color if debug setting on
	if DebugManager.draw_active_gravity_field:
		if active_field and !active_field.disabled:
			active_field.debug_draw_color = GravityField.ACTIVE_DEBUG_DRAW_COLOR
			if !active_field.debug:
				active_field.debug_draw()

#
# METHODS
#

# Returns the a field from an array of fields that is most suitable to be active
func get_active_field(
	fields: Array[GravityField], 
	global_position: Vector3,
	heighest_field_priority_index: int = -1
	) -> GravityField:
	# Get all fields with the heighest priority
	var heighest_priority_fields = _get_heighest_priority_fields(
		fields,
		heighest_field_priority_index
		)
	
	# Return first index if array only has one element
	if heighest_priority_fields.size() == 1:
		return heighest_priority_fields[0]
	
	# Sort fields from last entered to first entered
	heighest_priority_fields.sort_custom(
		func(a, b): return a.entered_timestamp > b.entered_timestamp
		)
	
	# Return the last entered field if it is not in a group
	if heighest_priority_fields[0].gravity_group < 0:
		return heighest_priority_fields[0]
	
	# Return the closest field in the last entered fields' group
	else:
		var group_number = heighest_priority_fields[0].gravity_group
		var closest : GravityField
		var closest_dist : float
		for field in heighest_priority_fields:
			if field.gravity_group != group_number: 
				continue
			
			if !closest:
				closest = field
				closest_dist = global_position.distance_to(field.global_position)
				continue
			
			var dist = global_position.distance_to(field.global_position)
			
			if dist < closest_dist:
				closest = field
				closest_dist = dist
		
		return closest

# Aligns a given transform to a gravity direction so that the it's upward axis
# is opposite of the gravity direction. 
# Returns aligned and orthonormalized transform
func align_transform_to_grav_dir(transform: Transform3D) -> Transform3D:
	transform.basis.y = -grav_dir
	transform.basis.x = -transform.basis.z.cross(-grav_dir)
	transform.basis = transform.basis.orthonormalized()
	return transform

# Gets the gravity direction from the closest gravity field in array of fields
# Returns normalized gravity direction vector
func get_gravity_dir(fields: Array[GravityField], global_position: Vector3) -> Vector3:
	if fields.size() == 0:
		active_field = fields[0]
		return fields[0].get_gravity_dir_global(global_position)
	
	var closest_field : GravityField = fields[0]
	var closest_dist = global_position.distance_to(fields[0].global_position)
	
	for i in range(fields.size()):
		if i == 0: continue
		
		var dist = global_position.distance_to(fields[i].global_position)
		if dist < closest_dist:
			closest_dist = dist
			closest_field = fields[i]
	
	active_field = closest_field
	return closest_field.get_gravity_dir_global(global_position)

# Returns all fields with the heighest priority in an array of fields.
func _get_heighest_priority_fields(
	fields: Array[GravityField],
	heighest_priority_field_index: int = -1
	) -> Array[GravityField]:
	var heighest_priority := -1
	if heighest_priority_field_index >= 0:
		if heighest_priority_field_index < fields.size():
			heighest_priority = fields[heighest_priority_field_index].gravity_priority
	
	var heighest_priority_fields: Array[GravityField] = []
	
	for field in fields:
		if field.gravity_priority < heighest_priority: 
			continue
		
		if field.gravity_priority == heighest_priority:
			heighest_priority_fields.append(field)
			continue
		
		if field.gravity_priority > heighest_priority:
			heighest_priority_fields.clear()
			heighest_priority_fields.append(field)
			heighest_priority = field.gravity_priority
	
	return heighest_priority_fields

# Returns the index for the field with the heighest gravity priority in an array
# of fields
func _get_heighest_priority_index_in_fields(fields: Array[GravityField]) -> int:
	var priority = -1
	var index = 0
	for i in range(fields.size()):
		if fields[i].priority < priority:
			continue
		priority = fields[i].priority
		index = i
	
	return index

#
# SIGNAL FUNCTIONS
#

func _connect_signals():
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _disconnect_signals():
	if area_entered.is_connected(_on_area_entered):
		area_entered.disconnect(_on_area_entered)
	
	if area_exited.is_connected(_on_area_exited):
		area_exited.disconnect(_on_area_exited)

func _on_area_entered(area: Area3D):
	if !(area is GravityField): return
	
	area.entered_timestamp = Time.get_ticks_msec()
	entered_fields.append(area)
	
	# If no heighest priority, set index to own
	if heighest_field_priority_index < 0:
		heighest_field_priority_index = entered_fields.size() - 1
		return
	
	var heighest_priority = -1
	if heighest_field_priority_index < entered_fields.size():
		heighest_priority = entered_fields[heighest_field_priority_index].gravity_priority
	
	if area.gravity_priority > heighest_priority:
		heighest_field_priority_index = entered_fields.size() - 1
		return

func _on_area_exited(area: Area3D):
	if !(area is GravityField): return
	
	var find_index = entered_fields.find(area)
	if find_index >= 0: 
		entered_fields.pop_at(find_index)
	
	# Get new index for heighest priority field if removed field was heighest
	if find_index == heighest_field_priority_index:
		heighest_field_priority_index = _get_heighest_priority_index_in_fields(entered_fields)
