class_name Testmodus
extends RefCounted
## Testmodus auf der Quest: Ein Mensch spielt die Spinne. Die KI spielt Mitspieler nach, die unterschiedlich gut sind.
## Nach jeder Runde prüft sie, ob es fair und spannend war. Nach drei Runden gibt es ein Gesamturteil.

const PLAN := [2, 4, 6]                              # So viele Mitspieler sind in Runde 1, 2 und 3 dabei
const LEUTE := [0.15, 0.85, 0.5]                     # Reihum: ein kleines Kind, ein Profi, jemand mit Übung
const DATEI := "user://testlauf.jsonl"
const GEFUEHL := [["zu schwer", "too hard"], ["genau richtig", "just right"], ["zu leicht", "too easy"]]
# Ab hier zieht die Prüfung Punkte ab
const KURZ := 90.0                # So schnell darf keine Runde vorbei sein
const RAUS_MAX := 0.45            # Niemand soll fast die halbe Runde nur zuschauen
const ERWISCHT_MAX := 8.0         # So oft in der Minute erwischt zu werden macht keinen Spaß

var v: Verteidiger
var runde := 0
var ergebnisse := []
var gefuehl := 1
var _leute := {}                  # nr -> Was dieser Mitspieler erlebt hat
var _benommen := 0.0
var _koennen_vorher := 0.5

# ---------- So spielt die KI einen Menschen nach ----------
## t.ki = 1: zielt genau und trödelt nie. t.ki = 0: läuft Schlangenlinien und schaut sich oft um.
static func spielen(s: Verteidiger, t: Verteidiger.Tier, dt: float) -> void:
	t.laune += dt
	var ziel := Regeln.bau_ort(t.b.art) if t.ladung >= 0 else Regeln.futter_ort(maxi(0, Regeln.naechstes_futter(t.b.pos, s.reste)))
	var lenk := t.b.lenk_zu(ziel)
	var wackeln := (sin(t.laune * 2.1) + 0.6 * sin(t.laune * 3.7)) * (1.0 - t.ki)
	lenk = lenk + Vector2(wackeln, wackeln * 0.4) if t.b.fliegt() else lenk.rotated(wackeln * 1.1)
	if fmod(t.laune, 5.0) < 2.2 * (1.0 - t.ki):
		lenk = Vector2.ZERO
	var flott := lerpf(0.6, 1.0, t.ki)
	t.lenk = lenk
	t.b.schritt(dt, lenk * flott, s._faktor() * (flott if t.b.fliegt() else 1.0), (Regeln.STURZFLUG_FAKTOR if t.b.art in Regeln.SCHNELL and t.wirkt > 0.0 else 1.0) * s._trage_tempo(t))
	if s.phase == Verteidiger.SPIEL and t.kann_pause <= 0.0 and t.b.pos.distance_to(ziel) < 2.5 and randf() < dt * t.ki:
		s._faehigkeit(t)

## Tippt sich frei wie ein Mensch: Kleine langsam, Große schnell.
static func tippen(s: Verteidiger, t: Verteidiger.Tier, dt: float) -> void:
	if randf() < 6.0 * lerpf(0.4, 1.0, t.ki) * dt:
		t.zappeln += 1
		if t.zappeln >= Regeln.zappeln_noetig(s._gerade(t), s.spinnen_art):
			s._befreien(t)

# ---------- Ablauf ----------
func beginnen(spinne: Verteidiger) -> void:
	v = spinne
	_koennen_vorher = v.koennen
	aufstellen()

func beenden() -> void:
	_weg()
	v.koennen = _koennen_vorher
	v._auffuellen()

## Nächste Runde. Nach der letzten fängt die Reihe von vorn an.
func weiter() -> void:
	runde += 1
	if runde >= PLAN.size():
		runde = 0
		ergebnisse.clear()
	aufstellen()

func _weg() -> void:
	for t: Verteidiger.Tier in v.tiere.values():
		if t.ki >= 0.0:
			v._entfernen(t)

## Echte iPhones zählen mit, die KI füllt nur auf.
func aufstellen() -> void:
	_weg()
	gefuehl = 1
	var arten := Regeln.REIHENFOLGE.duplicate()
	arten.shuffle()
	for i in maxi(0, PLAN[runde] - v._menschen()):
		var t := v._neues_tier(arten[i % arten.size()], "KI %d" % (i + 1), 0, i % Regeln.FARBEN.size())
		t.koennen = LEUTE[i % LEUTE.size()]
		t.ki = clampf(t.koennen + randf_range(-0.1, 0.1), 0.0, 1.0)
		v._modell_dazu(t)
		t.zustand = Verteidiger.TOT          # _start() weckt sie
		t.uhr = INF
		t.modell.visible = false
	v._auffuellen()

