@warning_ignore("int_as_enum_without_cast")
extends Node

signal vendita_effettuata(guadagno_reale: float)

# Informazioni sul gioco - player, mappa e definizioni basilar
var player: CharacterBody2D = null
var mappa_attuale_container: Node2D = null
var nodo_main_game: Node2D = null
var scena_destinazione: String = ""
enum Giorno {
	LUNEDI,
	MARTEDI,
	MERCOLEDI,
	GIOVEDI,
	VENERDI,
	SABATO,
	DOMENICA
}
enum Settimana {
	PRIMA,
	SECONDA,
	TERZA,
	QUARTA
}
var timestamp_ultimo_salvataggio: int = 0
var slot_corrente: int = 1
var interfaccia_bloccata: bool = false
var deve_fare_tutorial: bool = false
var mostra_crediti_all_avvio: bool = false

#Informazioni sul gameplay
var giorno_corrente: Giorno = Giorno.LUNEDI
var settimana_corrente: Settimana = Settimana.PRIMA
var prezzo_sidro: float = 3.0
var clienti_giornalieri: int = 10
var messaggio_porta_chiusa: String = ""
var in_crisi_emotiva: bool = false
var personaggi_ascoltati_oggi: Array = []
var aiuola_innaffiata_oggi: bool = false
var ricerche_cespuglio_oggi: int = 0
var cespugli_frugati_oggi: Array = []
var cespuglio_corrente: String = ""
var desiderio_espresso_settimana: bool = false
var indovinello_ricci_iniziato: bool = false
var indovinello_ricci_risolto: bool = false
var indovinello_teschi_iniziato: bool = false
var indovinello_teschi_risolto: bool = false
# Tracciamento scelte del primo incontro e ultimo incontro
var scelta_fruttaia: String = ""
var scelta_zuccheraio: String = ""
var scelta_speziaia: String = ""
var trueGoodEndingViola: bool = true
var trueGoodEndingGaia: bool = true
var trueGoodEndingMario: bool = true

# Informazioni sul negozio e sugli outfi
var outfit_sbloccati: Array = ["uno"]
var outfit_corrente: String = "uno"
var negozio_aperto: bool = false
const SCENA_NEGOZIO = preload("res://Scenes/negozioOutfit.tscn")

# Informazioni sull'economia e sulle vendite
var monete: float = 30.0
var incassi_settimana: float = 0.0
var spese_settimana: float = 0.0
var ha_mele: bool = false
var ha_zucchero: bool = false 
var ha_spezie: bool = false
var vendita_completata_oggi: bool = false
var npc3_bannato_settimana: bool = false
var npc4_bannato_settimana: bool = false
var npc5_incontrato: bool = false     # Ricorda per sempre se lo hai già conosciuto
var npc5_apparso_oggi: bool = false   # Limite di 1 al giorno
var id_cliente_dialogo_corrente: int = 0
var bonus_taglio_valido: bool = true
var bonus_cottura_valido: bool = true
var bonus_imbottigliamento_valido: bool = true
const SCENA_BANCAROTTA = preload("res://Scenes/bancarottaGameOver.tscn")

# Informazioni sulla resilienza
const RESILIENZA_MAX: int = 100
const RESILIENZA_MIN: int = 0
var resilienza_precedente: int = 100
var resilienza: int = 100:
	set(nuovo_valore):
		resilienza = clampi(nuovo_valore, RESILIENZA_MIN, RESILIENZA_MAX)
		if resilienza <= 0:
			in_crisi_emotiva = true
const SCENA_CRISI = preload("res://Scenes/gameOver.tscn")
const SCENA_FINALE = preload("res://Scenes/finale.tscn")

func _ready() -> void:
	randomize()

# Gestione dei controller e tastiera
signal input_cambiato(nuovo_tipo: TipoInput)
var usa_controller: bool = false
var input_corrente: TipoInput = TipoInput.PC
enum TipoInput {PC, XBOX, PLAYSTATION, NINTENDO}

