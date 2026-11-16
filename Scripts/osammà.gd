extends CharacterBody2D

@onready var animatedSprite2D: AnimatedSprite2D = $AnimatedSprite2D
@onready var chat_box: Area2D = $ChatBox
@onready var camera_2d: Camera2D = $Camera2D
@onready var indicatore_tasto: Label = $IndicatoreTasto

var SPEED = 1500.0
var correndo: bool = false
var last_direction: Vector2 = Vector2.DOWN
var chatbox_offset: Vector2
var npc_vicini: Array[CharacterBody2D] = []
var objects: Array[Node2D] = []
var sta_parlando: bool = false
var npc_con_cui_sto_parlando: Node2D = null
var limite_min: Vector2 = Vector2(-INF, -INF)
var limite_max: Vector2 = Vector2(INF, INF)
var layer_mappa: Array[TileMapLayer] = []
var tempo_passo: float = 0.0
const RITARDO_PASSO = 0.35 #serve per velocizzare o rallentare i passi
const SCENA_GAME_OVER = preload("res://Scenes/gameOver.tscn")

func sta_correndo(corre: bool) -> int:
	if corre:
		return 2500
	else:
		return 1500

func ferma_corsa() -> void:
	correndo = false
	SPEED = sta_correndo(correndo)

#DA CANCELLARE ALLA FINE; SERVE SOLO PER AVERE LA POSIZIONE QUANDO CLICCO P e mo anche la n per sapere la resilienza è da togliere eh
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_P:
		print("Coordinate attuali: Vector2", global_position)
		print("Arrotondato: Vector2", global_position.round())
	if event is InputEventKey and event.pressed and event.keycode == KEY_N:
		print(StatoGioco.resilienza)
		
	if event.is_action_pressed("corsa"):
		correndo = not correndo
		SPEED = sta_correndo(correndo)

	if event.is_action_pressed("chat"):
		chat()
		
	if event.is_action_pressed("interagisci"):
		if sta_parlando:
			return
		npc_vicini = npc_vicini.filter(func(npc): return is_instance_valid(npc))
		objects = objects.filter(func(obj): return is_instance_valid(obj))
		if objects.size() > 0:
			var target = objects[0]
			if target.has_method("interagisci"):
				if StatoGioco.deve_fare_tutorial and target.name.to_lower().begins_with("bancarella"):
					return 
				ferma_corsa()
				indicatore_tasto.hide()
				target.interagisci()
				return
			for figlio in target.get_children():
				if figlio.has_method("interagisci"):
					if StatoGioco.deve_fare_tutorial and target.name.to_lower().begins_with("bancarella"):
						return
					ferma_corsa()
					indicatore_tasto.hide()
					figlio.interagisci()
					return
		var aree = chat_box.get_overlapping_areas()
		for area in aree:
			if area.has_method("interagisci"):
				ferma_corsa()
				indicatore_tasto.hide()
				area.interagisci()
				return

func imposta_limiti_camera(mappa_tile: TileMapLayer) -> void:
	if camera_2d and mappa_tile:
		camera_2d.imposta_limiti_con_mappa(mappa_tile)
		var rettangolo: Rect2i = mappa_tile.get_used_rect()
		var dimensione_cella: Vector2i = mappa_tile.tile_set.tile_size
		var offset_mappa: Vector2 = mappa_tile.global_position
		limite_min = offset_mappa + Vector2(rettangolo.position.x * dimensione_cella.x, rettangolo.position.y * dimensione_cella.y)
		limite_max = offset_mappa + Vector2(rettangolo.end.x * dimensione_cella.x, rettangolo.end.y * dimensione_cella.y)

func _ready() -> void:
	indicatore_tasto.hide()
	chatbox_offset = chat_box.position
	chat_box.monitoring = true
	DialogueManager.dialogue_started.connect(_on_dialogo_iniziato)
	DialogueManager.dialogue_ended.connect(_on_dialogo_finito)
	StatoGioco.player = self
	aggiorna_outfit()

