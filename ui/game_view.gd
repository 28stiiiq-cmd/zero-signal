extends CanvasLayer

signal action(key: String, index: int)
const Skyline = preload("res://ui/skyline.gd")
const Stick = preload("res://ui/stick.gd")
const TITLE = preload("res://assets/fonts/russoone.ttf")
const REGULAR = preload("res://assets/fonts/manrope.ttf")
const AMBER = Color("ffc362")
const MINT = Color("5af9df")
const WHITE = Color("eaf5fe")
const INK = Color("071727")
var canvas := Control.new()
var safe := Control.new()
var cfg
var body_font := FontVariation.new()
var stick
var interact
var pause_key
var meter
var notice
var marks := {}
var buttons := {}

func _ready():
	body_font.base_font = REGULAR
	body_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"): 560}
	add_child(canvas)
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.resized.connect(insets)
	canvas.add_child(safe)
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	insets()

func insets():
	var margin := Vector2(32,22)
	if OS.has_feature("mobile"):
		var area := DisplayServer.get_display_safe_area()
		var display := Vector2(DisplayServer.screen_get_size())
		if display.x > 0 and area.has_area():
			var edges := Vector2(area.position).max(display-Vector2(area.end))
			margin = margin.max(edges*canvas.size/display+Vector2(12,10))
	safe.position = margin
	safe.size = canvas.size-2*margin

func clear(city := false, dim := false):
	buttons.clear()
	marks.clear()
	for node in canvas.get_children():
		if node != safe:
			canvas.remove_child(node)
			node.queue_free()
	for node in safe.get_children():
		safe.remove_child(node)
		node.queue_free()
	if city:
		var sky = Skyline.new()
		canvas.add_child(sky)
		sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if dim:
		var bg = ColorRect.new()
		bg.color = Color("030d1abf")
		canvas.add_child(bg)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.move_child(safe,-1)
	notice = null
	stick = null
	meter = null

func place(parent, node, pos: Vector2, dims: Vector2, anchor := Vector2.ZERO):
	parent.add_child(node)
	node.set_anchor(SIDE_LEFT,anchor.x)
	node.set_anchor(SIDE_RIGHT,anchor.x)
	node.set_anchor(SIDE_TOP,anchor.y)
	node.set_anchor(SIDE_BOTTOM,anchor.y)
	node.position = pos+parent.size*anchor
	node.size = dims
	return node

func rect(parent,pos,dims,color):
	var block := ColorRect.new()
	block.color = color
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return place(parent,block,pos,dims)

func label(parent,text,pos,px=20,tint=WHITE,heading=false):
	var item := Label.new()
	item.text = text
	item.add_theme_font_override("font",TITLE if heading else body_font)
	item.add_theme_font_size_override("font_size",px)
	item.add_theme_color_override("font_color",tint)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return place(parent,item,pos,Vector2.ZERO)

func style(fill,edge):
	var box = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(5)
	box.content_margin_left = 20
	box.content_margin_right = 20
	return box

func button(parent,key,text,pos,dims,primary=false,index=-1,px=21):
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font",TITLE)
	b.add_theme_font_size_override("font_size",px)
	b.add_theme_stylebox_override("normal",style(MINT if primary else Color("0d2236ec"),MINT if primary else Color("376076")))
	b.add_theme_stylebox_override("hover",style(Color("93ffec") if primary else Color("173951"),MINT))
	b.add_theme_stylebox_override("pressed",style(AMBER,AMBER))
	b.add_theme_stylebox_override("disabled",style(Color("0b192999"),Color("244256")))
	for state in ["font_color","font_hover_color"]:
		b.add_theme_color_override(state,INK if primary else WHITE)
	b.add_theme_color_override("font_pressed_color",INK)
	b.add_theme_color_override("font_disabled_color",Color("748da1"))
	b.pressed.connect(func(): action.emit(key,index))
	buttons[key if index == -1 else key+str(index)] = b
	return place(parent,b,pos,dims)

func panel(width:float,height:float):
	var body := Panel.new()
	body.add_theme_stylebox_override("panel",style(Color("081929fb"),Color("396478")))
	place(safe,body,Vector2(-width,-height)/2,Vector2(width,height),Vector2(0.5,0.5))
	rect(body,Vector2(24,0),Vector2(86,4),MINT)
	return body

