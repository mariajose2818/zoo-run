extends Label

var mundo: Node

func _process(_delta):
	if mundo:
		text = str(int(mundo.distancia)) + " m"
