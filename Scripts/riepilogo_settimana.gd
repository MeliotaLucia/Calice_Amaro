extends Control

@onready var descrizione_post: RichTextLabel = $MarginContainer/HBoxContainer/VBoxContainer/DescrizionePost
@onready var btn_continua: TextureButton = $MarginContainer/HBoxContainer/VBoxContainer2/Continua
@onready var testo_commento_1: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento1/Testo
@onready var testo_commento_2: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento2/Testo
@onready var testo_commento_3: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento3/Testo
@onready var icona_commento_1: TextureRect = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento1/Icon
@onready var icona_commento_2: TextureRect = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento2/Icon
@onready var icona_commento_3: TextureRect = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento3/Icon
@onready var slider_musica: HSlider = $PanelOpzioni/MarginContainer/VBoxContainer/HSliderMusica
@onready var slider_effetti: HSlider = $PanelOpzioni/MarginContainer/VBoxContainer/HSliderEffetti
@onready var pannello_opzioni: PanelContainer = $PanelOpzioni
@onready var indietro_opzioni: TextureButton = $PanelOpzioni/MarginContainer/VBoxContainer/Indietro
@onready var option_risoluzione: OptionButton = $PanelOpzioni/MarginContainer/VBoxContainer/OptionButton
@onready var btn_opzioni: Button = $MarginContainer/HBoxContainer/VBoxContainer2/Opzioni
var bus_musica_id: int
var bus_effetti_id: int
const RISOLUZIONI = [
	{"nome": "Schermo Intero", "size": Vector2i.ZERO, "fullscreen": true},
	{"nome": "Finestra 1920x1080", "size": Vector2i(1920, 1080), "fullscreen": false},
	{"nome": "Finestra 1600x900", "size": Vector2i(1600, 900), "fullscreen": false},
	{"nome": "Finestra 1280x720", "size": Vector2i(1280, 720), "fullscreen": false},
	{"nome": "Finestra 1152x648", "size": Vector2i(1152, 648), "fullscreen": false}
]

func _ready() -> void:
	GestoreAudio.riproduci_musica(GestoreAudio.riepilogo)
	StatoGioco.interfaccia_bloccata = true
	imposta_descrizione()
	imposta_commenti()
	imposta_icone_casuali()
	btn_continua.grab_focus()
	bus_musica_id = AudioServer.get_bus_index("Musica")
	bus_effetti_id = AudioServer.get_bus_index("Effetti")
	slider_musica.value = db_to_linear(AudioServer.get_bus_volume_db(bus_musica_id))
	slider_effetti.value = db_to_linear(AudioServer.get_bus_volume_db(bus_effetti_id))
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

func _physics_process(_delta: float) -> void:
	match StatoGioco.input_corrente:
		StatoGioco.TipoInput.PC:
			btn_opzioni.text = "⚙️ [I]"
		StatoGioco.TipoInput.XBOX:
			btn_opzioni.text = "⚙️ (RB)"
		StatoGioco.TipoInput.PLAYSTATION:
			btn_opzioni.text = "⚙️ (R1)"
		StatoGioco.TipoInput.NINTENDO:
			btn_opzioni.text = "⚙️ (R)"
	if not pannello_opzioni.visible:
		btn_continua.grab_focus()

func imposta_descrizione() -> void:
	var nome_settimana = ""
	match StatoGioco.settimana_corrente:
		StatoGioco.Settimana.PRIMA: nome_settimana = "Prima"
		StatoGioco.Settimana.SECONDA: nome_settimana = "Seconda"
		StatoGioco.Settimana.TERZA: nome_settimana = "Terza"
		StatoGioco.Settimana.QUARTA: nome_settimana = "Quarta"
	
	var incassi = StatoGioco.incassi_settimana
	var spese = StatoGioco.spese_settimana
	
	var testo = "%s settimana conclusa!\n" % nome_settimana
	testo += "[b][font_size=20]Resoconto settimanale[/font_size]:[/b]\n"
	testo += "• Spese affrontate: %.2f €\n" % spese
	testo += "• Incassi dalla vendita: %.2f €\n" % incassi
	testo += "Saldo totale in cassa:[b][font_size=24] %.2f €[/font_size][/b]\n" % StatoGioco.monete
	testo += "Pronto per ricominciare a lavorare, grazie a chi è passato a supportarmi!"
	
	descrizione_post.text = testo