func start() -> void:
	_leute.clear()
	_benommen = 0.0

func schritt(dt: float) -> void:
	if v._vorsprung():
		return
	if v._benommen > 0.0:
		_benommen += dt
	for t: Verteidiger.Tier in v.tiere.values():
		if not v._ist_mensch(t):
			continue
		if not _leute.has(t.nr):
			_leute[t.nr] = {"name": Sprache.figur(t.titel), "art": t.b.art, "koennen": t.koennen, "ki": t.ki, "raus": 0.0, "gepackt": 0, "traegt": false}
		var l: Dictionary = _leute[t.nr]
		if t.zustand != Verteidiger.FLIEGT or t.b.starr > 0.0:
			l["raus"] += dt
		if t.ladung >= 0 and not l["traegt"]:
			l["gepackt"] += 1
		l["traegt"] = t.ladung >= 0
		l["erwischt"] = t.erwischt
		l["geklaut"] = t.geklaut

# ---------- Prüfung ----------
func ende() -> void:
	var d := {"runde": runde + 1, "mitspieler": _leute.size(), "spinne": v.spinnen_art, "koennen": v.koennen, "dauer": maxf(1.0, Regeln.RUNDEN_DAUER - v.zeit),
		"gestohlen": v.gestohlen, "gerettet": v.gerettet, "benommen": _benommen, "leute": _leute.values().duplicate(true)}
	d.merge(pruefen(d))
	ergebnisse.append(d)
	_schreiben(d)
	if ergebnisse.size() == PLAN.size():
		_schreiben({"gesamt": gesamt(ergebnisse)})

## Vergleicht eine Runde mit dem, was Spaß macht. richtung > 0: zu leicht für die Spinne, < 0: zu schwer für sie.
static func pruefen(d: Dictionary) -> Dictionary:
	var punkte := 100
	var richtung := 0
	var maengel := []
	var minuten: float = d["dauer"] / 60.0
	var alle := Regeln.FUTTER.size()
	if d["gestohlen"] >= alle:
		if d["dauer"] < KURZ:
			punkte -= 45
			richtung = -1
			maengel.append(["Schon nach %d Sekunden vorbei" % d["dauer"], "Over after only %d seconds" % d["dauer"]])
		elif d["dauer"] < KURZ * 1.6:
			punkte -= 20
			richtung = -1
			maengel.append(["Die Diebe waren recht schnell fertig", "The thieves finished rather quickly"])
	elif d["gestohlen"] <= 1:
		punkte -= 45
		richtung = 1
		maengel.append(["Nur %d von %d Schätzen gestohlen" % [d["gestohlen"], alle], "Only %d of %d treasures stolen" % [d["gestohlen"], alle]])
	elif d["gestohlen"] == 2:
		punkte -= 20
		richtung = 1
		maengel.append(["Die Diebe kamen nicht nah genug heran", "The thieves never came close"])
	var klein := []
	var gross := []
	var frust: Dictionary = {}
	var ohne := []
	for l: Dictionary in d["leute"]:
		var oft: float = l["erwischt"] / minuten
		if l["koennen"] < 0.34:
			klein.append(oft)
		elif l["koennen"] > 0.66:
			gross.append(oft)
		if (oft > ERWISCHT_MAX or l["raus"] / d["dauer"] > RAUS_MAX) and (frust.is_empty() or l["raus"] > frust["raus"]):
			frust = l
		if l["gepackt"] == 0 and d["dauer"] > 120.0:
			ohne.append(l["name"])
	if not frust.is_empty():
		punkte -= 25
		var p := roundi(100.0 * frust["raus"] / d["dauer"])
		maengel.append(["%s wurde %d-mal erwischt und konnte %d %% der Zeit nicht spielen" % [frust["name"], frust["erwischt"], p], "%s was caught %d times and sat out %d %% of the time" % [frust["name"], frust["erwischt"], p]])
	if klein and gross and _mittel(klein) > maxf(1.0, _mittel(gross) * 1.15):
		punkte -= 15
		maengel.append(["Neue wurden öfter erwischt als Profis", "Beginners got caught more often than pros"])
	if ohne:
		punkte -= mini(20, 10 * ohne.size())
		maengel.append(["Nie einen Schatz gepackt: " + ", ".join(ohne), "Never grabbed a treasure: " + ", ".join(ohne)])
	if d["benommen"] / d["dauer"] > 0.15:
		punkte -= 15
		maengel.append(["Die Spinne war zu oft benommen", "The spider was dizzy too often"])
	return {"punkte": maxi(0, punkte), "richtung": richtung, "maengel": maengel}

