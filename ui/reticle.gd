extends Control
var goal := false
var near := false:
	set(value):
		if near != value:
			near = value
			queue_redraw()

func _draw():
	var center = size/2
	var c = Color("ffc24a") if goal or near else Color("fff7e2")
	var r = 14 if goal or near else 8
	draw_circle(center,r+2,Color("071223cc"))
	if goal:
		var shape = PackedVector2Array()
		for j in 5: shape.append(center+Vector2.RIGHT.rotated(j*PI*.5)*(r+3))
		draw_polyline(shape,Color("041423"),5,true)
		draw_polyline(shape,c,2.4,true)
	else:
		draw_arc(center,r,0,TAU,32,c,1.8,true)
	draw_circle(center,4 if goal or near else 2.8,c,true,-1,true)
