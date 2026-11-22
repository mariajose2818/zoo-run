extends CanvasLayer

var menu: Control
var cuenta: Label
var btn_reanudar: Button
var pausado := false
var reanudando := false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS   # sigue funcionando mientras el juego está pausado
	layer = 30
	visible = false

	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.6)
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	menu = CenterContainer.new()
	add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	menu.add_child(panel)
	var margen := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 28)
	panel.add_child(margen)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 12)
	margen.add_child(caja)

	var titulo := Label.new()
	titulo.text = "Pausa"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 34)
	caja.add_child(titulo)

	btn_reanudar = _boton("Reanudar", caja)
	var btn_reiniciar := _boton("Reiniciar", caja)
	var btn_salir := _boton("Salir al menú", caja)
	btn_reanudar.pressed.connect(reanudar)
	btn_reiniciar.pressed.connect(_reiniciar)
	btn_salir.pressed.connect(_salir)

	cuenta = Label.new()
	cuenta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cuenta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cuenta.add_theme_font_size_override("font_size", 120)
	cuenta.visible = false
	cuenta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cuenta)
	cuenta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _boton(texto: String, padre: Node) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(220, 44)
	padre.add_child(b)
	return b

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
			if pausado and not reanudando:
				reanudar()
			elif not pausado:
				pausar()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pausar()

func pausar():
	if pausado or not get_parent().activa:
		return
	pausado = true
	get_tree().paused = true
	visible = true
	menu.visible = true
	cuenta.visible = false
	btn_reanudar.grab_focus()

func reanudar():
	reanudando = true
	menu.visible = false
	for n in ["3", "2", "1"]:
		cuenta.text = n
		cuenta.visible = true
		await get_tree().create_timer(0.8).timeout
	cuenta.visible = false
	visible = false
	get_tree().paused = false
	pausado = false
	reanudando = false

func _reiniciar():
	get_tree().paused = false
	Partida.nueva_semilla()
	get_tree().reload_current_scene()

func _salir():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://escenas/menu.tscn")
