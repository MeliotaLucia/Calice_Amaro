extends StaticBody2D

@export_file("*.tscn") var scena_destinazione: String
@export var posizione_arrivo: Vector2 = Vector2.ZERO

func interagisci() -> void:
	if scena_destinazione == "":
		printerr("Attenzione: nessuna scena assegnata a ", name)
		return
		
	var scena_caricata = load(scena_destinazione)
	if not scena_caricata:
		printerr("Errore nel caricamento della scena: ", scena_destinazione)
		return

	get_tree().paused = true
	
	if has_node("FadeAnimation"):
		$FadeAnimation.fade()
		await get_tree().create_timer(0.5, true).timeout
	else:
		await get_tree().create_timer(0.2, true).timeout
	
	StatoGioco.carica_mappa(scena_caricata, posizione_arrivo)
	
	await get_tree().create_timer(0.5, true).timeout
	get_tree().paused = false
