extends RefCounted

var rig: Skeleton3D
var joints := {}
var breath := 0.0
var eye_time := 0.0
var phase := 0.0
var stride := 0.0
var tension := 0.0
var target := 0.0
var speech := ""
var elapsed := 0.0
var opening := 0.0
var tag : Node3D
var badge_paint := ShaderMaterial.new()

func _init(model: Node3D):
	rig = model.find_children("*","Skeleton3D",true,false)[0]
	for i in rig.get_bone_count():
		joints[rig.get_bone_name(i)] = i
	var mesh = rig.get_child(0)
	var ink = ShaderMaterial.new()
	ink.shader = preload("res://shaders/ink.gdshader")
	ink.next_pass = ShaderMaterial.new()
	ink.next_pass.shader = preload("res://shaders/outline.gdshader")
	mesh.material_override = ink
	var mount = BoneAttachment3D.new()
	rig.add_child(mount)
	mount.bone_name = "Spine"
	tag = preload("res://assets/models/tag.scn").instantiate()
	mount.add_child(tag)
	tag.position = Vector3(.116,.25,-.155)
	tag.rotation.y = -.16
	badge_paint.shader = preload("res://shaders/ink.gdshader")
	var badge = tag.find_children("*","MeshInstance3D",true,false)[0]
	badge.material_override = badge_paint

func react(key:String,speaker:String,text:String,alarm:float):
	target = -.7 if key == "photo" else alarm
	speech = text.to_lower() if speaker == "kai" else ""
	elapsed = 0.0
	opening = 0.0

func expression(delta:float):
	elapsed += delta
	tension = move_toward(tension,target,delta*3.5)
	var index = int(elapsed*16)
	var shape = 0.0
	if index < speech.length():
		var ch = speech[index]
		if ch in "аеёиоуыэюяaeiouy": shape = 1.0
		elif not ch in " мбпmpb.,…?!—": shape = .22
	opening = move_toward(opening,shape,delta*11)
	rig.set_bone_pose_scale(joints.Mouth,Vector3(1-.25*opening,1+3.1*opening,1))
	turn("BrowL",0,0,-.24*tension)
	turn("BrowR",0,0,.24*tension)
	badge_paint.set_shader_parameter("signal_strength",.23+.14*sin(breath*2)+maxf(0,tension)*.56)


func turn(key: String,x:float,y:=0.0,z:=0.0):
	rig.set_bone_pose_rotation(joints[key], Quaternion.from_euler(Vector3(x,y,z)))

func animate(delta:float, speed:float, reach:float):
	breath += delta*2.35
	expression(delta)
	eye_time = fmod(eye_time+delta,4.7)
	var lid = clampf(absf(eye_time-3.85)/.09,.055,1.)
	for eye in ["EyeL","EyeR"]:
		rig.set_bone_pose_scale(joints[eye],Vector3(1,lid,1))
	stride = move_toward(stride,speed,delta*7)
	phase = fmod(phase+delta*(5.2+stride*5.9),TAU)
	var sway = sin(phase)*stride
	var inhale = sin(breath)
	var use = sin(PI*reach/0.55)
	var bounce = .046*stride*abs(cos(phase))-.015*stride
	rig.set_bone_pose_position(joints.Hips,Vector3(.013*sway,.926+bounce,0))
	turn("Hips",0,-.11*sway)
	turn("Spine",-.12*stride-.009*inhale-.08*use,.22*sway-.21*use,.025*sway)
	turn("Head",.14*minf(0,tension)+.095*stride+.012*inhale,-.11*sway+.095*sin(breath*.31)+.16*use)
	for side in ["L","R"]:
		var sign_x = 1 if side == "R" else -1
		var swing = sign_x*sway
		var lift = maxf(0,sign_x*cos(phase))*stride
		var bend = .98*lift+.08*stride
		var hand = use if side == "R" else 0
		turn("Thigh"+side,.66*swing+.34*bend)
		turn("Shin"+side,-bend)
		turn("Boot"+side,-.51*swing+.17*bend)
		turn("Arm"+side,-.55*swing-.14+.92*hand,0,sign_x*(.049+.014*inhale))
		turn("Forearm"+side,.2+.65*stride+.31*hand,sign_x*.07)
		turn("Hand"+side,.035+.08*swing)
