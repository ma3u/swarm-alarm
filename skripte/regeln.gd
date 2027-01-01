class_name Regeln
## HIER DÜRFT IHR SCHRAUBEN: alle Zahlen, die das Spiel leichter oder schwerer machen.
## Längen in Metern, Zeiten in Sekunden, Tempo in Metern pro Sekunde.

# --- Runde ---
## Die Insekten stehlen die Schätze aus dem Netz und tragen sie auf dem Rücken in ihren Bau.
## Sind alle fünf weg, hat die Spinne verloren. Ist vorher die Zeit um, hat sie gewonnen.
const RUNDEN_DAUER := 300.0
const VORSPRUNG := 6.0            # So lange warten die Insekten am Anfang in ihren Nestern.
const SCHATZ_FEST := 20.0         # So fest klebt ein Schatz im Netz. Jeder Knabberbiss löst ihn um "biss".
const KNABBER_TAKT := 0.45        # So schnell folgen die Knabberbisse aufeinander.
const TRAGE_TEMPO := 0.5          # Mit einem Schatz auf dem Rücken ist man nur halb so schnell.
const TRAGE_HILFE := 0.9          # Ameisen mit Helfern sind auch beladen fast so schnell wie sonst.
const HEIM_NAH := 0.65            # So nah muss man an den Bau heran.
const SCHWARM_GROESSE := 4        # So viele Insekten sind es mindestens, der Rest sind Computer-Insekten.
const SPRUCH_PAUSE := 7.0         # So lange sind die Computer-Insekten nach einem Spruch still.
const NEUSTART_ZEIT := 3.0        # So lange dauert es, bis ein erwischtes Insekt wieder aus seinem Bau kommt.

# --- Ausgleich: Damit es für Kleine und Große, für wenige und viele spannend bleibt ---
## Jeder hat ein Können von 0 (ganz neu) bis 1 (Profi). Man wählt eine Stufe, danach passt es sich nach jeder Runde an.
const KOENNEN := [["Neu hier", "New here"], ["Geübt", "Skilled"], ["Profi", "Pro"]]
const KOENNEN_WERT := [0.15, 0.5, 0.85]
## So stark hilft oder bremst das Können. 1.0 heißt: ganz neu ist es anderthalb Mal so leicht, als Profi anderthalb Mal so schwer.
const HILFE_BISS := 2.8           # Knabbern: Zu viert braucht eine Hornisse etwa 1,6, 3,2 oder 6,3 Sekunden
const HILFE_TRAGEN := 0.8         # Tempo mit Beute
const HILFE_TREFFER := 1.4        # Wie genau Klaue und Faden treffen müssen
const HILFE_ZAPPELN := 1.6        # Wie oft man tippen muss
const HILFE_NEUSTART := 1.0       # Wie lange man wartet
const HILFE_SPINNE := 1.0         # Dasselbe für die Spinne: Zielen, Treffen und Aufladen
## Eine neue Spinne muss erst lernen, wohin sie schauen und greifen soll. Diese Hilfe wirkt nur unter "Geübt" und wächst, je mehr Runden sie verliert.
const NEU_HILFE := 0.5            # Zielen, Aufladen und wie fest die Schätze kleben
const NEU_TRAGEN := 0.7           # So viel langsamer schleppen die Diebe, dann kann man sie noch einholen.
const NEU_EILIG := 0.8            # Sind die Diebe viel zu schnell, schleppen sie noch langsamer.
const NEU_AUSGLEICH := 0.3        # Und die übrigen Schätze kleben dann noch fester.
const NEU_COMPUTER := 2.0         # Computer-Insekten knabbern dann nur noch gemütlich.
const NEU_VORSPRUNG := 4.0        # So viele Sekunden mehr hat sie, um sich umzusehen.
const NEU_NACHEINANDER := 12.0    # Computer-Insekten kommen dann einzeln, so viele Sekunden nacheinander.
const NEU_LERNEN := 2.5           # Nach einer verlorenen Runde kommt die Hilfe für die Spinne so viel schneller.
const SPINNE_KOENNEN_MIN := -0.2
const SCHUTZ := 2.0              # So lange kann die Spinne ein frisch geschlüpftes Insekt nicht erwischen.
const HILFE_SCHUTZ := 2.0         # Neue haben länger Schutz.
const PECH_HILFE := 0.12          # Bei jedem Erwischtwerden ohne Beute wird es sofort so viel leichter ...
const PECH_MAX := 3               # ... aber höchstens so oft.
const LERNEN_TEAM := 0.06         # So viel ändert ein Sieg oder eine Niederlage das Können.
const LERNEN_SELBST := 0.05       # So viel ändert es sich, wenn man besser oder schlechter war als die anderen.
const LERNEN_TROST := 1.8         # Hilfe kommt so viel schneller als Strenge.
## Wer fliegt, kommt der Spinne leicht davon. Dafür trägt er schwerer. Langsame Krabbler sind dafür beim Tragen stark.
const TRAGE_ART := {"wespe": 0.55, "motte": 0.7, "walker": 1.5, "minotaurus": 1.6, "heuschrecke": 1.7, "eichelbohrer": 1.4, "wanze": 1.2, "hundertfuesser": 1.3}
## Für 0, 1, 2 ... echte Mitspieler: So viel fester kleben die Schätze. Nur ein wenig, denn langes Knabbern ist langweilig.
const FEST_JE_SPIELER := [1.0, 1.0, 1.3, 1.6, 1.8, 2.0, 2.2, 2.3, 2.4]
## Dafür trägt man gegen viele Mitspieler langsamer: Da wird man gejagt, das ist spannend.
const TRAGE_JE_SPIELER := [1.0, 1.0, 0.88, 0.76, 0.65, 0.48, 0.34, 0.3, 0.28]
const TRAGE_MIN := 0.22           # Aber niemand schleicht nur noch.
const KNABBER_BISSE_MIN := 3      # So viele Bisse braucht jeder mindestens, damit die Spinne reagieren kann.
const LADEN_JE_SPIELER := 0.12    # So viel schneller lädt die Spinne für jeden Mitspieler nach dem ersten.
const TEMPO_AUSGLEICH := 0.5      # Liegen die Diebe weit vorn, kleben die übrigen Schätze fester, liegen sie zurück, lockerer.

