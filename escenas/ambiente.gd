extends Node

@export var mundo: Node3D
@export var luz: DirectionalLight3D
@export var meta_metros := 3000.0
@export var usar_brillo := true            # glow: las lámparas se ven luminosas
@export var ambiente_noche := 0.18         # luz general de noche (sube si todo se ve negro)
@export var luna_noche := 0.25             # fuerza de la luz direccional de noche

# [color arriba, color horizonte]
const FASES = [
	[Color("050619"), Color("1a1245")],   # noche profunda
	[Color("0a0b2a"), Color("2a1860")],   # noche
	[Color("2a1a6e"), Color("8a3a9e")],   # madrugada
	[Color("ff7a59"), Color("ffc27a")],   # amanecer
	[Color("4db3ff"), Color("d4f4ff")],   # día
]

var mat := ProceduralSkyMaterial.new()
var env := Environment.new()

func _ready():
	var sky := Sky.new()
	sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.3
	env.adjustment_contrast = 1.1
	env.glow_enabled = usar_brillo
	env.glow_intensity = 0.9
	env.glow_hdr_threshold = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	if luz:
		luz.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY   # sin disco de sol en la noche

func _color_en(t: float, idx: int) -> Color:
	var n = FASES.size() - 1
	var f = clampf(t, 0.0, 1.0) * n
	var i = mini(int(f), n - 1)
	return FASES[i][idx].lerp(FASES[i + 1][idx], f - i)

func _process(_delta):
	if mundo == null:
		return
	# la curva cuadrática alarga la noche y deja el amanecer para el final
	var t = pow(clampf(mundo.distancia / meta_metros, 0.0, 1.0), 2.0)
	mat.sky_top_color = _color_en(t, 0)
	mat.sky_horizon_color = _color_en(t, 1)
	mat.ground_horizon_color = mat.sky_horizon_color
	mat.ground_bottom_color = mat.sky_horizon_color.darkened(0.3)
	env.ambient_light_color = Color("3a4aa0").lerp(Color.WHITE, t)
	env.ambient_light_energy = lerpf(ambiente_noche, 0.8, t)
	if luz:
		luz.light_color = Color("7f94ff").lerp(Color("fff1d6"), t)
		luz.light_energy = lerpf(luna_noche, 1.0, t)
