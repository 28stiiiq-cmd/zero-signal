extends CanvasLayer

signal action(key: String, index: int)
const Skyline = preload("res://ui/skyline.gd")
const Stick = preload("res://ui/stick.gd")
const Action = preload("res://ui/action.gd")
const Reticle = preload("res://ui/reticle.gd")
const TITLE = preload("res://assets/fonts/russoone.ttf")
const REGULAR = preload("res://assets/fonts/manrope.ttf")
const AMBER = Color("ffb333")
const MINT = Color("86e8df")
const WHITE = Color("fff9ea")
const INK = Color("050e1b")
var canvas := Control.new()
var safe := Control.new()
var cfg
var body_font := FontVariation.new()
var bold := FontVariation.new()
var stick
var interact
var pause_key
var meter
var notice
var marks := {}
var buttons := {}

func _ready():
	for font in [body_font,bold]:
		font.base_font = REGULAR
		font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"): 595 if font==body_font else 790}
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

func shade(a: Color,b: Color,vertical:=false):
	var gradient = Gradient.new()
	gradient.colors = PackedColorArray([a,b])
	var paint = GradientTexture2D.new()
	paint.gradient = gradient
	paint.fill_to = Vector2.DOWN if vertical else Vector2.RIGHT
	paint.width = 1 if vertical else 128
	paint.height = 128 if vertical else 1
	var fade := TextureRect.new()
	fade.texture = paint
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.move_child(safe,-1)
	return fade

func clear(city := false, dim := false):
	buttons.clear()
	marks.clear()
	for node in canvas.get_children():
		if node != safe:
			node.hide()
			node.queue_free()
	for node in safe.get_children():
		node.hide()
		node.queue_free()
	if city:
		var sky = Skyline.new()
		canvas.add_child(sky)
		sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shade(Color(INK,.53),Color(INK,0)).anchor_right = .62
	if dim:
		shade(Color(INK,.99),Color(INK,.19))
		shade(Color(INK,.85),Color(INK,0)).anchor_right = .73
	canvas.move_child(safe,-1)
	notice = null
	stick = null
	meter = null

func place(parent,node,pos:Vector2,dims:Vector2,anchor:=Vector2.ZERO):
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

func button(parent,key,text,pos,dims,primary=false,index=-1,px=23):
	var b = Action.new()
	b.text = text
	b.face = bold
	b.pixels = px
	b.role = key
	b.primary = primary
	b.number = index
	b.pressed.connect(func(): action.emit(key,index))
	buttons[key if index == -1 else key+str(index)] = b
	return place(parent,b,pos,dims)

func column(height):
	return place(safe,Control.new(),Vector2(60,-height/2.),Vector2(680,height),Vector2(0,.5))

func section(body,text):
	rect(body,Vector2(0,1),Vector2(48,4),AMBER)
	label(body,text,Vector2(0,19),38,WHITE,true)

func menu(has_save:bool, message:String):
	clear(true)
	var group = column(549)
	var logo := TextureRect.new()
	logo.texture = preload("res://assets/art/title.svg")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	place(group,logo,Vector2(-11,0),Vector2(456,192))
	label(group,cfg.word("episode"),Vector2(0,203),17,WHITE,true)
	var keys = ["continue","new","settings","credits"] if has_save else ["new","settings","credits"]
	for i in keys.size():
		var key = keys[i]
		button(group,key,cfg.word(key),Vector2(-7,274+66*i),Vector2(330,57),i==0)
	if message != "": label(group,cfg.word(message),Vector2(0,558),17,AMBER)
	var version = label(safe,"v"+str(ProjectSettings.get_setting("application/config/version")),Vector2.ZERO,15,Color("abbfc7"))
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	version.position.x = 60

func settings(in_game:bool):
	clear(not in_game,true)
	var body = column(596)
	section(body,cfg.word("settings"))
	var v = cfg.values
	var names = ["Русский" if v.lang == "ru" else "English","× %.1f" % v.sensitivity,
		str(v.size),str(roundi(v.quality*100))+"%",str(v.fps),cfg.word("on" if v.timer else "off"),cfg.word(v.qte)]
	var i := 0
	for key in cfg.OPTIONS:
		var y = 93+65*i
		rect(body,Vector2(0,y+60),Vector2(577,1),Color("8abdd240"))
		label(body,cfg.word(key),Vector2(0,y+13),22)
		button(body,"cfg_"+key,names[i],Vector2(352,y),Vector2(225,56))
		i += 1
	button(body,"back",cfg.word("back"),Vector2(-8,552),Vector2(214,56),true)

