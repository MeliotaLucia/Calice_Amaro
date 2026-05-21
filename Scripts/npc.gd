extends CharacterBody2D

@export var nome_personaggio: String = ""
@export var animazioni_personalizzate: SpriteFrames
@onready var animatedSprite2D: AnimatedSprite2D = $AnimatedSprite2D
@export var risorsa_dialogo: DialogueResource
@export var titolo_dialogo: String = "inizio"

func _ready() -> void:
	if animazioni_personalizzate:
		animatedSprite2D.sprite_frames = animazioni_personalizzate
		animatedSprite2D.play("idle")
	else:
		print("Sono stupido e dò errore in ogni caso")

func inizia_parlare() -> void:
	if animatedSprite2D.sprite_frames.has_animation("talk"):
		animatedSprite2D.play("talk")
	else:
		printerr("Errore: Manca l'animazione 'talk' per " + nome_personaggio)

func finisci_parlare() -> void:
	animatedSprite2D.play("idle")

func _on_collision_shape_2d_child_entered_tree(node: Node) -> void:
	if Input.is_action_just_pressed("chat"):
		StatoGioco.avanza_giorno()
		if StatoGioco.is_DOMENICA():
			StatoGioco.avanza_settimana()
