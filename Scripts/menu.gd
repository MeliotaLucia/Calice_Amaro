extends Control

@export var velocita_sfondo: float = 40.0
@onready var sfondo: TextureRect = $TextureRect
@onready var titolo:  TextureRect = $MenuEffettivo/NameGioco
@onready var menu_bottoni: VBoxContainer = $MenuEffettivo/MenuBottoni
@onready var pannello_slot: PanelContainer = $MenuEffettivo/PannelloSlot
@onready var pannello_opzioni: PanelContainer = $MenuEffettivo/PanelOpzioni
@onready var indietro_opzioni: TextureButton = $MenuEffettivo/PanelOpzioni/MarginContainer/VBoxContainer/Indietro
@onready var btn_slot_1: Button = $MenuEffettivo/PannelloSlot/VBoxContainer/BtnSlot1
@onready var btn_slot_2: Button = $MenuEffettivo/PannelloSlot/VBoxContainer/BtnSlot2
@onready var popup_sovrascrivi: ConfirmationDialog = $MenuEffettivo/PopupSovrascrivi
@onready var popup_reset: ConfirmationDialog = $MenuEffettivo/PopupReset
@onready var cancelladati: AcceptDialog = $MenuEffettivo/DatiCancellati
@onready var inizia: Button = $MenuEffettivo/MenuBottoni/start
@onready var option_risoluzione: OptionButton = $MenuEffettivo/PanelOpzioni/MarginContainer/VBoxContainer/OptionRisoluzione
@onready var slider_musica: HSlider = $MenuEffettivo/PanelOpzioni/MarginContainer/VBoxContainer/HSliderMusica
@onready var slider_effetti: HSlider = $MenuEffettivo/PanelOpzioni/MarginContainer/VBoxContainer/HSliderEffetti
@onready var panel_crediti: PanelContainer = $MenuEffettivo/PannelloCrediti
@onready var indietro_crediti: TextureButton = $MenuEffettivo/PannelloCrediti/MarginContainer/VBoxContainer/HBoxContainer3/BtnIndietro

var scorrimento_x: float = 0.0
var stiamo_creando_nuova_partita: bool = false
var slot_in_attesa_di_conferma: int = 0
var bus_musica_id: int
var bus_effetti_id: int
var sfondo2: TextureRect

const RISOLUZIONI = [
	{"nome": "Schermo Intero", "size": Vector2i.ZERO, "fullscreen": true},
	{"nome": "Finestra 1920x1080", "size": Vector2i(1920, 1080), "fullscreen": false},
	{"nome": "Finestra 1600x900", "size": Vector2i(1600, 900), "fullscreen": false},
	{"nome": "Finestra 1280x720", "size": Vector2i(1280, 720), "fullscreen": false},
	{"nome": "Finestra 1152x648", "size": Vector2i(1152, 648), "fullscreen": false}
]

func _ready() -> void:
	sfondo2 = sfondo.duplicate()
	sfondo.get_parent().add_child(sfondo2)
	sfondo.get_parent().move_child(sfondo2, sfondo.get_index())
	GestoreAudio.riproduci_musica(GestoreAudio.menuPrincipale)
	popup_sovrascrivi.get_cancel_button().add_theme_font_size_override("font_size", 20)
	popup_sovrascrivi.get_ok_button().add_theme_font_size_override("font_size", 20)
	popup_reset.get_cancel_button().add_theme_font_size_override("font_size", 20)
	popup_reset.get_ok_button().add_theme_font_size_override("font_size", 20)
	cancelladati.get_ok_button().add_theme_font_size_override("font_size", 20)
	
	if pannello_slot:
		pannello_slot.visible = false
		
	option_risoluzione.clear()
	for res in RISOLUZIONI:
		option_risoluzione.add_item(res["nome"])
	option_risoluzione.item_selected.connect(_on_risoluzione_selezionata)
	option_risoluzione.mouse_entered.connect(option_risoluzione.grab_focus)
	
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		option_risoluzione.select(0)
	else:
		var current_size = DisplayServer.window_get_size()
		var trovato = false
		for i in range(1, RISOLUZIONI.size()):
			if current_size == RISOLUZIONI[i]["size"]:
				option_risoluzione.select(i)
				trovato = true
				break
		if not trovato:
			option_risoluzione.select(0)
			
	for bottone in menu_bottoni.get_children():
		if bottone is Button:
			bottone.mouse_entered.connect(bottone.grab_focus)
	for bottone in pannello_slot.get_node("VBoxContainer").get_children():
		if bottone is Button:
			bottone.mouse_entered.connect(bottone.grab_focus)
	var bottoni_popup = [
		popup_sovrascrivi.get_ok_button(),
		popup_sovrascrivi.get_cancel_button(),
		popup_reset.get_ok_button(),
		popup_reset.get_cancel_button()
	]
	for btn in bottoni_popup:
		if btn and not btn.mouse_entered.is_connected(btn.grab_focus):
			btn.mouse_entered.connect(btn.grab_focus)
			
	bus_musica_id = AudioServer.get_bus_index("Musica")
	bus_effetti_id = AudioServer.get_bus_index("Effetti")
	slider_musica.value = db_to_linear(AudioServer.get_bus_volume_db(bus_musica_id))
	slider_effetti.value = db_to_linear(AudioServer.get_bus_volume_db(bus_effetti_id))
	slider_musica.focus_entered.connect(_on_slider_musica_focus.bind(true))
	slider_musica.focus_exited.connect(_on_slider_musica_focus.bind(false))
	slider_musica.mouse_entered.connect(_on_slider_musica_focus.bind(true))
	slider_musica.mouse_exited.connect(_on_slider_musica_focus.bind(false))
	slider_effetti.focus_entered.connect(_on_slider_effetti_focus.bind(true))
	slider_effetti.focus_exited.connect(_on_slider_effetti_focus.bind(false))
	slider_effetti.mouse_entered.connect(_on_slider_effetti_focus.bind(true))
	slider_effetti.mouse_exited.connect(_on_slider_effetti_focus.bind(false))
	
	if StatoGioco.mostra_crediti_all_avvio:
		StatoGioco.mostra_crediti_all_avvio = false
		_on_crediti_pressed()
	else:
		menu_bottoni.visible = true
		inizia.grab_focus()

