extends Camera2D

@export var passo_zoom: float = 0.1
@export var zoom_minimo: float = 0.5
@export var zoom_massimo: float = 2.5
@export var velocita_smussamento: float = 10.0

var zoom_bersaglio: Vector2 = Vector2.ONE

func _ready() -> void:
	zoom = Vector2(zoom_minimo, zoom_minimo)
	zoom_bersaglio = zoom

# Questa funzione verrà chiamata da main_game!
func imposta_limiti_con_mappa(mappa_tile: TileMapLayer) -> void:
	if not mappa_tile:
		return
	
	var rettangolo_usato: Rect2i = mappa_tile.get_used_rect()
	var dimensione_cella: Vector2i = mappa_tile.tile_set.tile_size
	
	limit_left = rettangolo_usato.position.x * dimensione_cella.x
	limit_top = rettangolo_usato.position.y * dimensione_cella.y
	limit_right = rettangolo_usato.end.x * dimensione_cella.x
	limit_bottom = rettangolo_usato.end.y * dimensione_cella.y

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("zoom_in"):
		zoom_bersaglio += Vector2(passo_zoom, passo_zoom)
	elif event.is_action_pressed("zoom_out"):
		zoom_bersaglio -= Vector2(passo_zoom, passo_zoom)
	
	zoom_bersaglio.x = clamp(zoom_bersaglio.x, zoom_minimo, zoom_massimo)
	zoom_bersaglio.y = clamp(zoom_bersaglio.y, zoom_minimo, zoom_massimo)

func _process(delta: float) -> void:
	zoom = zoom.lerp(zoom_bersaglio, velocita_smussamento * delta)
