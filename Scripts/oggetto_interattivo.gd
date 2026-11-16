extends Area2D
class_name OggettoInterattivo

@export var id_dialogo: String = "frigo"

func interagisci() -> void:
	if name.to_lower().contains("cespuglio"):
		StatoGioco.cespuglio_corrente = name
	var risorsa_oggetti = load("res://Assets/Dialogues/oggetti.dialogue")
	DialogueManager.show_dialogue_balloon(risorsa_oggetti, id_dialogo)
