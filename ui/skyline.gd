extends TextureRect

func _ready():
	texture = preload("res://assets/art/horizon.png")
	material = ShaderMaterial.new()
	material.shader = preload("res://shaders/menu_rain.gdshader")
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
