extends "res://episodes/ep01/room.gd"

func furnish():
	gate(0,CYAN)
	gate(0,GOLD,1)
	point("lift",0,2.45,-3,2.0)
	point("return",0,2.24,3.1,1.45)
	for s in [-1,1]:
		box(s*1.29,0.015,0,0.055,0.02,6.9,CYAN)
		for j in range(-2,3,2):
			box(s*3.38,1.5,j,0.6,3,0.62,"263755",true)
			box(s*3.04,1.6,j,0.09,2.48,0.12,GOLD)
		for j in range(8):
			box(s*0.26,0.022,-2.5+j*0.7,0.65,0.01,0.09,"4b8395").rotation.y = -s*0.48
	glow(Vector3(0,2.25,-2.4),CYAN)
	glow(Vector3(2,1.7,1),GOLD)
