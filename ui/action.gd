extends Button

const PAPER = Color("fff9ea")
const AMBER = Color("ffb333")
const INK = Color("091627")
var role: String
var primary: bool
var number: int
var face: Font
var pixels := 24
var glow := 0.0
var ink: Color

func _init():
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	clip_text = true
	flat = true
	for state in ["normal","pressed","hover","disabled","focus","hover_pressed"]:
		add_theme_stylebox_override(state,StyleBoxEmpty.new())
	for state in ["font_color","font_pressed_color","font_hover_color","font_disabled_color","font_hover_pressed_color","font_focus_color"]:
		add_theme_color_override(state,Color.TRANSPARENT)
	mouse_entered.connect(highlight.bind(1.0))
	mouse_exited.connect(highlight.bind(0.0))

func highlight(value):
	if disabled: return
	var tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_method(set_glow,glow,value,.13)

func set_glow(value: float):
	glow = value
	queue_redraw()

func line(points,width:=2.3):
	draw_polyline(PackedVector2Array(points),ink,width,true)

func arrow(x,y,d=1):
	line([Vector2(x-5*d,y-8),Vector2(x+3*d,y),Vector2(x-5*d,y+8)],2.8)

func ribbon(w,h,c):
	var points = PackedVector2Array([Vector2(12,0),Vector2(w,0),Vector2(w-14,h),Vector2(0,h)])
	draw_colored_polygon(points,c)
	draw_polyline(points,c,1,true)

func glyph(key):
	match key:
		"new","resume":
			draw_colored_polygon(PackedVector2Array([Vector2(-7,-12),Vector2(11,0),Vector2(-7,12)]),ink)
		"continue":
			draw_arc(Vector2.ZERO,11,-PI*.76,PI*.94,32,ink,2.4,true)
			line([Vector2(-9,-14),Vector2(-9,-6),Vector2(-1,-6)])
			line([Vector2(0,-6),Vector2(0,0),Vector2(5,3)])
		"settings":
			for j in 3:
				var y = -9+j*9
				var x = 5 if j==1 else -5
				line([Vector2(-12,y),Vector2(x-4,y)],2)
				line([Vector2(x+4,y),Vector2(12,y)],2)
				draw_circle(Vector2(x,y),3.1,ink,false,2,true)
		"credits":
			draw_arc(Vector2.ZERO,12,0,TAU,36,ink,2,true)
			draw_circle(Vector2(0,-6),1.6,ink)
			line([Vector2(0,-2),Vector2(0,7)],2.5)
		"menu":
			line([Vector2(-12,-7),Vector2(12,-7)])
			line([Vector2(-12,0),Vector2(12,0)])
			line([Vector2(-12,7),Vector2(7,7)])
		"back":
			arrow(-6,0,-1)
			line([Vector2(-8,0),Vector2(12,0)])
		"cancel":
			line([Vector2(-9,-9),Vector2(9,9)])
			line([Vector2(-9,9),Vector2(9,-9)])
		"use":
			draw_arc(Vector2(0,-4),11,PI*.93,TAU+.27,24,ink,2,true)
			line([Vector2(-10,4),Vector2(-4,7),Vector2(-4,-5),Vector2(0,-6),Vector2(1,1),Vector2(10,4),Vector2(8,14),Vector2(-3,14),Vector2(-10,4)])
		_:
			arrow(0,0)
			arrow(8,0)

func _draw():
	if not face: return
	var h := size.y
	var w := size.x
	var hot := is_pressed() or (primary and not disabled)
	var bg := PAPER if is_pressed() else AMBER
	ink = INK if hot else PAPER.lerp(AMBER,glow)
	if disabled: ink = Color("8193a5")
	var x := 68.
	var y := (h+face.get_ascent(pixels)-face.get_descent(pixels))*.5
	if role == "pause":
		var center = size/2
		draw_circle(center,27,Color("071524ad"))
		draw_arc(center,26,-2.62,-.52,20,Color("58ffe8"),2.1,true)
		draw_arc(center,26,.52,2.62,20,AMBER,2.1,true)
		for i in [-1,1]: draw_rect(Rect2(center+Vector2(i*5-2,-10),Vector2(4,20)),AMBER if is_pressed() else PAPER)
		return
	if role.begins_with("cfg_"):
		if is_pressed(): ribbon(w,h,bg)
		else: ink = AMBER
		arrow(w-16,h*.5)
		x = w-45-face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
	elif role == "pick":
		ribbon(w,h,bg if hot else Color("0d192bf4").lerp(Color("134059"),glow))
		var stripe = INK if hot else Color("50fada")
		draw_line(Vector2(15,1),Vector2(4,h-2),stripe,3.,true)
		draw_line(Vector2(w-47,h-1),Vector2(w-14,h-1),Color(stripe,.65),1.6,true)
		draw_string(face,Vector2(29,y-1),"%02d" % (number+1),HORIZONTAL_ALIGNMENT_LEFT,-1,17,INK if hot else AMBER)
		draw_line(Vector2(65,16),Vector2(59,h-16),Color(ink,.4),1.5,true)
		x = 83+glow*4
	elif role == "cancel":
		draw_set_transform(size/2)
		glyph(role)
		return
	else:
		if hot:
			ribbon(w-15,h,bg)
			draw_colored_polygon(PackedVector2Array([Vector2(w-9,0),Vector2(w-4,0),Vector2(w-18,h),Vector2(w-23,h)]),bg)
		elif glow>0:
			ribbon(w-15,h,Color("477697",glow*.23))
		draw_set_transform(Vector2(36+glow*5,h*.5))
		glyph(role)
		draw_set_transform(Vector2.ZERO)
		x += glow*5
	draw_string(face,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,ink)
