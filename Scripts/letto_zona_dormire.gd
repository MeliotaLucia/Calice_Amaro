extends StaticBody2D

var popup_blocco: AcceptDialog
var popup_scelta: ConfirmationDialog

func _ready() -> void:
	# Creo i popup direttamente da codice per ora
	popup_blocco = AcceptDialog.new()
	popup_blocco.title = "Attenzione"
	popup_blocco.process_mode = Node.PROCESS_MODE_ALWAYS
	popup_blocco.confirmed.connect(_sblocca_giocatore)
	popup_blocco.canceled.connect(_sblocca_giocatore)
	add_child(popup_blocco)
	
	popup_scelta = ConfirmationDialog.new()
	popup_scelta.title = "Vai a dormire?"
	popup_scelta.dialog_text = "Oggi non ho parlato con nessuno. Dovrei già andare a dormire?"
	popup_scelta.get_ok_button().text = "Sì, vai a dormire"
	popup_scelta.get_cancel_button().text = "No, faccio un altro giro"
	popup_scelta.process_mode = Node.PROCESS_MODE_ALWAYS
	popup_scelta.confirmed.connect(_on_conferma_sonno)
	popup_scelta.canceled.connect(_sblocca_giocatore)
	add_child(popup_scelta)

func interagisci() -> void:
	var momento = StatoGioco.ottieni_momento_attuale()
	if momento.begins_with("LUNEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Fruttaia"):
			mostra_blocco("Non posso andare a dormire! Devo comprare la frutta per il sidro. Mi pare che sia Viola a venderla.")
			return
	elif momento.begins_with("MARTEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Zuccheraio"):
			mostra_blocco("Non posso andare a dormire! Devo comprare lo zucchero per il sidro. Mi pare che sia Mario a venderlo.")
			return
	elif momento.begins_with("MERCOLEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Speziaia"):
			mostra_blocco("Non posso andare a dormire! Devo comprare la spezie per il sidro. Mi pare che sia Gaia a venderle.")
			return
	elif momento.begins_with("GIOVEDI"):
		if StatoGioco.personaggi_ascoltati_oggi.size() == 0:
			get_tree().paused = true
			popup_scelta.popup_centered()
			return
	elif momento.begins_with("VENERDI") or momento.begins_with("SABATO") or momento.begins_with("DOMENICA"):
		if not StatoGioco.vendita_completata_oggi:
			mostra_blocco("Non posso saltare il giorno di vendita! Devo andare alla bancarella per produrre e vendere il mio sidro.")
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
