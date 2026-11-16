extends Node2D

@export var tex_frullatore_lvl1: Texture2D
@export var tex_frullatore_lvl2: Texture2D
@export var tex_frullatore_lvl3: Texture2D
@export var tex_frullatore_lvl4: Texture2D

@onready var timer_bonus: Timer = $TimerBonus
@onready var label_tempo: Label = $UI/MarginContainer/HBoxContainer/TempoLabel
@onready var label_istruzioni: Label = $UI/MarginContainer/HBoxContainer/IstruzioniLabel
@onready var fase_frullatore: Node2D = $FaseFrullatore
@onready var fase_ingredienti: Node2D = $FaseIngredienti
@onready var zucchero: Area2D = $FaseIngredienti/Zucchero
@onready var pentolino: Sprite2D = $Pentolino
@onready var fiamme: Sprite2D = $Fuoco
@onready var fornello: Area2D = $Fornello
@onready var telecamera: Camera2D = $Telecamera
@onready var freccia: TextureButton = $UI/FrecciaAvanti
@onready var ciotola: Area2D = $FaseFrullatore/CiotolaSucco
@onready var sprite_frullatore: Sprite2D = $FaseFrullatore/Frullatore/Frullatore
@onready var tutorial_layer: CanvasLayer = $TutorialLayer
@onready var video_tutorial: VideoStreamPlayer = $TutorialLayer/TutorialPanel/MarginContainer/VBoxContainer/HBoxContainer/VideoTutorial
@onready var testo_tutorial: Label = $TutorialLayer/TutorialPanel/MarginContainer/VBoxContainer/HBoxContainer/TestoTutorial
@onready var bottone_inizia: Button = $TutorialLayer/TutorialPanel/MarginContainer/VBoxContainer/Inizia
@onready var bottone_opzioni: Button = $Impostazioni/MarginContainer/Opzioni
@onready var pannello_opzioni: PanelContainer = $Impostazioni/MarginContainer2/PanelOpzioni
@onready var indietro_opzioni: TextureButton = $Impostazioni/MarginContainer2/PanelOpzioni/MarginContainer/VBoxContainer/Indietro
@onready var slider_musica: HSlider = $Impostazioni/MarginContainer2/PanelOpzioni/MarginContainer/VBoxContainer/HSliderMusica
@onready var slider_effetti: HSlider = $Impostazioni/MarginContainer2/PanelOpzioni/MarginContainer/VBoxContainer/HSliderEffetti

var bus_musica_id: int
var bus_effetti_id: int
var tutorial_attivo: bool = true
var scala_originale_ciotola: Vector2
var posizione_originale_ciotola: Vector2
var scala_originale_pentolino: Vector2
var scala_originale_fornello: Vector2
var fase_attuale: String = "METTI_MELE"
var ingredienti_mancanti: Array[String] = ["Acqua", "Limone", "Arancia", "Spezie"]
var pezzi_frutta_totali: int = 10
var pezzi_frutta_inseriti: int = 0

func _ready() -> void:
	bus_musica_id = AudioServer.get_bus_index("Musica")
	bus_effetti_id = AudioServer.get_bus_index("Effetti")
	slider_musica.value = db_to_linear(AudioServer.get_bus_volume_db(bus_musica_id))
	slider_effetti.value = db_to_linear(AudioServer.get_bus_volume_db(bus_effetti_id))
	GestoreAudio.riproduci_musica(GestoreAudio.minigiochi)
	aggiorna_testi_tutorial()
	bottone_opzioni.visible = true
	label_tempo.text = "In attesa..."
	label_istruzioni.text = "Leggi il tutorial per iniziare"
	fiamme.visible = false
	scala_originale_fornello = fornello.scale
	if StatoGioco.ha_zucchero:
		ingredienti_mancanti.append("Zucchero")
	else:
		zucchero.visible = false
		zucchero.get_node("CollisionShape2D").disabled = true
	scala_originale_pentolino = pentolino.scale
	connetti_area2d_in_nodo(fase_frullatore)
	connetti_area2d_in_nodo(fase_ingredienti)
	if fornello != null:
		fornello.input_event.connect(_on_oggetto_cliccato.bind(fornello.name, fornello))
	freccia.visible = false
	scala_originale_ciotola = ciotola.scale
	posizione_originale_ciotola = ciotola.global_position
	ciotola.visible = false
	ciotola.get_node("CollisionShape2D").disabled = true

