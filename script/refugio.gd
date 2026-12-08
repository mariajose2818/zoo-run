extends Area3D

signal cruzado

var usado := false

func construir():
	# zona de detección sobre el carril
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(1.2, 3.0, 1.6)
	forma.shape = caja
	forma.position = Vector3(0, 1.5, 0)
	add_child(forma)

	# la casa queda detrás del carril (z mayor = más lejos de la cámara)
	var z_casa := 1.3
	_caja(Vector3(3.0, 1.8, 0.8), Vector3(0, 0.9, z_casa), _mat(Color("2f5d62")))
	_techo(z_casa)
	_caja(Vector3(0.8, 1.2, 0.06), Vector3(0, 0.6, z_casa - 0.43), _mat(Color("ffd98a"), true))
	_caja(Vector3(0.5, 0.4, 0.06), Vector3(-1.0, 1.15, z_casa - 0.43), _mat(Color("ffd98a"), true))
	_caja(Vector3(0.5, 0.4, 0.06), Vector3(1.0, 1.15, z_casa - 0.43), _mat(Color("ffd98a"), true))

	var letrero := Label3D.new()
	letrero.text = "REFUGIO"
	letrero.font_size = 96
	letrero.pixel_size = 0.006
	letrero.modulate = Color("ffe6a8")
	letrero.outline_modulate = Color("1a1245")
	letrero.outline_size = 12
	letrero.shaded = false
	letrero.rotation_degrees = Vector3(0, 180, 0)    # de cara a tu cámara
	letrero.position = Vector3(0, 3.2, z_casa - 0.3)
	add_child(letrero)

	var luz := OmniLight3D.new()
	luz.light_color = Color("ffd98a")
	luz.light_energy = 1.2
	luz.omni_range = 4.0
	luz.shadow_enabled = false
	luz.position = Vector3(0, 1.0, z_casa - 1.1)
	add_child(luz)

	body_entered.connect(_al_entrar)

func _al_entrar(body):
	if usado:
		return
	if body.is_in_group("jugador"):
		usado = true
		cruzado.emit()

func _mat(color: Color, brillo := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if brillo:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _caja(tam: Vector3, pos: Vector3, mat: Material):
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _techo(z_casa: float):
	var mi := MeshInstance3D.new()
	var p := PrismMesh.new()
	p.size = Vector3(3.5, 0.8, 1.0)
	mi.mesh = p
	mi.material_override = _mat(Color("c9566a"))
	mi.position = Vector3(0, 2.2, z_casa)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