func _input(event: InputEvent) -> void:
	var pc_rilevato = event is InputEventKey or event is InputEventMouseButton
	var controller_rilevato = event is InputEventJoypadButton or event is InputEventJoypadMotion
	if pc_rilevato and input_corrente != TipoInput.PC:
		input_corrente = TipoInput.PC
		input_cambiato.emit(input_corrente)
	elif controller_rilevato:
		var nome_pad = Input.get_joy_name(event.device).to_lower()
		var nuovo_tipo = TipoInput.XBOX
		if "ps" in nome_pad or "playstation" in nome_pad or "dualshock" in nome_pad or "dualsense" in nome_pad:
			nuovo_tipo = TipoInput.PLAYSTATION
		elif "nintendo" in nome_pad or "switch" in nome_pad or "joy-con" in nome_pad or "pro controller" in nome_pad:
			nuovo_tipo = TipoInput.NINTENDO
		if input_corrente != nuovo_tipo:
			input_corrente = nuovo_tipo
			input_cambiato.emit(input_corrente)

# FUNZIONI SULLE GIORNATE: avanzamento, trovare il giorno attuale
func ottieni_momento_attuale() -> String:
	var stringa_giorno = ""
	match giorno_corrente:
		Giorno.LUNEDI: stringa_giorno = "LUNEDI"
		Giorno.MARTEDI: stringa_giorno = "MARTEDI"
		Giorno.MERCOLEDI: stringa_giorno = "MERCOLEDI"
		Giorno.GIOVEDI: stringa_giorno = "GIOVEDI"
		Giorno.VENERDI: stringa_giorno = "VENERDI"
		Giorno.SABATO: stringa_giorno = "SABATO"
		Giorno.DOMENICA: stringa_giorno = "DOMENICA"
		
	var numero_sett = 1
	match settimana_corrente:
		Settimana.PRIMA: numero_sett = 1
		Settimana.SECONDA: numero_sett = 2
		Settimana.TERZA: numero_sett = 3
		Settimana.QUARTA: numero_sett = 4
		
	return stringa_giorno + "_" + str(numero_sett)

func avanza_giorno() -> void:
	npc5_apparso_oggi = false
	aiuola_innaffiata_oggi = false
	ricerche_cespuglio_oggi = 0
	cespugli_frugati_oggi.clear()
	if giorno_corrente >= Giorno.LUNEDI and giorno_corrente < Giorno.DOMENICA:
		giorno_corrente = (giorno_corrente + 1) as Giorno
	elif giorno_corrente == Giorno.DOMENICA:
		giorno_corrente = Giorno.LUNEDI
		npc3_bannato_settimana = false
		npc4_bannato_settimana = false
	personaggi_ascoltati_oggi.clear()

func avanza_settimana() -> void:
	desiderio_espresso_settimana = false
	if settimana_corrente < Settimana.QUARTA:
		settimana_corrente = (settimana_corrente + 1) as Settimana
		reset_ingredienti_settimana()

func is_LUNEDI() -> bool:
	return giorno_corrente == Giorno.LUNEDI


# FUNZIONI PER IL FUNZIONAMENTO DEL GIOCO
func carica_mappa(nuova_mappa_scena: PackedScene, posizione_giocatore: Vector2) -> void:
	if player == null or mappa_attuale_container == null:
		print("Errore: Player o Container null in carica_mappa!")
		return
		
	if player.has_method("resetta_interazioni"):
		player.resetta_interazioni()
		
	if player.get_parent() != null:
		player.get_parent().remove_child(player)
	player.last_direction = Vector2.DOWN
		
	for figlio in mappa_attuale_container.get_children():
		figlio.queue_free()
		
	var mappa_istanziata = nuova_mappa_scena.instantiate()
	if mappa_istanziata == null:
		print("ATTENZIONE: Impossibile istanziare la mappa")
		return
		
	mappa_attuale_container.add_child(mappa_istanziata)
	
	player.global_position = posizione_giocatore
	mappa_istanziata.call_deferred("add_child", player)
	
	if nodo_main_game and nodo_main_game.has_method("aggiorna_limiti_per_mappa_corrente"):
		nodo_main_game.call_deferred("aggiorna_limiti_per_mappa_corrente")
	if get_tree().paused:
		get_tree().paused = false

func risveglia_giocatore_e_torna_in_citta(scena_citta: PackedScene, posizione_arrivo: Vector2) -> void:
	carica_mappa(scena_citta, posizione_arrivo)
	player.visible = true
	player.set_physics_process(true)
	
	if player.has_node("Camera2D"):
		player.get_node("Camera2D").enabled = true

func vai_a_scena_con_caricamento(percorso_scena: String) -> void:
	scena_destinazione = percorso_scena
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/caricamento.tscn")