static func _mittel(a: Array) -> float:
	return a.reduce(func(s: float, x: float) -> float: return s + x, 0.0) / maxi(1, a.size())

## Alle Runden zusammen: Fair ist es nur, wenn nicht immer dieselbe Seite haushoch gewinnt.
static func gesamt(runden: Array) -> Dictionary:
	var punkte := _mittel(runden.map(func(d: Dictionary) -> float: return d["punkte"]))
	var siege := runden.filter(func(d: Dictionary) -> bool: return d["gestohlen"] < Regeln.FUTTER.size()).size()
	var richtung := 0
	for d: Dictionary in runden:
		richtung += d["richtung"]
	return {"punkte": roundi(punkte), "siege": siege, "richtung": signi(richtung) if absi(richtung) >= 2 else 0}

static func wort(punkte: int) -> String:
	return Sprache.t("FAIR", "FAIR") if punkte >= 75 else (Sprache.t("FAST FAIR", "ALMOST FAIR") if punkte >= 50 else Sprache.t("NICHT FAIR", "NOT FAIR"))

static func rat(richtung: int) -> String:
	if richtung > 0:
		return Sprache.t("Zu leicht für die Spinne: Schätze lockerer kleben lassen.", "Too easy for the spider: make the treasures come loose faster.")
	if richtung < 0:
		return Sprache.t("Zu schwer für die Spinne: Schätze fester kleben lassen.", "Too hard for the spider: make the treasures stick better.")
	return Sprache.t("Beide Seiten hatten eine Chance.", "Both sides had a chance.")

func gefuehl_aendern(hoch: int) -> void:
	gefuehl = clampi(gefuehl + hoch, 0, 2)
	_schreiben({"runde": runde + 1, "gefuehl": GEFUEHL[gefuehl][0]})

## Eine Zeile je Runde. werkzeug/testlauf_holen.sh holt sie von der Brille.
func _schreiben(d: Dictionary) -> void:
	var zeile := JSON.stringify(d)
	print("TESTLAUF ", zeile)
	var f := FileAccess.open(DATEI, FileAccess.READ_WRITE if FileAccess.file_exists(DATEI) else FileAccess.WRITE)
	if f:
		f.seek_end()
		f.store_line(zeile)

# ---------- Tafel ----------
func start_text() -> String:
	return Sprache.t("TESTMODUS, Runde %d von %d\nDie KI spielt %d Mitspieler und prüft, ob es fair ist.", "TEST MODE, round %d of %d\nThe AI plays %d players and checks if it is fair.") % [runde + 1, PLAN.size(), PLAN[runde]]

func ende_text() -> String:
	if ergebnisse.is_empty():
		return ""
	var d: Dictionary = ergebnisse[-1]
	var s := Sprache.t("KI-PRÜFUNG, Runde %d von %d: %s (%d von 100)", "AI CHECK, round %d of %d: %s (%d of 100)") % [d["runde"], PLAN.size(), wort(d["punkte"]), d["punkte"]]
	s += "\n" + Sprache.t("%d Mitspieler, %d:%02d Minuten, gestohlen: %d", "%d players, %d:%02d minutes, stolen: %d") % [d["mitspieler"], int(d["dauer"]) / 60, int(d["dauer"]) % 60, d["gestohlen"]]
	for m: Array in d["maengel"].slice(0, 3):
		s += "\n• " + Sprache.w(m)
	if d["maengel"].is_empty():
		s += "\n• " + rat(0)
	if ergebnisse.size() == PLAN.size():
		var g := gesamt(ergebnisse)
		s += "\n\n" + Sprache.t("GESAMT: %s (%d von 100), Spinne gewinnt %d von %d", "OVERALL: %s (%d of 100), spider wins %d of %d") % [wort(g["punkte"]), g["punkte"], g["siege"], PLAN.size()] + "\n" + rat(g["richtung"])
	return s + "\n\n" + Sprache.t("Wie war es für dich? Stick ↕: %s", "How was it for you? Stick ↕: %s") % Sprache.w(GEFUEHL[gefuehl])