func _process(delta: float) -> void:
	var larghezza = sfondo.size.x
	scorrimento_x -= velocita_sfondo * delta
	scorrimento_x = fmod(scorrimento_x, larghezza)
	sfondo.position.x = scorrimento_x
	if is_instance_valid(sfondo2):
		sfondo2.position.x = sfondo.position.x + larghezza

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if popup_sovrascrivi.visible:
			popup_sovrascrivi.hide()
		elif popup_reset.visible:
			popup_reset.hide()
		elif pannello_slot.visible:
			_on_btn_indietro_pressed()
		elif pannello_opzioni.visible:
			_on_indietro_pressed()
		elif panel_crediti.visible:
			_on_btn_indietro_crediti_pressed()
		elif cancelladati.visible:
			cancelladati.visible = false
			inizia.grab_focus()

func _on_start_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	stiamo_creando_nuova_partita = true
	mostra_pannello_slot()

func _on_continua_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	stiamo_creando_nuova_partita = false
	mostra_pannello_slot()

func _on_exit_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	get_tree().quit()

func mostra_pannello_slot() -> void:
	titolo.visible = false
	menu_bottoni.visible = false
	pannello_slot.visible = true
	btn_slot_1.grab_focus()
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
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_slot.visible = false
	menu_bottoni.visible = true
	titolo.visible = true
	inizia.grab_focus()

func _on_indietro_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_opzioni.visible = false
	menu_bottoni.visible = true
	titolo.visible = true
	inizia.grab_focus()

func _on_btn_slot_1_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	gestisci_click_slot(1)

func _on_btn_slot_2_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	gestisci_click_slot(2)

func gestisci_click_slot(slot: int) -> void:
	if stiamo_creando_nuova_partita and StatoGioco.salvataggio_esiste(slot):
		slot_in_attesa_di_conferma = slot
		popup_sovrascrivi.dialog_text = "Lo Slot " + str(slot) + " contiene già dei dati.\nVuoi davvero sovrascriverli e perdere la vecchia partita?"
		popup_sovrascrivi.popup_centered()
		popup_sovrascrivi.get_cancel_button().grab_focus()
	else:
		avvia_gioco_nello_slot(slot)

func _on_popup_sovrascrivi_confirmed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	avvia_gioco_nello_slot(slot_in_attesa_di_conferma)

func avvia_gioco_nello_slot(slot_selezionato: int) -> void:
	StatoGioco.slot_corrente = slot_selezionato
	if stiamo_creando_nuova_partita:
		StatoGioco.reset_totale_nuova_partita()
		StatoGioco.salva_partita(slot_selezionato)
		StatoGioco.deve_fare_tutorial = true
	else:
		StatoGioco.carica_partita(slot_selezionato)
		StatoGioco.deve_fare_tutorial = false
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/main_game.tscn")

func _on_reset_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	popup_reset.dialog_text = "Sei sicuro di voler eliminare TUTTI i salvataggi?\nQuesta azione è irreversibile."
	popup_reset.popup_centered()
	popup_reset.get_cancel_button().grab_focus()

func _on_popup_reset_confirmed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	StatoGioco.elimina_tutti_i_salvataggi()
	if pannello_slot.visible:
		aggiorna_testo_slot(1, btn_slot_1)
		aggiorna_testo_slot(2, btn_slot_2)
	cancelladati.popup_centered()
	cancelladati.get_ok_button().grab_focus()

func _on_settings_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	titolo.visible = false
	menu_bottoni.visible = false
	pannello_opzioni.visible = true
	option_risoluzione.grab_focus()

func _on_risoluzione_selezionata(indice: int) -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	var cfg = RISOLUZIONI[indice]
	if cfg["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(cfg["size"])
		var screen_size = DisplayServer.screen_get_size()
		var window_pos = (screen_size - cfg["size"]) / 2
		DisplayServer.window_set_position(window_pos)

func _on_slider_musica_cambiato(valore: float) -> void:
	AudioServer.set_bus_volume_db(bus_musica_id, linear_to_db(valore))

func _on_slider_effetti_cambiato(valore: float) -> void:
	AudioServer.set_bus_volume_db(bus_effetti_id, linear_to_db(valore))

func _on_slider_effetti_rilasciato(_valore_non_usato: bool) -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)

func _on_crediti_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	titolo.visible = false
	menu_bottoni.visible = false
	panel_crediti.visible = true
	indietro_crediti.grab_focus()

func _on_btn_indietro_crediti_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	panel_crediti.visible = false
	menu_bottoni.visible = true
	titolo.visible = true
	inizia.grab_focus()

func _on_slider_musica_focus(ha_focus: bool) -> void:
	if ha_focus:
		slider_musica.modulate = Color(0.6, 0.6, 0.6)
	else:
		slider_musica.modulate = Color(1.0, 1.0, 1.0) 

func _on_slider_effetti_focus(ha_focus: bool) -> void:
	if ha_focus:
		slider_effetti.modulate = Color(0.6, 0.6, 0.6)
	else:
		slider_effetti.modulate = Color(1.0, 1.0, 1.0)

func _on_dati_cancellati_confirmed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
