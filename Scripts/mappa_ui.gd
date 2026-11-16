extends CanvasLayer

@export var larghezza_desiderata: float = 1000.0 
@onready var sfondo_scuro: ColorRect = $SfondoScuro
@onready var maschera_ritaglio: Control = $CentroSchermo/MascheraRitaglio
@onready var mappa_aperta: TextureRect = $CentroSchermo/MascheraRitaglio/MappaAperta
@onready var icona_osamma: TextureRect = $CentroSchermo/MascheraRitaglio/MappaAperta/IconOsamma
@onready var avviso_mappa: Label = $AvvisoMappa

var tween_avviso: Tween
var tween_animazione: Tween
var mappa_width: float = 0.0
var mappa_height: float = 0.0

func _ready() -> void:
	hide()
	await get_tree().process_frame 
	
	var grandezza_originale = mappa_aperta.texture.get_size()
	var proporzione = larghezza_desiderata / grandezza_originale.x
	mappa_width = larghezza_desiderata
	mappa_height = grandezza_originale.y * proporzione
	mappa_aperta.custom_minimum_size = Vector2(mappa_width, mappa_height)
	mappa_aperta.size = Vector2(mappa_width, mappa_height)
	sfondo_scuro.modulate.a = 0.0
	maschera_ritaglio.size = Vector2(0, mappa_height)
	maschera_ritaglio.position = Vector2(0, -mappa_height / 2.0)
	mappa_aperta.position = Vector2(-mappa_width / 2.0, 0)
	
	hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("apri_mappa"): 
		if visible:
			chiudi()
		else:
			if StatoGioco.interfaccia_bloccata:
				return
			if get_tree().paused:
				return
			var player = StatoGioco.player
			if player and player.camera_2d and player.camera_2d.telecamera_bloccata:
				mostra_avviso()
				return 
			apri()
	if event.is_action_pressed("ui_cancel") and visible:
		chiudi()
		get_viewport().set_input_as_handled()

func mostra_avviso() -> void:
	show()
	if tween_avviso and tween_avviso.is_valid():
		tween_avviso.kill()
	tween_avviso = create_tween()
	tween_avviso.tween_property(avviso_mappa, "modulate:a", 1.0, 0.2)
	tween_avviso.tween_interval(1.0)
	tween_avviso.tween_property(avviso_mappa, "modulate:a", 0.0, 0.5)
	tween_avviso.chain().tween_callback(func():
		if maschera_ritaglio.size.x == 0:
			hide()
	)

func apri() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	get_tree().paused = true 
	calcola_posizione_giocatore()
	show()
	
	if avviso_mappa:
		avviso_mappa.modulate.a = 0.0
	sfondo_scuro.modulate.a = 0.0
	maschera_ritaglio.size.x = 0
	maschera_ritaglio.position.x = 0
	mappa_aperta.position.x = -mappa_width / 2.0 
	
	if tween_animazione and tween_animazione.is_valid():
		tween_animazione.kill()
	tween_animazione = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween_animazione.tween_property(sfondo_scuro, "modulate:a", 1.0, 0.3)
	tween_animazione.tween_property(maschera_ritaglio, "size:x", mappa_width, 0.5)
	tween_animazione.tween_property(maschera_ritaglio, "position:x", -mappa_width / 2.0, 0.5)
	tween_animazione.tween_property(mappa_aperta, "position:x", 0.0, 0.5)

func chiudi() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	if tween_animazione and tween_animazione.is_valid():
		tween_animazione.kill()
	tween_animazione = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween_animazione.tween_property(sfondo_scuro, "modulate:a", 0.0, 0.3)
	tween_animazione.tween_property(maschera_ritaglio, "size:x", 0.0, 0.4)
	tween_animazione.tween_property(maschera_ritaglio, "position:x", 0.0, 0.4)
	tween_animazione.tween_property(mappa_aperta, "position:x", -mappa_width / 2.0, 0.4)
	tween_animazione.chain().tween_callback(func():
		hide()
		get_tree().paused = false
	)

func calcola_posizione_giocatore() -> void:
	var player = StatoGioco.player
	if player == null or player.limite_min.x == -INF:
		return 
	var larghezza_mondo = player.limite_max.x - player.limite_min.x
	var altezza_mondo = player.limite_max.y - player.limite_min.y
	if larghezza_mondo <= 0 or altezza_mondo <= 0:
		return
	var proporzione_x = (player.global_position.x - player.limite_min.x) / larghezza_mondo
	var proporzione_y = (player.global_position.y - player.limite_min.y) / altezza_mondo
	var offset_icona_x = icona_osamma.texture.get_width() / 2.0
	var offset_icona_y = icona_osamma.texture.get_height() / 2.0
	icona_osamma.position = Vector2(
		(proporzione_x * mappa_width) - offset_icona_x,
		(proporzione_y * mappa_height) - offset_icona_y
	)
