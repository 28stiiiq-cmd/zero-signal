extends "res://episodes/ep01/room.gd"

const Neon = preload("res://episodes/ep01/neon.gd")
const CAB = preload("res://assets/models/cab.scn")
const DRONE = preload("res://assets/models/drone.scn")
const WALKER = preload("res://assets/models/walker.scn")
const TRAM = preload("res://assets/models/tram.scn")
const SHOPS = [preload("res://assets/neon/soup.png"),preload("res://assets/neon/record.png"),
	preload("res://assets/neon/line.png"),preload("res://assets/neon/clinic.png"),preload("res://assets/neon/night.png")]
const GATE = preload("res://assets/neon/dock.png")
const PICKUP = preload("res://assets/neon/pickup.png")
const TINTS = [Color("ff4328"),Color("14ebc5"),Color("ffad21"),Color("856fff")]
var rain := MultiMeshInstance3D.new()
var ambience := AudioStreamPlayer.new()
var timer := 0.0
var cars = []
var people = []
var train
var flyer
var bot
var focus
var sky := ShaderMaterial.new()
var descending := false
var signals = []
var soft_signal_lenses = []
var stopped := [false,false]
var crossing_material:ShaderMaterial


func material(tower:=false):
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://shaders/quarter.gdshader")
	mat.set_shader_parameter("tower",tower)
	return mat

func _ready():
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("44ced6")
	add_child(env)
	shell = preload("res://assets/models/district.scn").instantiate()
	add_child(shell)
	sky = material(true)
	var steel = material()
	crossing_material = steel
	for item in shell.get_children():
		item.material_override = sky if item.name in ["Skyline","Horizon"] else steel
	var asphalt = MeshInstance3D.new()
	asphalt.mesh = PlaneMesh.new()
	asphalt.mesh.size = Vector2(130,100)
	paint.shader = preload("res://shaders/avenue.gdshader")
	paint.set_shader_parameter("surface_map",preload("res://assets/neon/alloy.png"))
	paint.set_shader_parameter("shop",GATE)
	paint.set_shader_parameter("posters",preload("res://assets/neon/broadcast.png"))
	asphalt.material_override = paint
	add_child(asphalt)
	solid(Vector3(0,-.2,0),Vector3(24,.4,48))
	for side in [-1,1]:
		solid(Vector3(side*5.94,1.5,-3),Vector3(.34,3,36))
		solid(Vector3(side*2.36,1.5,10.48),Vector3(.92,3,4.62))
		for z in [-6.,.05]:
			for x in [2.9,4.1,5.3]:
				solid(Vector3(side*x,.5,z),Vector3(.27,1,.27))
		for z in [4.5,-8.7,-15.8]:
			solid(Vector3(side*5.35,1.8,z),Vector3(.38,3.6,.38))
		solid(Vector3(-5 if side<0 else 6,3,-10),Vector3(.9,6,.9))
	solid(Vector3(0,2,13.91),Vector3(13,4,.34))
	solid(Vector3(0,2,-19.12),Vector3(13,4,.34))
	solid(Vector3(0,.72,-17.94),Vector3(1.34,1.44,1.19))
	point("pickup",0,2.52,-17.63,2.45)
	point("noodles",-5.66,1.72,2.4,2.)
	point("transit",5.66,2.,-11,2.)
	point("relay",4.66,1.96,5.75,1.9)
	decorate()
	spawn_traffic()
	shower()
	player.elevation = -.056
	player.min_pitch = -.166
	add_child(player)
	player.camera.fov = 59
	ambience.stream = preload("res://assets/audio/lower.wav")
	ambience.volume_db = -6
	add_child(ambience)
	ambience.play()
	step(0.)

func board(at,width,yaw,face):
	var panel = Neon.quad(shell,at,Vector2(width,width*face.get_height()/face.get_width()),yaw,preload("res://shaders/panel.gdshader"))
	panel.set_shader_parameter("face",face)
	panel.set_shader_parameter("phase",at.z)