## Zuschauen macht niemandem Spaß: Beim Warten und beim Schutz bekommen Neue Hilfe, aber Profis keinen Nachteil.
static func trost(koennen: float, kraft: float) -> float:
	return maxf(1.0, hilfe(koennen, kraft))

## Größer als 1: hilft. Kleiner als 1: bremst. In der Mitte (0.5) ist es genau 1.
static func hilfe(koennen: float, kraft: float) -> float:
	return pow(2.0, (0.5 - koennen) * kraft)

static func stufe(koennen: float) -> int:
	return clampi(int(koennen * 3.0), 0, 2)

## "Geübt ●●○"
static func koennen_text(koennen: float) -> String:
	var s := stufe(koennen)
	return Sprache.w(KOENNEN[s]) + " " + "●".repeat(s + 1) + "○".repeat(2 - s)

static func zappeln_noetig(koennen: float, spinnen_art: String) -> int:
	return maxi(4, roundi(ZAPPELN_NOETIG * spinne(spinnen_art, "halten") / hilfe(koennen, HILFE_ZAPPELN)))

static func trage_tempo(art: String, koennen: float, mit_helfern: bool, last := 1.0) -> float:
	return maxf(TRAGE_MIN, last * (TRAGE_HILFE if mit_helfern else minf(TRAGE_HILFE, TRAGE_TEMPO * TRAGE_ART.get(art, 1.0) * hilfe(koennen, HILFE_TRAGEN))))

