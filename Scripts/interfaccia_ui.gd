extends CanvasLayer

@onready var pannello_menu: PanelContainer = $PulsanteMenu
@onready var pulsante_menu: Button = $Menu
@onready var popup_conferma_esci: ConfirmationDialog = $PulsanteMenu/PopupEsci
@onready var popup_conferma_ritorno: ConfirmationDialog = $PulsanteMenu/PopupRitorno

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and !TaccuinoGui.taccuino_aperto:
		if popup_conferma_esci.visible:
			popup_conferma_esci.hide()
			get_viewport().set_input_as_handled()
			return
		if popup_conferma_ritorno.visible:
			popup_conferma_ritorno.hide()
			get_viewport().set_input_as_handled()
			return
		pannello_menu.visible = not pannello_menu.visible
		get_tree().paused = pannello_menu.visible
		get_viewport().set_input_as_handled()
