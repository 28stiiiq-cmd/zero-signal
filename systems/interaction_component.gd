extends Marker3D

var key: String
var radius := 1.65

func distance(player: Vector3) -> float:
	var offset = global_position-player
	return Vector2(offset.x,offset.z).length()
