extends Node2D

@export var tex_mela: Texture2D
@export var tex_mela_tagliata: Texture2D
@export var tex_arancia: Texture2D
@export var tex_arancia_tagliata: Texture2D
@export var tex_limone: Texture2D
@export var tex_limone_tagliata: Texture2D
@onready var area_taglio: Area2D = $AreaTaglio
@onready var sprite_frutta: Sprite2D = $SpriteFrutta
@onready var timer_bonus: Timer = $TimerBonus
@onready var label_tempo: Label = $UI/MarginContainer/HBoxContainer/TempoLabel
@onready var label_frutta: Label = $UI/MarginContainer/HBoxContainer/FruttaLabel
@onready var tutorial_layer: CanvasLayer = $TutorialLayer
@onready var video_tutorial: VideoStreamPlayer = $TutorialLayer/TutorialPanel/MarginContainer/VBoxContainer/HBoxContainer/VideoTutorial
@onready var testo_tutorial: Label = $TutorialLayer/TutorialPanel/MarginContainer/VBoxContainer/HBoxContainer/TestoTutorial
@onready var bottone_inizia: Button = $TutorialLayer/TutorialPanel/MarginContainer/VBoxContainer/Inizia
@onready var pannello_opzioni: PanelContainer = $Impostazioni/MarginContainer2/PanelOpzioni
@onready var indietro_opzioni: TextureButton = $Impostazioni/MarginContainer2/PanelOpzioni/MarginContainer/VBoxContainer/Indietro
@onready var slider_musica: HSlider = $Impostazioni/MarginContainer2/PanelOpzioni/MarginContainer/VBoxContainer/HSliderMusica
@onready var slider_effetti: HSlider = $Impostazioni/MarginContainer2/PanelOpzioni/MarginContainer/VBoxContainer/HSliderEffetti
@onready var bottone_opzioni: Button = $Impostazioni/MarginContainer/Opzioni

var bus_musica_id: int
var bus_effetti_id: int
var tutorial_attivo: bool = true
var coda_frutta: Array[String] = []
var frutta_tagliata: bool = false
var tagli_richiesti: int = 2
var tagli_effettuati: int = 0
var cursore_era_su_frutta: bool = false
const VELOCITA_TAGLIO_MINIMA: float = 400.0

func _ready() -> void:
	bus_musica_id = AudioServer.get_bus_index("Musica")
	bus_effetti_id = AudioServer.get_bus_index("Effetti")
	slider_musica.value = db_to_linear(AudioServer.get_bus_volume_db(bus_musica_id))
	slider_effetti.value = db_to_linear(AudioServer.get_bus_volume_db(bus_effetti_id))
	GestoreAudio.riproduci_musica(GestoreAudio.minigiochi)
	bottone_opzioni.visible = true
	aggiorna_testi_tutorial()
	label_tempo.text = "In attesa..."
	label_frutta.text = "Leggi il tutorial per iniziare!"
	StatoGioco.interfaccia_bloccata = true
	StatoGioco.bonus_taglio_valido = true
	timer_bonus.timeout.connect(_on_timer_bonus_scaduto)
	for i in range(10):
		coda_frutta.append("mela")
	coda_frutta.append("arancia")
	coda_frutta.append("limone")
	area_taglio.mouse_entered.connect(_on_mouse_sopra_frutta)
	carica_prossima_frutta()
	label_frutta.text = "Leggi il tutorial per iniziare"

func aggiorna_testi_tutorial() -> void:
	if not testo_tutorial or not bottone_inizia:
		return
	if StatoGioco.input_corrente == StatoGioco.TipoInput.PC:
		testo_tutorial.text = "Tieni premuto il tasto sinistro del mouse e scorri velocemente su e giù sul frutto per tagliare. Servono due tagli per ogni frutto. Appena uno è completato, apparirà il successivo.\n\nNB. Completa tutti e 3 i minigiochi entro i rispettivi 15 secondi per ottenere un moltiplicatore bonus alle vendite."
	else:
		var tasto_taglio = "(LT)"
		if StatoGioco.input_corrente == StatoGioco.TipoInput.PLAYSTATION:
			tasto_taglio = "(L2)"
		elif StatoGioco.input_corrente == StatoGioco.TipoInput.NINTENDO:
			tasto_taglio = "(ZL)"
		testo_tutorial.text = "Mantieni premuto " + tasto_taglio + " e usa la Levetta Sinistra su e giù sul frutto per tagliare. Servono due tagli per ogni frutto. Appena uno è completato, apparirà il successivo.\n\nNB. Completa tutti e 3 i minigiochi entro i rispettivi 15 secondi per ottenere un moltiplicatore bonus alle vendite."

