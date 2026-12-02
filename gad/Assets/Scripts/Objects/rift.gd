extends Node3D
@export var next: PackedScene = null
@export var online: bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$Area3D.monitoring = online
	$Portal.visible = online



func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.name == 'CharacterBody3D':
		print("Changed Scene!")
		get_tree().call_deferred("change_scene_to_packed", next)
