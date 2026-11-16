extends Node

@onready var player_musica: AudioStreamPlayer = $PlayerMusica
@onready var player_effetti: AudioStreamPlayer = $PlayerEffetti

# --- MUSICHE ---
var bancarotta = preload("res://Assets/Audio/Musica/bancarotta.mp3")
var caricamento = preload("res://Assets/Audio/Musica/caricamento.mp3")
var crisiEmotiva = preload("res://Assets/Audio/Musica/crisiEmotiva.mp3")
var gameplay = preload("res://Assets/Audio/Musica/gameplayNormale.mp3")
var dorme = preload("res://Assets/Audio/Musica/mentreDorme.mp3")
var menuPrincipale = preload("res://Assets/Audio/Musica/menuPrincipale.mp3")
var minigiochi = preload("res://Assets/Audio/Musica/minigiochi.mp3")
var riepilogo = preload("res://Assets/Audio/Musica/riepilogoSettimana.mp3")
var vendita = preload("res://Assets/Audio/Musica/vendita.mp3")
var finale = preload("res://Assets/Audio/Musica/finale.mp3")

# --- EFFETTI SONORI ---
var lowResilienza = preload("res://Assets/Audio/EffettiSonori/abbassamentoResilienza.mp3")
var walkWood = preload("res://Assets/Audio/EffettiSonori/camminareSulLegno.mp3")
var walkRock = preload("res://Assets/Audio/EffettiSonori/camminareSullaPietra.mp3")
var walkTile = preload("res://Assets/Audio/EffettiSonori/camminareSuMattonella.mp3")
var walkGrass = preload("res://Assets/Audio/EffettiSonori/camminareSulPrato.mp3")
var click = preload("res://Assets/Audio/EffettiSonori/click.mp3") # ogni volta che si clicca un pulsante
var shopBell1 = preload("res://Assets/Audio/EffettiSonori/shopBell1.mp3") # entrata negozio Viola
var shopBell2 = preload("res://Assets/Audio/EffettiSonori/shopBell2.mp3") # entrata negozio Gaia
var shopBell3 = preload("res://Assets/Audio/EffettiSonori/shopBell3.mp3") # entrata negozio Mario
var entrataMon = preload("res://Assets/Audio/EffettiSonori/soldiDentroVendita.mp3")
var uscitaMon = preload("res://Assets/Audio/EffettiSonori/soldiSpesiIngredienti.mp3")
var talk = preload("res://Assets/Audio/EffettiSonori/talk.mp3")

# Funzioni di riproduzione
func riproduci_musica(traccia: AudioStream) -> void:
	if player_musica.stream == traccia and player_musica.playing:
		return 
	player_musica.stream = traccia
	player_musica.play()

func ferma_musica() -> void:
	player_musica.stop()

func riproduci_effetto(suono: AudioStream, volume_extra: float = 0.0, pitch_scale: float = 1.0) -> void:
	var nuovo_player = AudioStreamPlayer.new()
	nuovo_player.stream = suono
	nuovo_player.bus = "Effetti"
	nuovo_player.volume_db = volume_extra 
	nuovo_player.pitch_scale = pitch_scale
	nuovo_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(nuovo_player)
	nuovo_player.finished.connect(nuovo_player.queue_free)
	nuovo_player.play()