# FUNZIONI PER I MINIGIOCHI (inclusa la VENDITA)
func avvia_minigioco(nuova_mappa_scena: PackedScene) -> void:
	if player == null or mappa_attuale_container == null:
		print("Errore: Player o Container null!")
		return
	if player.has_method("resetta_interazioni"):
		player.resetta_interazioni()
	if player.get_parent() != null:
		player.get_parent().remove_child(player)
	for figlio in mappa_attuale_container.get_children():
		figlio.queue_free()
	var mappa_istanziata = nuova_mappa_scena.instantiate()
	mappa_attuale_container.add_child(mappa_istanziata)
	mappa_attuale_container.call_deferred("add_child", player)
	player.visible = false
	player.set_physics_process(false)
	if player.has_node("Camera2D"):
		player.get_node("Camera2D").enabled = false
	get_tree().paused = false

func reset_bonus_vendita() -> void:
	bonus_taglio_valido = true
	bonus_cottura_valido = true
	bonus_imbottigliamento_valido = true

func ottieni_moltiplicatore_giornaliero() -> float:
	if bonus_taglio_valido and bonus_cottura_valido and bonus_imbottigliamento_valido:
		return 1.2
	else:
		return 1.0

func applica_esito_cliente(guadagno: float, cambio_resilienza: int) -> void:
	if guadagno > 0:
		guadagna(guadagno)
		vendita_effettuata.emit(guadagno)
	resilienza += cambio_resilienza

func banna_cliente_per_settimana(tipo_npc: int) -> void:
	if tipo_npc == 3:
		npc3_bannato_settimana = true
	elif tipo_npc == 4:
		npc4_bannato_settimana = true

func scegli_variante_dialogo(massimo: int) -> int:
	return randi() % massimo


# FUNZIONI PER I DIALOGHI
func segna_ascoltato(nome_npc: String) -> void:
	personaggi_ascoltati_oggi.append(nome_npc)


# FUNZIONI SULLA GESTIONE DELLA RESILIENZA
func ottieni_valutazione_resilienza() -> String:
	if resilienza >= 80:
		return "OTTIMA"
	elif resilienza >= 40:
		return "STABILE"
	else:
		return "CRITICA"

func avvia_crisi_emotiva() -> void:
	get_tree().paused = true
	var crisi_istanza = SCENA_CRISI.instantiate()
	GestoreAudio.ferma_musica()
	get_tree().root.add_child(crisi_istanza)

func avvia_finale() -> void:
	GestoreAudio.ferma_musica()
	get_tree().change_scene_to_packed(SCENA_FINALE)

func _process(_delta: float) -> void:
	if resilienza < resilienza_precedente:
		GestoreAudio.riproduci_effetto(GestoreAudio.lowResilienza, 12.0)
		resilienza_precedente = resilienza
	elif resilienza > resilienza_precedente:
		resilienza_precedente = resilienza


# FUNZIONI SULLA GESTIONE ECONOMICA
func puo_pagare(costo: float) -> bool:
	return monete >= costo

func spendi(quantita: float) -> bool:
	if puo_pagare(quantita):
		monete -= quantita
		spese_settimana += quantita
		GestoreAudio.riproduci_effetto(GestoreAudio.uscitaMon)
		return true
	return false

func guadagna(quantita: float) -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.entrataMon)
	monete += quantita
	incassi_settimana += quantita

func reset_ingredienti_settimana() -> void:
	ha_mele = false
	ha_zucchero = false
	ha_spezie = false
	prezzo_sidro = 3.0
	clienti_giornalieri = 10
	spese_settimana = 0
	incassi_settimana = 0

func ha_tutti_ingredienti() -> bool:
	return ha_mele and ha_zucchero and ha_spezie

func ha_ingredienti_bancarotta() -> bool:
	return ha_mele and ha_spezie

func avvia_bancarotta() -> void:
	get_tree().paused = true
	var bancarotta_istanza = SCENA_BANCAROTTA.instantiate()
	GestoreAudio.ferma_musica()
	get_tree().root.add_child(bancarotta_istanza)

func tenta_fortuna(probabilita_percentuale: int) -> bool:
	return randi_range(1, 100) <= probabilita_percentuale


