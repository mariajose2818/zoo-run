extends Control

@export var carril_escena: PackedScene

var carriles: Array = []
var vivos := 0
var activa := false
var tiempo := 0.0

@export var metros_revivir := 300.0   # cada cuántos metros hay una marca de revivir (2 jugadores)
var marcas := [0, 0]                  # última marca cruzada por cada jugador
var muertos := [false, false]

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$VBoxContainer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if carril_escena == null:
		print("ERROR: falta asignar Carril Escena en el Inspector de Juego")
		return

	$Sala.iniciar()
	await $Sala.terminado

	Partida.reiniciar_datos()
	_crear_carril(%SubViewportJ1, "saltar_j1", 0)
	if Partida.modo == 2:
		_crear_carril(%SubViewportJ2, "saltar_j2", 1)
	else:
		%ContenedorJ2.visible = false
	vivos = Partida.modo
	activa = true
	

func _process(delta):
	if activa:
		tiempo += delta   
	if Partida.modo == 2:
		_revisar_revivir()   # se detiene solo con la pausa

func _crear_carril(vp: SubViewport, accion: String, id: int):
	var c = carril_escena.instantiate()
	c.accion_salto = accion
	c.jugador_id = id
	vp.add_child(c)
	carriles.append(c)
	c.jugador_murio.connect(_on_murio)

func _revisar_revivir():
	if carriles.size() < 2:
		return
	for i in 2:
		if muertos[i]:
			continue
		var marca = int(carriles[i].get_node("Mundo").distancia / metros_revivir)
		if marca > marcas[i]:
			marcas[i] = marca
			if muertos[1 - i]:
				_revivir(1 - i, i)



func _revivir(id: int, rescatador: int):
	muertos[id] = false
	vivos += 1
	Partida.bonos[rescatador] += Partida.BONO_RESCATE
	carriles[id].revivir()

func _on_murio(id):
	muertos[id] = true
	Partida.distancias[id] = carriles[id].get_node("Mundo").distancia
	vivos -= 1
	if vivos <= 0:
		activa = false
		await get_tree().create_timer(1.0).timeout
		ScoreRepository.preparar(tiempo)
		$Resultados.mostrar()
