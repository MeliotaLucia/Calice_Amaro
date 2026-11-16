extends Area2D

@export_file("*.tscn") var scena_destinazione: String
@export var posizione_arrivo: Vector2 = Vector2.ZERO
@export var giorni_apertura: Array[String] = []
@export var messaggio_chiuso: String = "È chiuso a quest'ora."
@export var uscita_automatica: bool = false
@export_enum("Nessuno", "Viola", "Gaia", "Mario") var suono_entrata: String = "Nessuno"
const DIALOGO_PORTE = preload("res://Assets/Dialogues/porte.dialogue")

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if uscita_automatica and body.is_in_group("player"): 
		interagisci()

func interagisci() -> void:
	var momento = StatoGioco.ottieni_momento_attuale()
	
	if giorni_apertura.size() > 0 and giorni_apertura[0] != "":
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
	
	match suono_entrata:
		"Viola":
			GestoreAudio.riproduci_effetto(GestoreAudio.shopBell1)
		"Gaia":
			GestoreAudio.riproduci_effetto(GestoreAudio.shopBell2)
		"Mario":
			GestoreAudio.riproduci_effetto(GestoreAudio.shopBell3)
	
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