func _on_inizia_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	tutorial_attivo = false
	bottone_opzioni.visible = false
	pannello_opzioni.visible = false
	indietro_opzioni.visible = false
	if tutorial_layer:
		tutorial_layer.visible = false
	if video_tutorial:
		video_tutorial.stop()
	timer_bonus.start(15.0)
	label_frutta.text = "Da tagliare: %d" % coda_frutta.size()

func _input(event: InputEvent) -> void:
	if tutorial_attivo:
		if event.is_action_pressed("interagisci"):
			_on_inizia_pressed()
			get_viewport().set_input_as_handled()
		return

func _process(_delta: float) -> void:
	if tutorial_attivo:
		aggiorna_testi_tutorial()
		return
	if StatoGioco.bonus_taglio_valido and not timer_bonus.is_stopped():
		label_tempo.text = "Tempo Bonus: %d s" % int(timer_bonus.time_left)
	if StatoGioco.input_corrente != StatoGioco.TipoInput.PC:
		var cursore = get_node_or_null("CursoreVirtuale")
		if cursore:
			var cursore_su_frutta = cursore.overlaps_area(area_taglio)
			if cursore_su_frutta and not cursore_era_su_frutta:
				if Input.is_action_pressed("taglia_controller") and cursore.velocita_attuale.length() >= VELOCITA_TAGLIO_MINIMA:
					if not frutta_tagliata and not coda_frutta.is_empty():
						esegui_taglio()
			cursore_era_su_frutta = cursore_su_frutta

func _on_timer_bonus_scaduto() -> void:
	StatoGioco.bonus_taglio_valido = false
	label_tempo.text = "Tempo Bonus: SCADUTO!"
	label_tempo.modulate = Color.RED

func _on_mouse_sopra_frutta() -> void:
	if tutorial_attivo or frutta_tagliata or coda_frutta.is_empty():
		return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var velocita = Input.get_last_mouse_velocity()
		if velocita.length() >= VELOCITA_TAGLIO_MINIMA:
			esegui_taglio()

func esegui_taglio() -> void:
	tagli_effettuati += 1
	sprite_frutta.position.x += 8
	await get_tree().create_timer(0.05).timeout
	sprite_frutta.position.x -= 8
	if tagli_effettuati >= tagli_richiesti:
		frutta_tagliata = true
		mostra_frutta_tagliata()
		await get_tree().create_timer(0.4).timeout 
		coda_frutta.pop_front()
		carica_prossima_frutta()

func carica_prossima_frutta() -> void:
	if coda_frutta.is_empty():
		concludi_minigioco()
		return
	var tipo_attuale = coda_frutta[0]
	tagli_effettuati = 0
	frutta_tagliata = false
	label_frutta.text = "Da tagliare: %d" % coda_frutta.size()
	match tipo_attuale:
		"mela": sprite_frutta.texture = tex_mela
		"arancia": sprite_frutta.texture = tex_arancia
		"limone": sprite_frutta.texture = tex_limone

func mostra_frutta_tagliata() -> void:
	var tipo_attuale = coda_frutta[0]
	match tipo_attuale:
		"mela": sprite_frutta.texture = tex_mela_tagliata
		"arancia": sprite_frutta.texture = tex_arancia_tagliata
		"limone": sprite_frutta.texture = tex_limone_tagliata

func concludi_minigioco() -> void:
	label_frutta.text = "Tutto tagliato!"
	sprite_frutta.visible = false
	if not timer_bonus.is_stopped():
		timer_bonus.stop()
		StatoGioco.bonus_taglio_valido = true
	else:
		StatoGioco.bonus_taglio_valido = false
	await get_tree().create_timer(0.7).timeout 
	var scena_cottura = load("res://Scenes/minigiocoCottura.tscn")
	StatoGioco.avvia_minigioco(scena_cottura)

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
	indietro_opzioni.grab_focus()

func _on_indietro_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	pannello_opzioni.visible = false
	indietro_opzioni.visible = false
