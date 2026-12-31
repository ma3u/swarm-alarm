class_name Regeln
## HIER DÜRFT IHR SCHRAUBEN: alle Zahlen, die das Spiel leichter oder schwerer machen.
## Längen in Metern, Zeiten in Sekunden, Tempo in Metern pro Sekunde.

# --- Runde ---
const RUNDEN_DAUER := 120.0
const VORSPRUNG := 6.0            # So lange warten die Insekten am Anfang in ihren Nestern.
const FUTTER_LEBEN := 100.0       # Alle Leckerbissen zusammen.
const FUTTER_BISS := 0.2          # So viel von der Bissstärke geht am Futter ab. Kleiner = das Futter hält länger.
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
		"kann": "Giftklauen", "kann_dauer": 0.6, "kann_pause": 9.0, "info": "Packt mit Giftklauen zu und lähmt die Klaue der Spinne.",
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
		"kann": "Schuppen", "kann_dauer": 3.0, "kann_pause": 8.0, "info": "Fliegt. Wirft Flügelschuppen ab, dann rutscht jeder Faden ab.",
	},
}
const REIHENFOLGE := ["ameise", "hundertfuesser", "wanze", "heuschrecke", "wespe", "motte"]
const STURZFLUG_FAKTOR := 2.3
const SPRUNG_WEITE := 4.5         # Tempo nach vorn beim Mega-Sprung.
const SPRUNG_HOEHE := 4.3         # Tempo nach oben beim Mega-Sprung.
const HELFER_ANZAHL := 2
const HELFER_DAUER := 8.0
const GIFT_WEITE := 1.5
const GIFT_DAUER := 2.0
const WOLKE_RADIUS := 0.8
const WOLKE_DAUER := 4.0
const BISS_PAUSE := 2.5
const LENKEN := 2.6               # Wie schnell Insekten Kurven fliegen.
const ZAPPELN_NOETIG := 22        # So oft tippen, um sich aus dem Kokon zu befreien.
const GEFANGEN_MAX := 8.0        # Wer so lange nicht gefressen wird, kommt frei.

# --- Verteidiger ---
const SPINNE_LEBEN := 100.0
const FRESSEN_HEILT := 25.0      # So viel Leben bringt ein gefressenes Insekt.
const FRESSEN_NAH := 0.34        # So nah muss der Kokon an den Mund.
const GIFT_SCHADEN := 6.0
const JAGT_SPINNE := 0.3         # Anteil der Computer-Insekten, die lieber die Spinne beißen.
const KRALLE_TEMPO := 1.1       # So schnell muss man schlagen.
const KRALLE_RADIUS := 0.24
const LAUF_TEMPO := 1.8          # So schnell klettert die Spinne im Netz: links, rechts, hoch und runter.
const SPINNE_ABSTAND := 1.1      # So weit ist ihr Kopf vom Netz weg.
const SPINNE_RADIUS := 2.6       # So weit klettert sie von der Mitte weg.
const SPINNE_SPRUNG := 4.3       # So weit springt sie höchstens.
const SPINNE_TIEFE := 3.0        # So weit springt sie höchstens nach vorne in den Wald.
const SPINNE_HOEHE := 0.5
const SPINNE_FLUGZEIT := 0.8
const SPINNE_SPRUNG_PAUSE := 3.0
const SEIL_DAUER := 5.0          # So lange hängt sie am Sicherheitsfaden. Danach zieht er sie von allein zurück.
const FADEN_WEITE := 5.0
const FADEN_WINKEL := 14.0       # So genau muss man zielen.
const FADEN_KRAFT := 3.6         # So stark zieht der Faden. Schneller als eine Ameise läuft.
const FADEN_DAUER := 3.0         # So lange reicht der Faden.
const FADEN_LADEN := 5.0
const BEBEN_WEITE := 2.6
const BEBEN_KRAFT := 9.0
const BEBEN_PAUSE := 8.0
const KLEBNETZ_DAUER := 3.0
const KLEBNETZ_FAKTOR := 0.3
const KLEBNETZ_PAUSE := 15.0

# --- Spielfeld ---
# Das Netz hängt senkrecht zwischen den Bäumen. Gerechnet wird aber so, als läge es flach:
# x = rechts, z = nach unten zum Waldboden, y = weg vom Netz. Auf der Seite mit großem y sitzt die Spinne,
# auf der anderen Seite ist der Wald, aus dem Wespe und Motte kommen.
const BODEN := 0.7                # Hier (auf der y-Achse) ist das Netz.
const OBEN := Vector3(0, 0, -1)   # Wo im Wald oben ist.
const WALD := Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0))      # Aufrecht, Blick durch das Netz in den Wald
const FLUG := Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0))    # Aufrecht, Blick aus dem Wald auf das Netz
const FUTTER_RADIUS := 0.17
## Die Leckerbissen im Netz: Name und Richtung in Grad (0 = geradeaus, minus = links).
const FUTTER := [["Donut", -72.0], ["Honigwabe", -144.0], ["Apfel", 0.0], ["Käse", 72.0], ["Erdbeere", 144.0]]
const FUTTER_ABSTAND := 1.3
const FELD_RADIUS := 4.2
const FELD_TIEFE := 5.5           # So weit reicht der Wald vor dem Netz für Wespe und Motte.
## Eingesponnene Beute als Deckung im Netz: x, z, Radius
const STEINE := [Vector3(-2.3, -1.6, 0.28), Vector3(2.4, -1.1, 0.3), Vector3(-2.6, 1.4, 0.27), Vector3(2.2, 2.0, 0.3), Vector3(0.3, -3.0, 0.28), Vector3(0.0, 2.8, 0.3)]

