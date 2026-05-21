extends Node2D

@export var scena_citta: PackedScene = preload("res://Scenes/citta.tscn")
@onready var mappa_attuale_container: Node2D = $MappaAttuale
@onready var player: CharacterBody2D = $"Osammà"

func _ready() -> void:
	carica_mappa(scena_citta, Vector2(100, 100))

func carica_mappa(nuova_mappa_scena: PackedScene, posizione_giocatore: Vector2) -> void:
	if player.get_parent() != self and player.get_parent() != null:
		player.get_parent().remove_child(player)
		add_child(player)
	for figlio in mappa_attuale_container.get_children():
		figlio.queue_free()
	var mappa_istanziata = nuova_mappa_scena.instantiate()
	mappa_attuale_container.add_child(mappa_istanziata)
	player.global_position = posizione_giocatore
	remove_child(player)
	mappa_istanziata.call_deferred("add_child", player)
	print("Mappa caricata crazy")