func credits():
	clear(true,true)
	var body = column(459)
	section(body,cfg.word("credits"))
	label(body,cfg.word("by"),Vector2(0,102),22,AMBER)
	label(body,cfg.word("art"),Vector2(0,300),17)
	label(body,"Godot 4.4.1   /   MIT   /   godotengine.org/license",Vector2(0,161),20)
	label(body,"Russo One   /   Jovanny Lemonad   /   SIL OFL 1.1",Vector2(0,209),20)
	label(body,"Manrope   /   The Manrope Project Authors   /   SIL OFL 1.1",Vector2(0,257),20)
	button(body,"back",cfg.word("back"),Vector2(-8,361),Vector2(214,56),true)

func confirm():
	clear(true,true)
	var body = column(316)
	section(body,cfg.word("new"))
	var msg = label(body,"",Vector2(0,108),24)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.size = Vector2(511,93)
	msg.text = cfg.word("replace")
	button(body,"back",cfg.word("back"),Vector2(-8,226),Vector2(225,60),true)
	button(body,"reset",cfg.word("yes"),Vector2(241,226),Vector2(295,60))

func pause_screen():
	clear(false,true)
	var body = column(352)
	section(body,cfg.word("pause"))
	var i = 0
	for key in ["resume","settings","menu"]:
		button(body,key,cfg.word(key),Vector2(-8,112+i*72),Vector2(356,60),i==0)
		i += 1

var floor_count
func arrival(route):
	clear()
	shade(Color(INK,.98),Color(INK,0),true).anchor_bottom = .24
	var base = place(safe,Control.new(),Vector2(45,-160),Vector2(670,117),Vector2(0,1))
	rect(base,Vector2.ZERO,base.size,Color(INK,.88))
	rect(base,Vector2.ZERO,Vector2(6,117),AMBER)
	floor_count = label(base,"47",Vector2(26,12),68,AMBER,true)
	label(base,cfg.word("street"),Vector2(155,20),26,WHITE,true)
	label(base,cfg.word("via_"+route),Vector2(155,65),21,MINT)
	var slot = place(safe,Control.new(),Vector2(-259,-118),Vector2(225,64),Vector2.ONE)
	button(slot,"skip",cfg.word("skip"),Vector2.ZERO,slot.size,false,-1,19)

func hud(room,data):
	clear()
	shade(Color(INK,.9),Color(INK,0),true).anchor_bottom = .24
	var task = "find" if data.room == "street" else "ride" if data.room == "corridor" else ("leave" if data.choices.has("order") else "answer")
	var focus = {"find":"pickup","ride":"lift","leave":"door","answer":"terminal"}[task]
	var plaque = place(safe,Control.new(),Vector2(17,10),Vector2(426,75))
	label(plaque,cfg.word(data.room),Vector2(0,0),15,AMBER,true)
	var objective = label(plaque,cfg.word(task),Vector2(0,23),21)
	objective.add_theme_font_override("font",bold)
	objective.add_theme_color_override("font_shadow_color",INK)
	var slot = place(safe,Control.new(),Vector2(-74,0),Vector2(74,65),Vector2(1,0))
	pause_key = button(slot,"pause","",Vector2.ZERO,slot.size)
	stick = place(safe,Stick.new(),Vector2(44,-218),Vector2(180,180),Vector2(0,1))
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var area = place(safe,Control.new(),Vector2(-282,-139),Vector2(260,69),Vector2.ONE)
	interact = button(area,"use","",Vector2.ZERO,area.size,true)
	interact.visible = false
	for spot in room.points:
		var tag = Reticle.new()
		tag.goal = spot.key == focus
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place(safe,tag,Vector2.ZERO,Vector2(40,40))
		marks[spot] = tag
	notice = label(safe,"",Vector2.ZERO,17,WHITE)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_constant_override("outline_size",5)
	notice.add_theme_color_override("font_outline_color",INK)
	notice.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	notice.offset_left = -290
	notice.offset_right = 290
	notice.offset_top = -42
	notice.offset_bottom = -8
	if not data.choices.has("order"):
		notice.text = cfg.word("move")
		var tween = notice.create_tween()
		tween.tween_interval(5)
		tween.tween_property(notice,"modulate:a",0,.45)

