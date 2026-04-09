extends Button

func _ready():
	# Connect the 'pressed' signal of this button to the local function
	self.pressed.connect(_on_self_pressed)

func _on_self_pressed():
	# This closes the application immediately
	get_tree().quit()
