extends Node2D

@export var scena_cliente: PackedScene = load("res://Scenes/cliente.tscn")
@onready var label_monete: Label = $UI/MarginContainer/HBoxContainer/LabelMonete
@onready var label_clienti: Label = $UI/MarginContainer/HBoxContainer/LabelClienti
@onready var punto_spawn: Marker2D = $PuntoSpawn
@onready var punto_vendita: Marker2D = $PuntoVendita
@onready var punto_uscita: Marker2D = $PuntoUscita
@onready var pannello_transizione: ColorRect = $UI/PannelloTransizione
@onready var label_titolo: Label = $UI/PannelloTransizione/LabelTitolo
@onready var pannello_opzioni: PanelContainer = $Impostazioni/PanelOpzioni
@onready var indietro_opzioni: TextureButton = $Impostazioni/PanelOpzioni/MarginContainer/VBoxContainer/Indietro
@onready var bottone_opzioni: Button = $Impostazioni/MarginContainer/Opzioni
@onready var slider_musica: HSlider = $Impostazioni/PanelOpzioni/MarginContainer/VBoxContainer/HSliderMusica
@onready var slider_effetti: HSlider = $Impostazioni/PanelOpzioni/MarginContainer/VBoxContainer/HSliderEffetti
@onready var animated_osamma: AnimatedSprite2D = $AnimatedOsamma

var bus_musica_id: int
var bus_effetti_id: int
var clienti_rimasti: int
var prezzo_finale_sidro: float
var fila_clienti: Array[Dictionary] = [] 

func _ready() -> void:
	bus_musica_id = AudioServer.get_bus_index("Musica")
	bus_effetti_id = AudioServer.get_bus_index("Effetti")
	slider_musica.value = db_to_linear(AudioServer.get_bus_volume_db(bus_musica_id))
	slider_effetti.value = db_to_linear(AudioServer.get_bus_volume_db(bus_effetti_id))
	GestoreAudio.riproduci_musica(GestoreAudio.vendita)
	bottone_opzioni.visible = true
	clienti_rimasti = StatoGioco.clienti_giornalieri
	var moltiplicatore = StatoGioco.ottieni_moltiplicatore_giornaliero()
	prezzo_finale_sidro = StatoGioco.prezzo_sidro * moltiplicatore
	
	imposta_outfit_osamma()
	genera_fila_clienti()
	aggiorna_ui()
	avvia_animazione_intro()
	StatoGioco.vendita_effettuata.connect(mostra_popup_monete)

func imposta_outfit_osamma() -> void:
	var anim_name = "idle_" + StatoGioco.outfit_corrente
	if animated_osamma.sprite_frames.has_animation(anim_name):
		animated_osamma.play(anim_name)
	else:
		animated_osamma.play("idle_uno")

func genera_fila_clienti() -> void:
	fila_clienti.clear()
	
	var pool_speciali: Array[int] = [1, 2]
	if not StatoGioco.npc3_bannato_settimana:
		pool_speciali.append(3)
	if not StatoGioco.npc4_bannato_settimana:
		pool_speciali.append(4)
	if not StatoGioco.npc5_apparso_oggi:
		pool_speciali.append(5)
	
	pool_speciali.shuffle()
	
	var numero_speciali = min(4, pool_speciali.size())
	var array_ids: Array[int] = []
	
	for i in range(StatoGioco.clienti_giornalieri):
		if i < numero_speciali:
			array_ids.append(pool_speciali[i])
			if pool_speciali[i] == 5:
				StatoGioco.npc5_apparso_oggi = true
		else:
			array_ids.append(6)
			
	array_ids.shuffle()
	
	var varianti_generiche: Array[String] = ["a", "b", "c"]
	var sacchetto_varianti: Array[String] = []
	var ultima_variante = ""
	
	for id in array_ids:
		if id != 6:
			fila_clienti.append({"id": id, "variante": ""})
		else:
			if sacchetto_varianti.is_empty():
				sacchetto_varianti = varianti_generiche.duplicate()
				sacchetto_varianti.shuffle()
				if sacchetto_varianti[0] == ultima_variante:
					var temp = sacchetto_varianti[0]
					sacchetto_varianti[0] = sacchetto_varianti[1]
					sacchetto_varianti[1] = temp
					
			var nuova_variante = sacchetto_varianti.pop_front()
			ultima_variante = nuova_variante
			fila_clienti.append({"id": 6, "variante": nuova_variante})