func menu(has_save:bool, message:String):
	clear(true)
	var group = place(safe,Control.new(),Vector2(53,-281),Vector2(620,560),Vector2(0,0.5))
	rect(group,Vector2(0,5),Vector2(38,4),AMBER)
	label(group,cfg.word("city")+"     /     2091",Vector2(55,-5),16,AMBER,true)
	label(group,"ZERO",Vector2(-5,27),89,WHITE,true)
	label(group,"SIGNAL",Vector2(-5,105),89,MINT,true)
	for j in 3:
		rect(group,Vector2(278+j*13,91-j*11),Vector2(7,15+j*11),AMBER)
	label(group,cfg.word("episode"),Vector2(0,217),18,WHITE,true)
	var keys = ["continue","new","settings","credits"] if has_save else ["new","continue","settings","credits"]
	for i in keys.size():
		var b = button(group,keys[i],cfg.word(keys[i]),Vector2(0,276+68*i),Vector2(384,57),i==0)
		b.disabled = keys[i] == "continue" and not has_save
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if i == 0:
			label(b,"›",Vector2(340,4),34,INK,true)
	label(group,"V 0.1.0     /     ARM64",Vector2(0,562),15,Color("92b5c7"),true)
	if message != "": label(group,cfg.word(message),Vector2(0,595),17,AMBER)

func settings(in_game:bool):
	clear(not in_game,true)
	var body = panel(608,612)
	label(body,cfg.word("settings"),Vector2(32,24),34,WHITE,true)
	var v = cfg.values
	var names = ["Русский" if v.lang == "ru" else "English","× %.1f" % v.sensitivity,
		str(v.size),str(roundi(v.quality*100))+"%",str(v.fps),cfg.word("on" if v.timer else "off")]
	var i := 0
	for key in cfg.OPTIONS:
		var y = 93+69*i
		label(body,cfg.word(key),Vector2(32,y+9),22)
		button(body,"cfg_"+key,names[i],Vector2(384,y),Vector2(192,52))
		i += 1
	button(body,"back",cfg.word("back"),Vector2(32,528),Vector2(544,57),true)

func credits():
	clear(true,true)
	var body = panel(730,432)
	label(body,cfg.word("credits"),Vector2(32,26),33,MINT,true)
	label(body,cfg.word("by"),Vector2(32,96),22)
	label(body,"Godot 4.4.1   /   MIT   /   godotengine.org/license",Vector2(32,144),21)
	label(body,"Russo One   /   Jovanny Lemonad   /   SIL OFL 1.1",Vector2(32,192),21)
	label(body,"Manrope   /   The Manrope Project Authors   /   SIL OFL 1.1",Vector2(32,240),21)
	button(body,"back",cfg.word("back"),Vector2(32,342),Vector2(666,59),true)

func confirm():
	clear(true,true)
	var body = panel(636,275)
	var msg = label(body,cfg.word("replace"),Vector2(32,46),25,WHITE,true)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.size = Vector2(568,102)
	button(body,"back",cfg.word("back"),Vector2(32,176),Vector2(273,60),true)
	button(body,"reset",cfg.word("yes"),Vector2(322,176),Vector2(282,60))

func pause_screen():
	clear(false,true)
	var body = panel(456,354)
	label(body,cfg.word("pause"),Vector2(28,26),34,WHITE,true)
	var i = 0
	for key in ["resume","settings","menu"]:
		button(body,key,cfg.word(key),Vector2(28,94+i*75),Vector2(400,60),i==0)
		i += 1