func _physics_process(_delta: float) -> void:
	if sta_parlando:
		velocity = Vector2.ZERO
		move_and_slide()
		process_animation()
		indicatore_tasto.hide()
		return
		
	if StatoGioco.interfaccia_bloccata:
		velocity = Vector2.ZERO
		process_animation()
		move_and_slide()
		indicatore_tasto.hide()
		return
		
	process_movement()
	process_animation()
	move_and_slide()
	var margine_sinistro: float = 120.0
	var margine_destro: float = 120.0
	var margine_alto: float = 475.0 # Valore basso o negativo per far salire di più la testa
	var margine_basso: float = 10.0
	position.x = clamp(position.x, limite_min.x + margine_sinistro, limite_max.x - margine_destro)
	position.y = clamp(position.y, limite_min.y + margine_alto, limite_max.y - margine_basso)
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
	if velocity != Vector2.ZERO: # non è fermo 
		play_animation("run", last_direction)
		tempo_passo -= get_process_delta_time()
		if tempo_passo <= 0:
			suona_passo()
			tempo_passo = RITARDO_PASSO / (1.5 if correndo else 1.0) 
	else:
		play_animation("idle", last_direction)
		tempo_passo = 0.0

func play_animation(prefix: String, direction: Vector2) -> void:
	if abs(direction.x) > abs(direction.y):
		animatedSprite2D.flip_h = direction.x < 0
		animatedSprite2D.play(prefix + "_right")
	else:
		if direction.y < 0:
			animatedSprite2D.play(prefix + "_up")
		elif direction.y > 0:
			animatedSprite2D.play(prefix + "_down")

func update_chat_box_offset() -> void:
	if abs(last_direction.x) > abs(last_direction.y):
		if last_direction.x > 0:
			chat_box.position = Vector2(88, -30) # destra
		else:
			chat_box.position = Vector2(-88, -30) # sinistra
	else:
		if last_direction.y > 0:
			chat_box.position = Vector2(0, 60) # sotto
		else:
			chat_box.position = Vector2(0, -60) # sopra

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
		"letto", "casa", "bancarella","oggetto":
			if not objects.has(body):
				objects.append(body)

func _on_chat_box_area_entered(area: Area2D) -> void:
	if area.name.to_lower().begins_with("oggetto"):
		if not objects.has(area):
			objects.append(area)

func _on_chat_box_area_exited(area: Area2D) -> void:
	if area.name.to_lower().begins_with("oggetto"):
		if objects.has(area):
			objects.erase(area)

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
	elif nome_min.begins_with("oggetto"): 
		return "oggetto"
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
		"letto", "casa", "bancarella", "oggetto":
			if objects.has(body):
				objects.erase(body)

func _on_dialogo_iniziato(_resource: DialogueResource) -> void:
	if not is_inside_tree():
		return
	
	indicatore_tasto.hide()
	StatoGioco.interfaccia_bloccata = true
	ferma_corsa()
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
	StatoGioco.interfaccia_bloccata = false
	
	if npc_con_cui_sto_parlando != null:
		if npc_con_cui_sto_parlando.has_method("finisci_parlare"):
			npc_con_cui_sto_parlando.finisci_parlare()
		npc_con_cui_sto_parlando = null

func avvia_crisi_emotiva() -> void:
	GestoreAudio.ferma_musica()
	sta_parlando = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	indicatore_tasto.hide()
	if has_node("AnimatedSprite2D"):
		animatedSprite2D.stop()
		animatedSprite2D.frame = 0
	
	var go_instance = SCENA_GAME_OVER.instantiate()
	get_tree().root.add_child(go_instance)

