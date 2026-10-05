extends StaticBody2D

var popup_blocco: AcceptDialog
var popup_scelta: ConfirmationDialog

func _ready() -> void:
	# 1. Creiamo il popup di avviso (per Lunedì - Mercoledì)
	popup_blocco = AcceptDialog.new()
	popup_blocco.title = "Attenzione"
	popup_blocco.process_mode = Node.PROCESS_MODE_ALWAYS # Ignora la pausa del gioco
	popup_blocco.confirmed.connect(_sblocca_giocatore)
	popup_blocco.canceled.connect(_sblocca_giocatore)
	add_child(popup_blocco)
	
	# 2. Creiamo il popup di scelta (per Giovedì)
	popup_scelta = ConfirmationDialog.new()
	popup_scelta.title = "Vai a dormire?"
	popup_scelta.dialog_text = "Oggi non hai parlato con nessuno. Sei sicuro di voler passare alla prossima giornata?"
	popup_scelta.get_ok_button().text = "Sì, vai a dormire"
	popup_scelta.get_cancel_button().text = "No, faccio un altro giro"
	popup_scelta.process_mode = Node.PROCESS_MODE_ALWAYS # Ignora la pausa del gioco
	popup_scelta.confirmed.connect(_on_conferma_sonno)
	popup_scelta.canceled.connect(_sblocca_giocatore)
	add_child(popup_scelta)

func interagisci() -> void:
	var momento = StatoGioco.ottieni_momento_attuale()
	if momento.begins_with("LUNEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Fruttaia"):
			mostra_blocco("Non puoi ancora dormire. Devi prima parlare con Viola, la Fruttaia.")
			return
	elif momento.begins_with("MARTEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Zuccheraio"):
			mostra_blocco("Non puoi ancora dormire. Devi prima parlare con Mario lo Zuccheraio.")
			return
	elif momento.begins_with("MERCOLEDI"):
		if not StatoGioco.personaggi_ascoltati_oggi.has("Speziaia"):
			mostra_blocco("Non puoi ancora dormire. Devi prima parlare con Gaia la Speziaia.")
			return
	elif momento.begins_with("GIOVEDI"):
		if StatoGioco.personaggi_ascoltati_oggi.size() == 0:
			get_tree().paused = true
			popup_scelta.popup_centered()
			return
	elif momento.begins_with("VENERDI") or momento.begins_with("SABATO") or momento.begins_with("DOMENICA"):
		if not StatoGioco.vendita_completata_oggi:
			mostra_blocco("La giornata non è finita! Devi prima andare alla bancarella a vendere il sidro.")
			return
	esegui_sonno()

func mostra_blocco(testo: String) -> void:
	get_tree().paused = true # Blocca Osammà
	popup_blocco.dialog_text = testo
	popup_blocco.popup_centered()

func _sblocca_giocatore() -> void:
	# Rimette in movimento Osammà quando chiudi il popup (con X, ESC o OK)
	get_tree().paused = false

func _on_conferma_sonno() -> void:
	esegui_sonno()

func esegui_sonno() -> void:
	get_tree().paused = true # Blocchiamo tutto
	
	# Facciamo partire l'animazione e ASPETTIAMO che finisca la prima parte
	$SonnoAnimation.start()
	await $SonnoAnimation.meta_sonno_raggiunta
	
	# --- ORA LO SCHERMO È NERO. POSSIAMO FARE LE MAGIE ---
	StatoGioco.personaggi_ascoltati_oggi.clear()
	StatoGioco.vendita_completata_oggi = false
	
	StatoGioco.avanza_giorno()
	if StatoGioco.is_LUNEDI():
		StatoGioco.avanza_settimana()
	
	# Se vuoi riposizionare il personaggio nel letto o cambiare musica, fallo qui!
	
	# --- FINE MAGIE. RISVEGLIAMO OSAMMÀ ---
	$SonnoAnimation.svegliati() # Fa sfumare il nero per mostrare il nuovo giorno
	await $SonnoAnimation.risveglio_completato
	
	# Tolgo la pausa: benvenuto nel nuovo giorno!
	get_tree().paused = false
