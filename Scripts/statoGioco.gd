extends Node

var personaggi_ascoltati_oggi: Array = []
enum Giorni {
	LUNEDI,
	MARTEDI,
	MERCOLEDI,
	GIOVEDI,
	VENERDI,
	SABATO,
	DOMENICA
}
var giorno_corrente = Giorni.LUNEDI
enum Settimana {
	PRIMA,
	SECONDA,
	TERZA,
	QUARTA
}
var settimana_corrente = Settimana.PRIMA

func ottieni_momento_attuale() -> String:
	var stringa_giorno = ""
	match giorno_corrente:
		Giorni.LUNEDI: stringa_giorno = "LUNEDI"
		Giorni.MARTEDI: stringa_giorno = "MARTEDI"
		Giorni.MERCOLEDI: stringa_giorno = "MERCOLEDI"
		Giorni.GIOVEDI: stringa_giorno = "GIOVEDI"
		Giorni.VENERDI: stringa_giorno = "VENERDI"
		Giorni.SABATO: stringa_giorno = "SABATO"
		Giorni.DOMENICA: stringa_giorno = "DOMENICA"
	if settimana_corrente == Settimana.PRIMA:
		return stringa_giorno + "_1"
	else:
		return stringa_giorno + "_2"

func avanza_giorno() -> void:
	giorno_corrente += 1
	personaggi_ascoltati_oggi.clear()

func avanza_settimana() -> void:
	settimana_corrente += 1
	
func is_DOMENICA() -> bool:
	return giorno_corrente == Giorni.DOMENICA
