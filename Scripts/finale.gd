extends CanvasLayer

@onready var immagine_sfondo: TextureRect = $ImmagineSfondo
@onready var sfumatura_nera: ColorRect = $SfumaturaNera
@onready var label_fine: Label = $LabelFine

func _ready() -> void:
	GestoreAudio.riproduci_musica(GestoreAudio.finale)
	sfumatura_nera.modulate.a = 1.0
	label_fine.modulate.a = 0.0
	imposta_immagine_finale()
	var tween = create_tween()
	tween.tween_property(sfumatura_nera, "modulate:a", 0.0, 2.0)
	tween.tween_callback(avvia_dialogo)

func imposta_immagine_finale() -> void:
	var res = StatoGioco.resilienza
	if res >= 85:
		immagine_sfondo.texture = load("res://Assets/Images/Sfondi/finale_positivo.png")
	elif res >= 50:
		immagine_sfondo.texture = load("res://Assets/Images/Sfondi/finale_neutro_pos.png")
	elif res >= 25:
		immagine_sfondo.texture = load("res://Assets/Images/Sfondi/finale_neutro_neg.png")
	else:
		immagine_sfondo.texture = load("res://Assets/Images/Sfondi/finale_negativo.png")

func avvia_dialogo() -> void:
	var risorsa_finale = load("res://Assets/Dialogues/finale.dialogue")
	DialogueManager.dialogue_ended.connect(_on_dialogo_finito, CONNECT_ONE_SHOT)
	DialogueManager.show_dialogue_balloon(risorsa_finale, "inizio")

func _on_dialogo_finito(_resource: DialogueResource) -> void:
	var tween = create_tween()
	tween.tween_property(sfumatura_nera, "modulate:a", 1.0, 2.0)
	tween.tween_property(label_fine, "modulate:a", 1.0, 1.5)
	tween.tween_interval(3.0) 
	tween.tween_callback(concludi_gioco)

func concludi_gioco() -> void:
	var percorso = "user://salvataggio_slot_" + str(StatoGioco.slot_corrente) + ".json"
	if FileAccess.file_exists(percorso):
		DirAccess.remove_absolute(percorso)
	StatoGioco.reset_totale_nuova_partita()
	StatoGioco.mostra_crediti_all_avvio = true
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/menu.tscn")
