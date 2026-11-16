extends CanvasLayer

@onready var testo_tutorial: RichTextLabel = $MargineFumetto/HBoxContainer/SfondoFumetto/TestoTutorial
var fase_corrente: Fase = Fase.INTRO
var timer_transizione: bool = false
enum Fase {
	INTRO,
	MOVIMENTO,
	CORSA,
	ESAMINA,
	USCITA,
	RIENTRO,
	PARLARE,
	ZOOMINOUT,
	ZOOMREG,
	TACCUINO,
	CHIUSOTACCUINO,
	MAPPA,
	CHIUSAMAPPA,
	RESILIENZA,
	SALVATAGGIO,
	BANCARELLA,
	INFO,
	MENU,
	FINE,
	FINETUT
}

func _ready() -> void:
	StatoGioco.interfaccia_bloccata = true
	aggiorna_testo_tutorial()

func get_tasto(azione: String) -> String:
	var pc = (StatoGioco.input_corrente == StatoGioco.TipoInput.PC)
	var xbox = (StatoGioco.input_corrente == StatoGioco.TipoInput.XBOX)
	var ps = (StatoGioco.input_corrente == StatoGioco.TipoInput.PLAYSTATION)
	var nintendo = (StatoGioco.input_corrente == StatoGioco.TipoInput.NINTENDO)
	var colore = "[b][color=#000000][font_size=16]"
	var chiudi = "[/font_size][/color][/b]"
	match azione:
		"muoversi":
			if pc: return colore + "W A S D" + chiudi
			else: return colore + "Levetta Sinistra" + chiudi
		"corsa":
			if pc: return colore + "Shift" + chiudi
			else: return colore + "Click Levetta Sinistra" + chiudi
		"interagisci":
			if pc: return colore + "Spazio" + chiudi
			elif xbox: return colore + "(A)" + chiudi
			elif ps: return colore + "(✖)" + chiudi
			elif nintendo: return colore + "(B)" + chiudi
		"parlare":
			if pc: return colore + "F" + chiudi
			elif xbox: return colore + "(X)" + chiudi
			elif ps: return colore + "(▢)" + chiudi
			elif nintendo: return colore + "(Y)" + chiudi
		"taccuino":
			if pc: return colore + "T" + chiudi
			elif xbox: return colore + "(Y)" + chiudi
			elif ps: return colore + "(△)" + chiudi
			elif nintendo: return colore + "(X)" + chiudi
		"mappa":
			if pc: return colore + "M" + chiudi
			elif xbox: return colore + "View" + chiudi
			elif ps: return colore + "Share" + chiudi
			elif nintendo: return colore + "(-)" + chiudi
		"menu":
			if pc: return colore + "ESC" + chiudi
			elif xbox: return colore + "Menu" + chiudi
			elif ps: return colore + "Options" + chiudi
			elif nintendo: return colore + "(+)" + chiudi
		"zoominout":
			if pc: return colore + "Rotellina Mouse" + chiudi
			else: return colore + "Croce Direzionale" + chiudi
		"zoomreg":
			if pc: return colore + "Z" + chiudi
			else: return colore + "Click Levetta Destra" + chiudi
	return ""

