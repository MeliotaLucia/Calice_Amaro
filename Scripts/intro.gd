extends CanvasLayer

@onready var video: VideoStreamPlayer = $VideoStreamPlayer
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D
var intro_saltata: bool = false

func _ready() -> void:
	video.play()
	audio.play()
	video.finished.connect(_on_video_finished)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not intro_saltata:
		intro_saltata = true
		video.stop()
		audio.stop()
		transizione_menu()

func _on_video_finished() -> void:
	if not intro_saltata:
		transizione_menu()

func transizione_menu() -> void:
	await get_tree().create_timer(0.5).timeout
	audio.stop()
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")
