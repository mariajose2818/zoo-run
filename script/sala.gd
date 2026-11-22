extends CanvasLayer

signal terminado

var datos: Array = []
var claves: Array = []
var columna: Control
var aviso: Label
var cuenta: Label
var iniciando := false

func _ready():
	layer = 20
	visible = false

func _texto(t: String, tam: int) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	return l

func iniciar():
	claves = Partida.ANIMALES.keys()
	datos.clear()
	visible = true

	var fondo := ColorRect.new()
	fondo.color = Color("14122b")
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	columna = VBoxContainer.new()
	columna.add_theme_constant_override("separation", 16)
	centro.add_child(columna)

	cuenta = _texto("", 120)
	cuenta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cuenta.visible = false
	add_child(cuenta)
	cuenta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cuenta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	# si vienen de "Jugar de nuevo", se salta la selección y va directo a la cuenta
	if Partida.configurado:
		columna.visible = false
		_arrancar()
		return

	columna.add_child(_texto("Elige tu animal", 34))
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 24)
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	columna.add_child(fila)
	for i in Partida.modo:
		fila.add_child(_crear_panel(i))
	aviso = _texto("Escribe tu nombre, elige animal y pulsa Listo", 16)
	columna.add_child(aviso)

func _crear_panel(i: int) -> Control:
	var d := {"indice": i % claves.size(), "listo": false}

	var panel := PanelContainer.new()
	var m := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + lado, 20)
	panel.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)

	v.add_child(_texto("Jugador %d" % (i + 1), 24))

	var campo := LineEdit.new()
	campo.placeholder_text = "Tu nombre"
	campo.max_length = 12
	campo.custom_minimum_size = Vector2(260, 36)
	v.add_child(campo)

	# vista previa 3D del animal
	var cont := SubViewportContainer.new()
	cont.stretch = true
	cont.custom_minimum_size = Vector2(260, 220)
	v.add_child(cont)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	cont.add_child(vp)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.55, 2.4)
	cam.rotation_degrees = Vector3(-4, 0, 0)
	vp.add_child(cam)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-35, 20, 0)
	vp.add_child(luz)
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var pivote := Node3D.new()
	vp.add_child(pivote)

	var sel := HBoxContainer.new()
	sel.alignment = BoxContainer.ALIGNMENT_CENTER
	var izq := Button.new()
	izq.text = "◀"
	var der := Button.new()
	der.text = "▶"
	var etiqueta := _texto("", 20)
	etiqueta.custom_minimum_size = Vector2(140, 0)
	sel.add_child(izq)
	sel.add_child(etiqueta)
	sel.add_child(der)
	v.add_child(sel)

	var boton := Button.new()
	boton.text = "¡Listo!"
	boton.custom_minimum_size = Vector2(0, 44)
	v.add_child(boton)

	d["campo"] = campo
	d["pivote"] = pivote
	d["etiqueta"] = etiqueta
	d["izq"] = izq
	d["der"] = der
	d["boton"] = boton
	datos.append(d)

	izq.pressed.connect(_cambiar.bind(i, -1))
	der.pressed.connect(_cambiar.bind(i, 1))
	boton.pressed.connect(_listo.bind(i))
	_mostrar(i)
	return panel

func _mostrar(i: int):
	var d = datos[i]
	var clave: String = claves[d["indice"]]
	d["etiqueta"].text = clave.capitalize()
	for h in d["pivote"].get_children():
		h.queue_free()
	var escena = load(Partida.ANIMALES[clave])
	if escena is PackedScene:
		d["pivote"].add_child(escena.instantiate())
	else:
		print("AVISO: no se pudo cargar ", Partida.ANIMALES[clave])

func _cambiar(i: int, paso: int):
	if iniciando:
		return
	datos[i]["indice"] = wrapi(datos[i]["indice"] + paso, 0, claves.size())
	_mostrar(i)

func _listo(i: int):
	if iniciando:
		return
	var d = datos[i]

	if not d["listo"]:
		var n: String = d["campo"].text.strip_edges()
		if n != "" and n.length() < 3:
			aviso.text = "El nombre debe tener al menos 3 letras"
			return
	d["listo"] = not d["listo"]
	d["campo"].editable = not d["listo"]
	d["izq"].disabled = d["listo"]
	d["der"].disabled = d["listo"]
	d["boton"].text = "Cambiar" if d["listo"] else "¡Listo!"
	for otro in datos:
		if not otro["listo"]:
			return
	_arrancar()

func _arrancar():
	iniciando = true
	if not Partida.configurado:
		for i in datos.size():
			var nombre: String = datos[i]["campo"].text.strip_edges()
			if nombre == "":
				nombre = "Jugador %d" % (i + 1)
			Partida.nombres[i] = nombre
			Partida.animales[i] = claves[datos[i]["indice"]]
		Partida.configurado = true
	columna.visible = false
	for paso in ["3", "2", "1", "¡Ya!"]:
		cuenta.text = paso
		cuenta.visible = true
		await get_tree().create_timer(0.8).timeout
	terminado.emit()
	queue_free()

func _process(delta):
	for d in datos:
		if is_instance_valid(d["pivote"]):
			d["pivote"].rotate_y(delta * 1.2)
