extends Control

@onready var sfondo: TextureRect = $TextureRect
@export var velocita_sfondo: float = 40.0
var scorrimento_x: float = 0.0
@onready var titolo:  TextureRect = $MenuEffettivo/NameGioco
@onready var menu_bottoni: VBoxContainer = $MenuEffettivo/MenuBottoni
@onready var pannello_slot: PanelContainer = $MenuEffettivo/PannelloSlot
@onready var btn_slot_1: Button = $MenuEffettivo/PannelloSlot/VBoxContainer/BtnSlot1
@onready var btn_slot_2: Button = $MenuEffettivo/PannelloSlot/VBoxContainer/BtnSlot2
@onready var popup_sovrascrivi: ConfirmationDialog = $MenuEffettivo/PopupSovrascrivi
@onready var popup_reset: ConfirmationDialog = $MenuEffettivo/PopupReset
# Variabile per ricordare se vogliamo caricare o iniziare da capo
var stiamo_creando_nuova_partita: bool = false
var slot_in_attesa_di_conferma: int = 0

func _ready() -> void:
	# All'avvio, mostriamo il menu principale e nascondiamo gli slot
	menu_bottoni.visible = true
	if pannello_slot:
		pannello_slot.visible = false

func _process(delta: float) -> void:
	scorrimento_x -= velocita_sfondo * delta
	sfondo.position.x = fmod(scorrimento_x, sfondo.texture.get_width())

# ==========================================
# BOTTONI DEL MENU PRINCIPALE
# ==========================================

func _on_start_pressed() -> void:
	stiamo_creando_nuova_partita = true
	mostra_pannello_slot()

func _on_continua_pressed() -> void:
	stiamo_creando_nuova_partita = false
	mostra_pannello_slot()

func _on_exit_pressed() -> void:
	get_tree().quit()

# ==========================================
# GESTIONE SLOT SALVATAGGIO
# ==========================================

func mostra_pannello_slot() -> void:
	titolo.visible = false
	menu_bottoni.visible = false
	pannello_slot.visible = true
	aggiorna_testo_slot(1, btn_slot_1)
	aggiorna_testo_slot(2, btn_slot_2)

func aggiorna_testo_slot(numero_slot: int, bottone: Button) -> void:
	var esiste = StatoGioco.salvataggio_esiste(numero_slot)
	
	if stiamo_creando_nuova_partita:
		bottone.disabled = false
		if esiste:
			var info = StatoGioco.ottieni_riassunto_salvataggio(numero_slot)
			bottone.text = "Slot " + str(numero_slot) + " (Sovrascrivi)\n[" + info + "]"
		else:
			bottone.text = "Slot " + str(numero_slot) + " (Vuoto)"
	else:
		if esiste:
			var info = StatoGioco.ottieni_riassunto_salvataggio(numero_slot)
			bottone.text = "Slot " + str(numero_slot) + " - Carica Partita\n" + info
			bottone.disabled = false
		else:
			bottone.text = "Slot " + str(numero_slot) + "\nNessun salvataggio"
			bottone.disabled = true

func _on_btn_indietro_pressed() -> void:
	pannello_slot.visible = false
	menu_bottoni.visible = true
	titolo.visible = true

func _on_btn_slot_1_pressed() -> void:
	gestisci_click_slot(1)

func _on_btn_slot_2_pressed() -> void:
	gestisci_click_slot(2)

func gestisci_click_slot(slot: int) -> void:
	if stiamo_creando_nuova_partita and StatoGioco.salvataggio_esiste(slot):
		slot_in_attesa_di_conferma = slot
		popup_sovrascrivi.dialog_text = "Lo Slot " + str(slot) + " contiene già dei dati.\nVuoi davvero sovrascriverli e perdere la vecchia partita?"
		popup_sovrascrivi.popup_centered()
	else:
		avvia_gioco_nello_slot(slot)

func _on_popup_sovrascrivi_confirmed() -> void:
	avvia_gioco_nello_slot(slot_in_attesa_di_conferma)

func avvia_gioco_nello_slot(slot_selezionato: int) -> void:
	StatoGioco.slot_corrente = slot_selezionato
	
	if stiamo_creando_nuova_partita:
		StatoGioco.reset_totale_nuova_partita()
		StatoGioco.salva_partita(slot_selezionato)
	else:
		StatoGioco.carica_partita(slot_selezionato)
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/main_game.tscn")

func _on_reset_pressed() -> void:
	popup_reset.dialog_text = "Sei sicuro di voler eliminare TUTTI i salvataggi?\nQuesta azione è irreversibile."
	popup_reset.popup_centered()

func _on_popup_reset_confirmed() -> void:
	StatoGioco.elimina_tutti_i_salvataggi()
	if pannello_slot.visible:
		aggiorna_testo_slot(1, btn_slot_1)
		aggiorna_testo_slot(2, btn_slot_2)
