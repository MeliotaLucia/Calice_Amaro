extends CharacterBody2D

@export var nome_personaggio: String = ""
@export var animazioni_personalizzate: SpriteFrames
@export var risorsa_dialogo: DialogueResource
@export var titolo_dialogo: String = "inizio"
@onready var animatedSprite2D: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	if animazioni_personalizzate:
		animatedSprite2D.sprite_frames = animazioni_personalizzate
		animatedSprite2D.play("idle")
	else:
		printerr("Non è presente alcuna animazione idle per " + nome_personaggio)

func inizia_parlare() -> void:
	if animatedSprite2D.sprite_frames.has_animation("talk"):
		animatedSprite2D.play("talk")
	else:
		printerr("Non è presente alcuna animazione talk per " + nome_personaggio)

func finisci_parlare() -> void:
	animatedSprite2D.play("idle")
