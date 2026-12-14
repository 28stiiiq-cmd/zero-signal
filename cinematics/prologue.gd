extends Control

const LINES = [
	["В детстве я считал огни на эстакаде.","As a kid, I counted the lights on the overpass."],
	["Мама говорила, что каждый третий едет домой.","Mum said every third light was heading home."],
	["В эфире что-то есть…","Something on the line…"],
	["Опять этот голос. Он знает моё имя.","That voice again. It knows my name."],
	["Ещё один заказ. И я тоже поеду домой.","One last job. Then I’m going home too."]
]
var t := 0.0
var qte = preload("res://systems/qte_manager.gd").new()
var audio := AudioStreamPlayer.new()
var view
var room
var subtitle
var catch_key
var logo

func begin(ui,stage):
	view = ui
	room = stage
	audio.stream = preload("res://assets/audio/shift.wav")
	add_child(audio)
	setup()
	audio.play()

func setup():
	view.clear()
	if not get_parent(): view.add_child(self)
	show()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var safe = Control.new()
	add_child(safe)
	safe.position = view.safe.position
	safe.size = view.safe.size
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.button(safe,"skip",view.cfg.word("skip"),Vector2(safe.size.x-244,12),Vector2(220,58),false,-1,19)
	catch_key = view.button(safe,"catch",view.cfg.word("catch"),Vector2(safe.size.x/2-182,safe.size.y-207),Vector2(364,76),true)
	subtitle = view.label(safe,"",Vector2(10,safe.size.y-75),view.cfg.values.size)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.size.x = safe.size.x-20
	logo = TextureRect.new()
	logo.texture = preload("res://assets/art/title.svg")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.place(safe,logo,Vector2(-242,-104),Vector2(484,204),Vector2(.5,.5))
	audio.stream_paused = false
	step(0.0)

func suspend():
	audio.stream_paused = true
	hide()
	for child in get_children():
		if child != audio:
			remove_child(child)
			child.queue_free()

func step(delta:float):
	t += delta
	var p = room.player
	var cam = p.camera
	if t < 12:
		var u = smoothstep(0.,12.,t)
		cam.position = Vector3(-.86+u*1.1,1.909,-3.28+u*1.12)
		cam.look_at(Vector3(-.66+.38*u,1.96,-3.45))
		cam.fov = 49+u*10
	elif not p.in_portrait:
		p.portrait(true,"prologue","signal")
	if t >= 8 and qte.duration == 0:
		qte.start(4.0,view.cfg.values.qte)
		delta = t-8
	qte.step(delta)
	catch_key.visible = qte.duration > 0 and qte.result == ""
	var i = 0 if t < 4 else (1 if t < 8 else (2 if t < 12 else (3 if t < 16 else 4)))
	var line = LINES[i]
	if i == 3 and qte.result == "": line = LINES[2]
	if i == 3 and qte.result == "lost": line = ["Тишина. А ведь кто-то звал меня.","Silence. Someone was calling me."]
	if i == 2 and qte.result in ["auto","caught"]: line = ["«Кай… Седьмой шлюз…»","“Kai… Gate Seven…”"]
	subtitle.text = view.cfg.local(line) if t < 19 else ""
	if i == 3 and qte.result != "" and p.camera.cue == "prologue":
		p.camera.cue = "recognition"
		p.pose.react("recognition","kai",subtitle.text,.7)
	logo.visible = t >= 16
	logo.modulate.a = smoothstep(16.,17.,t)
	room.update_walls()
	queue_redraw()

func _draw():
	var w = size.x
	var h = size.y
	if t < 12:
		for i in 145:
			var y = fmod(i*173.7+t*(420+i%6*82),h)
			var x = fposmod(i*379.5-y*.16,w)
			draw_line(Vector2(x,y),Vector2(x-3,y+19),Color(.66,.86,1,.25),1.2)
		if t < 4:
			var x = 56 + view.safe.position.x
			var y = h-179
			var title = view.cfg.word("city")
			var length_px = view.TITLE.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x+152
			draw_rect(Rect2(x,y,length_px,55),Color(.014,.041,.09,.91))
			draw_rect(Rect2(x,y,5,55),view.AMBER)
			draw_string(view.TITLE,Vector2(x+21,y+37),title,HORIZONTAL_ALIGNMENT_LEFT,-1,25,view.WHITE)
			draw_string(view.TITLE,Vector2(x+length_px-95,y+37),"2091",HORIZONTAL_ALIGNMENT_LEFT,-1,25,view.AMBER)
		if t >= 8 and fmod(t,.87)<.09:
			for i in 6:
				draw_rect(Rect2(0,fmod(t*410+i*143,h),w,i+1),Color(.2,.93,.97,.22))
	if t >= 16: draw_rect(Rect2(Vector2.ZERO,size),Color(.01,.04,.09,.86*smoothstep(16.,17.,t)))
	draw_rect(Rect2(0,0,w,88),Color(.02,.04,.08,.8))
	draw_rect(Rect2(0,h-96,w,96),Color(.02,.04,.08,.92))
	if catch_key.visible:
		draw_rect(Rect2(w/2-169,h-121,338*qte.left/qte.duration,4),view.AMBER)