# --- Insekten ---
## Texte stehen immer doppelt da: erst Deutsch, dann Englisch.
const ARTEN := {
	"sandlaeufer": {
		"titel": ["Feld-Sandlaufkäfer", "Green Tiger Beetle"], "fliegt": false, "tempo": 2.6, "biss": 5.0,
		"kann": ["Blitzlauf", "Sprint"], "kann_dauer": 1.0, "kann_pause": 4.0,
		"info": ["Rennt so schnell, dass ihm alles vor den Augen verschwimmt.", "Runs so fast that everything turns into a blur."],
	},
	"walker": {
		"titel": ["Walker", "Pine Chafer"], "fliegt": false, "tempo": 1.9, "biss": 7.0,
		"kann": ["Zirpen", "Screech"], "kann_dauer": 0.8, "kann_pause": 10.0,
		"info": ["Selten! Zirpt so laut, dass die Spinne ihre Beute loslässt.", "Rare! Screeches so loudly that the spider drops its catch."],
	},
	"minotaurus": {
		"titel": ["Minotauruskäfer", "Minotaur Beetle"], "fliegt": false, "tempo": 1.9, "biss": 7.0,
		"kann": ["Hornstoß", "Horn Charge"], "kann_dauer": 1.4, "kann_pause": 6.0,
		"info": ["Stürmt mit drei Hörnern los. Die Klaue der Spinne prallt ab.", "Charges with three horns. The spider's claw bounces off."],
	},
	"eichelbohrer": {
		"titel": ["Eichelbohrer", "Acorn Weevil"], "fliegt": false, "tempo": 1.7, "biss": 5.0,
		"kann": ["Bohren", "Drill"], "kann_dauer": 5.0, "kann_pause": 9.0,
		"info": ["Bohrt mit dem langen Rüssel. So löst er Schätze dreimal so schnell.", "Drills with its long snout and frees treasures three times as fast."],
	},
	"ameise": {
		"titel": ["Streblognathus-Ameise", "Streblognathus Ant"], "fliegt": false, "tempo": 2.4, "biss": 4.0,
		"kann": ["Verstärkung", "Call Friends"], "kann_dauer": 0.5, "kann_pause": 9.0,
		"info": ["Flink. Ruft zwei Helfer, dann trägt sie Schätze viel schneller.", "Quick. Calls two helpers and carries treasures much faster."],
	},
	"hundertfuesser": {
		"titel": ["Rotkopf-Hundertfüßer", "Red-headed Centipede"], "fliegt": false, "tempo": 2.2, "biss": 7.0,
		"kann": ["Giftklauen", "Venom Claws"], "kann_dauer": 0.6, "kann_pause": 9.0,
		"info": ["Packt mit Giftklauen zu und lähmt die Klaue der Spinne.", "Grabs with venom claws and numbs the spider's claw."],
	},
	"wanze": {
		"titel": ["Gelbfleckige Stinkwanze", "Yellow-spotted Stink Bug"], "fliegt": false, "tempo": 1.6, "biss": 10.0,
		"kann": ["Stinkwolke", "Stink Cloud"], "kann_dauer": 4.0, "kann_pause": 10.0,
		"info": ["Langsam, löst Schätze aber schnell. Die Wolke hält Fäden ab.", "Slow, but frees treasures fast. Its cloud keeps threads away."],
	},
	"heuschrecke": {
		"titel": ["Wanderheuschrecke", "Migratory Locust"], "fliegt": false, "tempo": 1.7, "biss": 6.0,
		"kann": ["Mega-Sprung", "Mega Jump"], "kann_dauer": 0.9, "kann_pause": 2.2,
		"info": ["Springt weit und hoch über alles hinweg.", "Leaps far and high over everything."],
	},
	"wespe": {
		"titel": ["Japanische Riesenhornisse", "Japanese Giant Hornet"], "fliegt": true, "tempo": 2.8, "biss": 5.0,
		"kann": ["Sturzflug", "Dive"], "kann_dauer": 0.8, "kann_pause": 4.0,
		"info": ["Fliegt. Schießt im Sturzflug zum Schatz und zurück.", "Flies. Dives to the treasure and back."],
	},
	"motte": {
		"titel": ["Wiener Nachtpfauenauge", "Giant Peacock Moth"], "fliegt": true, "tempo": 2.3, "biss": 6.0,
		"kann": ["Schuppen", "Scales"], "kann_dauer": 3.0, "kann_pause": 8.0,
		"info": ["Fliegt. Wirft Flügelschuppen ab, dann rutscht jeder Faden ab.", "Flies. Sheds wing scales, so every thread slips off."],
	},
}
## Der wissenschaftliche Name. Genau dieses Tier zeigt der Scan.
const LATEIN := {"sandlaeufer": "Cicindela campestris", "walker": "Polyphylla fullo", "minotaurus": "Typhaeus typhoeus", "eichelbohrer": "Curculio", "ameise": "Streblognathus peetersi", "hundertfuesser": "Scolopendra mutilans", "wanze": "Erthesina fullo", "heuschrecke": "Locusta migratoria", "wespe": "Vespa mandarinia japonica", "motte": "Saturnia pyri"}
const REIHENFOLGE := ["sandlaeufer", "walker", "minotaurus", "eichelbohrer", "ameise", "hundertfuesser", "wanze", "heuschrecke", "wespe", "motte"]
const SCHNELL := ["wespe", "sandlaeufer"]      # Ihre Fähigkeit ist ein Tempo-Schub.
const BOHR_FAKTOR := 3.0          # So viel mehr zählt jeder Biss beim Bohren.
const HORN_SCHUB := 6.0           # Tempo nach vorn beim Hornstoß.
const HORN_TAUB := 1.0            # So lange ist die Klaue taub, wenn sie auf die Hörner trifft.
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

