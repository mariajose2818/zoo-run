
extends Node3D

@onready var animaciones: AnimationPlayer = $AnimationPlayer

func _ready():
	animaciones.play("dance")
