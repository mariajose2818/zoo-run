extends CanvasLayer

var contenido: VBoxContainer
var estado: Label
var tabla: Label
var b_reintentar: Button

func _ready():
	layer = 10
	visible = false

	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.6)
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	centro.add_child(panel)

	var margen := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 24)
	panel.add_child(margen)

	contenido = VBoxContainer.new()
	contenido.add_theme_constant_override("separation", 10)
	margen.add_child(contenido)

func _etiqueta(texto: String, tam: int) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	contenido.add_child(l)
	return l

func _boton(texto: String, padre: Node) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(150, 44)
	b.disabled = true
	padre.add_child(b)
	return b

func mostrar():
	for h in contenido.get_children():
		h.queue_free()

	_etiqueta("Fin de la partida", 34)
	var total := 0
	for i in Partida.modo:
		var p := Partida.puntaje(i)
		total += p
		_etiqueta("%s: %d m  (+%d bonos)  =  %d pts" % [Partida.nombres[i], int(Partida.distancias[i]), Partida.bonos[i], p], 20)
	if Partida.modo == 2:
		_etiqueta("Total del equipo: %d pts" % total, 26)

	estado = _etiqueta("Guardando tu puntaje...", 16)
	tabla = _etiqueta("", 16)

	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 12)
	contenido.add_child(fila)
	var b1 := _boton("Jugar de nuevo", fila)
	var b2 := _boton("Menú", fila)
	b_reintentar = _boton("Reintentar", fila)
	b_reintentar.visible = false
	b_reintentar.disabled = false
	b1.pressed.connect(_jugar_de_nuevo)
	b2.pressed.connect(_ir_menu)
	b_reintentar.pressed.connect(_guardar)

	visible = true
	_guardar()
	await get_tree().create_timer(1.2).timeout
	b1.disabled = false
	b2.disabled = false
	b1.grab_focus()

func _guardar():
	b_reintentar.visible = false
	estado.text = "Guardando tu puntaje..."
	tabla.text = ""

	var r = await ScoreRepository.guardar_partida()
	if not r["ok"]:
		estado.text = "No se pudo guardar: " + r["error"]
		b_reintentar.visible = true
		return
	estado.text = "Puntaje guardado en la nube"

	var top = await ScoreRepository.obtener_top10(Partida.modo)
	if not top["ok"]:
		tabla.text = "No se pudo cargar el ranking"
		b_reintentar.visible = true
		return
	tabla.text = _formato(top["datos"])

func _formato(filas: Array) -> String:
	var t := "Top 10 (%s)\n" % ("1 jugador" if Partida.modo == 1 else "dúo")
	var n := 1
	for f in filas:
		var nombre: String = f["alias_1"]
		if f.get("alias_2") != null:
			nombre += " y " + f["alias_2"]
		t += "%d. %s: %d pts\n" % [n, nombre, int(f["puntuacion_total"])]
		n += 1
	return t

func _jugar_de_nuevo():
	Partida.nueva_semilla()
	get_tree().reload_current_scene()

func _ir_menu():
	get_tree().change_scene_to_file("res://escenas/menu.tscn")
