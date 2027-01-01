class_name Ratgeber
extends Node3D
## Hilfe für neue Spinnen: Vor der ersten Runde übt man drei Griffe, und die Insekten warten so lange.
## Danach steht immer nur EIN Tipp vor den Augen: was man jetzt am besten drückt.

const UEBUNGEN := ["laufen", "stechen", "faden"]
const UEBEN_LAENGSTENS := 12.0     # Klappt eine Übung nicht, geht es trotzdem weiter. Die anderen warten ja.
const LOB_DAUER := 0.9
const TIPP_DAUER := 1.5            # So lange bleibt ein Tipp mindestens stehen, sonst flackert es.

var tipp := ""                     # Der Tipp, der gerade zu sehen ist
var ziel := Vector3.INF            # Dorthin zeigt der Pfeil
var _uebung := -1                  # Nummer der Übung, -1 = keine
var _uhr := 0.0
var _geschafft := 0.0
var _lob := 0.0
var alles_geschafft := true        # false: Mindestens eine Übung ist nur abgelaufen
var _steht := 0.0
var _gross: Label3D
var _klein: Label3D
var _grund: MeshInstance3D         # Dunkle Fläche, damit man vor dem hellen Wald gut lesen kann
var _symbole := {}                 # Taste -> Knopfbild

func bauen() -> Ratgeber:
	var dunkel := Formen.stoff(Color(0.02, 0.07, 0.04, 0.72), 0.0, true)
	dunkel.no_depth_test = true
	dunkel.render_priority = 11
	_grund = Formen.teil(self, QuadMesh.new(), dunkel, Vector3(0, -0.03, -0.002))
	_gross = _zeile(Vector3.ZERO, 0.085, Color("ffe14a"))
	_klein = _zeile(Vector3(0, -0.075, 0), 0.046, Color.WHITE)
	for taste: String in ["L", "A", "X", "rechts", "links"]:
		var k := Node3D.new()
		k.position = Vector3(0, 0.12, 0)
		add_child(k)
		Faehigkeiten.symbol(k, taste, Color("5fe0ff") if taste in ["L", "X", "links"] else Color("ffc23a"), Vector3.ZERO, 0.1, 13)
		_symbole[taste] = k
	visible = false
	return self

func _zeile(ort: Vector3, groesse: float, farbe: Color) -> Label3D:
	var l := Formen.schild(self, "", ort, groesse, farbe, false)
	l.no_depth_test = true
	l.render_priority = 14
	l.outline_render_priority = 13
	return l

## [große Zeile, kleine Zeile, Taste]
static func text(was: String) -> Array:
	match was:
		"laufen": return [Sprache.t("KLETTERN", "CLIMB"), Sprache.t("Linker Stick", "Left stick"), "L"]
		"hin": return [Sprache.t("HINKLETTERN!", "CLIMB THERE!"), Sprache.t("Linker Stick, dem Pfeil nach", "Left stick, follow the arrow"), "L"]
		"stechen": return [Sprache.t("ZUSTECHEN!", "STAB!"), Sprache.t("Rechte Hand schnell nach vorn", "Right hand, fast forward"), ""]
		"faden": return [Sprache.t("FADEN SCHIESSEN!", "SHOOT THREAD!"), Sprache.t("Linke Hand zielt, Zeigefinger halten", "Aim left hand, hold index finger"), "links"]
		"halten": return [Sprache.t("FESTHALTEN!", "KEEP HOLDING!"), Sprache.t("Linker Zeigefinger bleibt gedrückt", "Keep left index finger pressed"), "links"]
		"fressen": return [Sprache.t("FRESSEN!", "EAT!"), Sprache.t("Linke Hand zum Mund", "Left hand to your mouth"), ""]
		"beben": return [Sprache.t("BEBEN!", "QUAKE!"), Sprache.t("Rechter Zeigefinger", "Right index finger"), "rechts"]
		"sprung": return [Sprache.t("SPRINGEN!", "JUMP!"), Sprache.t("Zum Insekt schauen, dann A", "Look at the insect, then A"), "A"]
		"netz": return [Sprache.t("ALLE AUFHALTEN!", "SLOW THEM ALL!"), Sprache.t("Knopf X", "Button X"), "X"]
		"lob": return [Sprache.t("GUT!", "GOOD!"), "", ""]
	return ["", "", ""]

func ueben() -> void:
	_uebung = 0
	alles_geschafft = true
	_uhr = 0.0
	_geschafft = 0.0
	_lob = 0.0

func uebt() -> bool:
	return _uebung >= 0

func aus() -> void:
	_uebung = -1
	_lob = 0.0
	_zeigen("")

