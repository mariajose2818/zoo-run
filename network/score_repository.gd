extends Node

var paquete := {}

func _uuid() -> String:
	var b := Crypto.new().generate_random_bytes(16)
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	var h := b.hex_encode()
	return "%s-%s-%s-%s-%s" % [h.substr(0, 8), h.substr(8, 4), h.substr(12, 4), h.substr(16, 4), h.substr(20, 12)]

# Arma los datos UNA vez; los IDs se generan aquí para que reintentar no duplique la partida.
func preparar(duracion_s: float):
	var modo: int = Partida.modo
	var ids := [_uuid(), _uuid()]
	var jugadores := []
	for i in modo:
		jugadores.append({"id_jugador": ids[i], "alias": Partida.nombres[i]})

	var d1 := int(Partida.distancias[0])
	var d2 = null
	if modo == 2:
		d2 = int(Partida.distancias[1])
	var mayor := d1
	if d2 != null:
		mayor = maxi(d1, d2)

	paquete = {
		"jugadores": jugadores,
		"partida": {
			"id_partida": _uuid(),
			"id_jugador": ids[0],
			"id_jugador_2": ids[1] if modo == 2 else null,
			"modo": modo,
			"animal_1": Partida.animales[0],
			"animal_2": Partida.animales[1] if modo == 2 else null,
			"distancia_1": d1,
			"distancia_2": d2,
			"bonos": Partida.bonos[0] + Partida.bonos[1],
			"nivel_alcanzado": int(mayor / 300.0),
			"semilla": Partida.semilla,
			"duracion_s": snappedf(duracion_s, 0.01),
		}
	}

func guardar_partida() -> Dictionary:
	if paquete.is_empty():
		return {"ok": false, "error": "No hay partida para guardar"}
	var r1 = await ApiClient.peticion(HTTPClient.METHOD_POST, "jugadores", paquete["jugadores"])
	if not r1["ok"] and r1["codigo"] != 409:       # 409 = ya se había guardado
		return r1
	var r2 = await ApiClient.peticion(HTTPClient.METHOD_POST, "partidas", paquete["partida"])
	if r2["codigo"] == 409:
		r2["ok"] = true
	return r2

func obtener_top10(modo: int) -> Dictionary:
	return await ApiClient.peticion(HTTPClient.METHOD_GET,
		"ranking?modo=eq.%d&order=puntuacion_total.desc,fecha_partida.asc&limit=10" % modo)
