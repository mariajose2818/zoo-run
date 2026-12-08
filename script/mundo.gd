extends Node3D
const VELOCIDAD_INICIAL := 3.5     # ritmo de arranque (antes 5.0)
const VELOCIDAD_MAX := 10.0
const METROS_PARA_MAX := 1000.0    # a esta distancia llega a la velocidad máxima
@export var direccion := 1.0       # 1 o -1, como lo tenías
@export var largo_tramo := 4.0     # tu largo real de tramo

var velocidad := VELOCIDAD_INICIAL
var distancia := 0.0               # metros recorridos
var activo := true
var tramos: Array = []             # solo los tramos de pista; las capas de fondo se mueven solas

func _ready():
	add_to_group("mundo")
	for h in get_children():
		if not h.is_in_group("parallax"):
			tramos.append(h)
	var n = tramos.size()
	for i in n:
		tramos[i].position.x = (i - (n - 1) / 2.0) * largo_tramo
	print("Mundo: ", n, " tramos, ciclo de ", n * largo_tramo)
	

func _process(delta):
	if activo:
		velocidad = lerpf(VELOCIDAD_INICIAL, VELOCIDAD_MAX, clampf(distancia / METROS_PARA_MAX, 0.0, 1.0))
		distancia += velocidad * delta

	var n = tramos.size()	
	var total = n * largo_tramo
	var mitad = total / 2.0
	for tramo in tramos:
		tramo.position.x += velocidad * direccion * delta
		if tramo.position.x > mitad:
			tramo.position.x -= total
			_revisar_pop(tramo)
		elif tramo.position.x < -mitad:
			tramo.position.x += total
			_revisar_pop(tramo)

func detener():
	activo = false
	velocidad = 0.0
	
func _revisar_pop(tramo: Node3D):
	var cam := get_viewport().get_camera_3d()
	var x := tramo.position.x - signf(tramo.position.x) * largo_tramo / 2.0
	var punto := Vector3(x, tramo.position.y, tramo.position.z)
	if cam and cam.is_position_in_frustum(to_global(punto)):
		print("POP en tramo ", tramo.name, " (x=", tramo.position.x, ")")
