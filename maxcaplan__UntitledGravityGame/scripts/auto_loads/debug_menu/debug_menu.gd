extends Control

@onready var draw_player_debug: DebugMenuSetting = %DrawPlayerDebug
@onready var draw_gravity_fields: DebugMenuSetting = %DrawGravityFields
@onready var draw_active_gravity_field: DebugMenuSetting = %DrawActiveGravityField

func _ready():
	visible = false
	update_settings()
	_connect_signals()

func _exit_tree():
	_disconnect_signals()

func _process(_delta):
	if Input.is_action_just_pressed("debug_menu_toggle"):
		visible = !visible
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if visible else Input.MOUSE_MODE_CAPTURED

func update_settings():
	draw_player_debug.button_pressed = DebugManager.draw_player_debug
	draw_gravity_fields.button_pressed = DebugManager.draw_gravity_fields
	draw_active_gravity_field.button_pressed = DebugManager.draw_active_gravity_field

func _connect_signals():
	DebugManager.debug_setting_changed.connect(_on_debug_setting_changed)
	
	draw_player_debug.button_toggled.connect(_on_draw_player_debug_toggled)
	draw_gravity_fields.button_toggled.connect(_on_draw_gravity_fields_toggled)
	draw_active_gravity_field.button_toggled.connect(_on_draw_active_gravity_field_toggled)

func _disconnect_signals():
	if DebugManager.debug_setting_changed.is_connected(_on_debug_setting_changed):
		DebugManager.debug_setting_changed.disconnect(_on_debug_setting_changed)
	
	if draw_player_debug.button_toggled.is_connected(_on_draw_player_debug_toggled):
		draw_player_debug.button_toggled.disconnect(_on_draw_player_debug_toggled)
		
	if draw_gravity_fields.button_toggled.is_connected(_on_draw_gravity_fields_toggled):
		draw_gravity_fields.button_toggled.disconnect(_on_draw_gravity_fields_toggled)
		
	if draw_active_gravity_field.button_toggled.is_connected(_on_draw_active_gravity_field_toggled):
		draw_active_gravity_field.button_toggled.disconnect(_on_draw_active_gravity_field_toggled)
		

func _on_debug_setting_changed():
	update_settings()

func _on_draw_player_debug_toggled(button_toggled: bool):
	DebugManager.draw_player_debug = button_toggled

func _on_draw_gravity_fields_toggled(button_toggled: bool):
	DebugManager.draw_gravity_fields = button_toggled

func _on_draw_active_gravity_field_toggled(button_toggled: bool):
	DebugManager.draw_active_gravity_field = button_toggled
