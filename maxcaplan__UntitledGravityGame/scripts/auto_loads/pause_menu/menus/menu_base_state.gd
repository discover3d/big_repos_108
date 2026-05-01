extends State
class_name MenuBaseState

func enter():
	super()
	if "visible" in self: self.visible = true

func exit():
	if "visible" in self: self.visible = false

func _enter_tree():
	if "visible" in self: self.visible = false
