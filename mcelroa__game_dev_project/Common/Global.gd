extends Node

@onready var inventory_slot_scene = preload('res://Inventory/Slot/inventory_slot.tscn')

signal inventory_updated

var inventory = []

var player_node: Node = null

# Called when the node enters the scene tree for the first time.
func _ready():
	inventory.resize(30)

#set reference to player node
func set_player_reference(player):
	player_node = player

#add item to inventory
func add_item(item):
	for i in range(inventory.size()):
		if inventory[i] != null and inventory[i]['type'] == item['type'] and inventory[i]['effect'] == item['effect']:
			inventory[i]['quantity'] += item['quantity']
			inventory_updated.emit()
			print('item added')
			return true
		elif inventory[i] == null:
			inventory[i] = item
			inventory_updated.emit()
			print('item added')
			return true
	return false

# remove item from inventory
func remove_item(item_type, item_effect):
	for i in range(inventory.size()):
		if inventory[i] != null and inventory[i]['type'] == item_type and inventory[i]['effect'] == item_effect:
			inventory[i]['quantity'] -= 1
			if inventory[i]['quantity'] <= 0:
				inventory[i] = null
			inventory_updated.emit()
			return true
	return false

# drop item into world
func drop_item(item_data, drop_position):
	var item_scene = load("res://Inventory/Item/InventoryItem.tscn")
	var item_instance = item_scene.instantiate()
	item_instance.set_item_data(item_data)
	item_instance.global_position = drop_position
	get_tree().current_scene.add_child(item_instance)
