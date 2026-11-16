extends CanvasLayer

@onready var pannello_menu: PanelContainer = $PulsanteMenu
@onready var pulsante_menu: Button = $Menu
@onready var popup_conferma_esci: ConfirmationDialog = $PulsanteMenu/PopupEsci
@onready var popup_conferma_ritorno: ConfirmationDialog = $PulsanteMenu/PopupRitorno
@onready var pulsante_riprendi: Button = $PulsanteMenu/VBoxContainer/Riprendi
@onready var menu_bottoni: VBoxContainer = $PulsanteMenu/VBoxContainer
@onready var pannello_riepilogo: PanelContainer = $PannelloRiepilogo
@onready var imgriepilogo: TextureRect = $PannelloRiepilogo/riepilogoComandi
@onready var ritornaIndietro: Button = $PannelloRiepilogo/MarginContainer/ritornaIndietro
@onready var pannello_opzioni: PanelContainer = $PanelOpzioni
@onready var indietro_opzioni: TextureButton = $PanelOpzioni/MarginContainer/VBoxContainer/Indietro
@onready var slider_musica: HSlider = $PanelOpzioni/MarginContainer/VBoxContainer/HSliderMusica
@onready var slider_effetti: HSlider = $PanelOpzioni/MarginContainer/VBoxContainer/HSliderEffetti
@onready var option_risoluzione: OptionButton = $PanelOpzioni/MarginContainer/VBoxContainer/OptionRisoluzione

const RISOLUZIONI = [
	{"nome": "Schermo Intero", "size": Vector2i.ZERO, "fullscreen": true},
	{"nome": "Finestra 1920x1080", "size": Vector2i(1920, 1080), "fullscreen": false},
	{"nome": "Finestra 1600x900", "size": Vector2i(1600, 900), "fullscreen": false},
	{"nome": "Finestra 1280x720", "size": Vector2i(1280, 720), "fullscreen": false},
	{"nome": "Finestra 1152x648", "size": Vector2i(1152, 648), "fullscreen": false}
]

var bus_musica_id: int
var bus_effetti_id: int

func _ready() -> void:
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

func _on_slider_musica_cambiato(valore: float) -> void:
	AudioServer.set_bus_volume_db(bus_musica_id, linear_to_db(valore))

func _on_slider_effetti_cambiato(valore: float) -> void:
	AudioServer.set_bus_volume_db(bus_effetti_id, linear_to_db(valore))

func _on_slider_effetti_rilasciato(_valore_non_usato: bool) -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("menu_pausa") and pannello_riepilogo.visible:
		return
	if event.is_action_pressed("menu_pausa") and pannello_opzioni.visible:
		return
	if event.is_action_pressed("menu_pausa") and !TaccuinoGui.taccuino_aperto:
		_on_menu_pressed()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") and pannello_menu.visible:
		if popup_conferma_esci.visible:
			popup_conferma_esci.hide()
		elif popup_conferma_ritorno.visible:
			popup_conferma_ritorno.hide()
		else:
			_on_riprendi_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") and not pannello_menu.visible:
		if pannello_riepilogo.visible:
			pannello_riepilogo.hide()
			if ritornaIndietro.visible:
				ritornaIndietro.visible = false
			_on_menu_pressed()
		if pannello_opzioni.visible:
			pannello_opzioni.hide()
			_on_menu_pressed()

func _on_menu_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_menu.visible = not pannello_menu.visible
	get_tree().paused = pannello_menu.visible
	if pannello_menu.visible:
		for bottone in menu_bottoni.get_children():
			if bottone is Button:
				if not bottone.mouse_entered.is_connected(bottone.grab_focus):
					bottone.mouse_entered.connect(bottone.grab_focus)
		for bottone in pannello_menu.get_node("VBoxContainer").get_children():
			if bottone is Button:
				if not bottone.mouse_entered.is_connected(bottone.grab_focus):
					bottone.mouse_entered.connect(bottone.grab_focus)
		var bottoni_popup = [
			popup_conferma_esci.get_ok_button(),
			popup_conferma_esci.get_cancel_button(),
			popup_conferma_ritorno.get_ok_button(),
			popup_conferma_ritorno.get_cancel_button()
		]
		for btn in bottoni_popup:
			if btn and not btn.mouse_entered.is_connected(btn.grab_focus):
				btn.mouse_entered.connect(btn.grab_focus)
		pulsante_riprendi.grab_focus()

func _on_riprendi_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_menu.visible = false
	get_tree().paused = false
	get_viewport().gui_release_focus()

func _on_esci_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	var avviso = _ottieni_avviso_salvataggio()
	popup_conferma_esci.dialog_text = avviso + "\nI progressi della giornata in corso andranno persi.\n\nVuoi davvero chiudere il gioco?"
	popup_conferma_esci.visible = true
	popup_conferma_esci.popup_centered()
	popup_conferma_esci.get_cancel_button().grab_focus()

func _on_ritorna_al_menu_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	var avviso = _ottieni_avviso_salvataggio()
	popup_conferma_ritorno.dialog_text = avviso + "\nI progressi della giornata in corso andranno persi.\n\nVuoi tornare al menu principale?"
	popup_conferma_ritorno.visible = true
	popup_conferma_ritorno.popup_centered()
	popup_conferma_ritorno.get_cancel_button().grab_focus()

func _on_popup_esci_confirmed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	get_tree().paused = false
	StatoGioco.interfaccia_bloccata = false
	get_tree().quit()

func _on_popup_ritorno_confirmed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	get_tree().paused = false
	StatoGioco.interfaccia_bloccata = false
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/menu.tscn")

func _ottieni_avviso_salvataggio() -> String:
	if StatoGioco.timestamp_ultimo_salvataggio == 0:
		return "Nessun salvataggio in corso."
		
	var tempo_attuale = int(Time.get_unix_time_from_system())
	var minuti_trascorsi = int((tempo_attuale - StatoGioco.timestamp_ultimo_salvataggio) / 60.0)
	
	if minuti_trascorsi == 0:
		return "Ultimo salvataggio: meno di un minuto."
	elif minuti_trascorsi == 1:
		return "Ultimo salvataggio: 1 minuto."
	else:
		return "Ultimo salvataggio: %d minuti." % minuti_trascorsi

func _on_tasti_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	match StatoGioco.input_corrente:
		StatoGioco.TipoInput.PC:
			imgriepilogo.texture = load("res://Assets/Images/Sfondi/RiepilogoComandi/tastiera.png")
		StatoGioco.TipoInput.XBOX:
			imgriepilogo.texture = load("res://Assets/Images/Sfondi/RiepilogoComandi/xbox.png")
		StatoGioco.TipoInput.PLAYSTATION:
			imgriepilogo.texture = load("res://Assets/Images/Sfondi/RiepilogoComandi/playstation.png")
		StatoGioco.TipoInput.NINTENDO:
			imgriepilogo.texture = load("res://Assets/Images/Sfondi/RiepilogoComandi/ninntendo.png")
	imgriepilogo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pannello_riepilogo.visible = true
	pannello_menu.visible = false
	if StatoGioco.input_corrente == StatoGioco.TipoInput.PC:
		ritornaIndietro.visible = true

func _on_ritorna_indietro_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_riepilogo.visible = false
	ritornaIndietro.visible = false
	pannello_menu.visible = true

func _on_opzioni_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_menu.visible = false
	pannello_opzioni.visible = true
	indietro_opzioni.visible = true
	option_risoluzione.grab_focus()

func _on_indietro_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_opzioni.visible = false
	indietro_opzioni.visible = false
	pannello_menu.visible = true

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
