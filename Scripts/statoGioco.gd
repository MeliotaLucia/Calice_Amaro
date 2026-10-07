@warning_ignore("int_as_enum_without_cast")
extends Node

signal vendita_effettuata(guadagno_reale: float)

var player: CharacterBody2D = null
var mappa_attuale_container: Node2D = null
var giorno_corrente: Giorno = Giorno.LUNEDI
var settimana_corrente: Settimana = Settimana.PRIMA
var nodo_main_game: Node2D = null
var messaggio_porta_chiusa: String = ""

var prezzo_sidro: float = 3.0
var clienti_giornalieri: int = 10

# Tracciamento scelte del primo incontro
var scelta_fruttaia: String = ""
var scelta_zuccheraio: String = ""
var scelta_speziaia: String = ""

#GESTIONE ECONOMICA ZONE
var monete: float = 40.0
var incassi_settimana: float = 0.0
var spese_settimana: float = 0.0
var ha_mele: bool = false
var ha_zucchero: bool = false 
var ha_spezie: bool = false
var vendita_completata_oggi: bool = false

#RESILIENZA ZONE
const RESILIENZA_MAX: int = 100
const RESILIENZA_MIN: int = 0

#CLIENTI VENDITA ZONE
var npc3_bannato_settimana: bool = false
var npc4_bannato_settimana: bool = false
var npc5_incontrato: bool = false     # Ricorda per sempre se lo hai già conosciuto
var npc5_apparso_oggi: bool = false   # Limite di 1 al giorno

var personaggi_ascoltati_oggi: Array = []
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
	if settimana_corrente == Settimana.PRIMA:
		return stringa_giorno + "_1"
	elif settimana_corrente == Settimana.SECONDA:
		return stringa_giorno + "_2"
	else:
		return stringa_giorno + "_N"

func avanza_giorno() -> void:
	npc5_apparso_oggi = false
	if giorno_corrente >= Giorno.LUNEDI and giorno_corrente < Giorno.DOMENICA:
		giorno_corrente = (giorno_corrente + 1) as Giorno
	elif giorno_corrente == Giorno.DOMENICA:
		giorno_corrente = Giorno.LUNEDI
		npc3_bannato_settimana = false
		npc4_bannato_settimana = false
		
	personaggi_ascoltati_oggi.clear()

func avanza_settimana() -> void:
	if settimana_corrente < Settimana.QUARTA:
		settimana_corrente = (settimana_corrente + 1) as Settimana
		reset_ingredienti_settimana()

func is_LUNEDI() -> bool:
	return giorno_corrente == Giorno.LUNEDI

func carica_mappa(nuova_mappa_scena: PackedScene, posizione_giocatore: Vector2) -> void:
	if player == null or mappa_attuale_container == null:
		print("Errore: Player o Container null in carica_mappa!")
		return
		
	if player.has_method("resetta_interazioni"):
		player.resetta_interazioni()
		
	# 1. SALVIAMO OSAMMA PRIMA DI TUTTO!
	if player.get_parent() != null:
		player.get_parent().remove_child(player)
		
	# 2. Ora possiamo spazzare via la vecchia mappa in sicurezza (Osammà non c'è più)
	for figlio in mappa_attuale_container.get_children():
		figlio.queue_free()
		
	# 3. Carichiamo e istanziamo la nuova mappa
	var mappa_istanziata = nuova_mappa_scena.instantiate()
	if mappa_istanziata == null:
		print("ATTENZIONE: Impossibile istanziare la mappa")
		return
		
	mappa_attuale_container.add_child(mappa_istanziata)
	
	# 4. Spostiamo Osammà alle coordinate della città e lo riaggiungiamo
	player.global_position = posizione_giocatore
	mappa_istanziata.call_deferred("add_child", player)
	
	# RICALCOLO DEI LIMITI E CAMERA PER LA NUOVA STANZA
	if nodo_main_game and nodo_main_game.has_method("aggiorna_limiti_per_mappa_corrente"):
		nodo_main_game.call_deferred("aggiorna_limiti_per_mappa_corrente")
	if get_tree().paused:
		get_tree().paused = false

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
	# 4. Parcheggiamo Osammà di fianco alla scena, ma "spento"
	mappa_attuale_container.call_deferred("add_child", player)
	player.visible = false
	player.set_physics_process(false)
	if player.has_node("Camera2D"):
		player.get_node("Camera2D").enabled = false
	get_tree().paused = false

