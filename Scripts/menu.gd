extends Control

@onready var sfondo: TextureRect = $TextureRect
@export var velocita_sfondo: float = 40.0
var scorrimento_x: float = 0.0

func _process(delta: float) -> void:
	scorrimento_x -= velocita_sfondo * delta
	sfondo.position.x = fmod(scorrimento_x, sfondo.texture.get_width())

func _on_start_pressed() -> void:
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/main_game.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
