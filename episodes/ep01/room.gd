extends Node3D

const Interaction = preload("res://systems/interaction_component.gd")
const Player = preload("res://characters/player_controller.gd")
const CYAN = "47ffe6"
const GOLD = "ffb44d"
var player := Player.new()
var points := []
var walls := {}
var materials := {}

func _ready():
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("091626")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("b4d2ff")
	env.environment.ambient_light_energy = 0.72
	add_child(env)
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55,-30,0)
	light.light_energy = 1.0
	add_child(light)
	box(0,-0.16,0,9.3,0.32,7.3,"273751",true)
	for i in range(-4,5): box(i,0.003,0,0.018,0.006,7,"101928")
	for i in range(-3,4): box(0,0.003,i,9,0.006,0.018,"101928")
	for side in [-1,1]:
		var longwall = box(0,1.7,3.55*side,9,3.4,0.18,"172841",true)
		walls[longwall] = Vector3(0,0,side)
		var shortwall = box(4.55*side,1.7,0,0.18,3.4,7.3,"192844",true)
		walls[shortwall] = Vector3(side,0,0)
		for y in [0.19,3.06]:
			var tone = "385271" if y < 1 else "49bbb9"
			box(0,y-1.7,-0.105*side,9,0.044,0.02,tone,false,longwall)
			box(-0.105*side,y-1.7,0,0.02,0.044,7,tone,false,shortwall)
		box(0,0.065,3.46*side,9,0.13,0.09,"426482")
		box(4.46*side,0.065,0,0.09,0.13,7,"426482")
	furnish()
	add_child(player)
	update_walls()

func furnish():
	pass

func box(x,y,z,w,h,d,hex:String,solid=false,parent:Node3D=self) -> Node3D:
	var node = StaticBody3D.new() if solid else Node3D.new()
	parent.add_child(node)
	node.position = Vector3(x,y,z)
	var dims = Vector3(w,h,d)
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = dims
	mesh.mesh = shape
	if not materials.has(hex):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(hex)
		if hex in [CYAN,GOLD]:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[hex] = mat
	mesh.material_override = materials[hex]
	node.add_child(mesh)
	if solid:
		var col := CollisionShape3D.new()
		var bounds := BoxShape3D.new()
		bounds.size = dims
		col.shape = bounds
		node.add_child(col)
	return node

func wall(normal: Vector3):
	return walls.find_key(normal)

func update_walls():
	var p = player.camera.global_position
	for node in walls:
		var n = walls[node]
		node.visible = p.dot(n) < node.position.dot(n)-0.25

func point(key: String,x,y,z,radius=1.65):
	var spot = Interaction.new()
	spot.key = key
	spot.position = Vector3(x,y,z)
	spot.radius = radius
	add_child(spot)
	points.append(spot)

func nearest():
	var found = null
	var distance := INF
	for spot in points:
		var d = spot.distance(player.position)
		if d < spot.radius and d < distance:
			distance = d
			found = spot
	return found

func glow(pos:Vector3,color:String):
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(color)
	lamp.position = pos
	lamp.omni_range = 4.5
	lamp.light_energy = 1.6
	add_child(lamp)

func gate(x, color, side = -1):
	var parent = wall(Vector3(0,0,side))
	box(x,-0.34,-0.14*side,1.86,2.72,0.13,"0c172d",false,parent)
	for s in [-1,1]:
		box(x+0.414*s,-0.36,-0.23*side,0.8,2.54,0.08,"344c65",false,parent)
		box(x+0.83*s,-0.48,-0.27*side,0.04,2.34,0.05,color,false,parent)
	box(x,0.96,-0.27*side,1.68,0.06,0.05,color,false,parent)
