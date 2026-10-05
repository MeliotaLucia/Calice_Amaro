extends CharacterBody2D

const SPEED = 500.0
var last_direction: Vector2 = Vector2.RIGHT
var chatbox_offset: Vector2
var npc_vicini: Array[CharacterBody2D] = []
var objects: Array[Node2D] = []
var sta_parlando: bool = false
var npc_con_cui_sto_parlando: Node2D = null
var limite_min: Vector2 = Vector2(-INF, -INF)
var limite_max: Vector2 = Vector2(INF, INF)
@onready var animatedSprite2D: AnimatedSprite2D = $AnimatedSprite2D
@onready var chat_box: Area2D = $ChatBox
@onready var camera_2d: Camera2D = $Camera2D
@onready var indicatore_tasto: Label = $IndicatoreTasto

#DA CANCELLARE ALLA FINE; SERVE SOLO PER AVERE LA POSIZIONE QUANDO CLICCO P
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_P:
		print("Coordinate attuali: Vector2", global_position)
		print("Arrotondato: Vector2", global_position.round())

func imposta_limiti_camera(mappa_tile: TileMapLayer) -> void:
	if camera_2d and mappa_tile:
		camera_2d.imposta_limiti_con_mappa(mappa_tile)
		
		var rettangolo: Rect2i = mappa_tile.get_used_rect()
		var dimensione_cella: Vector2i = mappa_tile.tile_set.tile_size
		
		limite_min = Vector2(rettangolo.position.x * dimensione_cella.x, rettangolo.position.y * dimensione_cella.y)
		limite_max = Vector2(rettangolo.end.x * dimensione_cella.x, rettangolo.end.y * dimensione_cella.y)

func _ready() -> void:
	chatbox_offset = chat_box.position
	chat_box.monitoring = true
	DialogueManager.dialogue_started.connect(_on_dialogo_iniziato)
	DialogueManager.dialogue_ended.connect(_on_dialogo_finito)
	StatoGioco.player = self

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("chat"):
		chat()
	if Input.is_action_just_pressed("interagisci"):
		if sta_parlando:
			return
		# Debug per capire cosa vede Osammà attorno a sé
		var aree = chat_box.get_overlapping_areas()
		var corpi = chat_box.get_overlapping_bodies()
		for area in aree:
			if area.has_method("interagisci"):
				area.interagisci()
				return
		for corpo in corpi:
			if corpo.has_method("interagisci"):
				corpo.interagisci()
				return
	if sta_parlando:
		velocity = Vector2.ZERO
		move_and_slide()
		process_animation()
		return
	process_movement()
	process_animation()
	move_and_slide()
	var margine: float = 16.0 
	position.x = clamp(position.x, limite_min.x + margine, limite_max.x - margine)
	position.y = clamp(position.y, limite_min.y + margine, limite_max.y - margine)
	gestisci_indicatore()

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
	
	match last_direction:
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
		else:
			print("Test: parlo con ", npc_con_cui_sto_parlando.nome_personaggio, " (nessun file dialogo)")
			sta_parlando = true
			velocity = Vector2.ZERO
			if npc_con_cui_sto_parlando.has_method("inizia_parlare"):
				npc_con_cui_sto_parlando.inizia_parlare()
			await get_tree().create_timer(2.0).timeout
			chiudi_dialogo()

func interagisci() -> void:
	objects = objects.filter(func(obj): return is_instance_valid(obj))
	if objects.is_empty():
		return
	var oggetto_bersaglio = objects[0]
	if oggetto_bersaglio.has_method("interagisci"):
		oggetto_bersaglio.interagisci()

func resetta_interazioni() -> void:
	objects.clear()
	npc_vicini.clear()
	sta_parlando = false
	npc_con_cui_sto_parlando = null

func chiudi_dialogo() -> void:
	sta_parlando = false
	if npc_vicini.size() > 0:
		var npc_corrente = npc_vicini[0]
		if npc_corrente.has_method("finisci_parlare"):
			npc_corrente.finisci_parlare()

func _on_chat_box_body_entered(body: Node2D) -> void:
	if body == self:
		return
	var nome = smistaElementi(body.name)
	match nome:
		"npc":
			if not npc_vicini.has(body):
				npc_vicini.append(body)
		"letto", "casa", "bancarella":
			if not objects.has(body):
				objects.append(body)