func markers(camera, nearby):
	interact.visible = nearby != null
	if nearby: interact.text = cfg.word(nearby.key)
	var occupied := [Rect2(Vector2.ZERO,Vector2(440,87)),stick.get_rect(),Rect2(pause_key.global_position-safe.position,pause_key.size)]
	occupied.append(Rect2(safe.size*0.5-Vector2(76,166),Vector2(152,332)))
	if interact.visible: occupied.append(Rect2(interact.global_position-safe.position,interact.size))
	for spot in marks:
		var tag = marks[spot]
		tag.visible = false
		if spot.key in ["relay","noodles","transit"] and spot.distance(camera.get_parent().position)>6.6: continue
		if camera.is_position_behind(spot.global_position): continue
		var point = camera.unproject_position(spot.global_position)-safe.position
		tag.position = point-tag.size*0.5
		if tag.goal: tag.position = tag.position.clamp(Vector2(0,78),safe.size-tag.size)
		if spot.key == "pickup" and occupied[3].intersects(tag.get_rect()):
			tag.position.y = safe.size.y*.5-210
		if not Rect2(Vector2.ZERO,safe.size).encloses(tag.get_rect()): continue
		if occupied.any(func(r): return r.intersects(tag.get_rect())): continue
		tag.visible = true
		tag.near = spot == nearby
		occupied.append(tag.get_rect())

func dialogue(story, timed):
	clear()
	shade(Color(INK,.0),Color(INK,.98))
	var shade_right = shade(Color(INK,0),Color(INK,.95))
	shade_right.anchor_left = .36
	var has_choice = not story.options.is_empty()
	var base_y = -218 if has_choice else -128
	var body = place(safe,Control.new(),Vector2(-585,base_y),Vector2(540,444),Vector2(1,.5))
	rect(body,Vector2(0,10),Vector2(32,3),AMBER)
	label(body,cfg.word(story.line.speaker),Vector2(45,-2),19,AMBER,true)
	var text = label(body,"",Vector2(0,46),int(cfg.values.size)+3)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size = Vector2(537,157)
	text.name = "Subtitle"
	text.text = cfg.local(story.line.text)
	if story.id == "terminal":
		button(body,"cancel",cfg.word("close"),Vector2(486,-14),Vector2(55,55))
	if timed and story.seconds > 0:
		rect(body,Vector2(0,126),Vector2(526,3),Color("ffffff33"))
		meter = rect(body,Vector2(0,126),Vector2(526,3),AMBER)
	if has_choice:
		for i in story.options.size():
			var option = story.options[i]
			button(body,"pick",cfg.local(option.text),Vector2(-8,157+i*69),Vector2(545,59),false,i,22)
	else:
		var more = button(body,"advance",cfg.word("next"),Vector2(-8,223),Vector2(248,60),true)
		var below_text = func(): more.position.y = text.position.y+text.size.y+20
		text.resized.connect(below_text)
		below_text.call()

func summary(data,story,ok):
	clear(true,true)
	var body = column(454)
	section(body,cfg.word("done"))
	label(body,cfg.word("preview"),Vector2(0,92),19,MINT)
	var y = 162
	for pair in [["order","terminal"],["route","route"]]:
		for option in story.lines[pair[1]].options:
			if option.id == data.choices[pair[0]]:
				label(body,cfg.word(pair[0]),Vector2(0,y),20,AMBER)
				label(body,cfg.local(option.text),Vector2(138,y),21)
		y += 54
	label(body,cfg.word("saved" if ok else "failed"),Vector2(0,298),18)
	button(body,"menu",cfg.word("menu"),Vector2(-8,372),Vector2(315,60),true)
