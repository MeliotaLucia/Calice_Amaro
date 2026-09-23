extends Node2D

@export var scena_citta: PackedScene = preload("res://Scenes/citta.tscn")
@onready var mappa_attuale_container: Node2D = $MappaAttuale
@onready var player: CharacterBody2D = $"Osammà"
@onready var tile_map_layer: TileMapLayer = $TileMapLayer
@onready var camera_osamma: Camera2D = $Osamma/Camera2D

func _ready() -> void:
	StatoGioco.player = player
	StatoGioco.mappa_attuale_container = mappa_attuale_container
	StatoGioco.carica_mappa(scena_citta, Vector2(100, 100))
	aggiorna_limiti_per_mappa_corrente()

func aggiorna_limiti_per_mappa_corrente() -> void:
	# Cerchiamo il primo TileMapLayer dentro al contenitore MappaAttuale
	var tilemap: TileMapLayer = trova_tilemap(mappa_attuale_container)
	
	if tilemap:
		player.imposta_limiti_camera(tilemap)
	else:
		print("Attenzione: nessun TileMapLayer trovato dentro MappaAttuale!")

# Funzione ausiliaria che cerca il TileMapLayer anche se è annidato
func trova_tilemap(nodo_partenza: Node) -> TileMapLayer:
	if nodo_partenza is TileMapLayer:
		return nodo_partenza
	for figlio in nodo_partenza.get_children():
		var risultato = trova_tilemap(figlio)
		if risultato:
			return risultato
	return null
