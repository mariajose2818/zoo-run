extends CharacterBody3D

signal murio

const GRAVEDAD = 30.0
const FUERZA_SALTO = 9.0

var accion := "saltar_j1"
var mundo: Node3D
var vivo := true
var gracia := 0.0          # segundos de invulnerabilidad tras revivir
var anim: AnimationPlayer

func _ready():
	add_to_group("jugador")
	_buscar_anim()

func _buscar_anim():
	anim = find_child("AnimationPlayer", true, false)
	if anim == null:
		return
	var lista := anim.get_animation_list()
	var elegida := ""
	for n in lista:
		if n.to_lower().contains("run"):
			elegida = n
			break
	if elegida == "" and lista.size() > 0:
		elegida = lista[0]
	if elegida != "":
		anim.play(elegida)

func poner_animal(clave: String):
	var ruta = Partida.ANIMALES.get(clave, "")
	var viejo = get_node_or_null("Modelo")
	if ruta == "" or viejo == null:
		print("AVISO: falta el nodo Modelo o la ruta del animal ", clave)
		return
	var escena = load(ruta)
	if not (escena is PackedScene):
		print("AVISO: no se pudo cargar ", ruta)
		return
	var nuevo: Node3D = escena.instantiate()
	nuevo.transform = viejo.transform      # misma posición, giro y escala que el gato
	remove_child(viejo)
	viejo.queue_free()
	add_child(nuevo)
	nuevo.name = "Modelo"
	_buscar_anim()

func _physics_process(delta):
	if gracia > 0.0:
		gracia -= delta
		visible = gracia <= 0.0 or int(gracia * 10.0) % 2 == 0   # parpadea mientras es invulnerable
	
	if not is_on_floor():
		velocity.y -= GRAVEDAD * delta

	if vivo and Input.is_action_just_pressed(accion) and is_on_floor():
		velocity.y = FUERZA_SALTO

	move_and_slide()

func morir():
	if not vivo or gracia > 0.0:
		return
	vivo = false
	if anim:
		anim.pause()
	if mundo:
		mundo.detener()
	murio.emit()
	
func revivir(segundos := 2.0):
	if vivo:
		return
	vivo = true
	velocity = Vector3.ZERO
	gracia = segundos
	if anim:
		anim.play()      # reanuda la animación de correr
