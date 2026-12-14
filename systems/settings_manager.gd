extends RefCounted

const PATH = "user://settings.cfg"
const OPTIONS = {"lang":["ru","en"], "sensitivity":[0.6,1.0,1.5,2.0], "size":[18,21,24],
	"quality":[0.6,0.8,1.0], "fps":[30,60], "timer":[true,false], "qte":["normal","easy","auto"]}
var values := {"lang":"ru", "sensitivity":1.0, "size":21, "quality":0.8, "fps":30, "timer":true, "qte":"normal"}
var strings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/ui.json"))

func _init():
	var file := ConfigFile.new()
	if file.load(PATH) == OK:
		for key in OPTIONS:
			var value = file.get_value("game",key)
			if value in OPTIONS[key]:
				values[key] = value

func cycle(key: String):
	var items = OPTIONS[key]
	values[key] = items[(items.find(values[key])+1) % items.size()]
	var file := ConfigFile.new()
	for name in values:
		file.set_value("game",name,values[name])
	return file.save(PATH) == OK

func local(pair: Array) -> String:
	return pair[0 if values.lang == "ru" else 1]

func word(key: String) -> String:
	return local(strings[key])

func apply(viewport: Viewport):
	Engine.max_fps = int(values.fps)
	viewport.scaling_3d_scale = values.quality
