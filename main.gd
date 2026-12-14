extends Node3D
var player: CharacterBody3D
var terminal_pos = Vector3(2.6,0,-2.0)
var dialog: PanelContainer
var status: Label
var interact: Button
var hud: Control
var flags: Dictionary = {}
var touch_dirs: Dictionary = {}
const SAVE = "user://zero_signal.json"

func block(pos: Vector3, dims: Vector3, color: Color, solid := true):
	var node = StaticBody3D.new() if solid else Node3D.new()
	add_child(node)
	node.position = pos
	var mesh = MeshInstance3D.new()
	var shape = BoxMesh.new()
	shape.size = dims
	mesh.mesh = shape
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	node.add_child(mesh)
	if solid:
		var col = CollisionShape3D.new()
		var box = BoxShape3D.new()
		box.size = dims
		col.shape = box
		node.add_child(col)
	return node

func _ready():
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("101722")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("a0b6d0")
	env.environment.ambient_light_energy = 0.8
	add_child(env)
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55,-30,0)
	light.light_energy = 1.2
	add_child(light)
	block(Vector3(0,-0.15,0),Vector3(9,0.3,7),Color("303c4b"))
	block(Vector3(0,1.3,-3.5),Vector3(9,2.6,0.2),Color("253042"))
	block(Vector3(-4.5,1.3,0),Vector3(0.2,2.6,7),Color("253042"))
	block(Vector3(4.5,1.3,0),Vector3(0.2,2.6,7),Color("253042"))
	block(Vector3(0,0.2,3.5),Vector3(9,0.4,0.2),Color("253042"))
	block(Vector3(-2.8,0.3,-1.7),Vector3(2,0.6,2.7),Color("526078"))
	block(Vector3(-2.8,0.67,-2.5),Vector3(1.7,0.15,0.6),Color("b0b8c5"),false)
	block(Vector3(2.6,0.5,-2.6),Vector3(2.3,1,0.9),Color("38485b"))
	var screen = block(Vector3(2.6,1.4,-2.65),Vector3(1.3,0.65,0.12),Color("21d4cc"),false)
	var sm = screen.get_child(0).material_override as StandardMaterial3D
	sm.emission_enabled = true
	sm.emission = Color("21d4cc")
	player = CharacterBody3D.new()
	add_child(player)
	player.position = Vector3(0,0.9,1)
	var collision = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)
	var body = MeshInstance3D.new()
	var body_mesh = CapsuleMesh.new()
	body_mesh.radius = 0.32
	body_mesh.height = 1.8
	body.mesh = body_mesh
	var material = StandardMaterial3D.new()
	material.albedo_color = Color("e2bd43")
	body.material_override = material
	player.add_child(body)
	var camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	camera.fov = 60.0
	camera.position = Vector3(0,8,9)
	camera.look_at(Vector3.ZERO)
	if FileAccess.file_exists(SAVE):
		var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if data is Dictionary:
			flags = data
	build_ui()

const ACCENT = Color("57eee0")
const COMPLETE = "Демо завершено. Решение сохранено локально."