# --- Spinnen zum Aussuchen ---
## Die Zahlen sind Malnehmer: 1.5 heißt anderthalb Mal so viel, 0.5 die Hälfte. Was fehlt, bleibt normal.
const SPINNEN := {
	"baboon": {
		"titel": ["Königs-Vogelspinne", "King Baboon Spider"], "x": ["Klebnetz", "Sticky web"],
		"info": ["Die Starke: Bebt ihr Netz, fallen die Insekten betäubt auf den Boden.", "The strong one: when its web quakes, insects drop to the ground, stunned."],
		"beben_weite": 1.1, "beben_kraft": 1.25, "beben_pause": 2.2,
	},
	"pfau": {
		"titel": ["Pfauenspinne", "Peacock Spider"], "x": ["Tanz", "Dance"],
		"info": ["Die Tänzerin: Wenn sie tanzt, verlieben sich alle im Netz und bleiben stehen.", "The dancer: when it dances, everyone in the web falls in love and stops."],
		"sprung_pause": 0.4, "sprung_weite": 1.2, "lauf": 1.2, "klebnetz_pause": 0.8,
	},
	"rinde": {
		"titel": ["Darwins Rindenspinne", "Darwin's Bark Spider"], "x": ["Klebnetz", "Sticky web"],
		"info": ["Die Weberin: Schießt mehrere Fäden und fängt bis zu drei Insekten auf einmal.", "The weaver: shoots several threads and catches up to three insects at once."],
		"faden_weite": 1.4, "faden_dauer": 1.5, "faden_kraft": 1.15, "faden_anzahl": 3.0,
	},
	"spei": {
		"titel": ["Speispinne", "Spitting Spider"], "x": ["Klebnetz", "Sticky web"],
		"info": ["Die Schützin: Spuckt ihr Klebnetz doppelt so oft.", "The shooter: spits its sticky web twice as often."],
		"klebnetz_pause": 0.45, "lauf": 0.9,
	},
	"bola": {
		"titel": ["Bolaspinne", "Bolas Spider"], "x": ["Klebnetz", "Sticky web"],
		"info": ["Die Lassowerferin: Hält ihre Beute am längsten fest, sogar Motten.", "The lasso thrower: holds its prey the longest, even moths."],
		"halten": 1.8, "faden_dauer": 1.8, "faden_kraft": 1.4, "faden_weite": 1.2,
	},
}
const SPINNEN_FOLGE := ["baboon", "pfau", "rinde", "spei", "bola"]

static func spinne(art: String, was: String) -> float:
	return SPINNEN[art].get(was, 1.0)

