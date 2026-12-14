extends RefCounted

var result := ""
var left := 0.0
var duration := 0.0

func start(seconds:float, assist:String):
	duration = seconds * (1.5 if assist == "easy" else 1.0)
	left = duration
	result = "auto" if assist == "auto" else ""

func tap():
	if result == "" and left > 0: result = "caught"

func step(delta:float):
	if result != "": return
	left = maxf(0,left-delta)
	if left == 0: result = "lost"