func avvia_animazione_intro() -> void:
	pannello_transizione.show()
	pannello_transizione.modulate.a = 1.0
	label_titolo.modulate.a = 1.0
	label_titolo.scale = Vector2(1, 1)
	
	var tween = create_tween().set_parallel(true)
	tween.tween_property(label_titolo, "scale", Vector2(2.5, 2.5), 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label_titolo, "modulate:a", 0.0, 1.5)
	tween.tween_property(pannello_transizione, "modulate:a", 0.0, 1.5)
	tween.chain().tween_callback(pannello_transizione.hide)
	GestoreAudio.riproduci_musica(GestoreAudio.vendita)
	tween.tween_callback(attendi_prossimo_cliente)

func aggiorna_ui() -> void:
	label_monete.text = "Cassa: %.2f €" % StatoGioco.monete
	label_clienti.text = "Clienti in fila: %d" % clienti_rimasti

func attendi_prossimo_cliente() -> void:
	if clienti_rimasti <= 0 or fila_clienti.is_empty():
		concludi_giornata_lavorativa()
		return
	var tempo_attesa = randf_range(1.0, 2.5)
	await get_tree().create_timer(tempo_attesa).timeout
	var prossimo_cliente = fila_clienti.pop_front()
	anima_ingresso_cliente(prossimo_cliente)

func anima_ingresso_cliente(dati_cliente: Dictionary) -> void:
	var cliente_corrente = scena_cliente.instantiate()
	cliente_corrente.id_cliente = dati_cliente["id"]
	if "variante_generica" in cliente_corrente and dati_cliente["id"] == 6:
		cliente_corrente.variante_generica = dati_cliente["variante"]
	cliente_corrente.prezzo_attuale = prezzo_finale_sidro
	cliente_corrente.scena_vendita = self
	
	add_child(cliente_corrente)
	cliente_corrente.global_position = punto_spawn.global_position
	var va_a_destra = punto_vendita.global_position.x > punto_spawn.global_position.x
	if cliente_corrente.has_method("cammina"):
		cliente_corrente.cammina(va_a_destra)
		
	var tween = create_tween()
	tween.tween_property(cliente_corrente, "global_position", punto_vendita.global_position, 1.5).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		if cliente_corrente.has_method("ferma"):
			cliente_corrente.ferma()
		if cliente_corrente.has_method("avvia_interazione_vendita"):
			pannello_opzioni.visible = false
			indietro_opzioni.visible = false
			cliente_corrente.avvia_interazione_vendita()
	)

func fa_andare_via_cliente(cliente_corrente: Node2D) -> void:
	if StatoGioco.in_crisi_emotiva:
		StatoGioco.reset_bonus_vendita()
		StatoGioco.interfaccia_bloccata = false
		StatoGioco.vendita_completata_oggi = false
		StatoGioco.avvia_crisi_emotiva()
		return
	
	var va_a_destra = punto_uscita.global_position.x > punto_vendita.global_position.x
	if cliente_corrente.has_method("cammina"):
		cliente_corrente.cammina(va_a_destra)
		
	var tween = create_tween()
	tween.tween_property(cliente_corrente, "global_position", punto_uscita.global_position, 1.5).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		cliente_corrente.queue_free()
		clienti_rimasti -= 1
		aggiorna_ui()
		attendi_prossimo_cliente()
	)

func mostra_popup_monete(quantita: float) -> void:
	if quantita <= 0:
		return
	
	var popup = Label.new()
	popup.text = "+%.2f €" % quantita
	popup.add_theme_color_override("font_color", Color.GOLD)
	popup.add_theme_font_size_override("font_size", 28)
	popup.add_theme_color_override("font_outline_color", Color.BLACK)
	popup.add_theme_constant_override("outline_size", 4)
	add_child(popup)
	popup.global_position = punto_vendita.global_position + Vector2(-30, -80)

	var tween = create_tween().set_parallel(true)
	tween.tween_property(popup, "global_position:y", popup.global_position.y - 60, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(popup, "modulate:a", 0.0, 1.0).set_delay(0.3)
	tween.chain().tween_callback(popup.queue_free)

func concludi_giornata_lavorativa() -> void:
	StatoGioco.reset_bonus_vendita()
	bottone_opzioni.visible = false
	pannello_opzioni.visible = false
	indietro_opzioni.visible = false
	StatoGioco.interfaccia_bloccata = false
	GestoreAudio.riproduci_musica(GestoreAudio.gameplay)
	var scena_citta = load("res://Scenes/citta.tscn")
	StatoGioco.vendita_completata_oggi = true
	var posizione_ritorno = Vector2(18, -2096)
	StatoGioco.risveglia_giocatore_e_torna_in_citta(scena_citta, posizione_ritorno)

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
