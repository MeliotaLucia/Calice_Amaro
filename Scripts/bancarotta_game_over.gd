extends CanvasLayer

@onready var sfondo: ColorRect = $SfondoNero
@onready var label_pensiero: Label = $LabelPensiero
@onready var vbox: VBoxContainer = $VBoxContainer
@onready var label_titolo: Label = $VBoxContainer/LabelTitolo
@onready var btn_menu: Button = $VBoxContainer/BtnMenu
@onready var img_bancarella: TextureRect = $VBoxContainer/ImgBancarella

func _ready() -> void:
	
	# 2. Reset visivo iniziale
	sfondo.modulate.a = 0.0
	label_pensiero.text = "...Ma aspetta...\nNon posso vendere, non ho abbastanza ingredienti per fare il sidro..."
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
	
	# FASE 1: Dissolvenza rapida a nero
	tween.tween_property(sfondo, "modulate:a", 1.0, 0.5)
	
	# FASE 2: Il pensiero compare lettera per lettera
	tween.tween_property(label_pensiero, "visible_ratio", 1.0, 3.0)
	tween.tween_interval(2.0) # Attesa
	
	# FASE 3: Il pensiero svanisce
	tween.tween_property(label_pensiero, "modulate:a", 0.0, 1.0)
	
	# FASE 4: Compare BANCAROTTA
	tween.tween_callback(func(): vbox.visible = true)
	tween.tween_property(label_titolo, "visible_ratio", 1.0, 2.5).set_trans(Tween.TRANS_BACK)
	
	# Aspettiamo mezzo secondo per far "sedere" la scritta BANCAROTTA prima dell'immagine
	tween.tween_interval(0.5)
	
	# FASE 5: Appare l'immagine della bancarella
	tween.tween_property(img_bancarella, "modulate:a", 1.0, 1.0)
	
	# FASE 6: Appare il tasto per tornare al menu
	tween.tween_property(btn_menu, "modulate:a", 1.0, 1.0)
	
	# FASE 7: Abilitiamo il click solo alla fine di tutto
	tween.tween_callback(func(): btn_menu.disabled = false)

func _on_btn_menu_pressed() -> void:
	btn_menu.disabled = true
	get_tree().paused = false
	visible = false
	call_deferred("queue_free")
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/menu.tscn")
