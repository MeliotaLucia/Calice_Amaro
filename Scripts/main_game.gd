extends Node2D

@export var scena_citta: PackedScene = preload("res://Scenes/citta.tscn")
@export var dentro_casa: PackedScene = preload("res://Scenes/dentro_casa.tscn")
@export var scena_tutorial: PackedScene = preload("res://Scenes/tutorial.tscn")
@onready var mappa_attuale_container: Node2D = $MappaAttuale
@onready var player: CharacterBody2D = $"Osammà"
@onready var pannello_menu: PanelContainer = $InterfacciaUI/PulsanteMenu
@onready var esci: ConfirmationDialog = $InterfacciaUI/PulsanteMenu/PopupEsci
@onready var ritorno: ConfirmationDialog = $InterfacciaUI/PulsanteMenu/PopupRitorno


func _ready() -> void:
	GestoreAudio.riproduci_musica(GestoreAudio.gameplay)
	esci.get_cancel_button().add_theme_font_size_override("font_size", 20)
	esci.get_ok_button().add_theme_font_size_override("font_size", 20)
	ritorno.get_cancel_button().add_theme_font_size_override("font_size", 20)
	ritorno.get_ok_button().add_theme_font_size_override("font_size", 20)
	StatoGioco.mappa_attuale_container = mappa_attuale_container
	StatoGioco.nodo_main_game = self
	StatoGioco.carica_mappa(dentro_casa, Vector2(511.0, 127.0))
	pannello_menu.visible = false
	if StatoGioco.deve_fare_tutorial:
		var tutorial_istanza = scena_tutorial.instantiate()
		add_child(tutorial_istanza)
		StatoGioco.deve_fare_tutorial = false

func aggiorna_limiti_per_mappa_corrente() -> void:
	var tilemap: TileMapLayer = trova_tilemap(mappa_attuale_container)
	
	if tilemap:
		if StatoGioco.player != null:
			StatoGioco.player.imposta_limiti_camera(tilemap)
		else:
			print("Attenzione: StatoGioco.player è null")
	else:
		print("Attenzione: nessun TileMapLayer trovato dentro MappaAttuale")

# Funzione ausiliaria che cerca il TileMapLayer (anche se è annidato)
func trova_tilemap(nodo_partenza: Node) -> TileMapLayer:
	if nodo_partenza is TileMapLayer:
		return nodo_partenza
	for figlio in nodo_partenza.get_children():
		var risultato = trova_tilemap(figlio)
		if risultato:
			return risultato
	return null
