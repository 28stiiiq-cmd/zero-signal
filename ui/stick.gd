extends Control
var axis := Vector2.ZERO:
	set(value):
		if axis != value:
			axis = value
			queue_redraw()

func _draw():
	var center = size/2
	draw_circle(center,82,Color("0612216a"))
	draw_arc(center,81,0,TAU,90,Color("f7f5e99a"),1.4,true)
	for j in 4:
		var a = PI*j/2
		draw_arc(center,76,a-.16,a+.16,12,Color("fff1d2cc"),3,true)
		var d = Vector2.RIGHT.rotated(a)
		var n = d.orthogonal()
		draw_polyline(PackedVector2Array([center+d*58+n*6,center+d*64,center+d*58-n*6]),Color("f5eddbcc"),2,true)
	var point = center+axis*55
	draw_circle(point,29,Color("f8efdc44"))
	draw_circle(point,21,Color("ffb237") if axis.length()>.1 else Color("ffffffe0"),true,-1,true)
