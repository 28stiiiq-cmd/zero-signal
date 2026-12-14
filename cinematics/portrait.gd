extends Camera3D

# Two tracks share a starting frame. Only the virtual lens moves during the line.
const DURATION := 2.4
const FRAME_OFFSET := .406
var clips := AnimationPlayer.new()
var mixer := AnimationTree.new()
var shot_time := 0.0
var cue := ""

func _ready():
	clips.name = "Shots"
	add_child(clips)
	var library := AnimationLibrary.new()
	var graph := AnimationNodeBlendTree.new()
	for key in ["listen","alarm"]:
		var clip := Animation.new()
		clip.length = DURATION
		add_curve(clip,":fov",48.0,46.0 if key=="listen" else 42.0)
		add_curve(clip,":h_offset",FRAME_OFFSET*1.049,FRAME_OFFSET if key=="listen" else FRAME_OFFSET*.91)
		library.add_animation(key,clip)
		var track := AnimationNodeAnimation.new()
		track.animation = key
		graph.add_node(key,track)
	clips.add_animation_library("",library)
	graph.add_node("reaction",AnimationNodeBlend2.new())
	graph.connect_node("reaction",0,"listen")
	graph.connect_node("reaction",1,"alarm")
	graph.connect_node("output",0,"reaction")
	mixer.tree_root = graph
	mixer.anim_player = ^"../Shots"
	mixer.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	add_child(mixer)
	mixer.active = false

func add_curve(clip:Animation, path:NodePath, start:float, finish:float):
	var idx = clip.add_track(Animation.TYPE_VALUE)
	clip.track_set_path(idx,path)
	clip.track_insert_key(idx,0.0,start,-2.0)
	clip.track_insert_key(idx,DURATION,finish)

func frame(key:String, intensity:float):
	if cue == key: return
	cue = key
	position = Vector3(.613,1.554,-.903)
	look_at(get_parent().global_position+Vector3.UP*1.551)
	shot_time = 0.0
	mixer.active = false
	mixer.set("parameters/reaction/blend_amount",intensity)
	mixer.active = true
	mixer.advance(0.0)

func step_shot(delta:float):
	if cue.is_empty() or shot_time >= DURATION: return
	var step = minf(delta,DURATION-shot_time)
	mixer.advance(step)
	shot_time += step

func release_shot():
	cue = ""
	mixer.active = false
	fov = 54
	h_offset = 0
