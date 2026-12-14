extends "res://episodes/ep01/room.gd"

func furnish():
	shell = preload("res://assets/models/studio.scn").instantiate()
	var window := MeshInstance3D.new()
	var pane := QuadMesh.new()
	pane.size = Vector2(5.85,2.56)
	window.mesh = pane
	var sky := StandardMaterial3D.new()
	sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky.albedo_texture = preload("res://assets/art/vector.png")
	sky.albedo_color = Color("bbd9e7")
	window.material_override = sky
	window.position = Vector3(-0.61,1.975,-3.418)
	shell.find_child("North",true,false).add_child(window)
	solid(Vector3(-2.87,0.27,-1.85),Vector3(2.06,0.54,2.71))
	solid(Vector3(2.6,0.49,-2.76),Vector3(2.5,0.98,1.05))
	solid(Vector3(-3.74,0.47,0.37),Vector3(1,0.94,0.71))
	point("terminal",2.6,2.1,-2.29,1.92)
	point("window",0,1.9,-3.11)
	point("photo",-3.63,1.74,0.45,1.8)
	point("mirror",-4.04,2.31,2.38)
	point("door",4.07,2.33,1.46,1.8)

func update_walls():
	super.update_walls()
	var eye = player.camera.get_camera_transform().origin
	if player.in_portrait:
		walls.North.visible = eye.z > -2.63
		walls.East.visible = eye.x < 3.93
	shell.get_node("Desk").visible = not (eye.x > 1.11 and eye.z < -2.05 and player.position.z > -2.44)
	shell.get_node("Table").visible = not (eye.x < -2.57 and absf(eye.z-.38) < .93)