func aggiorna_testi_tutorial() -> void:
	if not testo_tutorial or not bottone_inizia:
		return
	if StatoGioco.input_corrente == StatoGioco.TipoInput.PC:
		testo_tutorial.text = "Clicca gli elementi grafici con il tasto destro del mouse e segui le istruzioni a schermo.\n\nNB. Completa tutti e 3 i minigiochi entro i rispettivi 15 secondi per ottenere un moltiplicatore bonus alle vendite."
	else:
		var tasto = "(A)"
		if StatoGioco.input_corrente == StatoGioco.TipoInput.PLAYSTATION:
			tasto = "(✖)"
		elif StatoGioco.input_corrente == StatoGioco.TipoInput.NINTENDO:
			tasto = "(B)"
		testo_tutorial.text = "Usa la Levetta Sinistra per muovere il cursore e premi " + tasto + " per interagire con gli elementi grafici e seguire le istruzioni a schermo.\n\nNB. Completa tutti e 3 i minigiochi entro i rispettivi 15 secondi per ottenere un moltiplicatore bonus alle vendite."

func _on_inizia_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	tutorial_attivo = false
	tutorial_layer.visible = false
	bottone_opzioni.visible = false
	pannello_opzioni.visible = false
	indietro_opzioni.visible = false
	if video_tutorial:
		video_tutorial.stop()
	if not StatoGioco.bonus_taglio_valido:
		label_tempo.text = "Tempo Bonus: SCADUTO"
		label_tempo.modulate = Color.RED
		StatoGioco.bonus_cottura_valido = false
	else:
		timer_bonus.start(15.0)
		timer_bonus.timeout.connect(_on_timer_bonus_scaduto)
		StatoGioco.bonus_cottura_valido = true
	label_istruzioni.text = "Inserisci la frutta: 0 / %d" % pezzi_frutta_totali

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
	if StatoGioco.bonus_cottura_valido and not timer_bonus.is_stopped():
		label_tempo.text = "Tempo Bonus: %d s" % int(timer_bonus.time_left)
	if StatoGioco.input_corrente != StatoGioco.TipoInput.PC:
		if Input.is_action_just_pressed("ui_accept"):
			var cursore = get_node_or_null("CursoreVirtuale")
			if cursore:
				if freccia.visible:
					var pos_schermo = cursore.get_global_transform_with_canvas().origin
					var rect_freccia = freccia.get_global_rect()
					if rect_freccia.has_point(pos_schermo):
						_on_freccia_avanti_pressed()
						return
				var aree_toccate = cursore.get_overlapping_areas()
				for area in aree_toccate:
					if area.name == "Fornello" or ingredienti_mancanti.has(area.name) or area.name.begins_with("MeleTagliate") or area.name == "Frullatore" or area.name == "CiotolaSucco":
						gestisci_azione(area.name, area)
						break

func _on_timer_bonus_scaduto() -> void:
	StatoGioco.bonus_cottura_valido = false
	label_tempo.text = "Tempo Bonus: SCADUTO"
	label_tempo.modulate = Color.RED

func connetti_area2d_in_nodo(padre: Node2D) -> void:
	for figlio in padre.get_children():
		if figlio is Area2D:
			figlio.input_event.connect(_on_oggetto_cliccato.bind(figlio.name, figlio))

func _on_oggetto_cliccato(_viewport: Node, event: InputEvent, _shape_idx: int, nome: String, nodo: Area2D) -> void:
	if tutorial_attivo:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		gestisci_azione(nome, nodo)