# --- Verteidiger ---
const SPINNE_LEBEN := 100.0
const SPINNE_BENOMMEN := 5.0      # Bei null Leben ist die Spinne so lange benommen: kein Faden, keine Klaue.
const FRESSEN_HEILT := 25.0      # So viel Leben bringt ein gefressenes Insekt.
const FRESSEN_NAH := 0.34        # So nah muss der Kokon an den Mund.
const GIFT_SCHADEN := 6.0
const JAGT_SPINNE := 0.3         # Anteil der Computer-Insekten, die lieber die Spinne ablenken und beißen.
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
const FAEDEN_HOECHSTENS := 3      # Mehr Fäden auf einmal schießt keine Spinne.
const FADEN_FAECHER := 40.0      # So weit auseinander dürfen die Fäden von Darwins Rindenspinne treffen.
const BETAEUBT_DAUER := 3.0      # Beben der Königs-Vogelspinne: So lange fallen und liegen die Insekten.
const VERLIEBT_DAUER := 3.0      # Tanz der Pfauenspinne: So lange bleiben alle im Netz stehen.
const VERLIEBT_TIEFE := 1.5      # So weit vor dem Netz sehen auch Flieger den Tanz.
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
## Die Schätze der Spinne im Netz: Name und Richtung in Grad (0 = geradeaus, minus = links).
const FUTTER := [["Donut", -72.0], ["Honigwabe", -144.0], ["Apfel", 0.0], ["Käse", 72.0], ["Erdbeere", 144.0]]
const SCHATZ := [["Donut", "Doughnut"], ["Honigwabe", "Honeycomb"], ["Apfel", "Apple"], ["Käse", "Cheese"], ["Erdbeere", "Strawberry"]]
const SCHATZ_WEN := ["den Donut", "die Honigwabe", "den Apfel", "den Käse", "die Erdbeere"]
const FUTTER_ABSTAND := 1.3
const FELD_RADIUS := 4.2
const WALDBODEN := 4.55           # So tief unten ist der Waldboden (z-Achse).
const FELD_TIEFE := 5.5           # So weit reicht der Wald vor dem Netz für Wespe und Motte.
## Eingesponnene Beute als Deckung im Netz: x, z, Radius
const STEINE := [Vector3(-2.3, -1.6, 0.28), Vector3(2.4, -1.1, 0.3), Vector3(-2.6, 1.4, 0.27), Vector3(2.2, 2.0, 0.3), Vector3(0.3, -3.0, 0.28), Vector3(0.0, 2.8, 0.3)]

## Aus diesen Nestern kommen die Insekten: Ameisen aus einem Loch im morschen Stamm, der Hundertfüßer aus einem Spalt
## in der Rinde, die Wanze und der Eichelbohrer aus den Blättern, Heuschrecke, Sandlaufkäfer und Minotauruskäfer vom Waldboden,
## der Walker vom Kiefernstamm, die Wespe aus dem Papiernest.
## Alle Nester liegen außerhalb des Netzes: Es hört bei NETZ_RADIUS auf, von dort halten es Fäden an Stämmen und Ästen.
const NETZ_RADIUS := 3.75
const NESTER := {
	"sandlaeufer": Vector3(1.7, BODEN + 0.07, 3.7), "walker": Vector3(4.2, BODEN + 0.07, -0.9), "minotaurus": Vector3(0.2, BODEN + 0.07, 4.5), "eichelbohrer": Vector3(-3.15, BODEN + 0.07, -3.15),
	"ameise": Vector3(-4.2, BODEN + 0.07, -0.9), "hundertfuesser": Vector3(4.15, BODEN + 0.07, 1.2), "wanze": Vector3(3.3, BODEN + 0.07, -2.95),
	"heuschrecke": Vector3(-1.5, BODEN + 0.07, 3.85), "wespe": Vector3(2.9, BODEN - 3.7, -1.2), "motte": Vector3(-2.8, BODEN - 3.7, -0.3),
}

const FARBEN := [
	Color("ffc21a"), Color("ff3d6e"), Color("38e1ff"), Color("7dff5a"),
	Color("ff8a1f"), Color("c77dff"), Color("ffffff"), Color("4d8dff"),
]

