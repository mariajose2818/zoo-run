extends Node

var url := ""
var clave := ""

func _ready():
	var cfg := ConfigFile.new()
	var ruta := "res://config/dev.cfg" if OS.has_feature("editor") else "res://config/prod.cfg"
	if cfg.load(ruta) != OK:
		push_warning("No se pudo leer " + ruta)
		return
	url = cfg.get_value("supabase", "url", "")
	clave = cfg.get_value("supabase", "clave_publica", "")

func configurado() -> bool:
	return url != "" and clave != ""

func peticion(metodo: HTTPClient.Method, ruta: String, contenido = null) -> Dictionary:
	if not configurado():
		return {"ok": false, "codigo": 0, "datos": null, "error": "Falta configurar la conexión"}

	var req := HTTPRequest.new()
	req.timeout = 10.0
	add_child(req)

	# solo apikey: con la clave publicable NO se manda Authorization
	var cabeceras := PackedStringArray(["apikey: " + clave, "Content-Type: application/json"])
	var texto := "" if contenido == null else JSON.stringify(contenido)

	if req.request(url + "/rest/v1/" + ruta, cabeceras, metodo, texto) != OK:
		req.queue_free()
		return {"ok": false, "codigo": 0, "datos": null, "error": "No se pudo iniciar la petición"}

	var r = await req.request_completed      # [resultado, código, cabeceras, cuerpo]
	req.queue_free()

	if int(r[0]) != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "codigo": 0, "datos": null, "error": "Sin conexión con el servidor"}

	var codigo: int = r[1]
	var cuerpo_texto: String = r[3].get_string_from_utf8()
	var datos = null
	if cuerpo_texto != "":
		datos = JSON.parse_string(cuerpo_texto)
	print("Respuesta del servicio: ", codigo, " ", cuerpo_texto.left(200))   # evidencia para 9.6

	var ok := codigo >= 200 and codigo < 300
	return {"ok": ok, "codigo": codigo, "datos": datos,
		"error": "" if ok else "El servidor respondió con error " + str(codigo)}
