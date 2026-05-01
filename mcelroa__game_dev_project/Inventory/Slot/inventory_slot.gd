extends Control

@onready var item_button = $ItemButton
@onready var details_panel = $DetailsPanel
@onready var usage_panel = $UsagePanel
@onready var item_qty = $OuterBorder/MarginContainer/InnerBorder/ItemQty
@onready var item_icon = $ItemIcon
@onready var name_label = $DetailsPanel/MarginContainer/NameLabel
@onready var type_label = $DetailsPanel/MarginContainer/TypeLabel
@onready var effect_label = $DetailsPanel/MarginContainer/EffectLabel


var item = null

func set_empty():
	item_icon.texture = null
	item_qty.text = ''

func set_item(new_item):
	item = new_item
	item_qty.text = str(item['quantity'])
	item_icon.texture = item['texture']
	name_label.text = item['name']
	type_label.text = item ['type']
	if item['effect'] != '':
		effect_label.text = item['effect']
	else:
		effect_label.text = ''
	

func _on_item_button_mouse_entered():
	if item != null:
		details_panel.visible = true
		usage_panel.visible = false


func _on_item_button_mouse_exited():
	details_panel.visible = false


func _on_item_button_pressed():
	if item != null:
		details_panel.visible = false
		usage_panel.visible = !usage_panel.visible


func _on_dropbutton_pressed():
	if item != null:
		var drop_position = Global.player_node.global_position
		var drop_offset = Vector2(0, 15)
		drop_offset = drop_offset.rotated(randf_range(0, TAU))
		Global.drop_item(item, drop_position + drop_offset)
		Global.remove_item(item['type'], item['effect'])
		usage_panel.visible = false
