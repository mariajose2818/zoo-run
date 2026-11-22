extends Node3D

@export var mundo: Node3D
@export var color_luz := Color(1.0, 0.88, 0.65)   # cálida, contrasta con el fondo azul
@export var energia := 1.4
@export var angulo_x := -55.0                     # inclinación de la luz
@export var sombras := false                      # actívalo para sombra del animal (cuesta FPS)
@export var meta_metros := 3000.0                 # se apaga con el amanecer

const CAPA := 2
var luz := DirectionalLight3D.new()

func _ready():
	luz.light_color = color_luz
	luz.light_energy = energia
	luz.shadow_enabled = sombras
	luz.light_cull_mask = 1 << (CAPA - 1)          # solo ilumina lo de la capa 2
	luz.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	luz.rotation_degrees = Vector3(angulo_x, 180, 0)   # apunta hacia +Z, como tu cámara
	add_child(luz)

func preparar(nodos: Array):
	for n in nodos:
		marcar(n)

func marcar(n: Node):
	if n is VisualInstance3D:
		n.set_layer_mask_value(CAPA, true)
	for h in n.get_children():
		marcar(h)

func _process(_delta):
	if mundo == null:
		return
	var amanecer := clampf((mundo.distancia / meta_metros - 0.75) / 0.25, 0.0, 1.0)
	luz.light_energy = energia * (1.0 - amanecer)
