extends Node2D

@export var tex_bicchiere_vuoto: Texture2D
@export var tex_bicchiere_pieno: Texture2D
@onready var timer_bonus: Timer = $TimerBonus
@onready var label_tempo: Label = $UI/MarginContainer/HBoxContainer/TempoLabel
@onready var label_bicchieri: Label = $UI/MarginContainer/HBoxContainer/BicchieriLabel
@onready var pentolino_area: Area2D = $Pentolino
@onready var pentolino_sprite: Sprite2D = $Pentolino/Sprite2D
@onready var flusso_sidro: CanvasItem = $FlussoSidro 
@onready var nastro: Node2D = $NastroBicchieri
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
var bicchieri_totali: int = 10
var bicchieri_riempiti: int = 0
var distanza_bicchieri: float = 200.0 # Spazio tra un bicchiere e l'altro
var sta_versando: bool = false
var riempimento_attuale: float = 0.0 # Va da 0.0 a 1.0 (pieno)
var velocita_riempimento: float = 1.2 # Più è alto, più riempie in fretta
var tween_rotazione: Tween

func _ready() -> void:
	bus_musica_id = AudioServer.get_bus_index("Musica")
	bus_effetti_id = AudioServer.get_bus_index("Effetti")
	slider_musica.value = db_to_linear(AudioServer.get_bus_volume_db(bus_musica_id))
	slider_effetti.value = db_to_linear(AudioServer.get_bus_volume_db(bus_effetti_id))
	GestoreAudio.riproduci_musica(GestoreAudio.minigiochi)
	bottone_opzioni.visible = true
	aggiorna_testi_tutorial()
	label_tempo.text = "In attesa..."
	label_bicchieri.text = "Leggi il tutorial per iniziare"
	flusso_sidro.visible = false
	for i in range(bicchieri_totali):
		var nuovo_bicchiere = Sprite2D.new()
		nuovo_bicchiere.texture = tex_bicchiere_vuoto
		nuovo_bicchiere.position = Vector2(i * distanza_bicchieri, 0)
		nuovo_bicchiere.name = "Bicchiere_%d" % i
		nastro.add_child(nuovo_bicchiere)
	pentolino_area.input_event.connect(_on_pentolino_input)

func aggiorna_testi_tutorial() -> void:
	if not testo_tutorial or not bottone_inizia:
		return
	if StatoGioco.input_corrente == StatoGioco.TipoInput.PC:
		testo_tutorial.text = "Con il tasto sinistro del mouse, tieni premuto il pentolino per versare il succo nei calici. Una volta completato il calice, automaticamente passa a quello successivo.\n\nNB. Completa tutti e 3 i minigiochi entro i rispettivi 15 secondi per ottenere un moltiplicatore bonus alle vendite."
	else:
		var tasto = "(A)"
		if StatoGioco.input_corrente == StatoGioco.TipoInput.PLAYSTATION:
			tasto = "(✖)"
		elif StatoGioco.input_corrente == StatoGioco.TipoInput.NINTENDO:
			tasto = "(B)"
		testo_tutorial.text = "Usa la Levetta Sinistra per muovere il cursore e con il tasto " + tasto + " tieni premuto il pentolino per versare il succo nei calici. Una volta completato il calice, automaticamente passa a quello successivo.\n\nNB. Completa tutti e 3 i minigiochi entro i rispettivi 15 secondi per ottenere un moltiplicatore bonus alle vendite."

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
	if not StatoGioco.bonus_cottura_valido:
		label_tempo.text = "Tempo Bonus: SCADUTO"
		label_tempo.modulate = Color.RED
		StatoGioco.bonus_imbottigliamento_valido = false
	else:
		timer_bonus.start(15.0)
		timer_bonus.timeout.connect(_on_timer_scaduto)
		StatoGioco.bonus_imbottigliamento_valido = true
	aggiorna_ui_bicchieri()
	

func _process(delta: float) -> void:
	if tutorial_attivo:
		aggiorna_testi_tutorial()
		return
	if StatoGioco.bonus_imbottigliamento_valido and not timer_bonus.is_stopped():
		label_tempo.text = "Tempo: %d s" % int(timer_bonus.time_left)
	if sta_versando:
		riempimento_attuale += delta * velocita_riempimento
		if riempimento_attuale >= 1.0:
			concludi_riempimento_bicchiere()
	if StatoGioco.input_corrente != StatoGioco.TipoInput.PC:
		var cursore = get_node_or_null("CursoreVirtuale")
		if cursore:
			if Input.is_action_just_pressed("ui_accept"):
				if cursore.overlaps_area(pentolino_area) and bicchieri_riempiti < bicchieri_totali:
					inizia_a_versare()
			elif Input.is_action_just_released("ui_accept"):
				if sta_versando:
					smetti_di_versare()

func _input(event: InputEvent) -> void:
	if tutorial_attivo:
		if event.is_action_pressed("interagisci"):
			_on_inizia_pressed()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed and sta_versando:
			smetti_di_versare()

func _on_pentolino_input(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if tutorial_attivo:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and bicchieri_riempiti < bicchieri_totali:
			inizia_a_versare()

func inizia_a_versare() -> void:
	sta_versando = true
	if tween_rotazione:
		tween_rotazione.kill()
	tween_rotazione = create_tween()
	tween_rotazione.tween_property(pentolino_sprite, "rotation_degrees", 45.0, 0.2)
	await get_tree().create_timer(0.2).timeout 
	if sta_versando:
		flusso_sidro.visible = true

func smetti_di_versare() -> void:
	sta_versando = false
	flusso_sidro.visible = false
	if tween_rotazione:
		tween_rotazione.kill()
	tween_rotazione = create_tween()
	tween_rotazione.tween_property(pentolino_sprite, "rotation_degrees", 0.0, 0.2)

func concludi_riempimento_bicchiere() -> void:
	smetti_di_versare() 
	var bicchiere_attuale = nastro.get_node("Bicchiere_%d" % bicchieri_riempiti)
	if bicchiere_attuale:
		bicchiere_attuale.texture = tex_bicchiere_pieno
	bicchieri_riempiti += 1
	riempimento_attuale = 0.0
	aggiorna_ui_bicchieri()
	if bicchieri_riempiti < bicchieri_totali:
		var tween_slide = create_tween()
		var nuova_pos_x = nastro.position.x - distanza_bicchieri
		tween_slide.tween_property(nastro, "position:x", nuova_pos_x, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		concludi_minigioco()

func aggiorna_ui_bicchieri() -> void:
	label_bicchieri.text = "Bicchieri: %d / %d" % [bicchieri_riempiti, bicchieri_totali]

func _on_timer_scaduto() -> void:
	StatoGioco.bonus_imbottigliamento_valido = false
	label_tempo.text = "Tempo Bonus: SCADUTO"
	label_tempo.modulate = Color.RED

func concludi_minigioco() -> void:
	label_bicchieri.text = "Tutti i bicchieri sono riempiti!"
	if not timer_bonus.is_stopped():
		timer_bonus.stop()
	await get_tree().create_timer(0.7).timeout 
	var scena_vendita = load("res://Scenes/schermataVendita.tscn")
	StatoGioco.avvia_minigioco(scena_vendita)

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
