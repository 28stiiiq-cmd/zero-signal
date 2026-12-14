extends SceneTree

# Convert generator output offline. The APK contains only Godot's compressed scenes.
func _initialize():
	for asset in OS.get_cmdline_user_args():
		var loader := GLTFDocument.new()
		var state := GLTFState.new()
		if loader.append_from_file("res://tools/" + asset + ".glb",state) != OK:
			quit(1)
			return
		var root_node = loader.generate_scene(state)
		root_node.name = asset
		var packed := PackedScene.new()
		if packed.pack(root_node) != OK or ResourceSaver.save(packed,"res://assets/models/"+asset+".scn",ResourceSaver.FLAG_COMPRESS) != OK:
			quit(1)
			return
		root_node.free()
	quit()
