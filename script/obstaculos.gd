extends Node3D

@export var obstaculos_escenas: Array[PackedScene] = []
@export var mundo: Node3D
@export var distancia_spawn := 12.0
@export var y_suelo := 0.0
@export var z_carril := 0.0
@export var distancia_min := 5.0
@export var distancia_max := 9.0
@export var semilla := 0

@export_group("Partículas de aviso")
@export var usar_particulas := true
@export var color_particulas := Color(1.0, 0.85, 0.3)   # luz cálida
@export var cantidad := 6
@export var tamano := 0.35
@export var usar_luz_real := false    # ilumina el piso, pero pesa más

var rng := RandomNumberGenerator.new()
var acumulado := 0.0
var siguiente := 0.0

var textura_luz: GradientTexture2D
var malla_particula: QuadMesh
var gradiente: Gradient

func _ready():
	if Partida.semilla != 0:
		semilla = Partida.semilla
	if semilla == 0:
		rng.randomize()
	else:
		rng.seed = semilla
	siguiente = rng.randf_range(distancia_min, distancia_max)
	_preparar_particulas()

func _preparar_particulas():
	# círculo suave: centro brillante, halo, borde transparente
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 1.0),
		Color(1, 1, 1, 0.45),
		Color(1, 1, 1, 0.0),
	])
	textura_luz = GradientTexture2D.new()
	textura_luz.gradient = g
	textura_luz.fill = GradientTexture2D.FILL_RADIAL
	textura_luz.fill_from = Vector2(0.5, 0.5)
	textura_luz.fill_to = Vector2(0.5, 0.0)
	textura_luz.width = 64
	textura_luz.height = 64

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = textura_luz

	malla_particula = QuadMesh.new()
	malla_particula.size = Vector2(tamano, tamano)
	malla_particula.material = mat

	# aparece, brilla y se apaga suavemente
	gradiente = Gradient.new()
	gradiente.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	gradiente.colors = PackedColorArray([
		Color(color_particulas, 0.0),
		Color(color_particulas, 1.0),
		Color(color_particulas, 0.0),
	])

func _agregar_particulas(o: Node3D):
	# medimos el obstáculo con su caja de colisión, si tiene
	var centro := Vector3(0, 0.4, 0)
	var medio := Vector3(0.3, 0.3, 0.3)
	for h in o.get_children():
		if h is CollisionShape3D and h.shape is BoxShape3D:
			medio = h.shape.size / 2.0
			centro = h.position
			break

	var p := CPUParticles3D.new()
	p.amount = cantidad
	p.lifetime = 1.6
	p.local_coords = true                  # las luces viajan con el obstáculo
	p.mesh = malla_particula
	p.color_ramp = gradiente
	p.position = centro
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = medio * 1.1
	p.direction = Vector3.UP
	p.spread = 15.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.15
	p.initial_velocity_max = 0.4
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.add_child(p)

	if usar_luz_real:
		var l := OmniLight3D.new()
		l.light_color = color_particulas
		l.light_energy = 0.8
		l.omni_range = 2.5
		l.position = centro
		l.shadow_enabled = false
		o.add_child(l)

	p.emitting = true

func _process(delta):
	if mundo == null or obstaculos_escenas.is_empty():
		return

	var avance = mundo.velocidad * mundo.direccion * delta

	for o in get_children():
		o.position.x += avance
		if abs(o.position.x) > distancia_spawn + 4.0:
			o.queue_free()

	acumulado += abs(mundo.velocidad) * delta
	if acumulado >= siguiente:
		acumulado = 0.0
		siguiente = rng.randf_range(distancia_min, distancia_max)
		var o = obstaculos_escenas[rng.randi() % obstaculos_escenas.size()].instantiate()
		add_child(o)
		o.position = Vector3(-mundo.direccion * distancia_spawn, y_suelo, z_carril)
		if usar_particulas:
			_agregar_particulas(o)
