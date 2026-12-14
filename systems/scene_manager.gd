extends Node3D

const SCENES = {"street":preload("res://episodes/ep01/street.tscn"),"apartment":preload("res://episodes/ep01/apartment.tscn"), "corridor":preload("res://episodes/ep01/corridor.tscn")}
var current

func unload():
	if current != null:
		remove_child(current)
		current.queue_free()
		current = null

func enter(data):
	unload()
	current = SCENES[data.room].instantiate()
	add_child(current)
	var player = current.player
	player.position = Vector3(data.at[0],0.01,data.at[1])
	player.yaw = data.yaw
	player.aim()
	current.update_walls()
