extends Control

@onready var descrizione_post: RichTextLabel = $MarginContainer/HBoxContainer/VBoxContainer/DescrizionePost
@onready var btn_continua: TextureButton = $MarginContainer/HBoxContainer/VBoxContainer/Continua
@onready var testo_commento_1: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento1/Testo
@onready var testo_commento_2: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento2/Testo
@onready var testo_commento_3: Label = $MarginContainer/HBoxContainer/VBoxContainer/SezioneCommenti/Commento3/Testo

func _ready() -> void:
	imposta_descrizione()
	imposta_commenti()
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
	testo += "• Spese per ingredienti: %.2f €\n" % spese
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

func _on_continua_pressed() -> void:
	StatoGioco.vendita_completata_oggi = false
	StatoGioco.avanza_giorno() 
	StatoGioco.avanza_settimana() 
	StatoGioco.salva_partita(StatoGioco.slot_corrente)
	StatoGioco.interfaccia_bloccata = false
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/main_game.tscn")