func decorate():
	board(Vector3(0,3.37,-17.68),6.77,0,GATE)
	board(Vector3(0,7.53,-19.99),3.12,0,PICKUP)
	Neon.print_panel(shell,Vector3(-4.32,5.95,-6.84),3.47,.34,false)
	Neon.print_panel(shell,Vector3(4.43,5.38,-7.76),2.87,-.28,true)
	Neon.signboard(shell,Vector3(4.92,6.58,.65),2.29,-.49,Neon.METRO,Neon.CYAN)
	Neon.print_panel(shell,Vector3(-4.,7.14,13.4),3.45,PI,false)
	Neon.print_panel(shell,Vector3(11.62,6.88,-6.24),5.41,-1.16,false)
	Neon.print_panel(shell,Vector3(-11.82,6.88,.18),5.41,2.,true)
	for side in [-1,1]:
		var z = .31 if side<0 else -5.74
		var light = Neon.quad(shell,Vector3(side*3.03,3.66,z),Vector2(3.2,.89),0.,preload("res://shaders/glow.gdshader"))
		light.set_shader_parameter("power",.86)
		light.set_shader_parameter("hue",Color("39ffd6"))
		signals.append(light)
		soft_signal_lenses.append(shell.get_child(-1))
		var beam = Neon.quad(shell,Vector3(side*2.35,3.115,-9.1),Vector2(8.7,6.19),-.19*side,preload("res://shaders/underpass.gdshader"))
		beam.set_shader_parameter("drift",preload("res://assets/neon/alloy.png"))
		beam.set_shader_parameter("tint",Color("ff7846") if side<0 else Color("42ffe2"))
		beam.set_shader_parameter("sign_x",float(side))
		soft_lights.append(shell.get_child(-1))
	Neon.glow(shell,Vector3(.1,2.13,-13.),Vector2(12.,7.7),0.,Color("ff6222"),.42)
	Neon.glow(shell,Vector3(-1.,1.83,-5.89),Vector2(13.,5.5),0.,Color("00dcc5"),.28)
	for s in [-1,1]:
		var color = Color("ff4218") if s<0 else Color("19fddd")
		var art = [Neon.FOX,Neon.METRO,Neon.FOX,Neon.WAVE,Neon.METRO] if s<0 else [Neon.METRO,Neon.METRO,Neon.WAVE,Neon.FOX,Neon.METRO]
		var stores = [1,4,0,3,1] if s<0 else [3,2,1,4,0]
		for i in 5:
			var z=[-18.,-11.,2.4,8.4,14.4][i]
			board(Vector3(s*6.265,3.75,z),5.31,-s*PI/2,SHOPS[stores[i]])
			if i != 4:
				board(Vector3(s*6.46,1.68,z),1.14,-s*PI/2,art[i])
			Neon.glow(shell,Vector3(s*5.31,2.92,z),Vector2(6.7,2.14),-s*PI/2,color,.57)
		for j in 3:
			if (s>0 and j!=2) or (s<0 and j==1): continue
			var banner = [Neon.FOX,preload("res://assets/neon/avenue.png"),Neon.METRO][(j+int(s>0))%3]
			var pos = Vector3(s*5.48,6.94,[-12.6,.42,8.4][j])
			Neon.signboard(shell,pos,2.29,-s*.44,banner,color)
			Neon.glow(shell,Vector3(s*3.9,4.,[-15.8,-8.7,4.5][j]),Vector2(2.84,1.09),0.,Color("ffd6a2"),.55)
		Neon.steam(shell,4.58*s,-13.7,color)
		Neon.steam(shell,4.52*s,1.25,color)
		board(Vector3(s*2.36,1.37,8.20),.71,PI,Neon.METRO)
		board(Vector3(s*2.36,1.37,12.76),.71,0.,Neon.METRO)
		board(Vector3(s*4.,3.84,13.79),3.56,PI,SHOPS[2])
	Neon.glow(shell,Vector3(0,3.41,-17.32),Vector2(10.21,3.6),0.,Color("ff953a"),.43)
	for mesh in shell.get_children():
		if mesh.has_meta("atmosphere"): soft_lights.append(mesh)
	focus = Neon.quad(shell,Vector3(0,1.94,-17.91),Vector2(1.22,1.38),0,preload("res://shaders/beacon.gdshader"))

func actor(scene):
	var instance = scene.instantiate()
	add_child(instance)
	var mat = material()
	for node in instance.get_children(): node.material_override = mat
	return instance

func ground_shadow(walker):
	var shadow = MeshInstance3D.new()
	shadow.mesh = PlaneMesh.new()
	shadow.mesh.size = Vector2(1.34,1.67)
	shadow.position = Vector3(0,.012,.08)
	shadow.material_override = ShaderMaterial.new()
	shadow.material_override.shader = preload("res://shaders/contact.gdshader")
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	walker.add_child(shadow)

func spawn_traffic():
	train = actor(TRAM)
	flyer = actor(preload("res://assets/models/skimmer.scn"))
	bot = actor(DRONE)
	for i in 2:
		var car = actor(CAB)
		car.rotation.y = -PI*.5 if i==0 else PI*.5
		car.position = Vector3(-16 if i==0 else 8,0,-1.6-2.8*i)
		cars.append(car)
	for i in 8:
		var walker = actor(WALKER)
		ground_shadow(walker)
		var dye = TINTS[i%4]
		walker.get_node("Body").material_override.set_shader_parameter("coat",Vector3(dye.r,dye.g,dye.b)*.89)
		var film = ShaderMaterial.new()
		film.shader = preload("res://shaders/canopy.gdshader")
		film.set_shader_parameter("tint",Vector3(dye.r,dye.g,dye.b))
		walker.get_node("Canopy").material_override = film
		walker.scale *= .87+.045*(i%4)
		people.append(walker)

