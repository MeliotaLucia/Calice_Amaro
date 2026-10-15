extends Camera2D

@export var passo_zoom: float = 0.1
@export var zoom_regular: float = 0.30
@export var zoom_minimo: float = 0.20
@export var zoom_massimo: float = 1.00
@export var velocita_smussamento: float = 10.0
var zoom_bersaglio: Vector2 = Vector2.ONE
var telecamera_bloccata: bool = false

func _ready() -> void:
	zoom = Vector2(zoom_minimo, zoom_minimo)
	zoom_bersaglio = zoom

func imposta_limiti_con_mappa(mappa_tile: TileMapLayer) -> void:
	if not mappa_tile:
		return
	
	var rettangolo_usato: Rect2i = mappa_tile.get_used_rect()
	var dimensione_cella: Vector2i = mappa_tile.tile_set.tile_size
	var larghezza_px: float = rettangolo_usato.size.x * dimensione_cella.x
	var altezza_px: float = rettangolo_usato.size.y * dimensione_cella.y
	var viewport: Vector2 = get_viewport_rect().size # Dimensioni della finestra di gioco
	
	# Calcola il fattore di zoom necessario per far stare tutta la mappa nella finestra
	var fattore_zoom_x: float = viewport.x / larghezza_px
	var fattore_zoom_y: float = viewport.y / altezza_px
	var zoom_adattivo: float = min(fattore_zoom_x, fattore_zoom_y)
	var e_stanza_interna: bool = zoom_adattivo >= zoom_minimo # Consideriamo stanza se la mappa è piccola
	
	if e_stanza_interna:
		telecamera_bloccata = true
		top_level = true # Si scollegano lo zoom e lo spostamento della camera dai movimenti di Osammà
		var centro_x: float = (rettangolo_usato.position.x * dimensione_cella.x) + (larghezza_px / 2.0)
		var centro_y: float = (rettangolo_usato.position.y * dimensione_cella.y) + (altezza_px / 2.0)
		global_position = Vector2(centro_x, centro_y)
		var zoom_finale: float = clamp(zoom_adattivo * 0.95, zoom_minimo, zoom_massimo)
		zoom_bersaglio = Vector2(zoom_finale, zoom_finale)
		zoom = zoom_bersaglio
		limit_left = -10000000
		limit_top = -10000000
		limit_right = 10000000
		limit_bottom = 10000000
	else:
		telecamera_bloccata = false
		top_level = false
		position = Vector2(0,-120)
		var offset_mappa: Vector2 = mappa_tile.global_position
		
		limit_left = int(offset_mappa.x + (rettangolo_usato.position.x * dimensione_cella.x))
		limit_top = int(offset_mappa.y + (rettangolo_usato.position.y * dimensione_cella.y))
		limit_right = int(offset_mappa.x + (rettangolo_usato.end.x * dimensione_cella.x))
		limit_bottom = int(offset_mappa.y + (rettangolo_usato.end.y * dimensione_cella.y))
		
		# Calcolo dello zoom minimo reale per non mostrare il vuoto grigio all'esterno, ovvero la visuale non deve essere più grande della mappa
		var zoom_min_x: float = viewport.x / larghezza_px
		var zoom_min_y: float = viewport.y / altezza_px
		var zoom_sicuro: float = max(zoom_min_x, zoom_min_y)
		var zoom_iniziale: float = max(zoom_regular, zoom_sicuro)
		zoom_bersaglio = Vector2(zoom_iniziale, zoom_iniziale)
		zoom = zoom_bersaglio

func _unhandled_input(event: InputEvent) -> void:
	if telecamera_bloccata:
		return
		
	if event.is_action_pressed("zoom_in"):
		zoom_bersaglio += Vector2(passo_zoom, passo_zoom)
	elif event.is_action_pressed("zoom_out"):
		zoom_bersaglio -= Vector2(passo_zoom, passo_zoom)
	elif event.is_action_pressed("zoom_regular"):
		zoom_bersaglio = Vector2(zoom_regular, zoom_regular)
	
	zoom_bersaglio.x = clamp(zoom_bersaglio.x, zoom_minimo, zoom_massimo)
	zoom_bersaglio.y = clamp(zoom_bersaglio.y, zoom_minimo, zoom_massimo)

func _process(delta: float) -> void:
	zoom = zoom.lerp(zoom_bersaglio, velocita_smussamento * delta)
