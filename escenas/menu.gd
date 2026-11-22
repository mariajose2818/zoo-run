extends Control   # si tu raíz es otro tipo (Node3D, Node...), cambia esta línea

func _ready():
	%btnPlay.pressed.connect(_on_play)
	%Boton1.pressed.connect(_iniciar.bind(1))
	%Boton2.pressed.connect(_iniciar.bind(2))

func _on_play():
	print("Play presionado")
	%btnPlay.visible = false
	%Opciones.visible = true
	print("Opciones visible: ", %Opciones.visible, " posición: ", %Opciones.global_position, " tamaño: ", %Opciones.size)

func _iniciar(modo: int):
	print("Iniciar modo: ", modo)
	Partida.modo = modo
	Partida.nueva_semilla()
	Partida.configurado = false
	get_tree().change_scene_to_file("res://escenas/juego.tscn")
