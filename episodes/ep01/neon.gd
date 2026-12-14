extends RefCounted

const FOX = preload("res://assets/neon/lisa.png")
const LEVEL = preload("res://assets/neon/level.png")
const METRO = preload("res://assets/neon/metro.png")
const WAVE = preload("res://assets/neon/wave.png")
const ROSE = Color("ff206b")
const CYAN = Color("20e5ff")

static func quad(parent, at:Vector3, dims:Vector2, angle:float, shader:Shader):
	var surface = MeshInstance3D.new()
	surface.mesh = QuadMesh.new()
	surface.mesh.size = dims
	surface.position = at
	surface.rotation.y = angle
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat = ShaderMaterial.new()
	mat.shader = shader
	surface.material_override = mat
	if shader in [preload("res://shaders/glow.gdshader"),preload("res://shaders/vent.gdshader")]:
		surface.set_meta("atmosphere",true)
	parent.add_child(surface)
	return mat

static func glow(parent, at, size, angle, hue, brightness, spread=1.0):
	var mat = quad(parent,at,size,angle,preload("res://shaders/glow.gdshader"))
	mat.set_shader_parameter("hue",hue)
	mat.set_shader_parameter("power",brightness)
	mat.set_shader_parameter("spread",spread)
	mat.set_shader_parameter("phase",at.x+at.z)

static func signboard(parent, at, width, angle, face, tint):
	var dims = Vector2(width,width*face.get_height()/face.get_width())
	var mat = quad(parent,at,dims,angle,preload("res://shaders/panel.gdshader"))
	mat.set_shader_parameter("face",face)
	mat.set_shader_parameter("phase",at.x*3.)
	mat.set_shader_parameter("receiver",face == WAVE)
	var outward = Vector3(sin(angle),0,cos(angle))
	glow(parent,at+outward*.026,dims*1.44,angle,tint,.16)
	glow(parent,at-outward*.024,dims*2.3,angle,tint,.48)

# Shared two-up LED print, addressed in the shader to avoid a second texture.
static func print_panel(parent, at:Vector3, width:float, yaw:float, echo:bool):
	var dims = Vector2(width,width*2.)
	var mat = quad(parent,at,dims,yaw,preload("res://shaders/broadcast.gdshader"))
	mat.set_shader_parameter("atlas",preload("res://assets/neon/broadcast.png"))
	mat.set_shader_parameter("echo",echo)
	mat.set_shader_parameter("phase",at.z+.7*at.x)
	var behind = at-Vector3(sin(yaw),0,cos(yaw))*.03
	glow(parent,behind,dims*1.95,yaw,Color("19ffcf") if echo else Color("ff421a"),.69)

static func studio(shell):
	var north = shell.get_node("North")
	var pane = quad(north,Vector3(-.61,1.975,-3.418),Vector2(5.85,2.56),0.,preload("res://shaders/night_window.gdshader"))
	pane.set_shader_parameter("city",preload("res://assets/art/vector.png"))
	pane.set_shader_parameter("advert",preload("res://assets/neon/avenue.png"))
	pane.set_shader_parameter("glass",preload("res://assets/neon/alloy.png"))
	print_panel(shell.get_node("West"),Vector3(-4.28,1.94,.04),1.18,PI/2,false)
	signboard(shell.get_node("East"),Vector3(4.24,1.69,-1.89),1.24,-PI/2,METRO,CYAN)
	signboard(shell.get_node("South"),Vector3(-1.32,1.65,3.32),1.32,PI,preload("res://assets/neon/shift.png"),Color("ff7321"))
	signboard(shell.get_node("Desk"),Vector3(2.612,1.52,-2.83),1.619,0.,WAVE,CYAN)
	glow(north,Vector3(-3.64,1.975,-2.44),Vector2(1.61,.97),0.,Color("ff682e"),.6)
	glow(north,Vector3(-2.26,1.81,-3.24),Vector2(2.7,2.4),0.,ROSE,.25)
	glow(shell.get_node("Bed"),Vector3(-2.89,.2,-.47),Vector2(2.41,.63),0.,ROSE,.61)
	glow(shell.get_node("Desk"),Vector3(2.6,.8,-2.14),Vector2(3.21,.48),0.,CYAN,.52)

static func hall(shell):
	var north = shell.get_node("North")
	print_panel(north,Vector3(-2.32,1.66,-3.36),1.22,0.,false)
	signboard(north,Vector3(2.48,1.66,-3.36),1.32,0.,LEVEL,CYAN)
	signboard(shell.get_node("South"),Vector3(2.4,1.66,3.36),1.32,PI,METRO,CYAN)
	print_panel(shell.get_node("South"),Vector3(-2.4,1.66,3.36),1.22,PI,true)
	for s in [-1,1]:
		var side = shell.get_node("East" if s==1 else "West")
		steam(side,2.52*s,-2.62,ROSE if s < 0 else CYAN)
		steam(side,3.01*s,.68,ROSE if s < 0 else CYAN)
		for z in [-2,0,2]:
			glow(side,Vector3(s*3.1,1.34,z+.23),Vector2(.94,3.02),-.35*s,ROSE if s < 0 else CYAN,.46,.39)
		glow(north,Vector3(s*1.216,1.46,-3.26),Vector2(.66,3.18),0.,CYAN,.47,.32)

static func steam(parent, x, z, tint):
	var vapor = quad(parent,Vector3(x,.46,z),Vector2(1.63,1.14),x*.13,preload("res://shaders/vent.gdshader"))
	vapor.set_shader_parameter("tint",tint)
	vapor.set_shader_parameter("phase",x*3.1)
	vapor.set_shader_parameter("flow",preload("res://assets/neon/alloy.png"))

# One draw call for a bounded volume of drifting dust, no CPU particle updates.
static func dust(parent):
	var specks = MultiMeshInstance3D.new()
	specks.name = "Air"
	var mesh = MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.use_custom_data = true
	mesh.mesh = QuadMesh.new()
	mesh.mesh.size = Vector2(.034,.034)
	mesh.instance_count = 128
	mesh.visible_instance_count = 56
	var rng = RandomNumberGenerator.new()
	rng.seed = 4791
	for i in mesh.instance_count:
		var at = Vector3(rng.randf_range(-3.9,3.9),rng.randf_range(.41,2.88),rng.randf_range(-2.87,2.87))
		mesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,at))
		mesh.set_instance_custom_data(i,Color(rng.randf(),rng.randf_range(.23,.72),rng.randf_range(.28,1.),1.))
	specks.multimesh = mesh
	specks.custom_aabb = AABB(Vector3(-4.4,0,-3.3),Vector3(8.8,3.5,6.6))
	specks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	specks.material_override = ShaderMaterial.new()
	specks.material_override.shader = preload("res://shaders/dust.gdshader")
	parent.add_child(specks)
	return specks