func aggiorna_testo_tutorial() -> void:
	match fase_corrente:
		Fase.INTRO:
			testo_tutorial.text = "Eccomi qui! Dovrei fare mente locale prima di proseguire: mi chiamo Osammà e mi sono appena trasferito in questo paese. Ho investito tutti i miei risparmi per acquistare una bancarella del sidro di mele e pagare le relative certificazioni... Ora mi rimangono solo 30 euro, giusti giusti per comprare gli ingredienti della prima settimana!\n(Premi " + get_tasto("interagisci") + " per iniziare)"
		Fase.MOVIMENTO:
			testo_tutorial.text = "Dovrei iniziare a familiarizzare con questa nuova casa. Posso muovermi usando " + get_tasto("muoversi") + "."
		Fase.CORSA:
			testo_tutorial.text = "Un po' di energia! Se clicco " + get_tasto("corsa") + ", posso correre e spostarmi più velocemente."
		Fase.ESAMINA:
			testo_tutorial.text = "Avvicinandomi ad alcuni oggetti, come il mio tavolo qui a destra o altri elementi in città, posso esaminarli premendo " + get_tasto("interagisci") + " per schiarirmi le idee e fare utili riflessioni."
		Fase.USCITA:
			testo_tutorial.text = "Ho bisogno un po' di aria. Devo andare sul tappeto per uscire (il passaggio è automatico).\n(Premi " + get_tasto("interagisci") + " quando sei fuori)"
		Fase.RIENTRO:
			testo_tutorial.text = "Ah, aspetta! Ho scordato una cosa dentro... Avvicinandomi alla porta dall'esterno e premendo " + get_tasto("interagisci") + " posso interagire con gli edifici per entrare."
		Fase.PARLARE:
			testo_tutorial.text = "Fatto! Ora esco di nuovo (sempre in automatico). Guarda, lì c'è qualcuno. Dovrei avvicinarmi e premere " + get_tasto("parlare") + " per fare due chiacchiere."
		Fase.ZOOMINOUT:
			testo_tutorial.text = "A volte serve una prospettiva diversa. Posso ingrandire o allontanare la telecamera usando " + get_tasto("zoominout") + "."
		Fase.ZOOMREG:
			testo_tutorial.text = "Non va bene così? Meglio tornare allo zoom predefinito premendo " + get_tasto("zoomreg") + "."
		Fase.TACCUINO:
			testo_tutorial.text = "Mi porto sempre un taccuino con me! Lo posso aprire premendo " + get_tasto("taccuino") + "."
		Fase.CHIUSOTACCUINO:
			testo_tutorial.text = "Nel mio taccuino sono segnati la giornata corrente, i soldi che mi rimangono e la presenza o meno degli ingredienti che mi servono, segnalati rispettivamente da una spunta o da una croce. Per chiudere il taccuino, premo lo stesso tasto " + get_tasto("taccuino") + "."
		Fase.MAPPA:
			testo_tutorial.text = "Per orientarmi nel paese, devo consultare la mappa premendo " + get_tasto("mappa") + "."
		Fase.CHIUSAMAPPA:
			testo_tutorial.text = "La mia posizione è raffigurata dall'icona con il mio volto! Così non mi perderò. Per chiuderla, devo premere " + get_tasto("mappa") + "."
		Fase.RESILIENZA:
			testo_tutorial.text = "La mia [outline_size=3][outline_color=black][font_size=20][color=white]Resilienza[/color][/font_size][/outline_color][/outline_size] è ciò che mi porta avanti in questo paese in cui è tutto nuovo. Lo stress emotivo si combatte prendendomi cura di me stesso e mostrando rispetto verso gli altri.\n(Premi " + get_tasto("interagisci") + " per continuare)"
		Fase.SALVATAGGIO:
			testo_tutorial.text = "I progressi si salvano in automatico alla fine della giornata, non appena vado a dormire nel mio letto.\n(Premi " + get_tasto("interagisci") + " per continuare)"
		Fase.BANCARELLA:
			testo_tutorial.text = "La mia bancarella si trova a nord della piazza centrale. In caso non la trovassi posso sempre usare la mappa per ricordarmi esattamente la sua posizione!\n(Premi " + get_tasto("interagisci") + " per continuare)"
		Fase.INFO:
			testo_tutorial.text = "Il mercato del paese avviene venerdì, sabato e domenica, quindi sarannno quelli i giorni in cui venderò il sidro. I giorni precedenti, invece, devo assicurarmi di comprare tutti gli ingredienti dai fornitori.\nChissà che tipi sono... Beh oggi è aperta l'ortofrutta quindi dovrei iniziare da lì!\n(Premi " + get_tasto("interagisci") + " per continuare)"
		Fase.MENU:
			testo_tutorial.text = "Infine, se ho bisogno di mettere in pausa o rivedere i comandi, posso aprire il menu principale con " + get_tasto("menu") + "."
		Fase.FINETUT:
			testo_tutorial.text = "Questo è tutto quello che devo sapere! Ricorda: se dimenticassi qualche tasto, posso sempre controllare il riepilogo nel menu.\n(Premi " + get_tasto("interagisci") + " per iniziare l'avventura)"

