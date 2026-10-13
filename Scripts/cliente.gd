extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var id_cliente: int = 6
var prezzo_attuale: float = 3.0
var scena_vendita: Node2D = null
var variante_estetica: String = ""

func _ready() -> void:
	imposta_aspetto()

func imposta_aspetto() -> void:
	if id_cliente == 6:
		var estetiche_normali = ["a", "b", "c"]
		variante_estetica = "6_" + estetiche_normali.pick_random()
	else:
		variante_estetica = str(id_cliente)
	
	if animated_sprite.sprite_frames.has_animation("idle_" + variante_estetica):
		animated_sprite.play("idle_" + variante_estetica)
	else:
		# Per ora visto che non ci sono gli sprite, per distinguerli, li coloro
		match id_cliente:
			1: modulate = Color.LIGHT_BLUE
			2: modulate = Color.ORANGE
			3: modulate = Color.GREEN
			4: modulate = Color.RED
			5: modulate = Color.PURPLE
			6: modulate = Color.GRAY

func cammina(attivo: bool) -> void:
	if attivo:
		if animated_sprite.sprite_frames.has_animation("walk_" + variante_estetica):
			animated_sprite.play("walk_" + variante_estetica)
	else:
		ferma()

func ferma() -> void:
	if animated_sprite.sprite_frames.has_animation("idle_" + variante_estetica):
		animated_sprite.play("idle_" + variante_estetica)

func avvia_interazione_vendita() -> void:
	var titolo_dialogo = "npc_" + str(id_cliente)
	if id_cliente == 5:
		if not StatoGioco.npc5_incontrato:
			titolo_dialogo = "npc_5_prima_volta"
			StatoGioco.npc5_incontrato = true
		else:
			titolo_dialogo = "npc_5_conosciuto"
			
	var risorsa_vendita = load("res://Assets/Dialogues/vendita.dialogue") 
	DialogueManager.dialogue_ended.connect(_on_dialogo_finito, CONNECT_ONE_SHOT)
	DialogueManager.show_dialogue_balloon(risorsa_vendita, titolo_dialogo, [self])

func _on_dialogo_finito(_resource: DialogueResource) -> void:
	if scena_vendita != null and scena_vendita.has_method("fa_andare_via_cliente"):
		scena_vendita.fa_andare_via_cliente(self)