# Con indicatore intendo il tasto che il player deve cliccare quando sta interagendo 
func gestisci_indicatore() -> void:
	if sta_parlando or StatoGioco.interfaccia_bloccata:
		indicatore_tasto.hide()
		return

	npc_vicini = npc_vicini.filter(func(npc): return is_instance_valid(npc))
	objects = objects.filter(func(obj): return is_instance_valid(obj))

	var target: Node2D = null
	var tasto_parla: String = ""
	var tasto_interagisci: String = ""
	var testo_tasto: String = ""
	
	match StatoGioco.input_corrente:
		StatoGioco.TipoInput.PC:
			tasto_parla = "[F]"
			tasto_interagisci = "[␣]"
		StatoGioco.TipoInput.XBOX:
			tasto_parla = "(X)"
			tasto_interagisci = "(A)"
		StatoGioco.TipoInput.PLAYSTATION:
			tasto_parla = "(▢)"
			tasto_interagisci = "(✖)"
		StatoGioco.TipoInput.NINTENDO:
			tasto_parla = "(Y)"
			tasto_interagisci = "(B)"
	
	var aree_vicine = chat_box.get_overlapping_areas()
	
	if npc_vicini.size() > 0:
		target = npc_vicini[0]
		if target.name.to_lower() == "chatbox" and target.owner != null:
			target = target.owner
		testo_tasto = tasto_parla + " - Parla"
		
	elif aree_vicine.size() > 0 or objects.size() > 0:
		if aree_vicine.size() > 0:
			target = aree_vicine[0]
		else:
			target = objects[0]
			
		if (target.name.to_lower() == "porta" or target.name.to_lower() == "entrata") and target.get_parent() != null:
			target = target.get_parent()
			
		if target.name.begins_with("casa"):
			testo_tasto = tasto_interagisci + " - Entra"
		elif target.name.begins_with("letto"):
			testo_tasto = tasto_interagisci + " - Dormi"
		elif target.name.begins_with("Bancarella"):
			testo_tasto = tasto_interagisci + " - Vendi"
		elif target.name.to_lower().begins_with("oggetto"):
			testo_tasto = tasto_interagisci + " - Esamina"
		
	if target != null and not sta_parlando:
		indicatore_tasto.text = testo_tasto
		indicatore_tasto.reset_size()
		indicatore_tasto.show()
		
		var altezza_indicatore: int = -580 
		if target.name.begins_with("Bancarella"):
			altezza_indicatore = -500
		elif target.name.begins_with("casa"):
			altezza_indicatore = -260
		elif target.name.begins_with("letto"):
			altezza_indicatore = -550
		elif target.name.to_lower().begins_with("oggetto"):
			altezza_indicatore = -300
		var offset_x = -(indicatore_tasto.size.x / 2.0)
		var offset_y = altezza_indicatore + sin(Time.get_ticks_msec() * 0.005) * 5.0
		
		indicatore_tasto.global_position = target.global_position + Vector2(offset_x, offset_y)
	else:
		indicatore_tasto.hide()

func aggiorna_outfit() -> void:
	var percorso_frames = ""
	match StatoGioco.outfit_corrente:
		"uno": percorso_frames = "res://Assets/Themes/osamma_uno.tres"
		"due": percorso_frames = "res://Assets/Themes/osamma_due.tres"
		"tre": percorso_frames = "res://Assets/Themes/osamma_tre.tres"
		"quattro": percorso_frames = "res://Assets/Themes/osamma_quattro.tres"
		
	if ResourceLoader.exists(percorso_frames):
		animatedSprite2D.sprite_frames = load(percorso_frames)
		play_animation("idle", last_direction)
	else:
		printerr("Impossibile caricare l'outfit di Osammà: ", percorso_frames)

func _aggiorna_layer_mappa() -> void:
	layer_mappa.clear()
	if get_parent():
		for figlio in get_parent().get_children():
			_cerca_tilemap_ricorsivo(figlio)

func _cerca_tilemap_ricorsivo(nodo: Node) -> void:
	if nodo is TileMapLayer:
		layer_mappa.append(nodo)
	for figlio in nodo.get_children():
		_cerca_tilemap_ricorsivo(figlio)

func ottieni_terreno_attuale() -> String:
	layer_mappa = layer_mappa.filter(func(layer): return is_instance_valid(layer))
	if layer_mappa.is_empty():
		_aggiorna_layer_mappa()
		layer_mappa = layer_mappa.filter(func(layer): return is_instance_valid(layer))
	var posizione_piedi = global_position
	for i in range(layer_mappa.size() - 1, -1, -1):
		var layer = layer_mappa[i]
		if is_instance_valid(layer): 
			var tile_pos = layer.local_to_map(layer.to_local(posizione_piedi))
			var tile_data = layer.get_cell_tile_data(tile_pos)
			if tile_data:
				var terreno = tile_data.get_custom_data("tipo_pavimento")
				if terreno and terreno != "":
					return terreno
	return "pietra"

func suona_passo() -> void:
	var terreno = ottieni_terreno_attuale()
	match terreno:
		"legno":
			GestoreAudio.riproduci_effetto(GestoreAudio.walkWood)
		"erba":
			GestoreAudio.riproduci_effetto(GestoreAudio.walkGrass)
		"mattonella":
			GestoreAudio.riproduci_effetto(GestoreAudio.walkTile)
		"pietra", _:
			GestoreAudio.riproduci_effetto(GestoreAudio.walkRock)
