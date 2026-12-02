extends CharacterBody3D

#to be changed
var aim = true
var holding = false
var object = null
#I have an idea on how to implement what you want out of the movement. See the README.txt in the root folder

const SENSITIVITY = 0.15 #Uses degrees instead of radians per call
const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const selfMass = 80

#controls how "slippery" the movement is, yay!
var slip = 0.25

@onready var head = $head
@onready var camera = $head/Camera3D
@onready var hold = $head/Camera3D/SpringArm3D
@onready var raycast = %Interact

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent):
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY * (PI / 180))
		camera.rotate_x(-event.relative.y * SENSITIVITY * (PI / 180))
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		aim = false
		velocity += get_gravity() * delta
	
	if is_on_floor():
		aim = true

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if aim == true or get_parent().get_meta('legacyMovement'):
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, slip)
			velocity.z = move_toward(velocity.z, 0, slip)
	
		
	move_and_slide()
	#Checks for pushable objects upon collision
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if "pushable" in collider.get_meta_list():
			if collider.get_meta("pushable"):
				var dir = -collision.get_normal()
				dir.y = 0
				collider.apply_central_impulse(dir * selfMass)
	
	
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if raycast.is_colliding():
			print(raycast.get_collider().get_meta_list())
			if "liftable" in raycast.get_collider().get_meta_list():
				print('Tried')
				if raycast.get_collider().get_meta('liftable'):
					print('Hi')
					holding = true
					object = raycast.get_collider()
					object.gravity_scale = 0.0
					raycast.add_exception(object)
					hold.add_excluded_object(object)
					object.reparent(hold)
					object.position = $head/Camera3D/SpringArm3D/Marker3D.position
	if event.is_action_released("interact"):
		if holding == true:
			raycast.remove_exception(object)
			object.gravity_scale = 1
			hold.remove_excluded_object(object)
			object.reparent(get_tree().current_scene)
			object = null
			holding = false


func _interact():
	pass
