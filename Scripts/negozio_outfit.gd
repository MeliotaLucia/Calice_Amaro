extends CanvasLayer

@onready var btn_outfit_1: Button = $PanelContainer/HBoxContainer/VBoxContainer/BtnOutfit1
@onready var btn_outfit_2: Button = $PanelContainer/HBoxContainer/VBoxContainer2/BtnOutfit2
@onready var btn_outfit_3: Button = $PanelContainer/HBoxContainer/VBoxContainer3/BtnOutfit3
@onready var btn_outfit_4: Button = $PanelContainer/HBoxContainer/VBoxContainer4/BtnOutfit4
@onready var btn_indietro: Button = $PanelContainer/MarginContainer/Indietro
@onready var tex_outfit_1: TextureRect = $PanelContainer/HBoxContainer/VBoxContainer/Outfit1
@onready var tex_outfit_2: TextureRect = $PanelContainer/HBoxContainer/VBoxContainer2/Outfit2
@onready var tex_outfit_3: TextureRect = $PanelContainer/HBoxContainer/VBoxContainer3/Outfit3
@onready var tex_outfit_4: TextureRect = $PanelContainer/HBoxContainer/VBoxContainer4/Outfit4
@onready var attenzione_soldi: AcceptDialog = $PanelContainer/AttenzioneSoldi
@onready var conferma_acquisto: ConfirmationDialog = $PanelContainer/ConfermaAcquisto
@onready var conferma_conferma_acquisto: ConfirmationDialog = $PanelContainer/ConfermaConfermaAcquisto
@onready var gia_indossato: AcceptDialog = $PanelContainer/GiaIndossato

var outfit_in_sospeso: String = ""
var ultimo_bottone_premuto: Button = null

func _ready() -> void:
	StatoGioco.negozio_aperto = true
	aggiorna_ui()
	btn_outfit_1.grab_focus()
	attenzione_soldi.get_ok_button().add_theme_font_size_override("font_size", 16)
	conferma_acquisto.get_cancel_button().add_theme_font_size_override("font_size", 16)
	conferma_acquisto.get_ok_button().add_theme_font_size_override("font_size", 16)
	conferma_conferma_acquisto.get_cancel_button().add_theme_font_size_override("font_size", 16)
	conferma_conferma_acquisto.get_ok_button().add_theme_font_size_override("font_size", 16)
	gia_indossato.get_ok_button().add_theme_font_size_override("font_size", 16)
	btn_outfit_1.pressed.connect(_gestisci_click_outfit.bind("uno", btn_outfit_1))
	btn_outfit_2.pressed.connect(_gestisci_click_outfit.bind("due", btn_outfit_2))
	btn_outfit_3.pressed.connect(_gestisci_click_outfit.bind("tre", btn_outfit_3))
	btn_outfit_4.pressed.connect(_gestisci_click_outfit.bind("quattro", btn_outfit_4))
	btn_indietro.pressed.connect(_chiudi_negozio)
	
	conferma_acquisto.confirmed.connect(_esegui_acquisto)
	conferma_acquisto.canceled.connect(_ridai_focus)
	conferma_conferma_acquisto.confirmed.connect(_esegui_acquisto)
	conferma_conferma_acquisto.canceled.connect(_ridai_focus)
	attenzione_soldi.confirmed.connect(_ridai_focus)
	gia_indossato.confirmed.connect(_ridai_focus)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and non_ci_sono_popup_aperti():
		_chiudi_negozio()

func non_ci_sono_popup_aperti() -> bool:
	return not (attenzione_soldi.visible or conferma_acquisto.visible or gia_indossato.visible or conferma_conferma_acquisto.visible)

func aggiorna_ui() -> void:
	_imposta_stato_bottone(btn_outfit_1, tex_outfit_1, "uno")
	_imposta_stato_bottone(btn_outfit_2, tex_outfit_2, "due")
	_imposta_stato_bottone(btn_outfit_3, tex_outfit_3, "tre")
	_imposta_stato_bottone(btn_outfit_4, tex_outfit_4, "quattro")

#func _imposta_stato_bottone(bottone: Button, texture: TextureRect, nome_outfit: String) -> void:
#	if StatoGioco.outfit_sbloccati.has(nome_outfit):
#		if StatoGioco.outfit_corrente == nome_outfit:
#			bottone.text = "ATTUALE"
#			texture.modulate.a = 1.0
#		else:
#			bottone.text = "INDOSSA"
#			texture.modulate.a = 1.0
#	else:
#		bottone.text = "ACQUISTA"
#		texture.modulate.a = 0.5

func _imposta_stato_bottone(bottone: Button, texture: TextureRect, nome_outfit: String) -> void:
	var colore_outfit: Color = Color.WHITE
	match nome_outfit:
		"uno": colore_outfit = Color.WHITE
		"due": colore_outfit = Color(0.5, 1.0, 0.5)
		"tre": colore_outfit = Color(0.5, 0.5, 1.0)
		"quattro": colore_outfit = Color(1.0, 0.5, 0.5)
	
	if StatoGioco.outfit_sbloccati.has(nome_outfit):
		if StatoGioco.outfit_corrente == nome_outfit:
			bottone.text = "ATTUALE"
			colore_outfit.a = 1.0 
		else:
			bottone.text = "INDOSSA"
			colore_outfit.a = 1.0 
	else:
		bottone.text = "ACQUISTA"
		colore_outfit.a = 0.5 
		
	texture.modulate = colore_outfit

func _gestisci_click_outfit(nome_outfit: String, bottone_premuto: Button) -> void:
	ultimo_bottone_premuto = bottone_premuto
	if StatoGioco.outfit_sbloccati.has(nome_outfit):
		if StatoGioco.outfit_corrente == nome_outfit:
			gia_indossato.popup_centered()
		else:
			StatoGioco.outfit_corrente = nome_outfit
			if StatoGioco.player and StatoGioco.player.has_method("aggiorna_outfit"):
				StatoGioco.player.aggiorna_outfit()
			aggiorna_ui()
	else:
		outfit_in_sospeso = nome_outfit
		if StatoGioco.monete < 100.0:
			attenzione_soldi.popup_centered()
		elif StatoGioco.monete < 128.99:
			conferma_conferma_acquisto.popup_centered()
		else:
			conferma_acquisto.popup_centered()

func _esegui_acquisto() -> void:
	if StatoGioco.spendi(100.0):
		StatoGioco.outfit_sbloccati.append(outfit_in_sospeso)
		StatoGioco.outfit_corrente = outfit_in_sospeso
		if StatoGioco.player and StatoGioco.player.has_method("aggiorna_outfit"):
			StatoGioco.player.aggiorna_outfit()
		aggiorna_ui()
		_ridai_focus()
	else:
		attenzione_soldi.popup_centered()

func _ridai_focus() -> void:
	if is_instance_valid(ultimo_bottone_premuto):
		ultimo_bottone_premuto.grab_focus()
	else:
		btn_outfit_1.grab_focus()

func _chiudi_negozio() -> void:
	StatoGioco.negozio_aperto = false
	get_tree().paused = false
	StatoGioco.interfaccia_bloccata = false
	queue_free()