func imposta_commenti() -> void:
	var resilienza = StatoGioco.resilienza
	var commenti_possibili = []
	
	if resilienza < 20:
		commenti_possibili = [
			"Non capisco perché la gente compri da lui.",
			"Tornatene a fare queste cose al paese tuo, qui non le vogliamo.",
			"Bancarella sporca, venditore scortese. Evitate.",
			"Ho chiesto uno sconto e mi ha risposto malissimo. Mai più.",
			"Veramente maleducato..."
		]
	elif resilienza < 50:
		commenti_possibili = [
			"Il sidro è ok, ma il venditore sembrava sempre sulla difensiva...",
			"Buono dai. Un po' caro forse? Boh.",
			"Non male, ma lui non mi convince del tutto.",
			"Senza infamia e senza lode. C'è di meglio al supermercato."
		]
	elif resilienza < 70:
		commenti_possibili = [
			"Ho provato il sidro oggi, davvero niente male! Ci tornerò.",
			"Un ragazzo molto gentile e che lavora sodo. Bravo!",
			"Ottimo rapporto qualità/prezzo. Lo consiglio a tutti.",
			"Bella iniziativa, dà un po' di colore alla piazza!"
		]
	else:
		commenti_possibili = [
			"Il miglior sidro della zona! Ormai sono un cliente fisso. ❤️",
			"Lascia perdere chi ti critica, fai un lavoro fantastico! Sei un valore aggiunto per la città.",
			"Ho comprato tre bicchieri, una bontà unica. Avanti così!",
			"Un esempio di professionalità e gentilezza. Cinque stelle meritatissime!"
		]
	commenti_possibili.shuffle()
	
	testo_commento_1.text = commenti_possibili[0]
	testo_commento_2.text = commenti_possibili[1]
	testo_commento_3.text = commenti_possibili[2]

func imposta_icone_casuali() -> void:
	var indici_icone = [1, 2, 3, 4, 5, 6, 7, 8, 9]
	indici_icone.shuffle()
	var path_base = "res://Assets/Images/Decorations/RiepilogoSettimana/icon"
	
	icona_commento_1.texture = load(path_base + str(indici_icone[0]) + ".png")
	icona_commento_2.texture = load(path_base + str(indici_icone[1]) + ".png")
	icona_commento_3.texture = load(path_base + str(indici_icone[2]) + ".png")
	
	icona_commento_1.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icona_commento_2.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icona_commento_3.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _on_continua_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	StatoGioco.vendita_completata_oggi = false
	StatoGioco.avanza_giorno() 
	StatoGioco.avanza_settimana() 
	StatoGioco.salva_partita(StatoGioco.slot_corrente)
	StatoGioco.interfaccia_bloccata = false
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/main_game.tscn")

func _on_slider_musica_cambiato(valore: float) -> void:
	AudioServer.set_bus_volume_db(bus_musica_id, linear_to_db(valore))

func _on_slider_effetti_cambiato(valore: float) -> void:
	AudioServer.set_bus_volume_db(bus_effetti_id, linear_to_db(valore))

func _on_slider_effetti_rilasciato(_valore_non_usato: bool) -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)

func _on_opzioni_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_opzioni.visible = true
	indietro_opzioni.visible = true
	option_risoluzione.grab_focus()

func _on_indietro_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_opzioni.visible = false
	indietro_opzioni.visible = false
	btn_continua.grab_focus()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if pannello_opzioni.visible:
			_on_indietro_pressed()
	if event.is_action_pressed("impostazioniRiepilogo"):
		pannello_opzioni.visible = not pannello_opzioni.visible
		if pannello_opzioni.visible:
			_on_opzioni_pressed()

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
