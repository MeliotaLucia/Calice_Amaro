extends CharacterBody2D

const SPEED = 500.0
var last_direction: Vector2 = Vector2.RIGHT
var chatbox_offset: Vector2
var npc_vicini: Array[Node2D] = []
var sta_parlando: bool = false
var npc_con_cui_sto_parlando: Node2D = null
@onready var animatedSprite2D: AnimatedSprite2D = $AnimatedSprite2D
@onready var chat_box: Area2D = $ChatBox
@onready var panel_dialogo: Panel = $Camera2D/Panel
@onready var nome_npc_label: RichTextLabel = $Camera2D/Panel/NomeNPC
@onready var testo_dialogo_label: RichTextLabel = $Camera2D/Panel/TestoDialogo


func _ready() -> void:
	chatbox_offset = chat_box.position
	chat_box.monitoring = true
	DialogueManager.dialogue_ended.connect(_on_dialogo_finito)

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("chat"):
		chat()
	if sta_parlando:
		velocity = Vector2.ZERO
		move_and_slide()
		process_animation()
		return
	process_movement()
	process_animation()
	move_and_slide()

func process_movement() -> void:
	var direction := Input.get_vector("sinistra", "destra", "sopra", "sotto")
	if direction != Vector2.ZERO:
		velocity = direction.normalized() * SPEED
		last_direction = direction
		update_chat_box_offset()
		
	else:
		velocity = Vector2.ZERO

func process_animation() -> void:
	if velocity != Vector2.ZERO: #non è fermo 
		play_animation("run", last_direction)
	else:
		play_animation("idle", last_direction)

func play_animation(prefix: String, direction: Vector2) -> void:
	if direction.x != 0: #si sta muovendo a destra o a sinistra (flippo l'animazione)
		animatedSprite2D.flip_h = direction.x < 0 #(vero o falso)
		animatedSprite2D.play(prefix+"_right")
	elif direction.y < 0: #si sta muovendo verso l'alto
		animatedSprite2D.play(prefix+"_up")
	elif direction.y > 0: #si sta muovendo verso il basso
		animatedSprite2D.play(prefix+"_down")

func update_chat_box_offset() -> void:
	var x := chatbox_offset.x
	var y := chatbox_offset.y
	
	match last_direction: #switch
		Vector2.RIGHT: chat_box.position = Vector2(x,y)
		Vector2.LEFT: chat_box.position = Vector2(-x,y)
		Vector2.UP: chat_box.position = Vector2(y,-x)
		Vector2.DOWN: chat_box.position = Vector2(-y,x)

func chat() -> void:
	if sta_parlando:
		return
	if npc_vicini.size() > 0:
		npc_con_cui_sto_parlando = npc_vicini[0]
		if npc_con_cui_sto_parlando.risorsa_dialogo and npc_con_cui_sto_parlando.titolo_dialogo != "":
			velocity = Vector2.ZERO
			sta_parlando = true
			if npc_con_cui_sto_parlando.has_method("inizia_parlare"):
				npc_con_cui_sto_parlando.inizia_parlare()
			DialogueManager.show_dialogue_balloon(npc_con_cui_sto_parlando.risorsa_dialogo, npc_con_cui_sto_parlando.titolo_dialogo)

func chiudi_dialogo() -> void:
	sta_parlando = false
	panel_dialogo.visible = false
	
	if npc_vicini.size() > 0:
		var npc_corrente = npc_vicini[0]
		if npc_corrente.has_method("finisci_parlare"):
			npc_corrente.finisci_parlare()

func _on_chat_box_body_entered(body: Node2D) -> void:
	if body != self: # non è sè stesso
		if not npc_vicini.has(body):
			npc_vicini.append(body)

func _on_chat_box_body_exited(body: Node2D) -> void:
	if npc_vicini.has(body):
		npc_vicini.erase(body)
		
func _on_dialogo_finito(_resource: DialogueResource) -> void:
	sta_parlando = false
	if npc_con_cui_sto_parlando != null:
		if npc_con_cui_sto_parlando.has_method("finisci_parlare"):
			npc_con_cui_sto_parlando.finisci_parlare()
		npc_con_cui_sto_parlando = null