func hud(room,data):
	clear()
	var plaque = rect(safe,Vector2.ZERO,Vector2(454,85),Color("061422eb"))
	rect(plaque,Vector2.ZERO,Vector2(4,85),MINT)
	label(plaque,"01   /   "+cfg.word(data.room),Vector2(20,11),16,MINT,true)
	var task = "ride" if data.room == "corridor" else ("leave" if data.choices.has("order") else "answer")
	label(plaque,cfg.word(task),Vector2(20,36),21,WHITE,true)
	var slot = place(safe,Control.new(),Vector2(-74,0),Vector2(74,64),Vector2(1,0))
	pause_key = button(slot,"pause","II",Vector2.ZERO,slot.size,false,-1,26)
	stick = place(safe,Stick.new(),Vector2(44,-218),Vector2(180,180),Vector2(0,1))
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var area = place(safe,Control.new(),Vector2(-294,-136),Vector2(254,82),Vector2.ONE)
	interact = button(area,"use","",Vector2.ZERO,area.size,true)
	interact.visible = false
	for spot in room.points:
		var tag = Panel.new()
		tag.add_theme_stylebox_override("panel",style(Color("041528df"),Color("59989d")))
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place(safe,tag,Vector2.ZERO,Vector2(0,36))
		var nameplate = label(tag,cfg.word(spot.key),Vector2(13,5),17,WHITE,true)
		tag.size.x = nameplate.size.x + 26
		marks[spot] = tag
	notice = label(safe,"",Vector2.ZERO,17,AMBER,true)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_constant_override("outline_size",6)
	notice.add_theme_color_override("font_outline_color",INK)
	notice.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	notice.offset_left = -290
	notice.offset_right = 290
	notice.offset_top = -42
	notice.offset_bottom = -8
	if not data.choices.has("order"): notice.text = cfg.word("move")

func markers(camera, nearby):
	interact.visible = nearby != null
	if nearby: interact.text = cfg.word(nearby.key)
	var occupied := [Rect2(Vector2.ZERO,Vector2(460,91)),stick.get_rect(),pause_key.get_global_rect()]
	occupied.append(Rect2(safe.size*0.5-Vector2(62,132),Vector2(124,268)))
	if interact.visible: occupied.append(interact.get_global_rect())
	for spot in marks:
		var tag = marks[spot]
		var pos = spot.global_position
		tag.visible = false
		if camera.is_position_behind(pos): continue
		var point = camera.unproject_position(pos)-safe.position
		tag.position = point-tag.size*0.5
		if not Rect2(Vector2.ZERO,safe.size).encloses(tag.get_rect()): continue
		if occupied.any(func(r): return r.intersects(tag.get_rect())): continue
		tag.visible = true
		tag.get_child(0).modulate = MINT if spot == nearby else WHITE
		occupied.append(tag.get_rect())

func dialogue(story, timed):
	clear(false,true)
	var body = panel(828,465 if story.options.size() > 0 else 284)
	label(body,cfg.word(story.line.speaker),Vector2(30,26),20,MINT,true)
	var text = label(body,cfg.local(story.line.text),Vector2(30,67),int(cfg.values.size))
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size = Vector2(768,106)
	if story.id == "terminal":
		button(body,"cancel",cfg.word("close"),Vector2(638,14),Vector2(160,46),false,-1,17)
	if timed and story.seconds > 0:
		meter = rect(body,Vector2(30,153),Vector2(768,4),AMBER)
	if story.options.is_empty():
		button(body,"advance",cfg.word("next"),Vector2(30,194),Vector2(768,60),true)
	else:
		for i in story.options.size():
			var option = story.options[i]
			var reply = button(body,"pick",cfg.local(option.text),Vector2(30,178+i*67),Vector2(768,57),false,i)
			reply.alignment = HORIZONTAL_ALIGNMENT_LEFT

func summary(data,story,ok):
	clear(true,true)
	var body = panel(678,424)
	label(body,cfg.word("preview"),Vector2(32,32),19,MINT,true)
	label(body,cfg.word("done"),Vector2(32,75),35,WHITE,true)
	var y = 145
	for pair in [["order","terminal"],["route","route"]]:
		for option in story.lines[pair[1]].options:
			if option.id == data.choices[pair[0]]:
				label(body,cfg.word(pair[0])+"    /    "+cfg.local(option.text),Vector2(32,y),21)
		y += 50
	label(body,cfg.word("saved" if ok else "failed"),Vector2(32,268),18,AMBER)
	button(body,"menu",cfg.word("menu"),Vector2(32,334),Vector2(614,60),true)
