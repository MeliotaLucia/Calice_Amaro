extends Node2D

@export var scena_citta: PackedScene = preload("res://Scenes/citta.tscn")
@export var dentro_casa: PackedScene = preload("res://Scenes/dentro_casa.tscn")
@onready var mappa_attuale_container: Node2D = $MappaAttuale
@onready var player: CharacterBody2D = $"Osammà"
@onready var pannello_menu: PanelContainer = $InterfacciaUI/PulsanteMenu
@onready var pulsante_menu: Button = $InterfacciaUI/Menu
@onready var popup_conferma_esci: ConfirmationDialog = $InterfacciaUI/PulsanteMenu/PopupEsci
@onready var popup_conferma_ritorno: ConfirmationDialog = $InterfacciaUI/PulsanteMenu/PopupRitorno

func _ready() -> void:
	#StatoGioco.player = player
	StatoGioco.mappa_attuale_container = mappa_attuale_container
	StatoGioco.nodo_main_game = self
	StatoGioco.carica_mappa(dentro_casa, Vector2(511.0, 127.0))
	pannello_menu.visible = false

func aggiorna_limiti_per_mappa_corrente() -> void:
	var tilemap: TileMapLayer = trova_tilemap(mappa_attuale_container)
	
	if tilemap:
		if StatoGioco.player != null:
			StatoGioco.player.imposta_limiti_camera(tilemap)
		else:
			print("Attenzione: StatoGioco.player è null al ritorno in città!")
	else:
		print("Attenzione: nessun TileMapLayer trovato dentro MappaAttuale!")

# Funzione ausiliaria che cerca il TileMapLayer anche se è annidato
func trova_tilemap(nodo_partenza: Node) -> TileMapLayer:
	if nodo_partenza is TileMapLayer:
		return nodo_partenza
	for figlio in nodo_partenza.get_children():
		var risultato = trova_tilemap(figlio)
		if risultato:
			return risultato
	return null

func _on_menu_pressed() -> void:
	pannello_menu.visible = not pannello_menu.visible
	get_tree().paused = pannello_menu.visible

func _on_riprendi_pressed() -> void:
	pannello_menu.visible = false
	get_tree().paused = false

func _on_esci_pressed() -> void:
	var avviso = _ottieni_avviso_salvataggio()
	popup_conferma_esci.dialog_text = avviso + "\nI progressi della giornata in corso andranno persi.\n\nVuoi davvero chiudere il gioco?"
	popup_conferma_esci.visible = true
	popup_conferma_esci.popup_centered()

func _on_ritorna_al_menu_pressed() -> void:
	var avviso = _ottieni_avviso_salvataggio()
	popup_conferma_ritorno.dialog_text = avviso + "\nI progressi della giornata in corso andranno persi.\n\nVuoi tornare al menu principale?"
	popup_conferma_ritorno.visible = true
	popup_conferma_ritorno.popup_centered()

func _on_popup_esci_confirmed() -> void:
	get_tree().paused = false
	get_tree().quit()

func _on_popup_ritorno_confirmed() -> void:
	get_tree().paused = false
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/menu.tscn")

func _ottieni_avviso_salvataggio() -> String:
	if StatoGioco.timestamp_ultimo_salvataggio == 0:
		return "Nessun salvataggio in corso."
		
	var tempo_attuale = int(Time.get_unix_time_from_system())
	# Calcoliamo i minuti di gioco effettivo passati dall'ultimo salvataggio/caricamento
	var minuti_trascorsi = int((tempo_attuale - StatoGioco.timestamp_ultimo_salvataggio) / 60.0)
	
	if minuti_trascorsi == 0:
		return "Ultimo salvataggio: meno di un minuto."
	elif minuti_trascorsi == 1:
		return "Ultimo salvataggio: 1 minuto."
	else:
		return "Ultimo salvataggio: %d minuti." % minuti_trascorsi