## Gibt true zurück, wenn gerade die letzte Übung fertig ist.
func uebung_schritt(v: Verteidiger, dt: float) -> bool:
	if _lob > 0.0:
		_lob -= dt
		if _lob > 0.0:
			return false
		_uebung += 1
		_uhr = 0.0
		_geschafft = 0.0
		if _uebung >= UEBUNGEN.size():
			aus()
			return true
	_zeigen(UEBUNGEN[_uebung])
	_uhr += dt
	match UEBUNGEN[_uebung]:
		"laufen": _geschafft += dt / 0.6 if v._stick().length() > 0.4 else 0.0
		"stechen": _geschafft += 1.0 if _uhr > 0.5 and v._schlag_tempo > Regeln.KRALLE_TEMPO else 0.0
		"faden": _geschafft += dt / 0.5 if v._faden_an else 0.0
	if _geschafft >= 1.0 or _uhr >= UEBEN_LAENGSTENS:
		_lob = LOB_DAUER if _geschafft >= 1.0 else 0.01
		alles_geschafft = alles_geschafft and _geschafft >= 1.0
		if _geschafft >= 1.0:
			_zeigen("lob")
			v._brummen(v._rechts, 0.5, 0.1)
			v._brummen(v._links, 0.5, 0.1)
	return false

## Was hilft jetzt am meisten?
static func empfehlung(v: Verteidiger) -> Array:
	if v._benommen > 0.0 or v._vorsprung():
		return ["", Vector3.INF]
	if v._kokon():
		return ["fressen", Vector3.INF]
	if v._faden_an and not v._faden_opfer.is_empty():
		return ["halten", Vector3.INF]
	var kopf := v._kopf.global_position
	var nah: Verteidiger.Tier = null           # Das gefährlichste Insekt: erst Diebe, dann Knabberer, dann das nächste
	var best := INF
	var im_beben := 0
	var am_werk := 0                           # So viele knabbern oder schleppen gerade im Netz
	for t: Verteidiger.Tier in v.tiere.values():
		if t.zustand != Verteidiger.FLIEGT or t.schutz > 0.0:
			continue
		var d := t.b.pos.distance_to(kopf)
		if d < v._wert(Regeln.BEBEN_WEITE, "beben_weite") * 0.9:
			im_beben += 1
		var knabbert := Regeln.am_schatz(t.b.pos, v.reste) >= 0
		if knabbert or (t.ladung >= 0 and not t.b.fliegt()):
			am_werk += 1
		var rang := d - (20.0 if t.ladung >= 0 else 10.0 if knabbert else 0.0)
		if rang < best:
			best = rang
			nah = t
	if nah == null:
		return ["", Vector3.INF]
	var ort := nah.b.pos
	var weit := ort.distance_to(kopf)
	if weit < 1.25 and v._vergiftet <= 0.0:
		return ["stechen", ort]
	if im_beben >= 3 and v._beben_pause <= 0.0:
		return ["beben", ort]
	if am_werk >= 2 and v._klebnetz_pause <= 0.0:
		return ["netz", ort]
	if not v._faden_leer and v._faden_haelt(nah) and weit < v._wert(Regeln.FADEN_WEITE, "faden_weite") * 0.9:
		return ["faden", ort]
	if nah.b.fliegt() and Regeln.BODEN - ort.y > 1.2:
		return ["sprung", ort] if v._sprung_pause <= 0.0 and v._seil_uhr <= 0.0 else ["", ort]
	if weit < 1.9 and v._beben_pause <= 0.0:
		return ["beben", ort]
	return ["hin", ort]

func spiel_schritt(v: Verteidiger, dt: float) -> void:
	_steht += dt
	var e := empfehlung(v)
	ziel = e[1]
	# Was man schon getan hat oder nicht mehr geht, verschwindet sofort. Sonst bleibt der Tipp kurz stehen.
	if e[0] != tipp and (_steht >= TIPP_DAUER or tipp == "" or tipp in ["halten", "fressen"] or e[0] in ["halten", "fressen", ""]):
		_zeigen(e[0])

func _zeigen(was: String) -> void:
	if was != tipp:
		_steht = 0.0
	tipp = was
	visible = was != ""
	var z := text(was)
	_gross.text = z[0]
	_klein.text = z[1]
	_grund.scale = Vector3(maxf(_gross.get_aabb().size.x, _klein.get_aabb().size.x) + 0.08, 0.2 if z[1] != "" else 0.13, 1)
	_grund.position.y = -0.03 if z[1] != "" else 0.0
	for taste: String in _symbole:
		_symbole[taste].visible = taste == z[2]

func vor_die_augen(k: Transform3D) -> void:
	global_transform = Transform3D(k.basis.orthonormalized(), k * Vector3(0, -0.19, -1.0))
