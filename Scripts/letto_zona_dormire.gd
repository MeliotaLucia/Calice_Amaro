extends StaticBody2D

func interagisci() -> void:
	get_tree().paused = true
	$FadeAnimation.fade()
	await get_tree().create_timer(0.5, true).timeout
	StatoGioco.avanza_giorno()
	if StatoGioco.is_LUNEDI():
		StatoGioco.avanza_settimana()
	await get_tree().create_timer(0.5, true).timeout
	get_tree().paused = false
