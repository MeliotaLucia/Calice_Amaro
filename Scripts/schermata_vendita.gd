extends Node2D

@export var scena_cliente: PackedScene = load("res://Scenes/cliente.tscn")

@onready var label_monete: Label = $UI/MarginContainer/HBoxContainer/LabelMonete
@onready var label_clienti: Label = $UI/MarginContainer/HBoxContainer/LabelClienti

@onready var punto_spawn: Marker2D = $PuntoSpawn
@onready var punto_vendita: Marker2D = $PuntoVendita
@onready var punto_uscita: Marker2D = $PuntoUscita

@onready var pannello_transizione: ColorRect = $UI/PannelloTransizione
@onready var label_titolo: Label = $UI/PannelloTransizione/LabelTitolo
var clienti_rimasti: int
var prezzo_finale_sidro: float

func _ready() -> void:
	clienti_rimasti = StatoGioco.clienti_giornalieri
	var moltiplicatore = StatoGioco.ottieni_moltiplicatore_giornaliero()
	prezzo_finale_sidro = StatoGioco.prezzo_sidro * moltiplicatore
	aggiorna_ui()
	avvia_animazione_intro()

func avvia_animazione_intro() -> void:
	# Creiamo un tween che fa avvenire le animazioni in parallelo
	var tween = create_tween().set_parallel(true)
	
	# 1. Ingrandisce la scritta e la fa svanire contemporaneamente (dura 1.5 secondi)
	tween.tween_property(label_titolo, "scale", Vector2(2.5, 2.5), 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label_titolo, "modulate:a", 0.0, 1.5)
	
	# 2. Fa svanire il pannello scuro
	tween.tween_property(pannello_transizione, "modulate:a", 0.0, 1.5)
	
	# 3. Quando ha finito, nasconde il pannello (per non bloccare i click) e fa partire il gioco
	tween.chain().tween_callback(pannello_transizione.hide)
	tween.tween_callback(attendi_prossimo_cliente)

func aggiorna_ui() -> void:
	label_monete.text = "Cassa: %.2f €" % StatoGioco.monete
	label_clienti.text = "Clienti in fila: %d" % clienti_rimasti

func attendi_prossimo_cliente() -> void:
	if clienti_rimasti <= 0:
		concludi_giornata_lavorativa()
		return
		
	# Attesa casuale tra 3 e 5 secondi prima che arrivi il prossimo
	var tempo_attesa = randf_range(2.0, 4.0)
	await get_tree().create_timer(tempo_attesa).timeout
	
	anima_ingresso_cliente()

func anima_ingresso_cliente() -> void:
	var cliente_corrente = scena_cliente.instantiate()
	add_child(cliente_corrente)
	cliente_corrente.global_position = punto_spawn.global_position
	cliente_corrente.cammina(true)
	var tween = create_tween()
	tween.tween_property(cliente_corrente, "global_position", punto_vendita.global_position, 1.5).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(cliente_corrente.ferma)
	tween.tween_callback(incassa_vendita).set_delay(1.0)
	tween.chain().tween_callback(func():
		cliente_corrente.cammina(true)
	)
	
	tween.tween_property(cliente_corrente, "global_position", punto_uscita.global_position, 1.5).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		cliente_corrente.queue_free()
		clienti_rimasti -= 1
		aggiorna_ui()
		attendi_prossimo_cliente()
	)

func incassa_vendita() -> void:
	StatoGioco.monete += prezzo_finale_sidro
	aggiorna_ui()
	mostra_popup_monete()

func mostra_popup_monete() -> void:
	# Creiamo una Label da zero direttamente via codice
	var popup = Label.new()
	popup.text = "+%.2f €" % prezzo_finale_sidro
	
	# La abbelliamo un po' (Oro, font grande, contorno)
	popup.add_theme_color_override("font_color", Color.GOLD)
	popup.add_theme_font_size_override("font_size", 28)
	popup.add_theme_color_override("font_outline_color", Color.BLACK)
	popup.add_theme_constant_override("outline_size", 4)
	
	# La aggiungiamo alla scena
	add_child(popup)
	
	# La posizioniamo esattamente sopra la bancarella (modifica i valori per centrarla bene)
	popup.global_position = punto_vendita.global_position + Vector2(-30, -80)
	
	# Animazione del testo che vola su e svanisce
	var tween = create_tween().set_parallel(true)
	tween.tween_property(popup, "global_position:y", popup.global_position.y - 60, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(popup, "modulate:a", 0.0, 1.0).set_delay(0.3) # Inizia a svanire poco dopo
	
	# Quando finisce, eliminiamo la Label per non intasare la memoria
	tween.chain().tween_callback(popup.queue_free)

func concludi_giornata_lavorativa() -> void:
	StatoGioco.reset_bonus_vendita()
	if StatoGioco.giorno_corrente == StatoGioco.Giorno.DOMENICA:
		StatoGioco.reset_ingredienti_settimana()
	var scena_citta = load("res://Scenes/citta.tscn")
	StatoGioco.vendita_completata_oggi = true
	var posizione_ritorno = Vector2(983, 446)
	StatoGioco.risveglia_giocatore_e_torna_in_citta(scena_citta, posizione_ritorno)
