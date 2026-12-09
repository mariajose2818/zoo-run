extends Node3D

signal jugador_murio(id)

var accion_salto := "saltar_j1"
var jugador_id := 0
@export var radio_limpieza := 3.0   # al revivir, se quitan los obstáculos a esta distancia del jugador

func _ready():
	var j = $Jugador
	j.accion = accion_salto
	j.mundo = $Mundo
	j.murio.connect(func(): jugador_murio.emit(jugador_id))
	$CanvasLayer/Metros.mundo = $Mundo
	$Ambiente.mundo = $Mundo
	$Ambiente.luz = $DirectionalLight3D
	$LuzCarril.mundo = $Mundo
	$LuzCarril.preparar([$Mundo, $Jugador, $Obstaculos])
	$Obstaculos.child_entered_tree.connect($LuzCarril.marcar)
	j.poner_animal(Partida.animales[jugador_id])

func revivir():
	for o in $Obstaculos.get_children():
		if absf(o.global_position.x - $Jugador.global_position.x) < radio_limpieza:
			o.queue_free()
	$Mundo.reanudar()
	$Jugador.revivir()
