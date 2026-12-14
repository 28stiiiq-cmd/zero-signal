extends "res://episodes/ep01/room.gd"

func furnish():
	shell = preload("res://assets/models/landing.scn").instantiate()
	preload("res://episodes/ep01/neon.gd").hall(shell)
	paint.shader = preload("res://shaders/room.gdshader")
	paint.set_shader_parameter("landing",true)
	point("lift",0,2.21,-3,2.0)
	point("return",0,2.24,3.1,1.45)
	for s in [-1,1]:
		for j in range(-2,3,2):
			solid(Vector3(s*3.38,1.5,j),Vector3(0.6,3,0.62))

func update_walls():
	super.update_walls()
	var p = player.camera.get_camera_transform().origin
	walls.East.visible = p.x < 2.98
	walls.West.visible = p.x > -2.98
