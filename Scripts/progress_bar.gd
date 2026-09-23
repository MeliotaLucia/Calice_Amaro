extends ProgressBar
@onready var progress_bar: ProgressBar = $"."

func _ready() -> void:
	avvia_caricamento()

func avvia_caricamento() -> void:
	progress_bar.value = 0
	var tween = create_tween()
	tween.tween_property(progress_bar, "value", 100.0, 3.0)
	tween.finished.connect(_on_caricamento_completato)

func _on_caricamento_completato() -> void:
	if StatoGioco.scena_destinazione != "":
		get_tree().change_scene_to_file(StatoGioco.scena_destinazione)
	else:
		get_tree().change_scene_to_file("res://Scenes/main_game.tscn")
