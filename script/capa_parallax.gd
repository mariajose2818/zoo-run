extends Node3D

@export var mundo: Node3D
@export var modelos: Array[PackedScene] = []
@export var factor := 0.3
@export var separacion := 3.0
@export var margen := 10.0
@export var max_edificios := 60
@export var variacion_altura := 0.3
@export var variacion_z := 0.8
@export var semilla_extra := 0
@export var depurar_pop := false   # true: avisa en la consola si un edificio reaparece a la vista
@export var usar_transparencia := false
@export_range(0.1, 1.0) var opacidad := 0.9
@export_range(0.0, 1.0) var oscuridad := 0.5          # NUEVO: 0 = color original, 1 = negro
@export_range(0.0, 1.0) var neblina := 0.12           # brillo azul tenue
@export var color_neblina := Color("3a4aa0")          # NUEVO: azul noche

var rng := RandomNumberGenerator.new()
var edificios: Array[Node3D] = []
var bases := PackedFloat32Array()
var total := 0.0
var desplazamiento := 0.0
var cache := {}

func _ready():
	add_to_group("parallax")
	if modelos.is_empty():
		print("ERROR: agrega modelos en el Inspector de ", name)
		return
	for h in get_children():
		h.queue_free()
	await get_tree().process_frame
	_generar()

func _ancho_visible() -> float:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return 60.0
	var tam := get_viewport().get_visible_rect().size
	var aspecto := tam.x / maxf(tam.y, 1.0)
	var mitad := 0.0
	if cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		mitad = cam.size * aspecto / 2.0 if cam.keep_aspect == Camera3D.KEEP_HEIGHT else cam.size / 2.0
	else:
		var d := absf((global_position - cam.global_position).dot(-cam.global_transform.basis.z))
		var t := d * tan(deg_to_rad(cam.fov / 2.0))
		mitad = t * aspecto if cam.keep_aspect == Camera3D.KEEP_HEIGHT else t
	mitad += absf(cam.global_position.x - global_position.x)
	return 2.0 * (mitad + margen)

func _generar():
	rng.seed = max(Partida.semilla, 1) + semilla_extra
	var ancho := _ancho_visible()
	var n := clampi(ceili(ancho / separacion), 2, max_edificios)
	var paso := maxf(separacion, ancho / n)   # si se llega al tope, se separan más en vez de dejar huecos
	if paso > separacion:
		print("AVISO ", name, ": max_edificios (", max_edificios, ") es poco, la separación subió a ", paso)
	total = n * paso
	var inicio_x := -total / 2.0

	for i in n:
		var m: Node3D = modelos[rng.randi() % modelos.size()].instantiate()
		add_child(m)
		var x := inicio_x + (i * paso)
		m.position = Vector3(x, 0.0, rng.randf_range(-variacion_z, variacion_z))
		m.scale.y *= 1.0 + rng.randf_range(-variacion_altura, variacion_altura)
		_preparar(m)
		edificios.append(m)
		bases.append(x)
		if i % 10 == 0 and i > 0:
			await get_tree().process_frame

	print(name, ": ", n, " edificios, ciclo de ", total)
	var cam := get_viewport().get_camera_3d()
	if cam:
		var prof := (global_position - cam.global_position).dot(-cam.global_transform.basis.z)
		print("   factor ", factor, " | profundidad ", prof, " | margen ", margen, " | transparencia ", usar_transparencia, " | fov ", cam.fov, " | proyección ", cam.projection)

func _preparar(nodo: Node):
	if nodo is MeshInstance3D:
		nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if nodo.mesh:
			for i in nodo.mesh.get_surface_count():
				var original = nodo.get_active_material(i)
				if original is BaseMaterial3D:
					if not cache.has(original):
						cache[original] = _crear_material(original)
					nodo.set_surface_override_material(i, cache[original])
	for h in nodo.get_children():
		_preparar(h)

func _crear_material(original: BaseMaterial3D) -> BaseMaterial3D:
	var mat: BaseMaterial3D = original.duplicate()
	var c: Color = original.albedo_color.darkened(oscuridad)   # NUEVO: oscurece el color
	if usar_transparencia:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		c.a = opacidad
	mat.albedo_color = c
	mat.emission_enabled = true
	mat.emission = color_neblina
	mat.emission_energy_multiplier = neblina
	return mat

func _process(delta):
	if mundo == null or total == 0.0 or mundo.velocidad == 0.0:
		return
	desplazamiento = fposmod(desplazamiento + mundo.velocidad * mundo.direccion * factor * delta, total)
	var mitad := total / 2.0
	for i in edificios.size():
		var nuevo := fposmod(bases[i] + desplazamiento + mitad, total) - mitad
		if depurar_pop and absf(nuevo - edificios[i].position.x) > mitad:
			_revisar_pop(edificios[i], nuevo)
		edificios[i].position.x = nuevo

func _revisar_pop(e: Node3D, nuevo_x: float):
	# prueba un punto un paso hacia el centro, porque el edificio tiene ancho
	var punto := Vector3(nuevo_x - signf(nuevo_x) * separacion, e.position.y, e.position.z)
	var cam := get_viewport().get_camera_3d()
	if cam and cam.is_position_in_frustum(to_global(punto)):
		print("POP en ", name, ": un edificio reaparece dentro de la vista (x=", nuevo_x, ", ciclo=", total, ")")
