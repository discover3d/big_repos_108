extends CharacterBody2D

@export var speed = 80

@onready var animated_sprite = $AnimatedSprite2D
@onready var inventory_ui = $InventoryUI
@onready var interact_ui = $InteractUI

func _ready():
	Global.set_player_reference(self)


func _physics_process(_delta):
	get_input()
	move_and_slide()
	update_animation()


func get_input():
	var input_direction = Input.get_vector("left", "right", "up", "down")
	velocity = input_direction * speed


func update_animation():
	if velocity == Vector2.ZERO:
		animated_sprite.play("idle")
	else:
		if velocity.x > 0:
			animated_sprite.flip_h = false
			animated_sprite.play("walk")
		else:
			animated_sprite.flip_h = true
			animated_sprite.play("walk")

func _input(event):
	if Input.is_action_just_pressed('toggle_inventory'):
		inventory_ui.visible = !inventory_ui.visible
