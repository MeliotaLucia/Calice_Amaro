extends CanvasLayer

@onready var sfondo: TextureRect = $Sfondo
@onready var giorno_label: Label = $MarginContainer/ContenitorePrincipale/Intestazione/GiornoLabel
@onready var soldi_label: Label = $MarginContainer/ContenitorePrincipale/Soldi/SoldiLabel
@onready var mele_label: Label = $MarginContainer/ContenitorePrincipale/Frutta/Presente
@onready var zucchero_label: Label = $MarginContainer/ContenitorePrincipale/ZuccheroOrdina/Presente
@onready var spezie_label: Label = $MarginContainer/ContenitorePrincipale/SpezieOrdina/Presente
var taccuino_aperto: bool = false

func _ready() -> void:
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and taccuino_aperto:
		alterna_taccuino()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("apri_taccuino"):
		if StatoGioco.interfaccia_bloccata and not taccuino_aperto:
			return
		if StatoGioco.player != null and StatoGioco.player.is_inside_tree():
			if not get_tree().paused or taccuino_aperto:
				alterna_taccuino()

func alterna_taccuino() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	visible = !visible
	if visible:
		taccuino_aperto = true
		get_tree().paused = true
		aggiorna_dati()
	else:
		taccuino_aperto = false
		get_tree().paused = false

func aggiorna_dati() -> void:
	if StatoGioco.ha_mele:
		mele_label.text = "✔️"  
	else:
		mele_label.text = "❌"
	if StatoGioco.ha_zucchero:
		zucchero_label.text = "✔️"
	else: 
		zucchero_label.text = "❌"
	if StatoGioco.ha_spezie:
		spezie_label.text = "✔️"  
	else:
		spezie_label.text = "❌"
	
	soldi_label.text = "%.2f" % StatoGioco.monete
	var momento_grezzo = StatoGioco.ottieni_momento_attuale()
	giorno_label.text = formatta_nome_giorno(momento_grezzo)

func formatta_nome_giorno(grezzo: String) -> String:
	if grezzo.begins_with("LUNEDI"): return "Lunedì"
	elif grezzo.begins_with("MARTEDI"): return "Martedì"
	elif grezzo.begins_with("MERCOLEDI"): return "Mercoledì"
	elif grezzo.begins_with("GIOVEDI"): return "Giovedì"
	elif grezzo.begins_with("VENERDI"): return "Venerdì"
	elif grezzo.begins_with("SABATO"): return "Sabato"
	elif grezzo.begins_with("DOMENICA"): return "Domenica"
	return ""
