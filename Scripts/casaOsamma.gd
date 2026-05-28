extends StaticBody2D
@export var scena_dentro_casa: PackedScene = preload("res://Scenes/dentro_casa.tscn")

func interagisci() -> void:
	get_tree().paused = true
	$FadeAnimation.fade()
	await get_tree().create_timer(0.5, true).timeout
	StatoGioco.carica_mappa(scena_dentro_casa, Vector2(100,413))
	await get_tree().create_timer(0.5, true).timeout
	get_tree().paused = false