# FUNZIONI PER L'ACQUISTO DI OUTFIT
func apri_negozio_outfit() -> void:
	await get_tree().create_timer(0.1).timeout
	interfaccia_bloccata = true
	get_tree().paused = true
	var negozio_istanza = SCENA_NEGOZIO.instantiate()
	get_tree().root.add_child(negozio_istanza)


# FUNZIONI PER IL SALVATAGGIO
func ottieni_dizionario_salvataggio() -> Dictionary:
	var dati = {
		"giorno_corrente": giorno_corrente,
		"settimana_corrente": settimana_corrente,
		"monete": monete,
		"incassi_settimana": incassi_settimana,
		"spese_settimana": spese_settimana,
		"ha_mele": ha_mele,
		"ha_zucchero": ha_zucchero,
		"ha_spezie": ha_spezie,
		"vendita_completata_oggi": vendita_completata_oggi,
		"prezzo_sidro": prezzo_sidro,
		"clienti_giornalieri": clienti_giornalieri,
		"resilienza": resilienza,
		"scelta_fruttaia": scelta_fruttaia,
		"scelta_zuccheraio": scelta_zuccheraio,
		"scelta_speziaia": scelta_speziaia,
		"trueGoodEndingViola": trueGoodEndingViola,
		"trueGoodEndingGaia": trueGoodEndingGaia,
		"trueGoodEndingMario":trueGoodEndingMario,
		"personaggi_ascoltati_oggi": personaggi_ascoltati_oggi,
		"npc3_bannato_settimana": npc3_bannato_settimana,
		"npc4_bannato_settimana": npc4_bannato_settimana,
		"npc5_incontrato": npc5_incontrato,
		"npc5_apparso_oggi": npc5_apparso_oggi,
		"outfit_sbloccati": outfit_sbloccati,
		"outfit_corrente": outfit_corrente,
		"aiuola_innaffiata_oggi": aiuola_innaffiata_oggi,
		"ricerche_cespuglio_oggi": ricerche_cespuglio_oggi,
		"cespugli_frugati_oggi": cespugli_frugati_oggi,
		"desiderio_espresso_settimana": desiderio_espresso_settimana,
		"indovinello_ricci_iniziato": indovinello_ricci_iniziato,
		"indovinello_ricci_risolto": indovinello_ricci_risolto,
		"indovinello_teschi_iniziato": indovinello_teschi_iniziato,
		"indovinello_teschi_risolto": indovinello_teschi_risolto
	}
	return dati

func applica_dati_salvataggio(dati: Dictionary) -> void:
	interfaccia_bloccata = false
	giorno_corrente = dati.get("giorno_corrente", Giorno.LUNEDI)
	settimana_corrente = dati.get("settimana_corrente", Settimana.PRIMA)
	monete = dati.get("monete", 30.0)
	incassi_settimana = dati.get("incassi_settimana", 0.0)
	spese_settimana = dati.get("spese_settimana", 0.0)
	ha_mele = dati.get("ha_mele", false)
	ha_zucchero = dati.get("ha_zucchero", false)
	ha_spezie = dati.get("ha_spezie", false)
	vendita_completata_oggi = dati.get("vendita_completata_oggi", false)
	prezzo_sidro = dati.get("prezzo_sidro", 3.0)
	clienti_giornalieri = dati.get("clienti_giornalieri", 10)
	resilienza = dati.get("resilienza", 100)
	scelta_fruttaia = dati.get("scelta_fruttaia", "")
	scelta_zuccheraio = dati.get("scelta_zuccheraio", "")
	scelta_speziaia = dati.get("scelta_speziaia", "")
	trueGoodEndingViola = dati.get("trueGoodEndingViola", true)
	trueGoodEndingGaia = dati.get("trueGoodEndingGaia", true)
	trueGoodEndingMario = dati.get("trueGoodEndingMario", true)
	personaggi_ascoltati_oggi = dati.get("personaggi_ascoltati_oggi", [])
	npc3_bannato_settimana = dati.get("npc3_bannato_settimana", false)
	npc4_bannato_settimana = dati.get("npc4_bannato_settimana", false)
	npc5_incontrato = dati.get("npc5_incontrato", false)
	npc5_apparso_oggi = dati.get("npc5_apparso_oggi", false)
	outfit_sbloccati = dati.get("outfit_sbloccati", ["uno"])
	outfit_corrente = dati.get("outfit_corrente", "uno")
	aiuola_innaffiata_oggi = dati.get("aiuola_innaffiata_oggi", false)
	ricerche_cespuglio_oggi = int(dati.get("ricerche_cespuglio_oggi", 0))
	cespugli_frugati_oggi = dati.get("cespugli_frugati_oggi", [])
	desiderio_espresso_settimana = dati.get("desiderio_espresso_settimana", false)
	indovinello_ricci_iniziato = dati.get("indovinello_ricci_iniziato",false)
	indovinello_ricci_risolto = dati.get("indovinello_ricci_risolto", false)
	indovinello_teschi_iniziato = dati.get("indovinello_teschi_iniziato", false)
	indovinello_teschi_risolto = dati.get("indovinello_teschi_risolto", false)

