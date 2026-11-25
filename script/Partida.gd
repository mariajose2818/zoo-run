extends Node

const BONO_RESCATE := 50
var modo := 1                                   # 1 o 2 jugadores
var nombres := ["Jugador 1", "Jugador 2"]
var animales := ["gato", "gato"]                # luego los elige cada jugador
var semilla := 0                                # misma secuencia para ambos

func nueva_semilla():
	semilla = randi_range(1, 2000000000)

var distancias := [0.0, 0.0]   # metros finales de cada jugador
var bonos := [0, 0]            # lo usará el rescate más adelante

func reiniciar_datos():
	distancias = [0.0, 0.0]
	bonos = [0, 0]

func puntaje(i: int) -> int:
	return int(distancias[i]) + bonos[i]    # fórmula de 2.4: distancia + bonos

# rutas de los modelos: pega aquí las rutas reales de tus animales
const ANIMALES := {
	"gato": "res://assets/animales/animal-cat.glb",
	"pinguino": "res://assets/animales/animal-penguin.glb",
	"vaca": "res://assets/animales/animal-cow.glb",
	"abeja": "res://assets/animales/animal-bee.glb",
	"cerdo": "res://assets/animales/animal-pig.glb",
}

var configurado := false   # true cuando ya eligieron animal y nombre
