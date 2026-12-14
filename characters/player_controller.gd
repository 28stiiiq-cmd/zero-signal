extends CharacterBody3D

var yaw := 0.0
var elevation := 0.60
var sensitivity := 1.0
var camera := Camera3D.new()
var axis := Vector2.ZERO
var move_finger := -1
var look_finger := -1
var model := Node3D.new()
var limbs: Array[Node3D] = []
var phase := 0.0
var stride := 0.0
var reach := 0.0

func _ready():
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.height = 1.8
	shape.radius = 0.32
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)
	add_child(model)
	# Articulated blockout. Local forward is -Z.
	var coat = "203954"
	var dark = "11192e"
	var trim = "ffb648"
	part(model,Vector3(0,1.08,0),Vector3(0.52,0.64,0.31),coat)
	part(model,Vector3(0,0.85,0),Vector3(0.54,0.12,0.34),dark)
	part(model,Vector3(0,1.36,0),Vector3(0.58,0.13,0.38),trim)
	part(model,Vector3(0,1.58,0),Vector3(0.4,0.4,0.38),"e4aa80")
	part(model,Vector3(0,1.76,0),Vector3(0.47,0.2,0.45),dark)
	part(model,Vector3(0,1.6,0.13),Vector3(0.45,0.23,0.18),dark)
	part(model,Vector3(0,1.09,0.17),Vector3(0.35,0.4,0.12),dark)
	part(model,Vector3(0,1.13,0.24),Vector3(0.23,0.048,0.025),trim).rotation.z = 0.55
	for side in [-1,1]:
		part(model,Vector3(side*0.102,1.58,-0.196),Vector3(0.066,0.04,0.025),dark)
		part(model,Vector3(side*0.17,1.78,-0.14),Vector3(0.15,0.28,0.19),dark).rotation.z = side*0.26
		var leg := Node3D.new()
		leg.position = Vector3(0.137*side,0.82,0)
		model.add_child(leg)
		part(leg,Vector3(0,-0.37,0),Vector3(0.21,0.72,0.24),dark)
		part(leg,Vector3(0,-0.725,-0.04),Vector3(0.23,0.18,0.34),"29374a")
		var arm := Node3D.new()
		arm.position = Vector3(0.35*side,1.33,0)
		model.add_child(arm)
		part(arm,Vector3(0,-0.23,0),Vector3(0.162,0.54,0.25),coat if side == 1 else dark)
		part(arm,Vector3(0,-0.16,0),Vector3(0.17,0.09,0.26),trim)
		part(arm,Vector3(0,-0.54,0),Vector3(0.15,0.17,0.2),dark)
		limbs.append_array([leg,arm])
	add_child(camera)
	camera.current = true
	camera.fov = 58
	aim()

func part(parent: Node3D, pos: Vector3, dims: Vector3, color: String):
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dims
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	box.material = material
	mesh.mesh = box
	mesh.position = pos
	parent.add_child(mesh)
	return mesh

func aim():
	var offset := Vector3(0,sin(elevation),cos(elevation)).rotated(Vector3.UP,yaw)
	camera.position = Vector3.UP*0.92+offset*4.85
	camera.look_at(global_position+Vector3.UP*0.92)

func orbit(delta: Vector2):
	yaw = wrapf(yaw-delta.x*0.005*sensitivity,-PI,PI)
	elevation = clampf(elevation+delta.y*0.004*sensitivity,0.28,1.12)
	aim()

func touch(event: InputEvent, center: Vector2) -> bool:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.distance_to(center) < 121 and move_finger == -1:
				move_finger = event.index
			elif event.position.x > get_viewport().get_visible_rect().size.x*0.4 and look_finger == -1:
				look_finger = event.index
		else:
			if event.index == move_finger:
				move_finger = -1
				axis = Vector2.ZERO
				return true
			if event.index == look_finger:
				look_finger = -1
				return true
	if event.index == move_finger:
		axis = ((event.position-center)/76.0).limit_length()
		return true
	if event.index == look_finger:
		if event is InputEventScreenDrag:
			orbit(event.relative)
		return true
	return false

func stop():
	axis = Vector2.ZERO
	velocity = Vector3.ZERO
	move_finger = -1
	look_finger = -1

func step(delta: float, active: bool):
	if active:
		var direction := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
		direction += Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
		direction = (direction+axis).limit_length()
		if direction.length() < 0.12: direction = Vector2.ZERO
		var motion = Vector3(direction.x,0,direction.y).rotated(Vector3.UP,yaw)
		velocity = velocity.move_toward(motion*3.65,delta*24)
		velocity.y = -0.5
		move_and_slide()
		velocity.y = 0
		if motion.length() > 0.1:
			model.rotation.y = lerp_angle(model.rotation.y,atan2(-motion.x,-motion.z),minf(delta*14,1))
	stride = move_toward(stride,velocity.length()/3.65,delta*6)
	phase += delta*(6.5+stride*5)
	model.position.y = abs(sin(phase))*0.055*stride
	for i in limbs.size():
		limbs[i].rotation.x = sin(phase)*0.63*stride*(1 if i in [0,3] else -1)
	reach = maxf(0,reach-delta)
	limbs[3].rotation.x += sin(reach*PI/0.55)*1.2
