class_name Regeln
## HIER DÜRFT IHR SCHRAUBEN: alle Zahlen, die das Spiel leichter oder schwerer machen.
## Längen in Metern, Zeiten in Sekunden, Tempo in Metern pro Sekunde.

# --- Runde ---
const RUNDEN_DAUER := 120.0
const FUTTER_LEBEN := 100.0       # Alle Leckerbissen zusammen.
const SCHWARM_GROESSE := 4        # So viele Insekten sind es mindestens, der Rest sind Computer-Insekten.
const NEUSTART_ZEIT := 3.0        # Pause, nachdem ein Insekt erlegt wurde.

# --- Insekten ---
const ARTEN := {
	"ameise": {
		"titel": "Ameise", "fliegt": false, "tempo": 2.4, "biss": 4.0,
		"kann": "Verstärkung", "kann_dauer": 0.5, "kann_pause": 9.0, "info": "Flink. Ruft zwei Helfer, die mit angreifen.",
	},
	"hundertfuesser": {
		"titel": "Hundertfüßer", "fliegt": false, "tempo": 2.2, "biss": 7.0,
		"kann": "Giftspucke", "kann_dauer": 0.6, "kann_pause": 9.0, "info": "Spuckt Gift und lähmt das Krallenbein der Spinne.",
	},
	"wanze": {
		"titel": "Wanze", "fliegt": false, "tempo": 1.6, "biss": 10.0,
		"kann": "Stinkwolke", "kann_dauer": 4.0, "kann_pause": 10.0, "info": "Langsam, frisst viel. Die Wolke schützt vor Fangfäden.",
	},
	"heuschrecke": {
		"titel": "Heuschrecke", "fliegt": false, "tempo": 1.7, "biss": 6.0,
		"kann": "Mega-Sprung", "kann_dauer": 0.9, "kann_pause": 2.2, "info": "Springt weit und hoch über alles hinweg.",
	},
	"wespe": {
		"titel": "Wespe", "fliegt": true, "tempo": 2.8, "biss": 5.0,
		"kann": "Sturzflug", "kann_dauer": 0.8, "kann_pause": 4.0, "info": "Fliegt. Schießt im Sturzflug aufs Futter.",
	},
	"motte": {
		"titel": "Motte", "fliegt": true, "tempo": 2.3, "biss": 6.0,
		"kann": "Tarnung", "kann_dauer": 3.0, "kann_pause": 8.0, "info": "Fliegt. Wird fast unsichtbar und schleicht sich an.",
	},
}
const REIHENFOLGE := ["ameise", "hundertfuesser", "wanze", "heuschrecke", "wespe", "motte"]
const STURZFLUG_FAKTOR := 2.3
const SPRUNG_WEITE := 4.5         # Tempo nach vorn beim Mega-Sprung.
const SPRUNG_HOEHE := 4.3         # Tempo nach oben beim Mega-Sprung.
const HELFER_ANZAHL := 2
const HELFER_DAUER := 8.0
const GIFT_WEITE := 2.6
const GIFT_DAUER := 2.0
const WOLKE_RADIUS := 0.8
const WOLKE_DAUER := 4.0
const BISS_PAUSE := 1.5
const LENKEN := 2.6               # Wie schnell Insekten Kurven fliegen.
const ZAPPELN_NOETIG := 14        # So oft tippen, um sich aus dem Kokon zu befreien.
const GEFANGEN_MAX := 7.0

# --- Verteidiger ---
const KRALLE_TEMPO := 1.1       # So schnell muss man schlagen.
const KRALLE_RADIUS := 0.24
const LAUF_TEMPO := 2.0          # So schnell krabbelt die Spinne durchs Netz.
const SPINNE_RADIUS := 5.3       # So weit darf sie vom Netz weg.
const SPINNE_SPRUNG := 4.5       # So weit springt sie höchstens.
const SPINNE_HOEHE := 1.3
const SPINNE_FLUGZEIT := 0.8
const SPINNE_SPRUNG_PAUSE := 3.0
const SEIL_DAUER := 6.0          # So lange kann der Sicherheitsfaden sie zurückziehen.
const FADEN_WEITE := 4.5
const FADEN_WINKEL := 14.0       # So genau muss man zielen.
const FADEN_KRAFT := 3.6         # So stark zieht der Faden. Schneller als eine Ameise läuft.
const FADEN_DAUER := 3.0         # So lange reicht der Faden.
const FADEN_LADEN := 5.0
const BEBEN_WEITE := 3.0
const BEBEN_KRAFT := 9.0
const BEBEN_PAUSE := 8.0
const KLEBNETZ_DAUER := 3.0
const KLEBNETZ_FAKTOR := 0.3
const KLEBNETZ_PAUSE := 15.0

# --- Spielfeld ---
const BODEN := 0.7                # Höhe des Waldbodens. In der Brille etwa Hüfthöhe.
const FUTTER_RADIUS := 0.17
## Die Leckerbissen im Netz: Name und Richtung in Grad (0 = geradeaus, minus = links).
const FUTTER := [["Donut", -72.0], ["Honigwabe", -144.0], ["Apfel", 0.0], ["Käse", 72.0], ["Erdbeere", 144.0]]
const FUTTER_ABSTAND := 1.6
const FELD_RADIUS := 6.5
const FELD_HOEHE := 3.2
## Steine als Deckung: x, z, Radius
const STEINE := [Vector3(-1.9, -2.0, 0.34), Vector3(2.0, -2.3, 0.4), Vector3(1.0, -4.8, 0.45), Vector3(-3.4, 0.2, 0.4),
	Vector3(3.3, 0.5, 0.36), Vector3(-1.7, 2.5, 0.42), Vector3(1.8, 2.7, 0.36), Vector3(-3.6, -3.2, 0.5), Vector3(3.9, -3.0, 0.5)]

const FARBEN := [
	Color("ffc21a"), Color("ff3d6e"), Color("38e1ff"), Color("7dff5a"),
	Color("ff8a1f"), Color("c77dff"), Color("ffffff"), Color("4d8dff"),
]

static func futter_ort(i: int) -> Vector3:
	var a := deg_to_rad(FUTTER[i][1])
	return Vector3(sin(a) * FUTTER_ABSTAND, BODEN + 0.14, -cos(a) * FUTTER_ABSTAND)

## Nummer des nächsten Leckerbissens, von dem noch etwas übrig ist. -1, wenn alles weg ist.
static func naechstes_futter(p: Vector3, reste: PackedFloat32Array) -> int:
	var best := -1
	for i in FUTTER.size():
		if reste[i] > 0.0 and (best < 0 or p.distance_to(futter_ort(i)) < p.distance_to(futter_ort(best))):
			best = i
	return best

static func volles_futter() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(FUTTER.size())
	f.fill(FUTTER_LEBEN / FUTTER.size())
	return f
