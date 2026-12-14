extends Node3D

const Interaction = preload("res://systems/interaction_component.gd")
const Player = preload("res://characters/player_controller.gd")
var player := Player.new()
var points := []
var shell: Node3D
var paint := ShaderMaterial.new()
var walls := {}

func _ready():
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("0d1929")
	add_child(env)
	solid(Vector3(0,-0.16,0),Vector3(9.3,0.32,7.3))
	for side in [-1,1]:
		solid(Vector3(0,1.7,3.55*side),Vector3(9,3.4,0.18))
		solid(Vector3(4.55*side,1.7,0),Vector3(0.18,3.4,7.3))
	furnish()
	paint.shader = preload("res://shaders/room.gdshader")
	add_child(shell)
	for mesh in shell.find_children("*","MeshInstance3D",true,false):
		if not mesh.material_override:
			mesh.material_override = paint
	for key in ["East","West","North","South","Roof"]:
		walls[key] = shell.find_child(key,true,false)
	add_child(player)
	update_walls()

func furnish():
	pass

func solid(pos: Vector3,dims: Vector3):
	var body := StaticBody3D.new()
	add_child(body)
	body.position = pos
	var collider := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = dims
	collider.shape = bounds
	body.add_child(collider)

func update_walls():
	var p = player.camera.get_camera_transform().origin
	walls.Roof.visible = p.y < 3.19
	walls.East.visible = p.x < 4.0
	walls.West.visible = p.x > -4.0
	walls.South.visible = p.z < 2.98
	walls.North.visible = p.z > -2.96
	paint.set_shader_parameter("feet",player.global_position)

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
