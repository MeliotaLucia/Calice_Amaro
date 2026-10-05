extends CharacterBody2D

var id_cliente: int = 6
var prezzo_attuale: float = 3.0
var scena_vendita: Node2D = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var variante_estetica: String = ""

func _ready() -> void:
	imposta_aspetto()

func imposta_aspetto() -> void:
	if id_cliente == 6:
		# I clienti normali hanno 3 varianti estetiche (a, b, c)
		var estetiche_normali = ["a", "b", "c"]
		variante_estetica = "6_" + estetiche_normali.pick_random()
	else:
		# I clienti speciali hanno la loro estetica fissa (1, 2, 3, 4, 5)
		variante_estetica = str(id_cliente)
	
	# Qui assumo che tu creerai le animazioni chiamate "idle_1", "idle_6_a", ecc.
	if animated_sprite.sprite_frames.has_animation("idle_" + variante_estetica):
		animated_sprite.play("idle_" + variante_estetica)
	else:
		# SE NON HAI ANCORA LE ANIMAZIONI, coloriamo gli sprite per distinguerli temporaneamente!
		match id_cliente:
			1: modulate = Color.LIGHT_BLUE  # L'Ignorante
			2: modulate = Color.ORANGE      # Il Paranoico
			3: modulate = Color.GREEN       # L'Alleato
			4: modulate = Color.RED         # Lo Sfruttatore
			5: modulate = Color.PURPLE      # La 2° Generazione
			6: modulate = Color.GRAY        # I Normali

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
	# Costruiamo il titolo del dialogo da cercare. Es: "npc_1", "npc_2"
	var titolo_dialogo = "npc_" + str(id_cliente)
	
	# Caso speciale: L'NPC 5 ha due dialoghi diversi
	if id_cliente == 5:
		if not StatoGioco.npc5_incontrato:
			titolo_dialogo = "npc_5_prima_volta"
			StatoGioco.npc5_incontrato = true
		else:
			titolo_dialogo = "npc_5_conosciuto"
			
	# Carichiamo il grande file che conterrà tutti i dialoghi del mercato
	# ATTENZIONE: Assicurati che il percorso e il nome del file siano esatti!
	var risorsa_vendita = load("res://Assets/Dialogues/vendita.dialogue") 
	
	# Diciamo al gioco: "Quando finisce questo dialogo, esegui la funzione _on_dialogo_finito"
	DialogueManager.dialogue_ended.connect(_on_dialogo_finito, CONNECT_ONE_SHOT)
	
	# E ora... parla! (Passiamo self come stato extra per fargli leggere 'prezzo_attuale' dal file di dialogo)
	DialogueManager.show_dialogue_balloon(risorsa_vendita, titolo_dialogo, [self])

func _on_dialogo_finito(_resource: DialogueResource) -> void:
	# Il dialogo è finito. Dico alla bancarella che posso andarmene.
	if scena_vendita != null and scena_vendita.has_method("fa_andare_via_cliente"):
		scena_vendita.fa_andare_via_cliente(self)
