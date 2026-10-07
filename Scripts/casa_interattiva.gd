extends Area2D

@export_file("*.tscn") var scena_destinazione: String
@export var posizione_arrivo: Vector2 = Vector2.ZERO

@export var giorni_apertura: Array[String] = []
@export var messaggio_chiuso: String = "È chiuso a quest'ora."

@export var uscita_automatica: bool = false

const DIALOGO_PORTE = preload("res://Assets/Dialogues/porte.dialogue") # Controlla che il percorso coincida con dove hai salvato porte.dialogue

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Controlliamo se chi è entrato è il player Osammà e se la porta è automatica
	if uscita_automatica and body.is_in_group("player"): 
		# In alternativa a is_in_group: if uscita_automatica and body.name == "Osammà":
		interagisci()

func interagisci() -> void:
	var momento = StatoGioco.ottieni_momento_attuale()
	if giorni_apertura.size() > 0:
		if not giorni_apertura.has(momento) or (get_parent().name == "Bancarella" and StatoGioco.vendita_completata_oggi):
			mostra_avviso_chiuso()
			return

	if get_parent().name == "Bancarella":
		if momento.begins_with("VENERDI") and not StatoGioco.ha_ingredienti_bancarotta():
			StatoGioco.avvia_bancarotta()
			return 

	if scena_destinazione == "":
		printerr("Attenzione: nessuna scena assegnata a ", name)
		return
		
	var scena_caricata = load(scena_destinazione)
	if not scena_caricata:
		printerr("Errore nel caricamento della scena: ", scena_destinazione)
		return

	get_tree().paused = true
	
	if get_parent().has_node("FadeAnimation"):
		get_parent().get_node("FadeAnimation").fade()
		await get_tree().create_timer(0.5, true).timeout
	else:
		await get_tree().create_timer(0.2, true).timeout
	
	if get_parent().name == "Bancarella":
		if !StatoGioco.vendita_completata_oggi:
			StatoGioco.avvia_minigioco(scena_caricata)
	else:
		StatoGioco.carica_mappa(scena_caricata, posizione_arrivo)
	
	await get_tree().create_timer(0.5, true).timeout
	get_tree().paused = false

func mostra_avviso_chiuso() -> void:
	StatoGioco.messaggio_porta_chiusa = messaggio_chiuso
	DialogueManager.show_dialogue_balloon(DIALOGO_PORTE, "chiuso")
