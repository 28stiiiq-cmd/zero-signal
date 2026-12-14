extends RefCounted

const TRAITS = ["pragmatism", "curiosity", "caution", "restraint"]
const ROOMS = ["apartment", "corridor", "street"]
var data := {
	"episode": 1, "room": "apartment", "at": [0.0, 1.4], "yaw": 0.0,
	"choices": {}, "flags": {}, "secrets": {}, "team": "unknown",
	"trust": {"nova": 0, "grey": 0, "vex": 0, "syntek": 0, "signal": 0},
	"traits": {"pragmatism": 0, "curiosity": 0, "caution": 0, "restraint": 0},
	"progress": {"ep01": "started"}
}

static func valid(d) -> bool:
	if not d is Dictionary or d.get("episode") != 1 or not d.get("room") in ROOMS:
		return false
	for key in ["choices", "flags", "secrets", "trust", "traits", "progress"]:
		if not d.get(key) is Dictionary:
			return false
	if not d.get("at") is Array or d.at.size() != 2 or not d.get("team") is String:
		return false
	for n in [d.get("yaw"), d.at[0], d.at[1]]:
		if typeof(n) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(n):
			return false
	if d.room == "street":
		if abs(d.at[0]) > 5.78 or d.at[1] < -19 or d.at[1] > 13.78: return false
		if not d.choices.has("route") or not d.progress.get("ep01") in ["street","gate"]: return false
	elif abs(d.at[0]) > 4.3 or abs(d.at[1]) > 3.3:
		return false
	for key in TRAITS:
		if typeof(d.traits.get(key)) not in [TYPE_FLOAT, TYPE_INT]:
			return false
	for key in ["nova", "grey", "vex", "syntek", "signal"]:
		if typeof(d.trust.get(key)) not in [TYPE_FLOAT, TYPE_INT]:
			return false
	if d.choices.has("order") and d.choices.order not in TRAITS:
		return false
	if d.choices.has("route") and d.choices.route not in ["stairs","express","service","listen"]:
		return false
	if (d.room == "corridor" or d.choices.has("route")) and not d.choices.has("order"):
		return false
	return d.progress.get("ep01") in ["started", "accepted", "landing", "street", "gate"]