func _input(event: InputEvent) -> void:
	if timer_transizione:
		return
	if StatoGioco.negozio_aperto:
		return
	if fase_corrente == Fase.INTRO:
		if event.is_action_pressed("interagisci"):
			StatoGioco.interfaccia_bloccata = false
			avanza_fase(Fase.MOVIMENTO,true)
		return
	if StatoGioco.interfaccia_bloccata:
		return
	match fase_corrente:
		Fase.MOVIMENTO:
			if event.is_action_pressed("sinistra") or event.is_action_pressed("destra") or event.is_action_pressed("sopra") or event.is_action_pressed("sotto") or event.is_action_pressed("corsa"):
				avanza_fase(Fase.CORSA)
		Fase.CORSA:
			if event.is_action_pressed("corsa"): 
				avanza_fase(Fase.ESAMINA)
		Fase.ESAMINA:
			if event.is_action_pressed("interagisci"):
				get_tree().call_group("MuriTutorial", "sblocca_uscita")
				avanza_fase(Fase.USCITA)
		Fase.USCITA:
			if event.is_action_pressed("interagisci"):
				avanza_fase(Fase.RIENTRO,true)
		Fase.RIENTRO:
			if event.is_action_pressed("interagisci"):
				avanza_fase(Fase.PARLARE)
		Fase.PARLARE:
			if event.is_action_pressed("chat"): 
				avanza_fase(Fase.ZOOMINOUT)
		Fase.ZOOMINOUT:
			if event.is_action_pressed("zoom_in") or event.is_action_pressed("zoom_out"): 
				avanza_fase(Fase.ZOOMREG)
		Fase.ZOOMREG:
			if event.is_action_pressed("zoom_regular"): 
				avanza_fase(Fase.TACCUINO)
		Fase.TACCUINO:
			if event.is_action_pressed("apri_taccuino"):
				avanza_fase(Fase.CHIUSOTACCUINO)
		Fase.CHIUSOTACCUINO:
			if event.is_action_pressed("apri_taccuino"):
				avanza_fase(Fase.MAPPA)
		Fase.MAPPA:
			if event.is_action_pressed("apri_mappa"):
				avanza_fase(Fase.CHIUSAMAPPA)
		Fase.CHIUSAMAPPA:
			if event.is_action_pressed("apri_mappa"):
				avanza_fase(Fase.RESILIENZA)
		Fase.RESILIENZA:
			if event.is_action_pressed("interagisci"):
				avanza_fase(Fase.SALVATAGGIO,true)
		Fase.SALVATAGGIO:
			if event.is_action_pressed("interagisci"):
				avanza_fase(Fase.BANCARELLA,true)
		Fase.BANCARELLA:
			if event.is_action_pressed("interagisci"):
				avanza_fase(Fase.INFO,true)
		Fase.INFO:
			if event.is_action_pressed("interagisci"):
				avanza_fase(Fase.MENU,true)
		Fase.MENU:
			if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu_pausa"): 
				avanza_fase(Fase.FINETUT)
		Fase.FINETUT:
			if event.is_action_pressed("interagisci"):
				StatoGioco.deve_fare_tutorial = false
				queue_free()

func avanza_fase(nuova_fase: Fase, consuma_input: bool = false) -> void:
	if consuma_input:
		get_viewport().set_input_as_handled()
	fase_corrente = nuova_fase
	timer_transizione = true
	aggiorna_testo_tutorial()
	await get_tree().create_timer(0.5).timeout
	timer_transizione = false