func gestisci_azione(nome: String, nodo: Area2D) -> void:
	match fase_attuale:
		"METTI_MELE":
			if nome.begins_with("MeleTagliate"):
				var coperchio = $FaseFrullatore/Frullatore/coperchio
				anima_volo(nodo, coperchio.global_position)
				pezzi_frutta_inseriti += 1
				label_istruzioni.text = "Inserisci la frutta: %d / %d" % [pezzi_frutta_inseriti, pezzi_frutta_totali]
				
				if pezzi_frutta_inseriti == 3:
					sprite_frullatore.texture = tex_frullatore_lvl1
				elif pezzi_frutta_inseriti == 5:
					sprite_frullatore.texture = tex_frullatore_lvl2
				elif pezzi_frutta_inseriti == 7:
					sprite_frullatore.texture = tex_frullatore_lvl3
				elif pezzi_frutta_inseriti == 10:
					sprite_frullatore.texture = tex_frullatore_lvl4
				
				if pezzi_frutta_inseriti >= pezzi_frutta_totali:
					fase_attuale = "FRULLA"
					label_istruzioni.text = "Premi il pulsante per frullare"
		"FRULLA":
			if nome == "Frullatore":
				var frullatore = $FaseFrullatore/Frullatore
				for i in range(6):
					frullatore.position.x += 8
					await get_tree().create_timer(0.04).timeout
					frullatore.position.x -= 16
					await get_tree().create_timer(0.04).timeout
					frullatore.position.x += 8
				ciotola.visible = true
				frullatore.visible = false
				ciotola.scale = Vector2.ZERO
				var tween_ciotola = create_tween()
				tween_ciotola.tween_property(ciotola, "scale", scala_originale_ciotola, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
				fase_attuale = "VERSA_SUCCO"
				label_istruzioni.text = "Succo pronto! Vai ai fornelli"
				await get_tree().create_timer(0.4).timeout
				freccia.visible = true
		"VERSA_SUCCO":
			if nome == "CiotolaSucco":
				anima_volo(nodo, pentolino.global_position)
				await get_tree().create_timer(0.4).timeout
				fase_frullatore.visible = false
				fase_ingredienti.visible = true
				fase_attuale = "AGGIUNGI_INGREDIENTI"
				label_istruzioni.text = "Aggiungi tutti gli ingredienti nel pentolino"
		"AGGIUNGI_INGREDIENTI":
			if ingredienti_mancanti.has(nome):
				anima_volo(nodo, pentolino.global_position)
				ingredienti_mancanti.erase(nome)
				if ingredienti_mancanti.is_empty():
					fase_attuale = "CUOCI"
					label_istruzioni.text = "Accendi la manopola del fuoco"
		"CUOCI":
			if nome == "Fornello":
				if not timer_bonus.is_stopped():
					timer_bonus.stop()
				fiamme.visible = true
				label_istruzioni.text = "Cottura in corso..."
				await get_tree().create_timer(2.0).timeout
				label_istruzioni.text = "Sidro completato!"
				fiamme.visible = false
				await get_tree().create_timer(0.7).timeout
				var scena_imbottigliamento = load("res://Scenes/minigiocoImbottigliamento.tscn")
				StatoGioco.avvia_minigioco(scena_imbottigliamento)

func anima_volo(nodo: Area2D, destinazione: Vector2) -> void:
	nodo.get_node("CollisionShape2D").disabled = true
	var durata_totale = 0.4
	var meta_durata = durata_totale / 2.0
	var punto_piu_alto = min(nodo.global_position.y, destinazione.y) - 150.0
	var tween_base = create_tween()
	tween_base.set_parallel(true)
	tween_base.tween_property(nodo, "global_position:x", destinazione.x, durata_totale)
	tween_base.tween_property(nodo, "scale", Vector2.ZERO, durata_totale)
	var tween_arco = create_tween()
	tween_arco.tween_property(nodo, "global_position:y", punto_piu_alto, meta_durata).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween_arco.tween_property(nodo, "global_position:y", destinazione.y, meta_durata).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _on_freccia_avanti_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	freccia.visible = false
	fase_attuale = "IN_VIAGGIO"
	var larghezza_schermo = get_viewport_rect().size.x
	var altezza_schermo = get_viewport_rect().size.y
	var tween_sollevamento = create_tween()
	tween_sollevamento.set_parallel(true)
	var centro_schermo_x = telecamera.global_position.x + (larghezza_schermo / 2.0)
	var centro_schermo_y = telecamera.global_position.y + (altezza_schermo / 1.2)
	tween_sollevamento.tween_property(ciotola, "global_position", Vector2(centro_schermo_x, centro_schermo_y), 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween_sollevamento.tween_property(ciotola, "scale", scala_originale_ciotola * 2.0, 0.5)
	tween_sollevamento.chain().tween_callback(esegui_slide_cucina)

func esegui_slide_cucina() -> void:
	var destinazione_telecamera_x = 1200.0
	var larghezza_schermo = get_viewport_rect().size.x
	var tween_camminata = create_tween()
	tween_camminata.set_parallel(true)
	tween_camminata.tween_property(telecamera, "global_position:x", destinazione_telecamera_x, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var nuovo_centro_schermo_x = destinazione_telecamera_x + (larghezza_schermo / 2.0)
	tween_camminata.tween_property(ciotola, "global_position:x", nuovo_centro_schermo_x, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_camminata.chain().tween_callback(func():
		ciotola.get_node("CollisionShape2D").disabled = false
		fase_attuale = "VERSA_SUCCO"
		label_istruzioni.text = "Versa il succo nel pentolino"
	)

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
