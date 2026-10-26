extends CanvasLayer

@onready var pannello_menu: PanelContainer = $PulsanteMenu
@onready var pulsante_menu: Button = $Menu
@onready var popup_conferma_esci: ConfirmationDialog = $PulsanteMenu/PopupEsci
@onready var popup_conferma_ritorno: ConfirmationDialog = $PulsanteMenu/PopupRitorno
@onready var pulsante_riprendi: Button = $PulsanteMenu/VBoxContainer/Riprendi
@onready var menu_bottoni: VBoxContainer = $PulsanteMenu/VBoxContainer
@onready var pannello_riepilogo: PanelContainer = $PannelloRiepilogo
@onready var imgriepilogo: TextureRect = $PannelloRiepilogo/riepilogoComandi
@onready var ritornaIndietro: Button = $PannelloRiepilogo/ritornaIndietro

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("menu_pausa") and pannello_riepilogo.visible:
		return
	if event.is_action_pressed("menu_pausa") and !TaccuinoGui.taccuino_aperto:
		_on_menu_pressed()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") and pannello_menu.visible:
		if popup_conferma_esci.visible:
			popup_conferma_esci.hide()
		elif popup_conferma_ritorno.visible:
			popup_conferma_ritorno.hide()
		else:
			_on_riprendi_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") and not pannello_menu.visible:
		if pannello_riepilogo.visible:
			pannello_riepilogo.hide()
			if ritornaIndietro.visible:
				ritornaIndietro.visible = false
			_on_menu_pressed()

func _on_menu_pressed() -> void:
	pannello_menu.visible = not pannello_menu.visible
	get_tree().paused = pannello_menu.visible
	if pannello_menu.visible:
		for bottone in menu_bottoni.get_children():
			if bottone is Button:
				if not bottone.mouse_entered.is_connected(bottone.grab_focus):
					bottone.mouse_entered.connect(bottone.grab_focus)
		for bottone in pannello_menu.get_node("VBoxContainer").get_children():
			if bottone is Button:
				if not bottone.mouse_entered.is_connected(bottone.grab_focus):
					bottone.mouse_entered.connect(bottone.grab_focus)
		var bottoni_popup = [
			popup_conferma_esci.get_ok_button(),
			popup_conferma_esci.get_cancel_button(),
			popup_conferma_ritorno.get_ok_button(),
			popup_conferma_ritorno.get_cancel_button()
		]
		for btn in bottoni_popup:
			if btn and not btn.mouse_entered.is_connected(btn.grab_focus):
				btn.mouse_entered.connect(btn.grab_focus)
		pulsante_riprendi.grab_focus()

func _on_riprendi_pressed() -> void:
	pannello_menu.visible = false
	get_tree().paused = false
	get_viewport().gui_release_focus()
	

func _on_esci_pressed() -> void:
	var avviso = _ottieni_avviso_salvataggio()
	popup_conferma_esci.dialog_text = avviso + "\nI progressi della giornata in corso andranno persi.\n\nVuoi davvero chiudere il gioco?"
	popup_conferma_esci.visible = true
	popup_conferma_esci.popup_centered()
	popup_conferma_esci.get_cancel_button().grab_focus()

func _on_ritorna_al_menu_pressed() -> void:
	var avviso = _ottieni_avviso_salvataggio()
	popup_conferma_ritorno.dialog_text = avviso + "\nI progressi della giornata in corso andranno persi.\n\nVuoi tornare al menu principale?"
	popup_conferma_ritorno.visible = true
	popup_conferma_ritorno.popup_centered()
	popup_conferma_ritorno.get_cancel_button().grab_focus()

func _on_popup_esci_confirmed() -> void:
	get_tree().paused = false
	StatoGioco.interfaccia_bloccata = false
	get_tree().quit()

func _on_popup_ritorno_confirmed() -> void:
	get_tree().paused = false
	StatoGioco.interfaccia_bloccata = false
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/menu.tscn")

func _ottieni_avviso_salvataggio() -> String:
	if StatoGioco.timestamp_ultimo_salvataggio == 0:
		return "Nessun salvataggio in corso."
		
	var tempo_attuale = int(Time.get_unix_time_from_system())
	var minuti_trascorsi = int((tempo_attuale - StatoGioco.timestamp_ultimo_salvataggio) / 60.0)
	
	if minuti_trascorsi == 0:
		return "Ultimo salvataggio: meno di un minuto."
	elif minuti_trascorsi == 1:
		return "Ultimo salvataggio: 1 minuto."
	else:
		return "Ultimo salvataggio: %d minuti." % minuti_trascorsi

func _on_tasti_pressed() -> void:
	match StatoGioco.input_corrente:
		StatoGioco.TipoInput.PC:
			imgriepilogo.texture = load("res://Assets/Images/Sfondi/RiepilogoComandi/tastiera.png")
		StatoGioco.TipoInput.XBOX:
			imgriepilogo.texture = load("res://Assets/Images/Sfondi/RiepilogoComandi/xbox.png")
		StatoGioco.TipoInput.PLAYSTATION:
			imgriepilogo.texture = load("res://Assets/Images/Sfondi/RiepilogoComandi/playstation.png")
		StatoGioco.TipoInput.NINTENDO:
			imgriepilogo.texture = load("res://Assets/Images/Sfondi/RiepilogoComandi/ninntendo.png")
	imgriepilogo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pannello_riepilogo.visible = true
	pannello_menu.visible = false
	if StatoGioco.input_corrente == StatoGioco.TipoInput.PC:
		ritornaIndietro.visible = true

func _on_ritorna_indietro_pressed() -> void:
	pannello_riepilogo.visible = false
	ritornaIndietro.visible = false
	pannello_menu.visible = true
