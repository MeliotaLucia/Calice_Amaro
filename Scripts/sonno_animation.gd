extends CanvasLayer

signal meta_sonno_raggiunta
signal risveglio_completato

@onready var sfondo_nero : ColorRect = $Sfondo_nero
@onready var nuvoletta : TextureRect = $Sfondo
@onready var z1 : Label = $Z1
@onready var z2 : Label = $Z2
@onready var z3 : Label = $Z3

func start() -> void:
	show() # Mostriamo il CanvasLayer
	
	# 1. Per evitare scatti strani, rendiamo TUTTO trasparente all'istante (Alpha a 0)
	sfondo_nero.modulate.a = 0.0
	nuvoletta.modulate.a = 0.0
	z1.modulate.a = 0.0
	z2.modulate.a = 0.0
	z3.modulate.a = 0.0
	
	# Assicuriamoci che siano visibili come nodi (solo che sono trasparenti per ora)
	sfondo_nero.visible = true
	nuvoletta.visible = true
	z1.visible = true
	z2.visible = true
	z3.visible = true
	
	parti_animazione()

func parti_animazione() -> void:
	var tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	
	# FASE 1: Dissolvenza verso il nero per coprire il gioco
	tween.tween_property(sfondo_nero, "modulate:a", 1.0, 0.5)
	
	# FASE 2: Appare la nuvoletta del sonno morbidamente
	tween.tween_property(nuvoletta, "modulate:a", 1.0, 0.5)
	
	# FASE 3: Compaiono le Z una alla volta in sequenza
	tween.tween_property(z1, "modulate:a", 1.0, 0.5)
	tween.tween_property(z2, "modulate:a", 1.0, 0.5)
	tween.tween_property(z3, "modulate:a", 1.0, 0.5)
	
	# Lasciamo tutto fermo per mezzo secondo
	tween.tween_interval(0.5)
	
	# Diciamo al letto: "Tutto coperto, cambia pure il giorno!"
	tween.tween_callback(func(): meta_sonno_raggiunta.emit())

func svegliati() -> void:
	var tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	
	# Facciamo svanire la nuvoletta e le Z TUTTE INSIEME
	tween.set_parallel(true) 
	tween.tween_property(z1, "modulate:a", 0.0, 0.5)
	tween.tween_property(z2, "modulate:a", 0.0, 0.5)
	tween.tween_property(z3, "modulate:a", 0.0, 0.5)
	tween.tween_property(nuvoletta, "modulate:a", 0.0, 0.5)
	tween.set_parallel(false) # Torniamo sequenziali per l'ultimo passaggio
	
	# Infine, togliamo lo sfondo nero rivelando Osammà nel nuovo giorno
	tween.tween_property(sfondo_nero, "modulate:a", 0.0, 0.5)
	
	# Finito tutto, nascondiamo la scena e avvisiamo il letto
	tween.tween_callback(func(): 
		hide() 
		risveglio_completato.emit()
	)
