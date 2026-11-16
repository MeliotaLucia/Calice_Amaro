extends CanvasLayer

@onready var sfondo: TextureRect = $Background
@export var velocita_sfondo: float = 40.0
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var label_curiosita: Label = $"Curiosità"
var scorrimento_x: float = 0.0
var curiosita: Array[String] = [
	"Lo sapevi? Il sidro di mele è una delle bevande più antiche del mondo, apprezzata fin dai tempi dell'antica Grecia e di Roma.",
	"Il segreto di un buon sidro non sono solo le mele dolci. Serve un equilibrio perfetto tra mele dolci, aspre e amare.",
	"In passato, il sidro era considerato più sicuro dell'acqua grazie al suo processo di fermentazione che eliminava i batteri.",
	"Riflessione: Il 'micro-razzismo' si nasconde spesso dietro finti complimenti basati su vecchi stereotipi.",
	"Riflessione: Chiedere insistentemente 'Di dove sei veramente?' fa sentire l'altro un eterno ospite, mai a casa propria.",
	"Riflessione: Stupirsi per l'italiano perfetto di chi è cresciuto qui significa giudicare ancora l'appartenenza in base all'aspetto fisico.",
	"\"Abbiamo imparato a volare come gli uccelli, a nuotare come i pesci, ma non abbiamo imparato l’arte di vivere come fratelli\" \n\n~Martin Luther King",
	"\"Io appartengo all’unica razza che conosco, quella umana\" \n\n~Albert Einstein",
	"\"Il razzismo è la più grave minaccia dell’uomo verso l’uomo - il massimo di odio con il minimo di ragione\"\n\n~Abraham Joshua Heschel ",
]

func _ready() -> void:
	imposta_testo_animato()
	GestoreAudio.riproduci_musica(GestoreAudio.caricamento)
	avvia_caricamento()

func _process(delta: float) -> void:
	scorrimento_x -= velocita_sfondo * delta
	sfondo.position.x = fmod(scorrimento_x, sfondo.texture.get_width())

func imposta_testo_animato() -> void:
	label_curiosita.text = curiosita.pick_random()
	label_curiosita.visible_ratio = 0.0
	var tween_testo = create_tween()
	tween_testo.tween_property(label_curiosita, "visible_ratio", 1.0, 2.0)

func avvia_caricamento() -> void:
	progress_bar.value = 0
	var tween = create_tween()
	tween.tween_property(progress_bar, "value", 100.0, 5.0)
	tween.finished.connect(_on_caricamento_completato)

func _on_caricamento_completato() -> void:
	if StatoGioco.scena_destinazione != "":
		get_tree().change_scene_to_file(StatoGioco.scena_destinazione)
	else:
		get_tree().change_scene_to_file("res://Scenes/main_game.tscn")
