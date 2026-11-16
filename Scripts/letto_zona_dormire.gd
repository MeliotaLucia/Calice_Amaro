extends StaticBody2D

@onready var sprite_coperta: Sprite2D = $"../zonaCopera/coperta"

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
	popup_blocco.get_ok_button().add_theme_font_size_override("font_size", 20)
	popup_blocco.confirmed.connect(_sblocca_giocatore)
	popup_blocco.canceled.connect(_sblocca_giocatore)
	add_child(popup_blocco)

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
	GestoreAudio.riproduci_musica(GestoreAudio.dorme)
	$SonnoAnimation.start()
	await $SonnoAnimation.meta_sonno_raggiunta
	if era_domenica:
		if StatoGioco.settimana_corrente == StatoGioco.Settimana.QUARTA:
			get_tree().paused = false
			StatoGioco.avvia_finale()
			return
		get_tree().paused = false
		get_tree().change_scene_to_file("res://Scenes/riepilogoSettimana.tscn")
		return
	
	StatoGioco.personaggi_ascoltati_oggi.clear()
	StatoGioco.vendita_completata_oggi = false
	StatoGioco.avanza_giorno()
	StatoGioco.salva_partita(StatoGioco.slot_corrente)
	
	$SonnoAnimation.svegliati()
	StatoGioco.interfaccia_bloccata = false
	await $SonnoAnimation.risveglio_completato
	GestoreAudio.riproduci_musica(GestoreAudio.gameplay)
	get_tree().paused = false

func _on_zona_copera_body_entered(body: Node2D) -> void:
	if body.name == "Osamma" or body.is_in_group("player"): 
		sprite_coperta.z_index = 10

func _on_zona_copera_body_exited(body: Node2D) -> void:
	if body.name == "Osamma" or body.is_in_group("player"):
		sprite_coperta.z_index = 0
