extends Node3D

const VELOCIDAD_MAX := 10.0
@export var direccion := 1.0       # 1 o -1, como lo tenías
@export var largo_tramo := 4.0     # tu largo real de tramo

var velocidad := 5.0
var distancia := 0.0               # metros recorridos
var activo := true

func _ready():
	add_to_group("mundo")
	var n = get_child_count()
	for i in n:
		get_child(i).position.x = (i - (n - 1) / 2.0) * largo_tramo

func _process(delta):
	if activo:
		velocidad = min(5.0 + 0.5 * (distancia / 100.0), VELOCIDAD_MAX)
		distancia += velocidad * delta

	var n = get_child_count()
	var total = n * largo_tramo
	var mitad = total / 2.0
	for tramo in get_children():
		tramo.position.x += velocidad * direccion * delta
		if tramo.position.x > mitad:
			tramo.position.x -= total
		elif tramo.position.x < -mitad:
			tramo.position.x += total

func detener():
	activo = false
	velocidad = 0.0
