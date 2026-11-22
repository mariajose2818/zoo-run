
extends Node3D

func _ready():
	for animal in get_children():
		reproducir_baile(animal)


func reproducir_baile(animal: Node):
	var animacion = animal.find_child("AnimationPlayer", true, false)

	if animacion != null:
		if animacion.has_animation("dance"):
			animacion.play("dance")
		else:
			print("No se encontró la animación dance en: ", animal.name)
	else:
		print("No se encontró AnimationPlayer en: ", animal.name)
