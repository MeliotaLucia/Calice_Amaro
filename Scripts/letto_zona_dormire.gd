extends StaticBody2D

var popup_blocco: AcceptDialog
var popup_scelta: ConfirmationDialog
var tema_personale = load("res://Assets/Themes/themeUniversal.tres")

func _ready() -> void:
	# Creo i popup direttamente da codice
	popup_blocco = AcceptDialog.new()
	popup_blocco.title = "Attenzione"
	popup_blocco.process_mode = Node.PROCESS_MODE_ALWAYS
	popup_blocco.theme = tema_personale
	popup_blocco.get_ok_button().text = " OK "
	popup_blocco.get_ok_button().add_theme_font_size_override("font_size", 16)
	popup_blocco.confirmed.connect(_sblocca_giocatore)
	popup_blocco.canceled.connect(_sblocca_giocatore)
	add_child(popup_blocco)
	
	popup_scelta = ConfirmationDialog.new()
	popup_scelta.title = "Vai a dormire?"
	popup_scelta.dialog_text = "Oggi non ho parlato con nessuno.\nDovrei già andare a dormire?"
	var bottone_ok = popup_scelta.get_ok_button()
	bottone_ok.text = " Sì, vai\n a dormire "
	bottone_ok.add_theme_font_size_override("font_size", 16)
	bottone_ok.custom_minimum_size = Vector2(120, 45)
	if not bottone_ok.mouse_entered.is_connected(bottone_ok.grab_focus):
		bottone_ok.mouse_entered.connect(bottone_ok.grab_focus)
	var bottone_annulla = popup_scelta.get_cancel_button()
	bottone_annulla.text = " No, faccio\n un altro giro "
	bottone_annulla.add_theme_font_size_override("font_size", 16)
	bottone_annulla.custom_minimum_size = Vector2(120, 45)
	if bottone_annulla != null and not bottone_annulla.mouse_entered.is_connected(bottone_annulla.grab_focus):
		bottone_annulla.mouse_entered.connect(bottone_annulla.grab_focus)
	popup_scelta.process_mode = Node.PROCESS_MODE_ALWAYS
	popup_scelta.theme = tema_personale
	popup_scelta.confirmed.connect(_on_conferma_sonno)
	popup_scelta.canceled.connect(_sblocca_giocatore)
	add_child(popup_scelta)

func interagisci() -> void:
	var momento = StatoGioco.ottieni_momento_attuale()
	if momento.begins_with("LUNEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Fruttaia"):
			mostra_blocco("Non posso andare a dormire!\nDevo comprare la frutta per il sidro.\nMi pare che sia Viola a venderla.")
			return
	elif momento.begins_with("MARTEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Zuccheraio"):
			mostra_blocco("Non posso andare a dormire!\nDevo comprare lo zucchero per il sidro.\nMi pare che sia Mario a venderlo.")
			return
	elif momento.begins_with("MERCOLEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Speziaia"):
			mostra_blocco("Non posso andare a dormire!\nDevo comprare la spezie per il sidro.\nMi pare che sia Gaia a venderle.")
			return
	elif momento.begins_with("GIOVEDI"):
		var mancanti: Array = []
		if not StatoGioco.personaggi_ascoltati_oggi.has("Fruttaia"):
			mancanti.append("Viola")
		if not StatoGioco.personaggi_ascoltati_oggi.has("Speziaia"):
			mancanti.append("Gaia")
		if not StatoGioco.personaggi_ascoltati_oggi.has("Zuccheraio"):
			mancanti.append("Mario")
		match mancanti.size():
			3:
				mostra_blocco("Dovrei andare a vedere che fanno i tre fornitori...")
				return
			2:
				mostra_blocco("Dovrei parlare anche con " + mancanti[0] + " e " + mancanti[1] + "...")
				return
			1:
				mostra_blocco("Dovrei parlare anche con " + mancanti[0] + "...")
				return
	elif momento.begins_with("VENERDI") or momento.begins_with("SABATO") or momento.begins_with("DOMENICA"):
		if not StatoGioco.vendita_completata_oggi:
			mostra_blocco("Non posso saltare il giorno di vendita!\nDevo andare alla bancarella per produrre e vendere il mio sidro.")
			return
	esegui_sonno()

func mostra_blocco(testo: String) -> void:
	get_tree().paused = true
	popup_blocco.dialog_text = testo
	popup_blocco.popup_centered()

func _sblocca_giocatore() -> void:
	get_tree().paused = false

func _on_conferma_sonno() -> void:
	esegui_sonno()

func esegui_sonno() -> void:
	get_tree().paused = true
	
	var era_domenica = StatoGioco.ottieni_momento_attuale().begins_with("DOMENICA")
	StatoGioco.interfaccia_bloccata = true
	$SonnoAnimation.start()
	await $SonnoAnimation.meta_sonno_raggiunta
	if era_domenica:
		if StatoGioco.settimana_corrente == StatoGioco.Settimana.QUARTA:
			StatoGioco.avvia_finale_buono()
			return
		get_tree().paused = false
		get_tree().change_scene_to_file("res://Scenes/RiepilogoSettimana.tscn")
		return
	
	StatoGioco.personaggi_ascoltati_oggi.clear()
	StatoGioco.vendita_completata_oggi = false
	StatoGioco.avanza_giorno()
	StatoGioco.salva_partita(StatoGioco.slot_corrente)
	
	$SonnoAnimation.svegliati()
	StatoGioco.interfaccia_bloccata = false
	await $SonnoAnimation.risveglio_completato
	
	get_tree().paused = false
