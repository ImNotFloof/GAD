extends Node3D

@export var triggers: Node3D = null
var entities = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if entities > 0:
		triggers.online = true
		
	else:
		triggers.online = false
		
	



func _on_to_press_button_body_entered(body: Node3D) -> void:
	if body.name == 'CharacterBody3D' or body.name == 'RigidBody3D':
		entities += 1

func _on_to_press_button_body_exited(body: Node3D) -> void:
	if body.name == 'CharacterBody3D' or body.name == 'RigidBody3D':
		entities -= 1
