extends StaticBody2D

@export_file("*.tscn") var scena_destinazione: String
@export var posizione_arrivo: Vector2 = Vector2.ZERO

@export var giorni_apertura: Array[String] = []
@export var messaggio_chiuso: String = "È chiuso a quest'ora."

const DIALOGO_PORTE = preload("res://Assets/Dialogues/porte.dialogue") # Controlla che il percorso coincida con dove hai salvato porte.dialogue

func interagisci() -> void:
	# 1. Controllo giorni di apertura
	if giorni_apertura.size() > 0:
		var momento_attuale = StatoGioco.ottieni_momento_attuale()
		if not giorni_apertura.has(momento_attuale):
			mostra_avviso_chiuso()
			return

	# 2. Controllo scena destinazione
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

func mostra_avviso_chiuso() -> void:
	StatoGioco.messaggio_porta_chiusa = messaggio_chiuso
	DialogueManager.show_dialogue_balloon(DIALOGO_PORTE, "chiuso")
