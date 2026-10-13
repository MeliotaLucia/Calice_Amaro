extends CanvasLayer

signal meta_sonno_raggiunta
signal risveglio_completato
@onready var sfondo_nero : ColorRect = $Sfondo_nero
@onready var nuvoletta : TextureRect = $Sfondo
@onready var z1 : Label = $Z1
@onready var z2 : Label = $Z2
@onready var z3 : Label = $Z3

func start() -> void:
	show()
	sfondo_nero.modulate.a = 0.0
	nuvoletta.modulate.a = 0.0
	z1.modulate.a = 0.0
	z2.modulate.a = 0.0
	z3.modulate.a = 0.0
	
	sfondo_nero.visible = true
	nuvoletta.visible = true
	z1.visible = true
	z2.visible = true
	z3.visible = true
	
	parti_animazione()

func parti_animazione() -> void:
	var tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(sfondo_nero, "modulate:a", 1.0, 0.5)
	tween.tween_property(nuvoletta, "modulate:a", 1.0, 0.5)
	tween.tween_property(z1, "modulate:a", 1.0, 0.5)
	tween.tween_property(z2, "modulate:a", 1.0, 0.5)
	tween.tween_property(z3, "modulate:a", 1.0, 0.5)
	tween.tween_interval(0.5)
	tween.tween_callback(func(): meta_sonno_raggiunta.emit())

func svegliati() -> void:
	var tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_parallel(true) 
	tween.tween_property(z1, "modulate:a", 0.0, 0.5)
	tween.tween_property(z2, "modulate:a", 0.0, 0.5)
	tween.tween_property(z3, "modulate:a", 0.0, 0.5)
	tween.tween_property(nuvoletta, "modulate:a", 0.0, 0.5)
	tween.set_parallel(false)
	tween.tween_property(sfondo_nero, "modulate:a", 0.0, 0.5)
	tween.tween_callback(func(): 
		hide() 
		risveglio_completato.emit()
	)