static func futter_ort(i: int) -> Vector3:
	var a := deg_to_rad(FUTTER[i][1])
	return Vector3(sin(a) * FUTTER_ABSTAND, BODEN + 0.03, -cos(a) * FUTTER_ABSTAND)

## "den Donut" oder "the doughnut"
static func schatz_wen(i: int) -> String:
	return Sprache.t(SCHATZ_WEN[i], "the " + SCHATZ[i][1].to_lower())

## Dorthin muss ein Insekt seinen Schatz bringen.
static func bau_ort(art: String) -> Vector3:
	return NESTER[art]

## Bei Fliegern zählt auch, wie tief der Bau im Wald liegt.
static func am_bau(art: String, p: Vector3) -> bool:
	var d := p - bau_ort(art)
	return d.length() < HEIM_NAH + 0.2 if ARTEN[art]["fliegt"] else Vector2(d.x, d.z).length() < HEIM_NAH

## Nah genug zum Knabbern? Dann die Nummer des Schatzes, sonst -1.
static func am_schatz(p: Vector3, reste: PackedFloat32Array) -> int:
	var f := naechstes_futter(p, reste)
	return f if f >= 0 and p.distance_to(futter_ort(f)) < FUTTER_RADIUS + 0.13 else -1

## Nummer des nächsten Schatzes, der noch im Netz klebt. -1, wenn keiner mehr da ist.
static func naechstes_futter(p: Vector3, reste: PackedFloat32Array) -> int:
	var best := -1
	for i in FUTTER.size():
		if reste[i] > 0.0 and (best < 0 or p.distance_to(futter_ort(i)) < p.distance_to(futter_ort(best))):
			best = i
	return best

static func volles_futter() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(FUTTER.size())
	f.fill(SCHATZ_FEST)
	return f

static func kein_futter() -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(FUTTER.size())
	return f

