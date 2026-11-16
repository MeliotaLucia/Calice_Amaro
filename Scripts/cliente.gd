extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var id_cliente: int = 6
var prezzo_attuale: float = 3.00
var scena_vendita: Node2D = null
var variante_generica: String = ""

func _ready() -> void:
	imposta_aspetto()

func imposta_aspetto() -> void:
	var nome_file = "cliente_" + str(id_cliente)
	if id_cliente == 6:
		if variante_generica == "":
			var estetiche_normali = ["a", "b", "c"]
			variante_generica = estetiche_normali.pick_random()
		nome_file = "cliente_6_" + variante_generica
	var percorso_tres = "res://Assets/Images/Characters/NPC/Clienti/" + nome_file + ".tres"
	if ResourceLoader.exists(percorso_tres):
		animated_sprite.sprite_frames = load(percorso_tres)
	else:
		printerr("Manca il file animazione: ", percorso_tres)
		
	ferma()

func cammina(verso_destra: bool) -> void:
	animated_sprite.flip_h = not verso_destra 
	if animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation("walk"):
		animated_sprite.play("walk")

func ferma() -> void:
	if animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation("idle"):
		animated_sprite.play("idle")

func avvia_interazione_vendita() -> void:
	StatoGioco.id_cliente_dialogo_corrente = id_cliente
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
