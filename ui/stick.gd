extends Control
var axis := Vector2.ZERO:
	set(value):
		axis = value
		queue_redraw()

func _draw():
	var center = size/2
	draw_circle(center,86,Color("07162699"))
	draw_arc(center,85,0,TAU,80,Color("8ad8ddaa"),2,true)
	for j in range(4):
		var v = Vector2.RIGHT.rotated(PI*j/2)
		draw_line(center+v*69,center+v*80,Color("73fae4"),4,true)
	draw_circle(center+axis*55,33,Color("61f5df55"))
	draw_arc(center+axis*55,33,0,TAU,48,Color("83fff0"),2,true)