## Aus diesen Nestern kommen die Insekten: Ameisen aus einem Loch im morschen Stamm, der Hundertfüßer aus einem Spalt
## in der Rinde, die Wanze aus den Blättern, die Heuschrecke aus dem Gras, die Wespe aus dem Papiernest.
const NESTER := {
	"ameise": Vector3(-4.2, BODEN + 0.07, -0.9), "hundertfuesser": Vector3(4.15, BODEN + 0.07, 1.2), "wanze": Vector3(3.1, BODEN + 0.07, -2.75),
	"heuschrecke": Vector3(-1.5, BODEN + 0.07, 3.85), "wespe": Vector3(2.9, BODEN - 3.7, -1.2), "motte": Vector3(-2.8, BODEN - 3.7, -0.3),
}

const FARBEN := [
	Color("ffc21a"), Color("ff3d6e"), Color("38e1ff"), Color("7dff5a"),
	Color("ff8a1f"), Color("c77dff"), Color("ffffff"), Color("4d8dff"),
]

static func futter_ort(i: int) -> Vector3:
	var a := deg_to_rad(FUTTER[i][1])
	return Vector3(sin(a) * FUTTER_ABSTAND, BODEN + 0.03, -cos(a) * FUTTER_ABSTAND)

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

static func kein_futter() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(FUTTER.size())
	return f

## Echtes Wissen über die Tiere. Quellen stehen in der README.
const WISSEN := {
	"ameise": ["Ameisen legen Duftspuren. So finden die anderen den Weg zum Futter.", "Ist die Beute zu schwer, holt die Ameise Hilfe aus dem Nest.", "Diese Ameise gibt es wirklich: Streblognathus peetersi. 3D-Scan: DiNArDa (CC BY 4.0)."],
	"hundertfuesser": ["Hundertfüßer sind keine Insekten. Genau 100 Beine hat keiner: Die Zahl der Beinpaare ist fast immer ungerade.", "Die Giftklauen sind umgebaute Vorderbeine. Das haben nur Hundertfüßer."],
	"wanze": ["Stinkwanzen haben Duftdrüsen. Der Gestank schreckt Feinde ab.", "Junge Stinkwanzen stinken aus dem Rücken, erwachsene aus der Brust."],
	"heuschrecke": ["Feldheuschrecken haben ihre Ohren am Hinterleib.", "Grillen hören mit den Vorderbeinen, Feldheuschrecken mit dem Hinterleib."],
	"wespe": ["Nur weibliche Wespen haben einen Stachel. Er ist ein umgebautes Organ zum Eierlegen.", "Wespen, Bienen und Ameisen sind miteinander verwandt.", "Das Wespennest im Wald ist echt. 3D-Scan: RISD Nature Lab (CC BY 4.0)."],
	"motte": ["Motten entkommen Spinnennetzen: Ihre Schuppen bleiben kleben, die Motte rutscht heraus.", "Eine Spinne in Japan hat Spezialkleber: Er fließt unter die Schuppen und hält Motten fest.",
		"Diese Motte ist ein Wiener Nachtpfauenauge, der größte Schmetterling Europas: bis zu 16 Zentimeter breit.", "In echt fressen Nachtpfauenaugen als Falter nie. Satt fressen sich nur die Raupen.",
		"Die Motte gibt es wirklich: Saturnia pyri. 3D-Scan: Yale Peabody Museum (CC BY 4.0)."],
	"spinne": ["Spinnen sind keine Insekten: Sie haben acht Beine, Insekten sechs.", "Echte Spinnen haben keinen Stachel. Sie beißen mit zwei Giftklauen.",
		"Spinnen kauen nicht. Verdauungssaft macht die Beute flüssig, dann saugen sie sie aus.", "Radnetzspinnen fressen ihr altes Netz und machen daraus neue Seide.",
		"Springspinnen kleben vor jedem Sprung einen Faden fest. Er hilft ihnen, sicher zu landen.",
		"Die Riesenspinne gibt es wirklich, nur kleiner: King-Baboon-Vogelspinne. 3D-Scan: Auckland Museum (CC BY 4.0)."],
}

static func wissen(art: String) -> String:
	return "Wusstest du? " + WISSEN[art].pick_random()