func shower():
	var cloud = MultiMesh.new()
	cloud.transform_format = MultiMesh.TRANSFORM_3D
	cloud.use_custom_data = true
	cloud.mesh = QuadMesh.new()
	cloud.mesh.size = Vector2(.012,.29)
	cloud.instance_count = 3600
	var rng = RandomNumberGenerator.new()
	rng.seed = 702
	for i in cloud.instance_count:
		var pos = Vector3(rng.randf_range(-6.5,6.5),rng.randf_range(0,7),rng.randf_range(-19,14))
		cloud.set_instance_transform(i,Transform3D(Basis.IDENTITY,pos))
		cloud.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),0.,1.))
	rain.multimesh = cloud
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.custom_aabb = AABB(Vector3(-7,0,-20),Vector3(15,8,35))
	rain.material_override = ShaderMaterial.new()
	rain.material_override.shader = preload("res://shaders/shower.gdshader")
	add_child(rain)

func step(dt):
	timer += dt
	var t = timer
	train.position = Vector3(wrapf(-18+t*9.,-56.,56.),7.18,-10)
	flyer.rotation.y = PI*.5
	flyer.position = Vector3(wrapf(13-t*5.2,-42.,42.),5.12+.31*sin(t),-4.9)
	bot.position = Vector3(4.66+.22*sin(t),1.94+.14*cos(t*2.),5.75)
	bot.rotation.y = 2.3+.36*sin(t*1.7)
	for i in 2:
		var car = cars[i]
		var direction = 1 if i==0 else -1
		var at = car.position.x*direction
		var next = at+dt*(6.6+i)
		# Keep a full stopping zone open even when Kai approaches at a run.
		var stop_here = abs(player.position.z-car.position.z)<6.6 and at<=-8.59
		if stopped[i] != stop_here:
			soft_signal_lenses[i].position.x = (-1. if i==0 else 1.)*(3.85 if stop_here else 3.03)
			stopped[i] = stop_here
			signals[i].set_shader_parameter("hue",Color("ff341a") if stop_here else Color("39ffd6"))
			crossing_material.set_shader_parameter("yielding",Vector2(float(stopped[0]),float(stopped[1])))
		if stop_here:
			next = minf(next,-8.6)
		car.position.x = direction*wrapf(next,-36.,36.)
	paint.set_shader_parameter("taxis",Vector2(cars[0].position.x,cars[1].position.x))
	for i in people.size():
		var w = people[i]
		if not w.visible: continue
		var side = -1 if i%2 else 1
		var a = t*(.29+.023*(i%4))+(i%4)*2.14+(PI if i>=4 else 0.)
		var centre = -12.56 if i%4>=2 else 4.1
		var span = 4.33 if centre<0 else 2.54
		w.position = Vector3(side*(3.92+.84*sin(a)),0,centre+span*cos(a))
		var gap = w.position-player.position
		gap.y = 0
		if gap.length()<1.11:
			w.position.x += (.97 if gap.x >= 0 else -.97)*(1.-smoothstep(.0,1.11,gap.length()))
		w.rotation.y = atan2(-side*.84*cos(a),span*sin(a))
		var swing = .43*sin(t*6.4+i)*(.28+.72*abs(sin(a)))
		for sign_x in [-1,1]:
			var leg = w.get_node("Left" if sign_x<0 else "Right")
			leg.position.y = .913
			leg.rotation.x = swing*sign_x
		w.get_node("Body").position.y = .021*abs(swing)

func set_effects(scale_factor:float):
	var simple = scale_factor < .7
	paint.set_shader_parameter("simple",simple)
	for light in soft_lights: light.visible = not simple
	for i in people.size(): people[i].visible = not simple or i<4
	rain.multimesh.visible_instance_count = 720 if simple else (3600 if scale_factor>.9 else 1900)

func update_walls():
	paint.set_shader_parameter("feet",player.global_position)
	if descending or player.in_portrait: return
	player.camera.fov = 59
	player.aim()
	player.camera.position += Vector3(.84,.24,-.61).rotated(Vector3.UP,player.yaw)
	var pivot = player.global_position+Vector3.UP*1.18
	var query = PhysicsRayQueryParameters3D.create(pivot,player.camera.global_position,1,[player.get_rid()])
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		player.camera.global_position = hit.position.lerp(pivot,.1)

# Descend over the street and settle on the exit chosen upstairs.
func sweep(u:float,route:String):
	var cam = player.camera
	var side = signf(player.position.x)
	var start = Vector3(side*1.81,5.74,4.32)
	if route == "listen": start = Vector3(-1.3,4.62,5.6)
	var anchor = player.global_position
	cam.global_position = start.lerp(anchor+Vector3(.84,1.055,3.404),u)
	cam.fov = lerpf(73.,59.,u)
	cam.h_offset = 0
	var end = anchor+Vector3(.84,1.246,0)
	cam.look_at(Vector3(0,2.38,-8.).lerp(end,u))
