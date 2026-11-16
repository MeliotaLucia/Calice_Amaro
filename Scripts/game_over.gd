extends CanvasLayer

@onready var sfondo_nero: ColorRect = $SfondoNero
@onready var testo_crisi: RichTextLabel = $TestoCrisi
@onready var btn_menu: Button = $BtnMenu

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	sfondo_nero.color.a = 0.0
	testo_crisi.visible_ratio = 0.0
	btn_menu.modulate.a = 0.0
	btn_menu.disabled = true
	
	avvia_sequenza()

func avvia_sequenza() -> void:
	var tween_nero = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_nero.tween_property(sfondo_nero, "color:a", 1.0, 2.0)
	await tween_nero.finished
	
	await get_tree().create_timer(0.5, true).timeout
	
	var tween_testo = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_testo.tween_property(testo_crisi, "visible_ratio", 1.0, 3.5)
	await tween_testo.finished
	
	await get_tree().create_timer(0.8, true).timeout
	GestoreAudio.riproduci_musica(GestoreAudio.crisiEmotiva)
	btn_menu.disabled = false
	btn_menu.grab_focus()
	var tween_btn = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_btn.tween_property(btn_menu, "modulate:a", 1.0, 1.0)

func _on_btn_menu_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	get_tree().paused = false
	StatoGioco.in_crisi_emotiva = false
	#StatoGioco.resilienza = 100
	StatoGioco.interfaccia_bloccata = false
	StatoGioco.personaggi_ascoltati_oggi.clear()
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/menu.tscn")
	queue_free()
