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

# Array che conterrà l'identikit dei 10 clienti della giornata (numeri da 1 a 6)
var fila_clienti: Array[int] = [] 

func _ready() -> void:
	clienti_rimasti = StatoGioco.clienti_giornalieri
	var moltiplicatore = StatoGioco.ottieni_moltiplicatore_giornaliero()
	prezzo_finale_sidro = StatoGioco.prezzo_sidro * moltiplicatore
	
	genera_fila_clienti()
	aggiorna_ui()
	avvia_animazione_intro()
	StatoGioco.vendita_effettuata.connect(mostra_popup_monete)

func genera_fila_clienti() -> void:
	fila_clienti.clear()
	
	# 1. Creiamo la "pool" (lista) dei clienti speciali disponibili oggi
	var pool_speciali: Array[int] = [1, 2] # L'1 e il 2 ci sono sempre
	if not StatoGioco.npc3_bannato_settimana:
		pool_speciali.append(3)
	if not StatoGioco.npc4_bannato_settimana:
		pool_speciali.append(4)
	if not StatoGioco.npc5_apparso_oggi:
		pool_speciali.append(5)
		
	# Mischiamo la pool per non avere un ordine prevedibile
	pool_speciali.shuffle()
	
	# Calcoliamo quanti speciali inserire oggi (massimo 4)
	var numero_speciali = min(4, pool_speciali.size())
	
	# 2. Riempiamo la fila di 10 clienti
	for i in range(StatoGioco.clienti_giornalieri):
		if i < numero_speciali:
			var id = pool_speciali[i]
			fila_clienti.append(id)
			if id == 5:
				StatoGioco.npc5_apparso_oggi = true # Assicura che appaia una sola volta
		else:
			fila_clienti.append(6) # Tutti gli altri sono clienti normali
			
	# 3. Mischiamo la fila finale così gli speciali si mimetizzano a caso tra i normali
	fila_clienti.shuffle()

func avvia_animazione_intro() -> void:
	var tween = create_tween().set_parallel(true)
	tween.tween_property(label_titolo, "scale", Vector2(2.5, 2.5), 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label_titolo, "modulate:a", 0.0, 1.5)
	tween.tween_property(pannello_transizione, "modulate:a", 0.0, 1.5)
	tween.chain().tween_callback(pannello_transizione.hide)
	tween.tween_callback(attendi_prossimo_cliente)

func aggiorna_ui() -> void:
	label_monete.text = "Cassa: %.2f €" % StatoGioco.monete
	label_clienti.text = "Clienti in fila: %d" % clienti_rimasti

func attendi_prossimo_cliente() -> void:
	if clienti_rimasti <= 0 or fila_clienti.is_empty():
		concludi_giornata_lavorativa()
		return
		
	# Attesa casuale tra 2 e 4 secondi per dare ritmo
	var tempo_attesa = randf_range(2.0, 4.0)
	await get_tree().create_timer(tempo_attesa).timeout
	
	# Peschiamo il prossimo ID dalla fila
	var prossimo_id = fila_clienti.pop_front()
	anima_ingresso_cliente(prossimo_id)

func anima_ingresso_cliente(id_cliente: int) -> void:
	var cliente_corrente = scena_cliente.instantiate()
	
	# Iniettiamo i dati nel cliente PRIMA di aggiungerlo alla scena, 
	# così lui sa chi deve essere appena nasce!
	cliente_corrente.id_cliente = id_cliente
	cliente_corrente.prezzo_attuale = prezzo_finale_sidro
	cliente_corrente.scena_vendita = self
	
	add_child(cliente_corrente)
	cliente_corrente.global_position = punto_spawn.global_position
	
	if cliente_corrente.has_method("cammina"):
		cliente_corrente.cammina(true)
		
	var tween = create_tween()
	tween.tween_property(cliente_corrente, "global_position", punto_vendita.global_position, 1.5).set_trans(Tween.TRANS_SINE)
	
	tween.tween_callback(func():
		if cliente_corrente.has_method("ferma"):
			cliente_corrente.ferma()
		
		# Invece di incassare e cacciarlo via, diciamo all'NPC di avviare il suo dialogo
		if cliente_corrente.has_method("avvia_interazione_vendita"):
			cliente_corrente.avvia_interazione_vendita()
	)

# Questa funzione verrà chiamata direttamente dall'NPC quando finirà il dialogo
func fa_andare_via_cliente(cliente_corrente: Node2D) -> void:
	if cliente_corrente.has_method("cammina"):
		cliente_corrente.cammina(true)
		
	var tween = create_tween()
	tween.tween_property(cliente_corrente, "global_position", punto_uscita.global_position, 1.5).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		cliente_corrente.queue_free()
		clienti_rimasti -= 1
		aggiorna_ui()
		attendi_prossimo_cliente()
	)

# Abbiamo modificato la funzione per accettare un valore variabile, 
# così mostra l'introito corretto (sconto, bonus, etc.)
func mostra_popup_monete(quantita: float) -> void:
	if quantita <= 0:
		return # Se si offende e non compra (0 euro), non facciamo comparire "+0 €"
		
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
	if StatoGioco.giorno_corrente == StatoGioco.Giorno.DOMENICA:
		StatoGioco.reset_ingredienti_settimana()
	var scena_citta = load("res://Scenes/citta.tscn")
	StatoGioco.vendita_completata_oggi = true
	var posizione_ritorno = Vector2(891, 400)
	StatoGioco.risveglia_giocatore_e_torna_in_citta(scena_citta, posizione_ritorno)
