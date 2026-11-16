extends CanvasLayer

@onready var sfondo: ColorRect = $SfondoNero
@onready var label_pensiero: Label = $LabelPensiero
@onready var vbox: VBoxContainer = $VBoxContainer
@onready var label_titolo: Label = $VBoxContainer/LabelTitolo
@onready var btn_menu: Button = $VBoxContainer/BtnMenu
@onready var img_bancarella: TextureRect = $VBoxContainer/ImgBancarella

func _ready() -> void:
	StatoGioco.interfaccia_bloccata = true
	sfondo.modulate.a = 0.0
	label_pensiero.text = "... Ma aspetta ...\nNon ho gli ingredienti necessari per produrre il sidro, non posso vendere..."
	label_pensiero.visible_ratio = 0.0
	label_pensiero.modulate.a = 1.0
	
	vbox.visible = false
	label_titolo.visible_ratio = 0.0
	btn_menu.modulate.a = 0.0
	img_bancarella.modulate.a = 0.0
	btn_menu.disabled = true
	
	avvia_sequenza()

func avvia_sequenza() -> void:
	var tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	
	# Compare la scritta iniziale
	tween.tween_property(sfondo, "modulate:a", 1.0, 0.5)
	tween.tween_property(label_pensiero, "visible_ratio", 1.0, 3.0)
	tween.tween_interval(2.0)
	tween.tween_property(label_pensiero, "modulate:a", 0.0, 1.0)
	
	#Compare BANCAROTTA con l'icon e il pulsante
	tween.tween_callback(func(): vbox.visible = true)
	tween.tween_property(label_titolo, "visible_ratio", 1.0, 2.5).set_trans(Tween.TRANS_BACK)
	tween.tween_interval(0.5)
	tween.tween_callback(func(): GestoreAudio.riproduci_musica(GestoreAudio.bancarotta))
	tween.tween_property(img_bancarella, "modulate:a", 1.0, 1.0)
	tween.tween_property(btn_menu, "modulate:a", 1.0, 1.0)
	tween.tween_callback(func(): btn_menu.disabled = false)
	btn_menu.grab_focus()

func _on_btn_menu_pressed() -> void:
	GestoreAudio.riproduci_effetto(GestoreAudio.click)
	btn_menu.disabled = true
	StatoGioco.interfaccia_bloccata = false
	get_tree().paused = false
	visible = false
	var percorso = "user://salvataggio_slot_" + str(StatoGioco.slot_corrente) + ".json"
	if FileAccess.file_exists(percorso):
		DirAccess.remove_absolute(percorso)
	StatoGioco.reset_totale_nuova_partita()
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/menu.tscn")
