extends CharacterBody3D

var yaw := 0.0
var min_pitch := .08
var elevation := 0.32
var sensitivity := 1.0
var camera := preload("res://cinematics/portrait.gd").new()
var axis := Vector2.ZERO
var move_finger := -1
var look_finger := -1
var model = preload("res://assets/models/kai.scn").instantiate()
var pose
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
	pose = preload("res://characters/pose.gd").new(model)
	add_child(camera)
	camera.current = true
	camera.fov = 54
	aim()

func aim():
	var offset := Vector3(0,sin(elevation),cos(elevation)).rotated(Vector3.UP,yaw)
	camera.position = Vector3.UP*1.04+offset*4.02
	camera.look_at(global_position+Vector3.UP*1.04)

func orbit(delta: Vector2):
	yaw = wrapf(yaw-delta.x*0.005*sensitivity,-PI,PI)
	elevation = clampf(elevation+delta.y*0.004*sensitivity,min_pitch,1.08)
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
	reach = maxf(0,reach-delta)
	pose.animate(delta,velocity.length()/3.65,reach)
	if in_portrait: camera.step_shot(delta)

var in_portrait := false
var previous_facing := 0.0

func portrait(enabled: bool, key := "", speaker := "", text := ""):
	if enabled:
		if not in_portrait:
			previous_facing = model.rotation.y
			model.rotation.y = 0.16
		in_portrait = true
		if camera.cue != key:
			var tension = 1.0 if speaker == "signal" else (.35 if speaker == "client" else 0.0)
			camera.frame(key,tension)
			pose.react(key,speaker,text,tension)
	elif in_portrait:
		in_portrait = false
		pose.react("","","",0.0)
		model.rotation.y = previous_facing
		camera.release_shot()
		aim()