## Echtes Wissen über die Tiere, Deutsch und Englisch. Quellen stehen in der README.
const WISSEN := {
	"sandlaeufer": [
		["Sandlaufkäfer rennen so schnell, dass sie dabei nichts mehr sehen. Zum Zielen halten sie kurz an.", "Tiger beetles run so fast that they go blind for a moment. They stop to take aim again."],
		["Ein Sandlaufkäfer aus Amerika schafft in einer Sekunde etwa 54 Mal seine eigene Länge.", "One American tiger beetle covers about 54 times its own length in a single second."],
		["Das hier ist ein Feld-Sandlaufkäfer: Cicindela campestris. 3D-Scan: DiNArDa (CC BY 4.0).", "This is a green tiger beetle: Cicindela campestris. 3D scan: DiNArDa (CC BY 4.0)."]],
	"walker": [
		["Der Walker ist selten. In Deutschland gilt er als gefährdet.", "The pine chafer is rare. In Germany it is listed as vulnerable."],
		["Die Männchen haben riesige Fächer an den Fühlern.", "The males carry huge fans on their antennae."],
		["Fasst man einen Walker an, zirpt er laut.", "Touch a pine chafer and it screeches loudly."],
		["Diesen Käfer gibt es wirklich: Polyphylla fullo. 3D-Scan: DiNArDa (CC BY 4.0).", "This beetle is real: Polyphylla fullo. 3D scan: DiNArDa (CC BY 4.0)."]],
	"minotaurus": [
		["Nur die Männchen haben drei Hörner. Damit kämpfen sie gegeneinander.", "Only the males have three horns. They use them to fight each other."],
		["Minotauruskäfer graben Gänge, die bis zu anderthalb Meter tief sind.", "Minotaur beetles dig tunnels up to one and a half metres deep."],
		["Diesen Käfer gibt es wirklich: Typhaeus typhoeus. 3D-Scan: DiNArDa (CC BY 4.0).", "This beetle is real: Typhaeus typhoeus. 3D scan: DiNArDa (CC BY 4.0)."]],
	"eichelbohrer": [
		["Das Weibchen bohrt mit dem Rüssel Löcher in Eicheln und legt seine Eier hinein.", "The female drills holes into acorns with her snout and lays her eggs inside."],
		["Beim Weibchen ist der Rüssel fast so lang wie der ganze Körper.", "The female's snout is almost as long as her whole body."],
		["Diesen Käfer gibt es wirklich: Curculio. 3D-Scan: Peter_TR (CC BY 4.0).", "This beetle is real: Curculio. 3D scan: Peter_TR (CC BY 4.0)."]],
	"ameise": [
		["Bei dieser Ameise gibt es keine Königin. Die Arbeiterinnen kämpfen darum, wer die Eier legen darf.", "This ant has no queen. The workers compete to decide who lays the eggs."],
		["Streblognathus-Ameisen leben in Südafrika. Ihre Arbeiterinnen gehören zu den größten in ganz Afrika.", "Streblognathus ants live in South Africa. Their workers are among the largest in all of Africa."],
		["Viele andere Ameisen legen Duftspuren. So finden alle den Weg zum Futter.", "Many other ants lay scent trails. That is how everyone finds the way to the food."],
		["Diese Ameise gibt es wirklich: Streblognathus peetersi. 3D-Scan: DiNArDa (CC BY 4.0).", "This ant is real: Streblognathus peetersi. 3D scan: DiNArDa (CC BY 4.0)."]],
	"hundertfuesser": [
		["Hundertfüßer sind keine Insekten. Genau 100 Beine hat keiner: Die Zahl der Beinpaare ist fast immer ungerade.", "Centipedes are not insects. None has exactly 100 legs: the number of leg pairs is almost always odd."],
		["Die Giftklauen sind umgebaute Vorderbeine. Das haben nur Hundertfüßer.", "The venom claws are modified front legs. Only centipedes have them."],
		["Der Rotkopf-Hundertfüßer lebt in Ostasien und wird etwa 20 Zentimeter lang.", "The red-headed centipede lives in East Asia and grows to about 20 centimetres."]],
	"wanze": [
		["Stinkwanzen haben Duftdrüsen. Der Gestank schreckt Feinde ab.", "Stink bugs have scent glands. The smell scares enemies away."],
		["Junge Stinkwanzen stinken aus dem Rücken, erwachsene aus der Brust.", "Young stink bugs stink from their backs, adults from their chests."],
		["Die Gelbfleckige Stinkwanze kommt aus Asien. Den Winter verbringt sie oft unter Baumrinde.", "The yellow-spotted stink bug comes from Asia. It often spends the winter under tree bark."]],
	"heuschrecke": [
		["Feldheuschrecken haben ihre Ohren am Hinterleib.", "Grasshoppers have their ears on their abdomen."],
		["Grillen hören mit den Vorderbeinen, Feldheuschrecken mit dem Hinterleib.", "Crickets hear with their front legs, grasshoppers with their abdomen."],
		["Allein ist die Wanderheuschrecke scheu. Im Gedränge verwandelt sie sich und zieht im Schwarm los.", "Alone, the migratory locust is shy. In a crowd it changes and sets off in a swarm."]],
	"wespe": [
		["Nur weibliche Wespen haben einen Stachel. Er ist ein umgebautes Organ zum Eierlegen.", "Only female wasps have a stinger. It is a modified egg-laying organ."],
		["Die Asiatische Riesenhornisse ist die größte Hornisse der Welt. Königinnen werden bis zu 5 Zentimeter lang.", "The Asian giant hornet is the largest hornet in the world. Queens grow up to 5 centimetres long."],
		["Japanische Honigbienen wehren sich: Sie hüllen die Hornisse in eine Kugel aus Bienen und erhitzen sie auf 47 Grad.", "Japanese honey bees fight back: they wrap the hornet in a ball of bees and heat it to 47 degrees Celsius."],
		["Das Wespennest im Wald ist echt. 3D-Scan: RISD Nature Lab (CC BY 4.0).", "The wasp nest in the forest is real. 3D scan: RISD Nature Lab (CC BY 4.0)."]],
	"motte": [
		["Motten entkommen Spinnennetzen: Ihre Schuppen bleiben kleben, die Motte rutscht heraus.", "Moths escape from spider webs: their scales stick, and the moth slips out."],
		["Eine Spinne in Japan hat Spezialkleber: Er fließt unter die Schuppen und hält Motten fest.", "A spider in Japan has special glue: it flows under the scales and holds moths tight."],
		["Diese Motte ist ein Wiener Nachtpfauenauge, der größte Schmetterling Europas: bis zu 16 Zentimeter breit.", "This moth is a giant peacock moth, the largest in Europe: up to 16 centimetres wide."],
		["In echt fressen Nachtpfauenaugen als Falter nie. Satt fressen sich nur die Raupen.", "Real adult peacock moths never eat. Only the caterpillars do."],
		["Die Motte gibt es wirklich: Saturnia pyri. 3D-Scan: Yale Peabody Museum (CC BY 4.0).", "This moth is real: Saturnia pyri. 3D scan: Yale Peabody Museum (CC BY 4.0)."]],
	"spinne": [
		["Spinnen sind keine Insekten: Sie haben acht Beine, Insekten sechs.", "Spiders are not insects: they have eight legs, insects have six."],
		["Echte Spinnen haben keinen Stachel. Sie beißen mit zwei Giftklauen.", "Real spiders have no stinger. They bite with two fangs."],
		["Spinnen kauen nicht. Verdauungssaft macht die Beute flüssig, dann saugen sie sie aus.", "Spiders do not chew. Digestive juice turns prey to liquid, then they drink it."],
		["Radnetzspinnen fressen ihr altes Netz und machen daraus neue Seide.", "Orb-weaving spiders eat their old web and make new silk from it."],
		["Springspinnen kleben vor jedem Sprung einen Faden fest. Er hilft ihnen, sicher zu landen.", "Jumping spiders attach a thread before every jump. It helps them land safely."]],
	"baboon": [
		["Die Königs-Vogelspinne lebt in tiefen Höhlen, die sie selbst gräbt.", "The king baboon spider lives in deep burrows that it digs itself."],
		["Diese Spinne gibt es wirklich, nur kleiner. 3D-Scan: Auckland Museum (CC BY 4.0).", "This spider is real, just smaller. 3D scan: Auckland Museum (CC BY 4.0)."]],
	"pfau": [
		["Echte Pfauenspinnen sind nur etwa fünf Millimeter groß.", "Real peacock spiders are only about five millimetres long."],
		["Das Männchen tanzt und zeigt dabei seinen bunten Hinterleib, um ein Weibchen zu beeindrucken.", "The male dances and shows off his colourful abdomen to impress a female."]],
	"rinde": [
		["Darwins Rindenspinne spinnt die zäheste Seide, die man kennt.", "Darwin's bark spider spins the toughest silk known."],
		["Ihre Haltefäden werden bis zu 25 Meter lang. So hängt ihr Netz sogar über Flüssen.", "Its anchor threads are up to 25 metres long. So its web can even hang across rivers."]],
	"spei": [
		["Die Speispinne spuckt klebrige Seide im Zickzack auf ihre Beute.", "The spitting spider shoots sticky silk at its prey in a zigzag."],
		["Der Kleber fliegt mit bis zu 28 Metern pro Sekunde. Das ist so schnell wie ein Auto auf der Autobahn.", "The glue flies at up to 28 metres per second. That is as fast as a car on the motorway."]],
	"bola": [
		["Die Bolaspinne baut kein Fangnetz. Sie schwingt einen Faden mit einer Klebekugel am Ende.", "The bolas spider does not build a web to catch prey. It swings a thread with a sticky ball at the end."],
		["Bolaspinnen duften wie ein Mottenweibchen. So locken sie die Männchen an.", "Bolas spiders smell like a female moth. That is how they attract the males."]],
}

static func wissen(art: String) -> String:
	return Sprache.t("Wusstest du? ", "Did you know? ") + Sprache.w(WISSEN[art].pick_random())
