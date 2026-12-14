extends Control
# Original layered skyline. Draw once at the viewport's aspect ratio.
const TYPE = preload("res://assets/fonts/russoone.ttf")
var rng := RandomNumberGenerator.new()
var ink := Color("071321")
var ice := Color("43f7e0")
var gold := Color("ffbc61")

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func line(x,y,x2,y2,c,weight=1.0):
	draw_line(Vector2(x,y),Vector2(x2,y2),Color(c),weight,true)

func fade(x,y,w,h,a,b,horizontal=false):
	var p := PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)])
	var colors = [a,b,b,a] if horizontal else [a,a,b,b]
	draw_polygon(p,PackedColorArray(colors))

func tower(x: float, y: float, w: float, layer: int):
	var c = [Color("365573"),Color("17344e"),Color("0a1c30"),Color("071120")][layer]
	var light = ice if rng.randf() > 0.26 else gold
	var rim = c.lightened(0.13)
	rect(x,y,w,760-y,c)
	rect(x,y,w*0.24,760-y,rim.darkened(0.26))
	rect(x+w*0.18,y-9,w*0.63,10,c)
	line(x,y,x+w,y,rim,1.4)
	if rng.randf() > 0.48:
		line(x+w*0.4,y-8,x+w*0.4,y-47,c,2)
		draw_circle(Vector2(x+w*0.4,y-47),1.8,Color("ff8368"))
	if layer < 1:
		return
	for yy in range(int(y+13),720,10+layer*2):
		if rng.randf() > 0.85:
			rect(x+2,yy,w-4,2,Color(light,0.42))
		else:
			for xx in range(int(x+6),int(x+w-4),9):
				if rng.randf() > 0.47:
					rect(xx,yy,5,3,Color(light,rng.randf_range(0.07,0.58)))
	if layer > 1:
		rect(x+w-10,y+8,3,86,Color(light,0.82))
		rect(x+4,y+12,2,124,rim)

func _draw():
	if size.y < 1: return
	rng.seed = 7091
	var scale_y = size.y/720.0
	var width = size.x/scale_y
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale_y)
	fade(0,0,width,391,Color("071834"),Color("327689"))
	fade(0,391,width,330,Color("327689"),Color("08182b"))
	var sun := Vector2(width*0.699,261)
	for i in range(32,0,-1):
		draw_circle(sun,154+i*6,Color("ff97540a"))
	draw_arc(sun,181,0,TAU,144,Color("ffce8066"),1.5,true)
	draw_arc(sun,197,-1.7,-0.5,50,gold,2,true)
	for j in range(-154,155):
		var length = sqrt(155*155-j*j)
		if j < -30 or j%16 > -10 and j%16 < 11:
			rect(sun.x-length,sun.y+j,length*2,1.1,gold.lerp(Color("ff635b"),(j+154)/309.0))
	for i in 95:
		var x = rng.randf_range(0,width)
		var y = rng.randf_range(32,420)
		rect(x,y,rng.randf_range(10,135),rng.randf_range(0.5,3),Color("b8e3f01a"))
	for layer in 3:
		var x := -25.0
		while x < width:
			var w := rng.randf_range(16,54)+layer*14
			var y := rng.randf_range(258,410)+layer*82
			tower(x,y,w,layer)
			x += w+rng.randf_range(-6,15)
	# Antenna array on the eastern needle.
	var tx = sun.x+142
	tower(tx,155,98,2)
	tower(tx+58,231,69,2)
	tower(tx-24,283,48,2)
	for j in 4:
		line(tx+15+j*17,165,tx+15+j*17,44+j*25,ink,3)
		rect(tx+13+j*17,40+j*25,4,5,gold)
	for j in 5: rect(tx+5,169+j*7,72,3,ice)
	rect(tx+24,214,44,138,Color("0b2435"))
	rect(tx+22,213,3,139,ice)
	draw_string(TYPE,Vector2(tx+30,256),"0",HORIZONTAL_ALIGNMENT_LEFT,-1,36,ice)
	draw_string(TYPE,Vector2(tx+30,295),"7",HORIZONTAL_ALIGNMENT_LEFT,-1,36,ice)
	for j in 4:
		rect(tx+34+j*6,312,3,22-j*4,gold)
	tower(width*0.42,207,82,2)
	tower(width*0.42+70,298,48,2)
	tower(width-80,121,125,3)
	for j in 4:
		var a = Vector2(width+2,83+j*8)
		for k in range(1,41):
			var t = k/40.0
			var b = Vector2(width+2-t*(width*0.58-36),83+j*8+151*t+106*sin(PI*t))
			draw_line(a,b,ink,1.7,true)
			a=b
	# Elevated tracks and an amber commuter train.
	var rise = width*0.12
	for x in range(0,int(width),178):
		rect(x,666-x*0.12,26,300,ink)
		line(x+14,692-x*0.12,x+72,651-x*0.12,ink,12)
	line(0,670,width,670-rise,ink,32)
	line(0,653,width,653-rise,ice,2)
	line(0,679,width,679-rise,Color("29506b"),3)
	draw_set_transform(Vector2(0,650)*scale_y,-0.11943,Vector2.ONE*scale_y)
	for j in 4:
		var x = width*0.53+j*108
		rect(x,-26,105,24,Color("112539"))
		rect(x,-25,105,3,Color("ffa857"))
		for k in 8: rect(x+6+k*12,-20,8,10,gold)
		rect(x,-7,105,2,Color("ff815b"))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale_y)
	for j in 245:
		var p := Vector2(rng.randf_range(0,width),rng.randf_range(0,720))
		draw_line(p,p+Vector2(-3,12),Color("abeaff24"),0.9,true)
	fade(0,477,width,245,Color("060d1800"),ink)
	fade(0,0,width*0.68,720,Color("06111efd"),Color("06111e00"),true)
	fade(0,0,width*0.46,720,Color("06111ee9"),Color("06111e00"),true)