func panel_style(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	return style

func make_button(parent: Node, title: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = title
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(90, 50)
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_stylebox_override("normal", panel_style(Color("192c3d"), Color("396073")))
	b.add_theme_stylebox_override("hover", panel_style(Color("1d4350"), ACCENT))
	b.add_theme_stylebox_override("pressed", panel_style(Color("17645e"), ACCENT))
	b.add_theme_stylebox_override("disabled", panel_style(Color("132131"), Color("263c51")))
	b.add_theme_color_override("font_disabled_color", Color("8ba3b7"))
	parent.add_child(b)
	if action.is_valid():
		b.pressed.connect(action)
	return b

func build_ui():
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := Label.new()
	hud.add_child(title)
	title.position = Vector2(44, 20)
	title.text = "ZERO SIGNAL   /   ЭПИЗОД 01"
	title.modulate = ACCENT
	status = Label.new()
	hud.add_child(status)
	status.position = Vector2(44, 46)
	status.text = COMPLETE if flags.has("first_reply") else "Подойдите к бирюзовому терминалу"
	var pad := GridContainer.new()
	pad.name = "Movement"
	pad.columns = 3
	hud.add_child(pad)
	pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	pad.offset_left = 44
	pad.offset_top = -166
	var arrows := {Vector2.UP:"↑", Vector2.DOWN:"↓", Vector2.LEFT:"←", Vector2.RIGHT:"→"}
	for d in [Vector2.ZERO, Vector2.UP, Vector2.ZERO, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT]:
		if d == Vector2.ZERO:
			pad.add_child(Control.new())
		else:
			var b := make_button(pad, arrows[d], Callable())
			b.add_theme_font_size_override("font_size", 27)
			b.custom_minimum_size = Vector2(70, 64)
			b.button_down.connect(func(): touch_dirs[b] = d)
			b.button_up.connect(func(): touch_dirs.erase(b))
	interact = make_button(hud, "Терминал" if OS.has_feature("mobile") else "Терминал [E]", open_dialog)
	interact.custom_minimum_size = Vector2(160, 64)
	interact.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact.offset_left = -204
	interact.offset_top = -98
	interact.offset_right = -44
	interact.offset_bottom = -34
	dialog = PanelContainer.new()
	layer.add_child(dialog)
	dialog.custom_minimum_size = Vector2(480, 350)
	dialog.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dialog.grow_horizontal = Control.GROW_DIRECTION_BOTH
	dialog.grow_vertical = Control.GROW_DIRECTION_BOTH
	var panel := panel_style(Color("0c1928"), Color("399b9b"))
	panel.set_content_margin_all(22)
	dialog.add_theme_stylebox_override("panel", panel)
	dialog.hide()

func close_dialog():
	dialog.hide()
	hud.show()

func open_dialog():
	if player.position.distance_to(terminal_pos) > 2.3 or dialog.visible:
		return
	touch_dirs.clear()
	hud.hide()
	for child in dialog.get_children():
		dialog.remove_child(child)
		child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	dialog.add_child(content)
	var speaker := Label.new()
	speaker.text = "ЗАКАЗЧИК"
	speaker.modulate = ACCENT
	content.add_child(speaker)
	var label := Label.new()
	label.text = "Есть срочная доставка. Оплата тройная."
	label.add_theme_font_size_override("font_size", 19)
	content.add_child(label)
	var replies = ["Согласен.","Сначала подробности.","Слишком подозрительно.","[Промолчать]"]
	for i in range(replies.size()):
		make_button(content,replies[i],func(): choose(i,content,label))
	make_button(content, "Закрыть", close_dialog)
	dialog.show()

func choose(i: int, content: VBoxContainer, label: Label):
	var updated := flags.duplicate()
	updated["first_reply"] = i
	updated["trait"] = ["pragmatism","curiosity","caution","restraint"][i]
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	var saved := false
	if file:
		file.store_string(JSON.stringify(updated))
		file.flush()
		saved = file.get_error() == OK
		file.close()
	if saved:
		flags = updated
	label.text = ["Координаты отправлены.","Контейнер с данными. Это всё.","Предложение действует сегодня.","Координаты у тебя."][i]
	for child in content.get_children():
		if child is Button:
			child.hide()
	make_button(content,"Завершить демо",func():
		close_dialog()
		status.text = COMPLETE if saved else "Не удалось сохранить решение. Повторите у терминала.")

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		touch_dirs.clear()

func _physics_process(delta):
	var direction = Vector2.ZERO
	if not dialog.visible:
		direction = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
		for d in touch_dirs.values():
			direction += d
		direction = direction.limit_length()
	player.velocity.x = direction.x * 3.2
	player.velocity.z = direction.y * 3.2
	if not player.is_on_floor():
		player.velocity.y -= 9.8 * delta
	player.move_and_slide()
	interact.disabled = player.position.distance_to(terminal_pos) > 2.3 or dialog.visible

func _unhandled_key_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		open_dialog()
