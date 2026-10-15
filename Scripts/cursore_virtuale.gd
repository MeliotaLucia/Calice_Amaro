extends Area2D

@onready var sprite = $CanvasLayer/Sprite2D 
var velocita_max: float = 1200.0
var velocita_attuale: Vector2 = Vector2.ZERO
var ultima_posizione_camera: Vector2 = Vector2.ZERO
var camera_tracciata: bool = false

func _process(delta: float) -> void:
	if StatoGioco.input_corrente == StatoGioco.TipoInput.PC:
		sprite.visible = false
		return
	sprite.visible = true
	var direzione = Input.get_vector("sinistra", "destra", "sopra", "sotto")
	velocita_attuale = direzione * velocita_max
	global_position += velocita_attuale * delta
	var camera = get_viewport().get_camera_2d()
	if camera:
		if camera_tracciata:
			var spostamento = camera.global_position - ultima_posizione_camera
			global_position += spostamento
		
		ultima_posizione_camera = camera.global_position
		camera_tracciata = true
	else:
		camera_tracciata = false
	var viewport = get_viewport()
	var rect = viewport.get_visible_rect()
	var transform_inverso = viewport.get_canvas_transform().affine_inverse()
	var limite_alto_sinistra = transform_inverso * rect.position
	var limite_basso_destra = transform_inverso * (rect.position + rect.size)
	global_position.x = clamp(global_position.x, limite_alto_sinistra.x, limite_basso_destra.x)
	global_position.y = clamp(global_position.y, limite_alto_sinistra.y, limite_basso_destra.y)
	sprite.global_position = get_global_transform_with_canvas().origin