func salva_partita(slot: int) -> void:
	var dati = ottieni_dizionario_salvataggio()
	var json_string = JSON.stringify(dati)
	var percorso_salvataggio = "user://salvataggio_slot_" + str(slot) + ".json"
	var file = FileAccess.open(percorso_salvataggio, FileAccess.WRITE)
	if file:
		file.store_line(json_string)
		file.close()
	timestamp_ultimo_salvataggio = int(Time.get_unix_time_from_system())

func carica_partita(slot: int) -> bool:
	var percorso_salvataggio = "user://salvataggio_slot_" + str(slot) + ".json"
	if not FileAccess.file_exists(percorso_salvataggio):
		return false
	var file = FileAccess.open(percorso_salvataggio, FileAccess.READ)
	if file:
		var json_string = file.get_line()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			applica_dati_salvataggio(json.get_data())
			slot_corrente = slot
			timestamp_ultimo_salvataggio = int(Time.get_unix_time_from_system())
			return true
	return false

func salvataggio_esiste(slot: int) -> bool:
	return FileAccess.file_exists("user://salvataggio_slot_" + str(slot) + ".json")

func ottieni_riassunto_salvataggio(slot: int) -> String:
	var percorso = "user://salvataggio_slot_" + str(slot) + ".json"
	if not FileAccess.file_exists(percorso):
		return ""
	var file = FileAccess.open(percorso, FileAccess.READ)
	if file:
		var json_string = file.get_line()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var dati = json.get_data()
			var giorno_int = int(dati.get("giorno_corrente", 0))
			var settimana_int = int(dati.get("settimana_corrente", 0))
			var nome_giorno = ""
			match giorno_int:
				0: nome_giorno = "Lunedì"
				1: nome_giorno = "Martedì"
				2: nome_giorno = "Mercoledì"
				3: nome_giorno = "Giovedì"
				4: nome_giorno = "Venerdì"
				5: nome_giorno = "Sabato"
				6: nome_giorno = "Domenica"
			var numero_settimana = settimana_int + 1
			return "%s - Settimana %d" % [nome_giorno, numero_settimana]
	return "Dati illeggibili"

func reset_totale_nuova_partita() -> void:
	giorno_corrente = Giorno.LUNEDI
	settimana_corrente = Settimana.PRIMA
	monete = 30.0
	resilienza = 100
	reset_ingredienti_settimana()
	reset_bonus_vendita()
	interfaccia_bloccata = false
	scelta_fruttaia = ""
	scelta_zuccheraio = ""
	scelta_speziaia = ""
	trueGoodEndingViola = true
	trueGoodEndingGaia = true
	trueGoodEndingMario = true
	personaggi_ascoltati_oggi.clear()
	npc3_bannato_settimana = false
	npc4_bannato_settimana = false
	npc5_incontrato = false
	npc5_apparso_oggi = false
	outfit_sbloccati = ["uno"]
	outfit_corrente = "uno"
	desiderio_espresso_settimana = false
	aiuola_innaffiata_oggi = false
	ricerche_cespuglio_oggi = 0
	cespugli_frugati_oggi.clear()
	indovinello_ricci_iniziato = false
	indovinello_ricci_risolto = false
	indovinello_teschi_iniziato = false
	indovinello_teschi_risolto = false
	timestamp_ultimo_salvataggio = int(Time.get_unix_time_from_system())

func elimina_tutti_i_salvataggi() -> void:
	for i in range(1, 3): # Controlla slot 1 e 2
		var percorso = "user://salvataggio_slot_" + str(i) + ".json"
		if FileAccess.file_exists(percorso):
			DirAccess.remove_absolute(percorso)
