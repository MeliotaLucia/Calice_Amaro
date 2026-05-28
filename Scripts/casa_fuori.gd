extends StaticBody2D

func interagisci() -> void:
	var scena_citta: PackedScene = load("res://Scenes/citta.tscn")
	get_tree().paused = true
	$FadeAnimation.fade()
	await get_tree().create_timer(0.5, true).timeout
	StatoGioco.carica_mappa(scena_citta, Vector2(327,126))
	await get_tree().create_timer(0.5, true).timeout
	get_tree().paused = false
