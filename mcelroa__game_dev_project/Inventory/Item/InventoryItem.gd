extends Node2D

# item data
@export var item_name: String
@export var item_type: String
@export var item_effect: String
@export var item_texture: Texture2D

var player_in_range: bool = false

func _ready():
	pass

func _process(delta):
	if player_in_range and Input.is_action_just_pressed("pickup"):
		pickup_item()

# pickup item
func pickup_item():
	var item = {
		'name': item_name,
		'type': item_type,
		'effect': item_effect,
		'texture': item_texture,
		'quantity': 1
	}
	
	if Global.player_node:
		Global.add_item(item)
		self.queue_free()

# Sets the item's dictionary data
func set_item_data(data):
	item_type = data["type"]
	item_name = data["name"]
	item_effect = data["effect"]
	item_texture = data["texture"]

# player walks into range
func _on_area_2d_body_entered(body):
	if body.is_in_group('player'):
		player_in_range = true
		body.interact_ui.visible = true


#player walks out of range
func _on_area_2d_body_exited(body):
	if body.is_in_group('player'):
		player_in_range = false
		body.interact_ui.visible = false