func smistaElementi(nome: String) -> String:
	var nome_min = nome.to_lower()
	if nome_min.begins_with("npc"):
		return "npc"
	elif nome_min.begins_with("casa"):
		return "casa"
	elif nome_min.begins_with("letto"):
		return "letto"
	elif nome_min.begins_with("bancarella"):
		return "bancarella"
	else:
		return ""

func _on_chat_box_body_exited(body: Node2D) -> void:
	if body == self:
		return
	var nome = smistaElementi(body.name)
	match nome:
		"npc":
			if npc_vicini.has(body):
				npc_vicini.erase(body)
		"letto", "casa", "bancarella":
			if objects.has(body):
				objects.erase(body)

func _on_dialogo_iniziato(_resource: DialogueResource) -> void:
	# Se il player non è attivo o è fuori dall'albero, ignoriamo la chiamata
	if not is_inside_tree():
		return

	sta_parlando = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	if has_node("AnimatedSprite2D"):
		var anim_corrente: String = $AnimatedSprite2D.animation
		var anim_idle: String = anim_corrente.replace("run_", "idle_")
		
		if $AnimatedSprite2D.sprite_frames.has_animation(anim_idle):
			$AnimatedSprite2D.play(anim_idle)
		else:
			$AnimatedSprite2D.stop()
			$AnimatedSprite2D.frame = 0

func _on_dialogo_finito(_resource: DialogueResource) -> void:
	await get_tree().create_timer(0.15).timeout
	
	if not is_inside_tree():
		return

	if StatoGioco.in_crisi_emotiva:
		avvia_crisi_emotiva()
		return
	sta_parlando = false
	set_physics_process(true)
	
	if npc_con_cui_sto_parlando != null:
		if npc_con_cui_sto_parlando.has_method("finisci_parlare"):
			npc_con_cui_sto_parlando.finisci_parlare()
		npc_con_cui_sto_parlando = null

const SCENA_GAME_OVER = preload("res://Scenes/gameOver.tscn") # Controlla il tuo percorso

func avvia_crisi_emotiva() -> void:
	sta_parlando = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.stop()
		$AnimatedSprite2D.frame = 0
		
	# Istanzia la schermata di Game Over direttamente a schermo intero
	var go_instance = SCENA_GAME_OVER.instantiate()
	get_tree().root.add_child(go_instance)

func gestisci_indicatore() -> void:
	# Se stiamo parlando, nascondiamo l'indicatore per non disturbare il dialogo
	if sta_parlando:
		indicatore_tasto.hide()
		return

	# Puliamo gli array da eventuali oggetti cancellati nel frattempo (es. bancarelle distrutte)
	npc_vicini = npc_vicini.filter(func(npc): return is_instance_valid(npc))
	objects = objects.filter(func(obj): return is_instance_valid(obj))

	var target: Node2D = null
	var testo_tasto: String = ""
	
	# Priorità 1: Gli NPC (Dialogo -> Tasto F)
	if npc_vicini.size() > 0:
		target = npc_vicini[0]
		testo_tasto = "[F]"
	# Priorità 2: Gli oggetti (Interazione -> Tasto SPAZIO)
	elif objects.size() > 0:
		target = objects[0]
		testo_tasto = "[SPAZIO]"
		
	# Se abbiamo un bersaglio valido nel raggio d'azione
	if target != null:
		indicatore_tasto.text = testo_tasto
		indicatore_tasto.show()
		
		# Effetto di galleggiamento (fluttua su e giù morbidamente)
		# Il moltiplicatore 0.005 cambia la velocità, il 5.0 cambia l'altezza
		var offset_y = -70 + sin(Time.get_ticks_msec() * 0.005) * 5.0
		
		# Posizioniamo l'indicatore centrato sopra la testa del bersaglio
		# Nota: potresti dover modificare il valore -20 (X) e -60 (Y) in base alle dimensioni dei tuoi sprite!
		indicatore_tasto.global_position = target.global_position + Vector2(-30, offset_y)
	else:
		indicatore_tasto.hide()
