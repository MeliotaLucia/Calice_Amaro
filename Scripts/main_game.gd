extends Node2D

@export var scena_citta: PackedScene = preload("res://Scenes/citta.tscn")
@onready var mappa_attuale_container: Node2D = $MappaAttuale
@onready var player: CharacterBody2D = $"Osammà"

func _ready() -> void:
	StatoGioco.player = player
	StatoGioco.mappa_attuale_container = mappa_attuale_container
	StatoGioco.carica_mappa(scena_citta, Vector2(100, 100))
