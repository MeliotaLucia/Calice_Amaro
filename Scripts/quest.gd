extends CanvasLayer

@onready var label: Label = $PanelContainer/Label

func _process(_delta: float) -> void:
	if non_deve_mostrare_quest():
		$PanelContainer.hide()
		return
	else:
		$PanelContainer.show()
	label.text = "Quest: " + elabora_testo_quest()

func non_deve_mostrare_quest() -> bool:
	if get_tree().paused:
		return true
	if StatoGioco.get("in_crisi_emotiva") == true:
		return true
	if StatoGioco.get("interfaccia_bloccata") == true:
		return true
	if StatoGioco.player == null or not StatoGioco.player.visible:
		return true
	return false

func elabora_testo_quest() -> String:
	if StatoGioco.vendita_completata_oggi:
		return "Torna a casa e riposati per la notte."
	var giorni_preparazione = [StatoGioco.Giorno.LUNEDI, StatoGioco.Giorno.MARTEDI, StatoGioco.Giorno.MERCOLEDI, StatoGioco.Giorno.GIOVEDI]
	if StatoGioco.giorno_corrente in giorni_preparazione:
		var fornitori_mancanti: Array[String] = []
		match StatoGioco.giorno_corrente:
			StatoGioco.Giorno.LUNEDI:
				if not StatoGioco.personaggi_ascoltati_oggi.has("Fruttaia"): 
					fornitori_mancanti.append("la fruttivendola Viola")
			StatoGioco.Giorno.MARTEDI:
				if not StatoGioco.personaggi_ascoltati_oggi.has("Zuccheraio"): 
					fornitori_mancanti.append("lo zuccheriere Mario")
			StatoGioco.Giorno.MERCOLEDI:
				if not StatoGioco.personaggi_ascoltati_oggi.has("Speziaia"): 
					fornitori_mancanti.append("la speziale Gaia")
			StatoGioco.Giorno.GIOVEDI:
				if not StatoGioco.personaggi_ascoltati_oggi.has("Fruttaia"): 
					fornitori_mancanti.append("Viola")
				if not StatoGioco.personaggi_ascoltati_oggi.has("Speziaia"): 
					fornitori_mancanti.append("Gaia")
				if not StatoGioco.personaggi_ascoltati_oggi.has("Zuccheraio"): 
					fornitori_mancanti.append("Mario")
		if fornitori_mancanti.size() > 0:
			if fornitori_mancanti.size() == 3:
				return "Parla con tutti i fornitori."
			elif fornitori_mancanti.size() == 2:
				return "Parla con " + fornitori_mancanti[0] + " e " + fornitori_mancanti[1] + "."
			else:
				return "Parla con " + fornitori_mancanti[0] + "."
		else:
			return "Torna a casa e riposati per la notte."
	else:
		return "Vai alla tua bancarella e avvia le vendite."
