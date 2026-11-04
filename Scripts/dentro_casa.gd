extends Node2D

@onready var collisione: CollisionShape2D = $zonaTutorial/collisioneTutorial

func _ready() -> void:
	if not StatoGioco.deve_fare_tutorial:
		if is_instance_valid(collisione):
			collisione.queue_free()
	else:
		collisione.disabled = false
		add_to_group("MuriTutorial")

func sblocca_uscita() -> void:
	if is_instance_valid(collisione):
		collisione.set_deferred("disabled", true)