func risveglia_giocatore_e_torna_in_citta(scena_citta: PackedScene, posizione_arrivo: Vector2) -> void:
	carica_mappa(scena_citta, posizione_arrivo)
	player.visible = true
	player.set_physics_process(true)
	
	if player.has_node("Camera2D"):
		player.get_node("Camera2D").enabled = true
# Percorso della scena a cui andare dopo la barra di caricamento
var scena_destinazione: String = ""
func vai_a_scena_con_caricamento(percorso_scena: String) -> void:
	scena_destinazione = percorso_scena
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/caricamento.tscn")

func segna_ascoltato(nome_npc: String) -> void:
	personaggi_ascoltati_oggi.append(nome_npc)

var in_crisi_emotiva: bool = false

var resilienza: int = 100:
	set(nuovo_valore):
		resilienza = clampi(nuovo_valore, RESILIENZA_MIN, RESILIENZA_MAX)
		if resilienza <= 0:
			in_crisi_emotiva = true

func ottieni_valutazione_resilienza() -> String:
	if resilienza >= 80:
		return "OTTIMA"
	elif resilienza >= 40:
		return "STABILE"
	else:
		return "CRITICA"
		

func puo_pagare(costo: float) -> bool:
	return monete >= costo

func spendi(quantita: float) -> bool:
	if puo_pagare(quantita):
		monete -= quantita
		spese_settimana += quantita
		return true
	return false

func guadagna(quantita: float) -> void:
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

# Variabili per tracciare se i bonus dei minigiochi sono ancora attivi
var bonus_taglio_valido: bool = true
var bonus_cottura_valido: bool = true
var bonus_imbottigliamento_valido: bool = true

func reset_bonus_vendita() -> void:
	bonus_taglio_valido = true
	bonus_cottura_valido = true
	bonus_imbottigliamento_valido = true

func ottieni_moltiplicatore_giornaliero() -> float:
	if bonus_taglio_valido and bonus_cottura_valido and bonus_imbottigliamento_valido:
		return 1.2
	else:
		return 1.0

# Funzione chiamata dai dialoghi per applicare l'esito economico ed emotivo
func applica_esito_cliente(guadagno: float, cambio_resilienza: int) -> void:
	if guadagno > 0:
		guadagna(guadagno)
		vendita_effettuata.emit(guadagno) # <-- Avvisa la bancarella di far volare il numerino!
	
	resilienza += cambio_resilienza

# Funzione per attivare i ban dai dialoghi
func banna_cliente_per_settimana(tipo_npc: int) -> void:
	if tipo_npc == 3:
		npc3_bannato_settimana = true
	elif tipo_npc == 4:
		npc4_bannato_settimana = true

const SCENA_BANCAROTTA = preload("res://Scenes/bancarottaGameOver.tscn")
func avvia_bancarotta() -> void:
	get_tree().paused = true
	
	var bancarotta_istanza = SCENA_BANCAROTTA.instantiate()
	get_tree().root.add_child(bancarotta_istanza)
	
# ==========================================
# PARTE PER IL SALVATAGGIO
# ==========================================
var timestamp_ultimo_salvataggio: int = 0
var slot_corrente: int = 1

