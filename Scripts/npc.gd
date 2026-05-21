extends CharacterBody2D

@export var nome_personaggio: String = "Pecora"
@export var animazioni_personalizzate: SpriteFrames
@onready var animatedSprite2D: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	if animazioni_personalizzate:
		animatedSprite2D.sprite_frames = animazioni_personalizzate
		animatedSprite2D.play("idle")

func inizia_parlare() -> void:
	if animatedSprite2D.sprite_frames.has_animation("talk"):
		animatedSprite2D.play("talk")
		print(nome_personaggio + " ha iniziato a parlare.")
	else:
		printerr("Errore: Manca l'animazione 'talk' per " + nome_personaggio)

func finisci_parlare() -> void:
	animatedSprite2D.play("idle")
	print(nome_personaggio + " ha finito di parlare.")
