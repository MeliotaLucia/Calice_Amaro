extends Node2D

@onready var animazione: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	animazione.play("idle")

func cammina(verso_sinistra: bool = false) -> void:
	animazione.play("walk")
	animazione.flip_h = verso_sinistra

func ferma() -> void:
	animazione.play("idle")