func ottieni_dizionario_salvataggio() -> Dictionary:
	var dati = {
		# Tempo
		"giorno_corrente": giorno_corrente,
		"settimana_corrente": settimana_corrente,
		
		# Economia e Ingredienti
		"monete": monete,
		"incassi_settimana": incassi_settimana,
		"spese_settimana": spese_settimana,
		"ha_mele": ha_mele,
		"ha_zucchero": ha_zucchero,
		"ha_spezie": ha_spezie,
		"vendita_completata_oggi": vendita_completata_oggi,
		"prezzo_sidro": prezzo_sidro,
		"clienti_giornalieri": clienti_giornalieri,
		
		# Status Giocatore
		"resilienza": resilienza,
		
		# Storia e NPC
		"scelta_fruttaia": scelta_fruttaia,
		"scelta_zuccheraio": scelta_zuccheraio,
		"scelta_speziaia": scelta_speziaia,
		"personaggi_ascoltati_oggi": personaggi_ascoltati_oggi,
		
		# Mercato
		"npc3_bannato_settimana": npc3_bannato_settimana,
		"npc4_bannato_settimana": npc4_bannato_settimana,
		"npc5_incontrato": npc5_incontrato,
		"npc5_apparso_oggi": npc5_apparso_oggi
	}
	return dati

func applica_dati_salvataggio(dati: Dictionary) -> void:
	giorno_corrente = dati.get("giorno_corrente", Giorno.LUNEDI)
	settimana_corrente = dati.get("settimana_corrente", Settimana.PRIMA)
	
	monete = dati.get("monete", 40.0)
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
	personaggi_ascoltati_oggi = dati.get("personaggi_ascoltati_oggi", [])
	
	npc3_bannato_settimana = dati.get("npc3_bannato_settimana", false)
	npc4_bannato_settimana = dati.get("npc4_bannato_settimana", false)
	npc5_incontrato = dati.get("npc5_incontrato", false)
	npc5_apparso_oggi = dati.get("npc5_apparso_oggi", false)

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

# Legge il file di salvataggio per dirci a che punto era arrivato il giocatore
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
			
			# Leggiamo i numeri salvati
			var giorno_int = int(dati.get("giorno_corrente", 0))
			var settimana_int = int(dati.get("settimana_corrente", 0))
			
			# Traduciamo il numero del giorno in una parola
			var nome_giorno = ""
			match giorno_int:
				0: nome_giorno = "Lunedì"
				1: nome_giorno = "Martedì"
				2: nome_giorno = "Mercoledì"
				3: nome_giorno = "Giovedì"
				4: nome_giorno = "Venerdì"
				5: nome_giorno = "Sabato"
				6: nome_giorno = "Domenica"
				
			# La settimana è 0 per la PRIMA, 1 per la SECONDA, ecc. Quindi aggiungiamo 1
			var numero_settimana = settimana_int + 1
			
			return "%s - Settimana %d" % [nome_giorno, numero_settimana]
			
	return "Dati illeggibili"

# Pulisce i dati quando si inizia una Nuova Partita
func reset_totale_nuova_partita() -> void:
	giorno_corrente = Giorno.LUNEDI
	settimana_corrente = Settimana.PRIMA
	monete = 40.0
	resilienza = 100
	
	reset_ingredienti_settimana()
	reset_bonus_vendita()
	
	scelta_fruttaia = ""
	scelta_zuccheraio = ""
	scelta_speziaia = ""
	personaggi_ascoltati_oggi.clear()
	
	npc3_bannato_settimana = false
	npc4_bannato_settimana = false
	npc5_incontrato = false
	npc5_apparso_oggi = false
	timestamp_ultimo_salvataggio = int(Time.get_unix_time_from_system())

# Elimina definitivamente tutti i file di salvataggio
func elimina_tutti_i_salvataggi() -> void:
	for i in range(1, 3): # Controlla slot 1 e 2
		var percorso = "user://salvataggio_slot_" + str(i) + ".json"
		if FileAccess.file_exists(percorso):
			DirAccess.remove_absolute(percorso)
