extends CanvasLayer

@onready var schermata_finale: CanvasLayer = $"."
@onready var label_resilienza: Label = $VBoxContainer/Label
@onready var ritorna: Button = $VBoxContainer/Ritorna

func _ready() -> void:
	get_tree().paused = true
	schermata_finale.visible = true 
	label_resilienza.text = "FINE DEL GIOCO\n\nResilienza totale: " + str(StatoGioco.resilienza) + " / 100"

func _on_ritorna_pressed() -> void:
	ritorna.disabled = true
	get_tree().paused = false
	visible = false
	schermata_finale.visible = false 
	var percorso = "user://salvataggio_slot_" + str(StatoGioco.slot_corrente) + ".json"
	if FileAccess.file_exists(percorso):
		DirAccess.remove_absolute(percorso)
	StatoGioco.reset_totale_nuova_partita()
	StatoGioco.vai_a_scena_con_caricamento("res://Scenes/menu.tscn")
