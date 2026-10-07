extends Control

@onready var descrizione_post: Label = $MarginContainer/HBoxContainer/VBoxContainer/DescrizionePost
@onready var btn_continua: TextureButton = $MarginContainer/HBoxContainer/VBoxContainer/Continua

@onready var testo_commento_1: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento1/Testo
@onready var testo_commento_2: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento2/Testo
@onready var testo_commento_3: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento3/Testo

func _ready() -> void:
	imposta_descrizione()
	imposta_commenti()

func imposta_descrizione() -> void:
	# 1. Troviamo il nome della settimana
	var nome_settimana = ""
	match StatoGioco.settimana_corrente:
		StatoGioco.Settimana.PRIMA: nome_settimana = "Prima"
		StatoGioco.Settimana.SECONDA: nome_settimana = "Seconda"
		StatoGioco.Settimana.TERZA: nome_settimana = "Terza"
		StatoGioco.Settimana.QUARTA: nome_settimana = "Quarta"
		
	# 2. Calcoliamo l'utile
	var incassi = StatoGioco.incassi_settimana
	var spese = StatoGioco.spese_settimana
	var utile = incassi - spese
	
	# 3. Formattiamo il testo in stile post
	var testo = "%s settimana di vendita andata!\n" % nome_settimana
	testo += "Questa settimana ho incassato %.2f€, con un utile netto di %.2f€ rispetto alle spese per gli ingredienti.\n" % [incassi, utile]
	testo += "Grazie a chi è passato a trovarmi!"
	
	descrizione_post.text = testo

func imposta_commenti() -> void:
	var resilienza = StatoGioco.resilienza
	var commenti_possibili = []
	
	# Selezioniamo il "pool" di commenti in base allo stato psicologico e all'andamento
	if resilienza < 20:
		commenti_possibili = [
			"Non capisco perché la gente compri questa roba.",
			"Tornatene a fare queste cose al paese tuo, qui non le vogliamo.",
			"Bancarella sporca, venditore scortese. Evitate.",
			"Ho chiesto uno sconto e mi ha risposto malissimo. Mai più."
		]
	elif resilienza < 50:
		commenti_possibili = [
			"Il sidro è ok, ma il venditore sembrava sempre sulla difensiva...",
			"Buono dai. Un po' caro forse? Boh.",
			"Simpatico, ma l'igiene non mi convince del tutto.",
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
			"Lascia perdere chi critica, fai un lavoro fantastico! Sei un valore aggiunto per la città.",
			"Ho comprato tre bicchieri, una bontà unica. Avanti così!",
			"Un esempio di professionalità e gentilezza. Cinque stelle meritatissime!"
		]
		
	# Mischiamo i commenti scelti per non avere sempre gli stessi 3 nelle stesse posizioni
	commenti_possibili.shuffle()
	
	# Assegniamo i primi 3 commenti rimescolati alle Label
	testo_commento_1.text = commenti_possibili[0]
	testo_commento_2.text = commenti_possibili[1]
	testo_commento_3.text = commenti_possibili[2]

func _on_continua_pressed() -> void:
	StatoGioco.vendita_completata_oggi = false
	StatoGioco.avanza_giorno() 
	StatoGioco.avanza_settimana() 
	StatoGioco.salva_partita(StatoGioco.slot_corrente)
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/main_game.tscn")
