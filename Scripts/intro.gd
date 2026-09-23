extends Node2D
@onready var animation_intro = $AnimationPlayer
var intro_saltata: bool = false

func _ready() -> void:
	animation_intro.play("fade_in")
	get_tree().create_timer(3.0).timeout.connect(_on_tempo_scaduto)

func _unhandled_input(event: InputEvent) -> void:
	# "ui_accept" sono la barra spaziatrice e l'invio
	if event.is_action_pressed("ui_accept") and not intro_saltata:
		salta_intro()

func salta_intro() -> void:
	intro_saltata = true
	animation_intro.stop()
	get_tree().create_timer(1.0).timeout.connect(start_menu_scene)

func _on_tempo_scaduto() -> void:
	if not intro_saltata:
		black_out()

func black_out():
	animation_intro.play("fade_out")
	get_tree().create_timer(3).timeout.connect(start_menu_scene)

func start_menu_scene():
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")
