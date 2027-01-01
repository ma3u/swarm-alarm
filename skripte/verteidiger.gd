class_name Verteidiger
extends Node3D
## Läuft auf der Quest: Hände, Fähigkeiten, Spielregeln und Computer-Insekten.
## Ohne Brille (am Mac) geht es zum Testen mit der Maus:
## Der Stachel folgt der Maus, linke Taste = Start/Netzbeben, rechte Taste = Faden, F = Klebnetz,
## E = fressen, W A S D = klettern, Leertaste = nach vorne springen und zurückziehen.

enum { WARTEN, SPIEL, ENDE }
enum { FLIEGT, TOT, GEFANGEN }

class Tier:
	var nr := 0
	var peer := 0                 # 0 = Computer
	var titel := ""
	var farbe := 0
	var b := Bewegung.new()
	var zustand := FLIEGT
	var uhr := 0.0
	var biss_pause := 0.0
	var kann_pause := 0.0
	var wirkt := 0.0
	var zappeln := 0
	var helfer_zeit := 0.0        # > 0: von einer Ameise gerufen
	var koennen := 0.5            # 0 = ganz neu, 1 = Profi
	var schutz := 0.0             # Gerade geschlüpft: So lange kann die Spinne es nicht erwischen
	var pech := 0                 # So oft wurde es seit dem letzten Erfolg erwischt
	var erwischt := 0             # ... und so oft in dieser Runde
	var ki := -1.0                # Testmodus: So gut (0 bis 1) spielt die KI diesen Mitspieler nach
	var schaden := 0.0
	var ladung := -1              # Dieser Schatz liegt auf dem Rücken
	var geklaut := 0              # So viele Schätze hat es heimgebracht
	var flucht := 0.0
	var ziel := Vector3.ZERO
	var lieblings := 0            # Welchen Leckerbissen ein Computer-Insekt ansteuert
	var jagt := false             # Greift die Spinne an statt das Futter
	var ende_text := "gestochen"
	var laune := randf() * 10.0
	var spruch := randi_range(1, 2)   # Diese Fassung hat es zuletzt gesagt
	var modell: InsektModell
	var lenk := Vector2.ZERO

var netz: Netz
var klang: Klang
var feld: Spielfeld
var optionen := {}

var tiere := {}                   # nr -> Tier
var phase := WARTEN
var zeit := 0.0
var reste := Regeln.volles_futter()   # So fest klebt jeder Schatz noch. 0 = unterwegs, -1 = gestohlen
var gestohlen := 0
var gerettet := 0                     # So oft hat die Spinne einen Schatz zurückgeholt
var spinnen_leben := Regeln.SPINNE_LEBEN
var gefressen := 0
var erlegt := 0
var gefangen := 0
var spinnen_art: String = Regeln.SPINNEN_FOLGE[0]      # Welche Spinne man ist
var koennen := 0.5                    # So gut ist die Spinne: 0 = ganz neu, 1 = Profi

var _nr := 0
var _xr := false
var _rig: Node3D                  # Trägt Kopf und Hände. Wer ihn bewegt, bewegt die Spinne.
var _kopf: Camera3D
var _lauf := Vector2.ZERO         # Wunschrichtung im Netz (x, z)
var _springt := false
var _sprung_uhr := 0.0
var _sprung_dauer := 1.0
var _sprung_bogen := Vector3.ZERO
var _draussen := false            # Hängt vor dem Netz im Wald am Sicherheitsfaden
var _zentriert := false
var _vorn := Regeln.WALD          # Dorthin zeigt die Startseite. Sie folgt dem Blick.
var _vorn_winkel := 0.0
var _vorn_folgt := false
var _test_uhr := 0.0              # So lange wird die Grifftaste für den Testmodus schon gehalten
var _sprung_von := Vector3.ZERO
var _sprung_nach := Vector3.ZERO
var _sprung_pause := 0.0
var _seil_uhr := 0.0              # > 0: Der Sicherheitsfaden hängt noch am Absprungort
var _seil_start := Vector3.ZERO   # Dorthin geht es zurück (Lage des Rigs)
var _anker := Vector3.ZERO        # Dort klebt der Sicherheitsfaden im Netz
var _faden_ende := Vector3.ZERO
var _faden_lang := 0.0
var _faden_opfer := []            # Nummern der Tiere, die am Faden kleben
var _faeden_alt := []             # Zusätzliche Fäden, von denen die iPhones schon wissen
var _blende: ShaderMaterial
var _blende_bild: MeshInstance3D
var _stachel_alt := Vector3.ZERO
var _rechts: Node3D
var _links: Node3D
var _kralle: Node3D
var _druese: Node3D
var _tafel: Label3D
var _r_info: Label3D
var _l_info: Label3D
var _r_kann: Faehigkeiten          # Knöpfe mit Wartezeit an den Händen
var _l_kann: Faehigkeiten
var _faden_ton: AudioStreamPlayer
var _kopf_alt := Vector3.ZERO
var _schlag_tempo := 0.0
var _faden_rest := Regeln.FADEN_DAUER
var _faden_leer := false
var _faden_an := false
var _beben_pause := 0.0
var _klebnetz_pause := 0.0
var _klebnetz := 0.0
var _vergiftet := 0.0
var _benommen := 0.0
var _alarm := {}                  # Schatz -> so lange gilt die Warnung noch
var _warnung: Label3D
var _zeiger: Node3D               # Pfeil vor den Augen, zeigt auf den Dieb
var _ende_uhr := 0.0
var rat: Ratgeber                 # Tipps für neue Spinnen
var _geuebt := false              # Die Übungen vor der ersten Runde sind schon geschafft
var _waermt := false              # Tiere und Effekte werden noch geladen
var _sende_uhr := 0.0
var _knopf_alt := {}
var _adresse := ""
var spinne: Riesenspinne
var _stufe_alt := 0                # Stick bei der Auswahl: hoch und runter für das Können
var _wahl_alt := 0                 # Stick bei der Auswahl: -1 links, 1 rechts
var _figur: Riesenspinne           # Startseite: So sieht man selbst aus
var _demo: Demo
var test: Testmodus                # Die KI spielt Mitspieler nach und prüft, ob es fair ist
var _auto_knopf := {}
var _auto_uhr := 0.0
var _schlag := 0.0
var _schlag_ziel := -1
var _faden_ziel := -1

func _ready() -> void:
	var gemerkt := ConfigFile.new()
	if gemerkt.load("user://spinne.cfg") == OK:
		spinnen_art = gemerkt.get_value("ich", "art", spinnen_art)
		koennen = clampf(gemerkt.get_value("ich", "koennen", koennen), Regeln.SPINNE_KOENNEN_MIN, 1.0)
		_geuebt = gemerkt.get_value("ich", "geuebt", false)
		if not gemerkt.has_section_key("ich", "geuebt"):      # Gemerkt von einer App ohne Übungen: einmal neu anfangen
			koennen = Regeln.KOENNEN_WERT[0]
	elif not optionen.has("auto") and not optionen.has("demo"):
		koennen = Regeln.KOENNEN_WERT[0]      # Wer zum ersten Mal spielt, ist neu
	spinnen_art = optionen.get("spinne", spinnen_art)
	if not Regeln.SPINNEN.has(spinnen_art):
		spinnen_art = Regeln.SPINNEN_FOLGE[0]
	_faden_rest = _faden_voll()
	_rig_bauen()
	var f := netz.gastgeber_starten()
	if f != OK:
		push_error("Netzwerk ließ sich nicht starten: %s" % error_string(f))
	netz.angemeldet.connect(_neuer_spieler)
	netz.abgemeldet.connect(_spieler_weg)
	netz.lage_erhalten.connect(_lage)
	netz.faehigkeit_erhalten.connect(func(p: int) -> void: _faehigkeit(_von_peer(p)))
	netz.zappeln_erhalten.connect(_zappeln)
	_adresse = Netz.eigene_adresse()
	if optionen.has("demo"):
		seed(int(optionen.get("saat", "3")))
		_demo = Demo.new()
		add_child(_demo)
		_demo.beginnen(self, optionen["demo"])
	else:
		_auffuellen()
		if optionen.has("test"):
			_test_umschalten()
	if not optionen.has("demo"):
		_waermt = true
		var w := Vorwaermer.new()
		w.fertig.connect(func() -> void: _waermt = false)
		w.beginnen(_kopf, feld, XRServer.find_interface("OpenXR") if _xr else null)
	print("GASTGEBER bereit auf ", _adresse, " XR=", _xr)

func _rig_bauen() -> void:
	var xr := XRServer.find_interface("OpenXR")
	_xr = xr != null and xr.is_initialized()
	_kralle = Werkzeuge.kralle()
	_druese = Werkzeuge.druese()
	if _xr:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		get_viewport().use_xr = true
		xr.connect("session_focussed", _aufgesetzt)
		var ursprung := XROrigin3D.new()
		add_child(ursprung)
		_rig = ursprung
		_kopf = XRCamera3D.new()
		ursprung.add_child(_kopf)
		_rechts = _hand(ursprung, "right_hand", "grip")
		_links = _hand(ursprung, "left_hand", "aim")
	else:
		_rig = Node3D.new()
		add_child(_rig)
		_kopf = Camera3D.new()
		_kopf.position = Vector3(0, 1.65, 0)
		_kopf.fov = 80
		_rig.add_child(_kopf)
		_rechts = Node3D.new()
		_links = Node3D.new()
		_rig.add_child(_rechts)
		_rig.add_child(_links)
		_rechts.position = Vector3(0.3, 1.2, -0.3)
		_links.position = Vector3(-0.3, 1.2, -0.3)
	_zentrieren()
	_kopf.near = 0.05
	_kopf.far = 40.0
	if _xr or optionen.has("blende"):
		_blende_bauen()
	_rechts.add_child(_kralle)
	_links.add_child(_druese)
	spinne = Riesenspinne.new().bauen(true, spinnen_art)
	add_child(spinne)
	_r_info = Formen.schild(_rechts, "", Vector3(0, 0.06, 0.05), 0.02, Color("ffd98a"))
	_l_info = Formen.schild(_links, "", Vector3(0, 0.2, 0.03), 0.02, Color("8ff0ff"))
	_r_kann = Faehigkeiten.new().bauen(["A", "rechts"], Color("ffc23a"), Vector3(0.06, 0.14, 0.05))
	_rechts.add_child(_r_kann)
	_l_kann = Faehigkeiten.new().bauen(["links", "X"], Color("5fe0ff"), Vector3(-0.09, 0.17, 0.05))
	_links.add_child(_l_kann)
	_tafel = Formen.schild(self, "", Vector3.ZERO, 0.17, Color.WHITE, false)
	_tafel.line_spacing = 6
	_tafel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tafel.width = 1700
	_tafel.render_priority = 10           # Immer vor dem Netz zeichnen
	_tafel.outline_render_priority = 9
	_warnung = Formen.schild(self, "", Vector3.ZERO, 0.13, Color("ff5a3c"), false)
	_warnung.render_priority = 12
	_warnung.outline_render_priority = 11
	_warnung.no_depth_test = true
	_zeiger = Node3D.new()
	add_child(_zeiger)
	var rot := Formen.stoff(Color("ff4a2c"), 0.0, true)      # Immer vor allem anderen, auch vor der Stinkwolke
	rot.no_depth_test = true
	rot.render_priority = 12
	Formen.teil(_zeiger, Formen.rohr(0.0, 0.035, 0.08, 12), rot, Vector3(0, 0, -0.07), Vector3(-PI / 2, 0, 0))
	Formen.teil(_zeiger, Formen.rohr(0.012, 0.012, 0.08, 8), rot, Vector3(0, 0, 0.0), Vector3(-PI / 2, 0, 0))
	_zeiger.visible = false
	rat = Ratgeber.new()
	add_child(rat)
	rat.bauen()
	_faden_ton = AudioStreamPlayer.new()
	_faden_ton.stream = Klang.toene["faden"]
	_faden_ton.volume_db = -14
	add_child(_faden_ton)

## Dunkler Rand beim Laufen und Springen. Er hilft gegen Schwindel in der Brille.
func _blende_bauen() -> void:
	_blende = ShaderMaterial.new()
	_blende.shader = Shader.new()
	_blende.shader.code = "
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled;
uniform float staerke = 0.0;
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	ALBEDO = vec3(0.0);
	ALPHA = smoothstep(1.0 - 0.3 * staerke, 1.5 - 0.35 * staerke, r) * staerke;
}
"
	_blende.render_priority = 100
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	_blende_bild = Formen.teil(_kopf, q, _blende, Vector3(0, 0, -1))
	_blende_bild.extra_cull_margin = 1000.0

func _hand(ursprung: Node3D, tracker: String, pose: String) -> XRController3D:
	var c := XRController3D.new()
	c.tracker = tracker
	c.pose = pose
	ursprung.add_child(c)
	return c

# ---------- Eingabe ----------
func _knopf(was: String) -> bool:
	if optionen.has("auto") or optionen.has("demo"):
		return _auto_knopf.get(was, false)
	if not _xr:
		match was:
			"beben": return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
			"faden": return Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
			"klebnetz": return Input.is_key_pressed(KEY_F)
			"sprung": return Input.is_key_pressed(KEY_SPACE)
			"fressen": return Input.is_key_pressed(KEY_E)
			"sprache": return Input.is_key_pressed(KEY_L)
			"geschichte": return Input.is_key_pressed(KEY_G)
			"test": return Input.is_key_pressed(KEY_T)
		return false
	var r := _rechts as XRController3D
	var l := _links as XRController3D
	match was:
		"beben": return r.get_float("trigger") > 0.6
		"faden": return l.get_float("trigger") > 0.4
		"klebnetz": return l.is_button_pressed("ax_button")
		"sprung": return r.is_button_pressed("ax_button")
		"sprache": return r.is_button_pressed("by_button")
		"geschichte": return l.is_button_pressed("by_button")
		"test": return l.get_float("grip") > 0.7
	return false

func _neu_gedrueckt(was: String) -> bool:
	var jetzt := _knopf(was)
	var neu: bool = jetzt and not _knopf_alt.get(was, false)
	_knopf_alt[was] = jetzt
	return neu

# ---------- Spinne aussuchen ----------
## Vor dem Start und nach einer Runde: X oder rechter Stick wechselt die Spinne, B die Sprache.
func _aussuchen() -> void:
	if _neu_gedrueckt("klebnetz"):
		_spinne_waehlen(1)
	if _neu_gedrueckt("sprache"):
		Sprache.wechseln()
		klang.schweig()
		_wissen = Regeln.wissen(spinnen_art)
	if _neu_gedrueckt("geschichte"):
		klang.erzaehlen(spinnen_art)
	var test_alt := _test_uhr          # Halten statt drücken: Den Griff umfasst man leicht aus Versehen
	_test_uhr = _test_uhr + minf(get_process_delta_time(), 0.05) if _knopf("test") and not _waermt else 0.0
	if test_alt < TEST_HALTEN and _test_uhr >= TEST_HALTEN:
		_test_umschalten()
	var x := 0.0
	if _xr:
		x = (_rechts as XRController3D).get_vector2("primary").x
	elif not optionen.has("auto") and not optionen.has("demo"):
		x = float(Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_LEFT))
	var seite := int(signf(x)) if absf(x) > (0.6 if _wahl_alt == 0 else 0.3) else 0
	if seite != 0 and _wahl_alt == 0:
		_spinne_waehlen(seite)
	_wahl_alt = seite
	# Stick hoch und runter: das eigene Können
	var y := 0.0
	if _xr:
		y = (_rechts as XRController3D).get_vector2("primary").y
	elif not optionen.has("auto") and not optionen.has("demo"):
		y = float(Input.is_key_pressed(KEY_UP)) - float(Input.is_key_pressed(KEY_DOWN))
	var hoch := int(signf(y)) if absf(y) > (0.6 if _stufe_alt == 0 else 0.3) and absf(y) > absf(x) else 0
	if hoch != 0 and _stufe_alt == 0:
		if test and phase == ENDE:          # Im Testmodus sagt man hier, wie sich die Runde angefühlt hat
			test.gefuehl_aendern(hoch)
		else:
			koennen = Regeln.KOENNEN_WERT[clampi(Regeln.stufe(koennen) + hoch, 0, 2)]
			if _ist_neu():                   # Vielleicht hat jetzt ein anderer die Brille auf
				_geuebt = false
			_merken()
		klang.spiele("frei")
		_brummen(_rechts, 0.4, 0.08)
	_stufe_alt = hoch

func _test_umschalten() -> void:
	_zur_startseite()
	if test:
		test.beenden()
		test = null
	else:
		test = Testmodus.new()
		test.beginnen(self)
	klang.spiele("ruf")
	_brummen(_links, 0.6, 0.15)

func _merken() -> void:
	if test:                      # Was man im Testmodus lernt, zählt nicht für das echte Spiel
		return
	var c := ConfigFile.new()
	c.set_value("ich", "art", spinnen_art)
	c.set_value("ich", "koennen", koennen)
	c.set_value("ich", "geuebt", _geuebt)
	c.save("user://spinne.cfg")

func _spinne_waehlen(richtung: int) -> void:
	var folge := Regeln.SPINNEN_FOLGE
	spinnen_art = folge[posmod(folge.find(spinnen_art) + richtung, folge.size())]
	spinne.queue_free()
	spinne = Riesenspinne.new().bauen(true, spinnen_art)
	add_child(spinne)
	if _figur:
		_figur.queue_free()
		_figur = null
	_faden_rest = _faden_voll()
	_merken()
	netz.ereignis.rpc("spinne", {"art": spinnen_art})
	klang.schweig()
	klang.spiele("frei")
	_brummen(_links, 0.4, 0.08)

## So stark ist die gewählte Spinne: Grundwert mal ihr Malnehmer.
func _wert(grund: float, was: String) -> float:
	return grund * Regeln.spinne(spinnen_art, was)

func _faden_voll() -> float:
	return _wert(Regeln.FADEN_DAUER, "faden_dauer")

# ---------- Ausgleich ----------
func _ist_mensch(t: Tier) -> bool:
	return t.peer != 0 or t.ki >= 0.0

func _menschen() -> int:
	return tiere.values().filter(_ist_mensch).size()

## So viel Hilfe bekommt die Spinne gerade: mehr, wenn sie neu ist, weniger, wenn sie Profi ist.
func _spinnen_hilfe(kraft := 1.0) -> float:
	return Regeln.hilfe(koennen, Regeln.HILFE_SPINNE * kraft) * pow(2.0, Regeln.NEU_HILFE * _neu() * kraft)

## 0 = die Spinne kann es schon, 1 = "Neu hier", bis 2 = hat danach noch oft verloren.
func _neu() -> float:
	return clampf((Regeln.KOENNEN_WERT[1] - koennen) / (Regeln.KOENNEN_WERT[1] - Regeln.KOENNEN_WERT[0]), 0.0, 2.0)

## Auf der Stufe "Neu hier" gibt es Tipps.
func _ist_neu() -> bool:
	return Regeln.stufe(koennen) == 0 and not _demo

## So viele Schätze sind mehr weg, als es jetzt spannend wäre.
func _zu_schnell() -> float:
	return gestohlen - Regeln.FUTTER.size() * (1.0 - zeit / Regeln.RUNDEN_DAUER)

## Pausen der Spinne: Gegen viele Mitspieler lädt sie schneller auf.
func _pause(grund: float, was: String) -> float:
	return _wert(grund, was) / _nachladen()

func _nachladen() -> float:
	return (1.0 + Regeln.LADEN_JE_SPIELER * maxi(0, _menschen() - 1)) * _spinnen_hilfe(0.5)

## So fest kleben die Schätze gerade. Das hängt an der Zahl der Mitspieler, am Können der Spinne und am Spielstand.
func _festigkeit() -> float:
	var n := clampi(_menschen(), 0, Regeln.FEST_JE_SPIELER.size() - 1)
	var vorn := clampf(_zu_schnell(), -2.0, 2.0) if n > 0 else 0.0
	return Regeln.FEST_JE_SPIELER[n] * _spinnen_hilfe() * pow(2.0, vorn * Regeln.TEMPO_AUSGLEICH + maxf(0.0, vorn) * Regeln.NEU_AUSGLEICH * _neu())

## Das Können, nach dem gerade gerechnet wird: Wer Pech hatte, bekommt sofort Hilfe.
func _gerade(t: Tier) -> float:
	return maxf(-0.2, t.koennen - Regeln.PECH_HILFE * t.pech)

func _pech_setzen(t: Tier, p: int) -> void:
	p = clampi(p, 0, Regeln.PECH_MAX)
	if p != t.pech and _ist_mensch(t):
		t.pech = p
		_an(t, "koennen", {"gerade": _gerade(t)})

## Nach jeder Runde: Gewinnen macht es etwas schwerer, Verlieren etwas leichter.
func _dazulernen() -> void:
	var leute: Array = tiere.values().filter(_ist_mensch)
	if leute.is_empty():
		return
	var rest := zeit / Regeln.RUNDEN_DAUER
	var team := 0.5 + rest if gestohlen >= Regeln.FUTTER.size() else -0.5 - 0.5 * (Regeln.FUTTER.size() - gestohlen) / Regeln.FUTTER.size()
	var leistung := func(t: Tier) -> float: return t.geklaut - 0.4 * t.erwischt
	var schnitt := 0.0
	for t: Tier in leute:
		schnitt += leistung.call(t) / leute.size()
	for t: Tier in leute:
		var selbst := clampf(leistung.call(t) - schnitt, -1.5, 1.5)
		if selbst < 0.0:
			selbst *= Regeln.LERNEN_TROST
		t.koennen = clampf(t.koennen + Regeln.LERNEN_TEAM * team + Regeln.LERNEN_SELBST * selbst, 0.0, 1.0)
		t.pech = 0
		_an(t, "koennen", {"gerade": t.koennen, "merken": t.koennen})
	koennen = clampf(koennen - Regeln.LERNEN_TEAM * team * (Regeln.NEU_LERNEN if team > 0.0 else 1.0), Regeln.SPINNE_KOENNEN_MIN, 1.0)
	if not optionen.has("auto") and not optionen.has("demo"):
		_merken()

# ---------- Die Spinne im Netz: laufen, springen, zurückziehen ----------
## Setzt die Spinne in die Mitte vor das Netz, egal wie groß man ist und wo man im Zimmer steht.
func _zentrieren() -> void:
	var z := _kopf.basis.z
	var schief := atan2(z.x, z.z) if Vector2(z.x, z.z).length() > 0.2 else 0.0
	_rig.basis = Regeln.WALD * Basis(Vector3.UP, -schief)
	_rig.position = Vector3(0, Regeln.BODEN + Regeln.SPINNE_ABSTAND, 0) - _rig.basis * _kopf.position
	_springt = false
	_draussen = false
	_seil_uhr = 0.0

func _stick() -> Vector2:
	if optionen.has("auto") or optionen.has("demo"):
		return Vector2.ZERO
	if not _xr:
		return Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S)))
	var v := (_links as XRController3D).get_vector2("primary")
	return v if v.length() > 0.15 else Vector2.ZERO

func _spinne_bewegen(dt: float) -> void:
	_sprung_pause = maxf(0.0, _sprung_pause - dt)
	_seil_uhr = maxf(0.0, _seil_uhr - dt)
	if _xr and not _zentriert and _kopf.position.length() > 0.2:      # Die Brille kennt jetzt ihre Lage
		_zentriert = true
		_zentrieren()
	if _draussen and not _springt and _seil_uhr <= 0.0:
		_zurueck()
	if _neu_gedrueckt("sprung") and phase != ENDE:
		_sprung_knopf(_sprung_ziel())
	var schnell := 0.0
	if _springt:
		_sprung_uhr += dt
		var q := clampf(_sprung_uhr / _sprung_dauer, 0, 1)
		_rig.position = _sprung_von.lerp(_sprung_nach, q) + _sprung_bogen * sin(PI * q)
		schnell = 1.0
		if q >= 1.0:
			_springt = false
			_landen()
	elif not _draussen:
		var s := _stick()                          # Hoch am Stick heißt hoch im Netz
		var v := Vector3(s.x, 0, -s.y) + Vector3(_lauf.x, 0, _lauf.y)
		v = v.limit_length(1.0) * _wert(Regeln.LAUF_TEMPO, "lauf")
		_rig.position += v * dt
		schnell = 0.75 * v.length() / _wert(Regeln.LAUF_TEMPO, "lauf")
		# Nicht über den Rand des Netzes hinaus
		var k := Vector2(_kopf.global_position.x, _kopf.global_position.z)
		if k.length() > Regeln.SPINNE_RADIUS:
			var zu_weit := k - k.normalized() * Regeln.SPINNE_RADIUS
			_rig.position -= Vector3(zu_weit.x, 0, zu_weit.y)
	if _blende:
		var alt: float = _blende.get_shader_parameter("staerke") if _blende.get_shader_parameter("staerke") != null else 0.0
		alt = lerpf(alt, schnell, 1.0 - exp(-8.0 * dt))
		_blende.set_shader_parameter("staerke", alt)
		_blende_bild.visible = alt > 0.02      # Unsichtbar kostet sie sonst trotzdem das ganze Bild
	# Der Faden läuft vom Netz über die linke Schulter in die linke Kralle. Hinter dem Rücken sähe man ihn nie.
	var schulter := _kopf.global_position + Regeln.WALD * Vector3(-0.42, 0.3, -0.3)
	feld.linie("seil", _seil_uhr > 0.0, schulter, _anker, 0.005)
	feld.linie("seil_hand", _seil_uhr > 0.0, _druese.to_global(Werkzeuge.DUESE), schulter, 0.005)

## Man springt dorthin, wo man hinschaut: nach vorne in den Wald oder an eine andere Stelle im Netz.
func _sprung_ziel() -> Vector3:
	return _kopf.global_position - _kopf.global_basis.z * _wert(Regeln.SPINNE_SPRUNG, "sprung_weite")

## Erster Druck: großer Sprung. Zweiter Druck: Der Sicherheitsfaden reißt die Spinne zurück.
func _sprung_knopf(ziel: Vector3) -> void:
	if _seil_uhr > 0.0:
		_zurueck()
	elif _sprung_pause <= 0.0 and not _springt:
		var k := _kopf.global_position
		_draussen = ziel.y < Regeln.BODEN - 0.6
		var z := Vector2(ziel.x, ziel.z).limit_length(Regeln.SPINNE_RADIUS)
		var y := maxf(ziel.y, Regeln.BODEN - Regeln.SPINNE_TIEFE) if _draussen else k.y
		_sprung_pause = _pause(Regeln.SPINNE_SPRUNG_PAUSE, "sprung_pause")
		_seil_uhr = Regeln.SEIL_DAUER
		_seil_start = _rig.position
		_anker = Vector3(k.x, Regeln.BODEN, k.z)
		_abheben(_rig.position + Vector3(z.x, y, z.y) - k, Regeln.SPINNE_FLUGZEIT, (Regeln.OBEN if _draussen else Vector3.UP) * Regeln.SPINNE_HOEHE)
		_effekt("absprung", {"pos": _anker})
	_brummen(_rechts, 0.6, 0.1)

func _zurueck() -> void:
	_seil_uhr = 0.6
	_draussen = false
	var weg := _rig.position.distance_to(_seil_start)
	_abheben(_seil_start, 0.22 + weg * 0.08, Regeln.OBEN * 0.2)
	_effekt("rueckzug", {"pos": _kopf.global_position})

func _abheben(nach: Vector3, dauer: float, bogen: Vector3) -> void:
	_springt = true
	_sprung_uhr = 0.0
	_sprung_dauer = dauer
	_sprung_bogen = bogen
	_sprung_von = _rig.position
	_sprung_nach = nach

## Beim Aufkommen wippt das Netz und wirft Insekten in der Nähe weg.
func _landen() -> void:
	var ort := _kopf.global_position if _draussen else Vector3(_kopf.global_position.x, Regeln.BODEN, _kopf.global_position.z)
	for t: Tier in tiere.values():
		var d := t.b.pos - ort
		if t.zustand == FLIEGT and d.length() < 1.1:
			_stoss(t, _schubs(t, d, 4.0, 1.8))
	if not _draussen:
		_effekt("landung", {"pos": ort})
	_brummen(_rechts, 0.8, 0.15)
	_brummen(_links, 0.8, 0.15)

func _brummen(hand: Node3D, staerke: float, dauer: float) -> void:
	if hand is XRController3D:
		hand.trigger_haptic_pulse("haptic", 0.0, staerke, dauer, 0.0)

func _maus_haende() -> void:
	if optionen.has("auto") or optionen.has("demo"):
		_auto_verteidigen()
		return
	var m := get_viewport().get_mouse_position()
	var ziel := _kopf.project_position(m, 1.35)
	_rechts.global_position = ziel + Regeln.WALD * Vector3(0.05, -0.1, 0.38)
	_rechts.rotation = Vector3(0.2, 0.1, 0)
	_links.look_at(_kopf.project_position(m, 3.0), Regeln.OBEN)

## Ein Flieger vor dem Netz, auf den sich ein Sprung lohnt.
func _auto_flieger() -> Tier:
	for t: Tier in tiere.values():
		var tief := Regeln.BODEN - t.b.pos.y
		if t.zustand == FLIEGT and t.b.fliegt() and tief > 1.2 and tief < 3.6 and not (_demo and _demo.held == t and _demo.uhr < 6.0):
			return t
	return null

func _auto_ziel(weit: float) -> Tier:
	var nah: Tier = null
	var best := weit
	var k := _kopf.global_position
	var mitte := k if _draussen else Vector3(k.x, Regeln.BODEN + 0.15, k.z)
	for t: Tier in tiere.values():
		var d := t.b.pos.distance_to(mitte)
		if t.zustand == FLIEGT and d < best and not (_demo and _demo.held == t and _demo.uhr < 7.5):
			best = d
			nah = t
	return nah

## Vorführung und Test: Die Riesenspinne spielt selbst.
func _auto_verteidigen() -> void:
	var dt := minf(get_process_delta_time(), 0.05)
	_auto_uhr += dt
	var g := Regeln.WALD
	var kopf := _kopf.global_position
	var schulter := kopf + g * Vector3(0.24, -0.3, 0.05)
	var wunsch := Transform3D(g * Basis.from_euler(Vector3(0.55, -0.15 + sin(_auto_uhr * 1.7) * 0.1, -0.2)), kopf + g * Vector3(0.34, -0.42 + sin(_auto_uhr * 2.1) * 0.02, -0.38))
	# Laufen: dem nächsten Insekt entgegen, aber beim Futter bleiben
	var nah := _auto_ziel(9.0)
	_lauf = Vector2.ZERO
	if nah and not _springt and _seil_uhr <= 0.0:
		var hin := Vector2(nah.b.pos.x - kopf.x, nah.b.pos.z - kopf.z)
		var platz := (Vector2(kopf.x, kopf.z) + hin.normalized() * maxf(0.0, hin.length() - 0.3)).limit_length(1.7)
		_lauf = ((platz - Vector2(kopf.x, kopf.z)) * 1.5).limit_length(0.8)
	var springen := false
	var beute: Tier = null
	if phase == SPIEL and _auto_uhr > 2.6 and fmod(_auto_uhr, 0.4) < 0.2:
		if _seil_uhr > 0.0:
			springen = not _springt and _seil_uhr < Regeln.SEIL_DAUER - 2.0 and _seil_uhr > 1.0
		elif _sprung_pause <= 0.0 and nah:
			beute = _auto_flieger()
			springen = beute != null
	if not optionen.has("auto") and _demo and _demo.held and _demo.uhr < 1.5:
		springen = false
	# Zeigt dem Sprung sein Ziel
	if springen and beute and _seil_uhr <= 0.0 and not _knopf_alt.get("sprung", false):
		_knopf_alt["sprung"] = true
		_sprung_knopf(beute.b.pos + Vector3(0, 0.3, 0))
	_schlag -= dt
	if _schlag <= -0.45:
		var t := _auto_ziel(1.05)
		if t:
			_schlag = 0.42
			_schlag_ziel = t.nr
	var weich := 9.0
	if _schlag > -0.12 and tiere.has(_schlag_ziel):
		var p: Vector3 = tiere[_schlag_ziel].b.pos
		var dir := (p - schulter).normalized()
		var bas := Basis.looking_at(dir, Regeln.OBEN)
		# Ausholen, dann nach vorn zustechen
		var tief := -0.3 if _schlag > 0.16 else lerpf(0.2, -0.3, clampf((_schlag + 0.12) / 0.28, 0, 1))
		var ort := schulter + dir * clampf(schulter.distance_to(p) - 0.5 + tief, 0.02, 0.85) + bas.y * 0.06
		wunsch = Transform3D(bas * Basis.from_euler(Vector3(-0.1, 0, 0)), ort)
		weich = 14.0 if _schlag > 0.16 else 45.0
	_rechts.global_transform = _rechts.global_transform.orthonormalized().interpolate_with(wunsch, 1.0 - exp(-weich * dt))
	# Linke Hand: Faden auf ein Tier in mittlerer Entfernung
	var takt := fmod(_auto_uhr, 4.5)
	var opfer: Tier = null
	for t: Tier in tiere.values():
		var d := t.b.pos - kopf
		if t.zustand == FLIEGT and d.length() > 1.2 and d.length() < 4.2 and (g.inverse() * d).z < -0.4 and t.nr != _schlag_ziel and not (_demo and _demo.held == t and _demo.uhr < 7.5):
			if opfer == null or t.nr == _faden_ziel:
				opfer = t
	_faden_ziel = opfer.nr if opfer else -1
	var l_ort := kopf + g * Vector3(-0.3, -0.38, -0.42)
	var l_blick := opfer.b.pos if opfer else l_ort + g * Vector3(0.1, -0.12, -1)
	if _kokon() and _kokon().uhr < _halten() - 1.1:      # Kokon zum Mund
		l_ort = kopf + g * Vector3(-0.04, -0.2, -0.24)
		l_blick = l_ort + g * Vector3(0.25, 0.1, -1)
	var l_wunsch := Transform3D(Basis.looking_at(l_blick - l_ort, Regeln.OBEN), l_ort)
	_links.global_transform = _links.global_transform.orthonormalized().interpolate_with(l_wunsch, 1.0 - exp(-9.0 * dt))
	_auto_knopf = {
		"faden": opfer != null and takt > 0.8 and takt < 3.4,
		"beben": phase != ENDE and _auto_uhr > 9.0 and _beben_pause <= 0.0 and fmod(_auto_uhr, 0.4) < 0.2,
		"klebnetz": _auto_uhr > 7.0 and _klebnetz_pause <= 0.0,
		"sprung": springen,
	}
	if phase == WARTEN:
		_auto_knopf["beben"] = _auto_uhr > 5.6 and fmod(_auto_uhr, 0.4) < 0.2

# ---------- Spieler und Schwarm ----------
func _von_peer(p: int) -> Tier:
	for t: Tier in tiere.values():
		if t.peer == p and p != 0:
			return t
	return null

func _neues_tier(art: String, titel: String, peer: int, farbe: int) -> Tier:
	var t := Tier.new()
	_nr += 1
	t.nr = _nr
	t.peer = peer
	t.titel = titel
	t.farbe = farbe
	t.b.art = art
	tiere[t.nr] = t
	_an_rand(t)
	return t

func _modell_dazu(t: Tier) -> void:
	t.modell = InsektModell.new().bauen(t.b.art, Regeln.FARBEN[t.farbe], t.titel, 0.6 if t.helfer_zeit > 0.0 else 1.0)
	add_child(t.modell)
	t.modell.ton_an()
	t.modell.setze(t.b.pos, t.b.yaw, 0.0, true)
	t.modell.schluepfen()

func _neuer_spieler(peer: int, titel: String, art: String, wie_gut := 0.5) -> void:
	var t := _von_peer(peer)
	if t:
		_entfernen(t)
	var belegt := []
	for x: Tier in tiere.values():
		if _ist_mensch(x):
			belegt.append(x.farbe)
	var farbe := 0
	while belegt.has(farbe) and farbe < Regeln.FARBEN.size() - 1:
		farbe += 1
	t = _neues_tier(art, titel if titel != "" else "#" + art, peer, farbe)
	t.koennen = wie_gut
	t.schutz = Regeln.SCHUTZ * Regeln.trost(wie_gut, Regeln.HILFE_SCHUTZ)      # Wer mitten in der Runde kommt, wird nicht sofort gefangen
	_modell_dazu(t)
	_auffuellen()
	netz.ereignis.rpc_id(peer, "spinne", {"art": spinnen_art})
	netz.ereignis.rpc_id(peer, "du", {"nr": t.nr, "pos": t.b.pos, "yaw": t.b.yaw})
	klang.spiele("ruf")
	print("DABEI ", t.titel, " als ", art)

func _spieler_weg(peer: int) -> void:
	var t := _von_peer(peer)
	if t:
		print("WEG ", t.titel)
		_entfernen(t)
		_auffuellen()

## Von manchen Sprüchen gibt es zwei Fassungen. Sie wechseln sich ab.
func _naechster_spruch(t: Tier) -> int:
	t.spruch = 3 - t.spruch
	return t.spruch

## Ein Spruch auf der Quest. Computer-Insekten reden nur ab und zu, und echte Mitspieler dürfen sie unterbrechen.
## Sonst redet die Spinne aus, auch wenn sie viele kurz nacheinander fängt. Nur ein Diebstahl geht immer vor.
func _spruch(was: String, t: Tier, n: int) -> void:
	if t.helfer_zeit > 0.0 or (t.peer == 0 and _spruch_pause > 0.0):
		return
	if klang.dialog(was, t.b.art, spinnen_art, n, "s", t.b.pos, t.peer != 0 and (was == "klau" or not _mensch_redet)):
		_spruch_pause = Regeln.SPRUCH_PAUSE
		_mensch_redet = t.peer != 0

func _entfernen(t: Tier) -> void:
	_fallen_lassen(t)
	tiere.erase(t.nr)
	if t.modell:
		t.modell.queue_free()

## Füllt den Schwarm mit Computer-Insekten auf oder schickt überzählige weg.
func _auffuellen() -> void:
	var echte := 0
	var computer: Array[Tier] = []
	for t: Tier in tiere.values():
		if _ist_mensch(t):
			echte += 1
		elif t.helfer_zeit <= 0.0:
			computer.append(t)
	var soll := maxi(0, Regeln.SCHWARM_GROESSE - echte)
	while computer.size() > soll:
		_entfernen(computer.pop_back())
	while computer.size() < soll:
		var t := _neues_tier(Regeln.REIHENFOLGE[_nr % Regeln.REIHENFOLGE.size()], "", 0, 7)
		_modell_dazu(t)
		if phase == WARTEN:           # Vor dem Start ist nur die eigene Figur zu sehen. _start() weckt sie.
			t.zustand = TOT
			t.uhr = INF
			t.modell.visible = false
		computer.append(t)
	_liste_senden()

func _liste_senden() -> void:
	var l := {}
	for t: Tier in tiere.values():
		l[t.nr] = [t.titel, t.b.art, t.farbe, t.helfer_zeit > 0.0]
	netz.ereignis.rpc("liste", l)

func _an_rand(t: Tier) -> void:
	# Jede Art kommt aus ihrem eigenen Nest
	t.b.pos = Regeln.NESTER[t.b.art] + Vector3(randf_range(-0.15, 0.15), 0, randf_range(-0.15, 0.15))
	t.b._grenzen()
	if t.modell:
		t.modell.schluepfen()
	t.jagt = randf() < Regeln.JAGT_SPINNE
	t.lieblings = randi() % Regeln.FUTTER.size()
	t.b.schau(Regeln.futter_ort(t.lieblings) - t.b.pos)
	t.b.impuls = Vector3.ZERO
	t.b.steigen = 0.0
	t.b.haelt = false
	t.b.starr = 0.0
	t.biss_pause = 0.5
	t.flucht = 0.0

func _lage(peer: int, pos: Vector3, yaw: float, pitch: float) -> void:
	var t := _von_peer(peer)
	if t and t.zustand == FLIEGT:
		t.b.pos = pos
		t.b.yaw = yaw
		t.b.pitch = pitch
		t.b._grenzen()

func _an(t: Tier, was: String, daten := {}) -> void:
	if t.peer != 0:
		netz.ereignis.rpc_id(t.peer, was, daten)

## Effekt auf allen Geräten zeigen.
func _effekt(was: String, daten: Dictionary) -> void:
	Effekte.zeigen(was, daten, feld, klang)
	netz.ereignis.rpc(was, daten)

## Wirft Krabbler zur Seite und vom Netz hoch, Flieger zurück in den Wald.
func _schubs(t: Tier, d: Vector3, kraft: float, hoch: float) -> Vector3:
	var flach := Vector3(d.x, 0, d.z).normalized()
	return flach * kraft * 0.5 + Vector3(0, -kraft, 0) if t.b.fliegt() else flach * kraft + Vector3(0, hoch, 0)

func _stoss(t: Tier, v: Vector3) -> void:
	if t.peer == 0:
		t.b.stossen(v)
	else:
		_an(t, "stoss", {"v": v})

# ---------- Fähigkeiten der Tiere ----------
func _faehigkeit(t: Tier) -> void:
	if t == null or t.zustand != FLIEGT or t.b.starr > 0.0 or _vorsprung() or t.kann_pause > 0.0 or t.helfer_zeit > 0.0:
		return
	var a: Dictionary = Regeln.ARTEN[t.b.art]
	t.kann_pause = a["kann_pause"]
	t.wirkt = a["kann_dauer"]
	match t.b.art:
		"ameise":
			for i in Regeln.HELFER_ANZAHL:
				var h := _neues_tier("ameise", "", 0, t.farbe)
				h.helfer_zeit = Regeln.HELFER_DAUER
				h.b.pos = t.b.pos + Vector3(0.35 if i % 2 == 0 else -0.35, 0, 0.2)
				h.b.yaw = t.b.yaw
				_modell_dazu(h)
			_liste_senden()
			_effekt("ruf", {"pos": t.b.pos, "farbe": t.farbe})
		"hundertfuesser":
			var kopf := _kralle.to_global(Werkzeuge.KOPF)
			var trifft := t.b.pos.distance_to(kopf) < Regeln.GIFT_WEITE
			var ende := kopf if trifft else t.b.pos + t.b.vorne() * Regeln.GIFT_WEITE
			if trifft:
				_vergiftet = Regeln.GIFT_DAUER
				if phase == SPIEL:
					_spinne_verletzt(Regeln.GIFT_SCHADEN)
				_brummen(_rechts, 0.8, 0.4)
			_effekt("gift", {"von": t.b.pos + Vector3(0, 0.1, 0), "nach": ende})
		"wanze":
			_effekt("wolke", {"pos": t.b.pos + Vector3(0, 0.15, 0)})
		"heuschrecke":
			if t.peer == 0:
				t.b.springen()
			_effekt("sprung", {"pos": t.b.pos})
		"sandlaeufer":
			_effekt("blitz", {"pos": t.b.pos})
		"eichelbohrer":
			_effekt("bohren", {"pos": t.b.pos})
		"minotaurus":
			if t.peer == 0:
				t.b.rammen()
			_effekt("hornstoss", {"pos": t.b.pos})
		"walker":                              # Vor Schreck reißt der Faden, und alle Gefangenen kommen frei
			_faden_rest = 0.0
			_faden_leer = true
			_effekt("zirpen", {"pos": t.b.pos})
			_brummen(_links, 1.0, 0.3)
			for x: Tier in tiere.values():
				if x.zustand == GEFANGEN:
					_befreien(x)
		"motte":
			_effekt("schuppen", {"pos": t.b.pos})
		"wespe":
			_effekt("sturz", {"pos": t.b.pos, "farbe": t.farbe})

func _zappeln(peer: int) -> void:
	var t := _von_peer(peer)
	if t and t.zustand == GEFANGEN:
		t.zappeln += 1
		_brummen(_links, 0.4, 0.05)
		if t.zappeln >= Regeln.zappeln_noetig(_gerade(t), spinnen_art):
			_befreien(t)

func _befreien(t: Tier) -> void:
	t.zustand = FLIEGT
	t.biss_pause = 0.8
	var weg := -_druese.global_basis.z
	t.b.pos = _druese.to_global(Werkzeuge.DUESE) + weg * 0.3
	t.b.schau(weg)
	t.b._grenzen()
	var n := _naechster_spruch(t)              # Quest und Handy sagen denselben
	_an(t, "befreit", {"pos": t.b.pos, "yaw": t.b.yaw, "v": weg * 5.0 + Vector3(0, 0.0 if t.b.fliegt() else 2.0, 0), "n": n})
	_effekt("frei", {"pos": t.b.pos, "farbe": t.farbe})
	_spruch("frei", t, n)

func _erledigt(t: Tier, wie := "gestochen") -> void:
	if t.helfer_zeit > 0.0:
		_entfernen(t)
		_liste_senden()
		return
	_fallen_lassen(t)
	t.zustand = TOT
	t.ende_text = wie
	t.erwischt += 1
	if phase == SPIEL:
		_pech_setzen(t, t.pech + 1)
	t.uhr = Regeln.NEUSTART_ZEIT / Regeln.trost(_gerade(t), Regeln.HILFE_NEUSTART)
	var n := _naechster_spruch(t)
	_an(t, "tot", {"zeit": t.uhr, "wie": wie, "n": n})
	if phase == SPIEL:
		_spruch("fang", t, n)

# ---------- Spielablauf ----------
const TEST_HALTEN := 1.0

## Nach jeder Runde geht es zurück auf die Startseite. Dort sucht man in Ruhe die nächste Spinne aus.
func _zur_startseite() -> void:
	klang.schweig()
	phase = WARTEN
	rat.aus()
	_ende_uhr = 0.8                # Ein zweiter schneller Druck soll sie nicht gleich wieder wegwischen
	reste = Regeln.volles_futter()
	gestohlen = 0
	_benommen = 0.0
	_vergiftet = 0.0
	_klebnetz = 0.0
	spinnen_leben = Regeln.SPINNE_LEBEN
	_alarm.clear()
	_zentrieren()
	for t: Tier in tiere.values():
		if t.helfer_zeit > 0.0:
			_entfernen(t)
		elif t.peer == 0:           # Computer-Insekten warten unsichtbar, _start() weckt sie
			t.zustand = TOT
			t.uhr = INF
			t.modell.visible = false
		elif t.zustand != FLIEGT:   # Wer am Handy sitzt, darf schon wieder üben
			t.zustand = FLIEGT
			_an_rand(t)
			_an(t, "lebt", {"pos": t.b.pos, "yaw": t.b.yaw})
	_liste_senden()

## Die Brille wurde gerade aufgesetzt. Oft lag sie beim Start noch auf dem Tisch, dann stimmt "vorne" nicht.
func _aufgesetzt() -> void:
	if phase != SPIEL:
		_zentriert = false
		_ende_uhr = maxf(_ende_uhr, 0.8)

## Vor und nach der Runde bleibt die Tafel vor den Augen, egal wohin man schaut.
func _vorn_nachfuehren(dt: float) -> void:
	if phase == SPIEL or _demo:
		_vorn_winkel = 0.0
		_vorn_folgt = false
		_vorn = Regeln.WALD
		return
	var z := Regeln.WALD.inverse() * _kopf.global_basis.z
	if Vector2(z.x, z.z).length() > 0.3:
		var ziel := atan2(z.x, z.z)
		var weg := absf(angle_difference(_vorn_winkel, ziel))
		_vorn_folgt = weg > (0.05 if _vorn_folgt else 0.45)      # Kleine Blicke zur Seite lassen sie stehen
		if _vorn_folgt:
			_vorn_winkel = lerp_angle(_vorn_winkel, ziel, 1.0 - exp(-4.0 * dt))
	_vorn = Regeln.WALD * Basis(Vector3.UP, _vorn_winkel)

func _start() -> void:
	klang.schweig()
	phase = SPIEL
	zeit = Regeln.RUNDEN_DAUER + (0.0 if _demo else Regeln.VORSPRUNG + Regeln.NEU_VORSPRUNG * minf(1.0, _neu()))
	reste = Regeln.volles_futter()
	gestohlen = 0
	gerettet = 0
	_benommen = 0.0
	_alarm.clear()
	spinnen_leben = Regeln.SPINNE_LEBEN
	gefressen = 0
	erlegt = 0
	gefangen = 0
	_beben_pause = 0.0
	_klebnetz_pause = 0.0
	_sprung_pause = 0.0
	_zentrieren()
	for t: Tier in tiere.values():
		t.schaden = 0.0
		t.erwischt = 0
		_pech_setzen(t, 0)
		t.ladung = -1
		t.geklaut = 0
		t.kann_pause = 0.0
		t.zustand = FLIEGT
		_an_rand(t)
		_an(t, "lebt", {"pos": t.b.pos, "yaw": t.b.yaw})
	if _ist_neu():                   # Nicht alle auf einmal: Computer-Insekten kommen einzeln
		var wartet := zeit - Regeln.RUNDEN_DAUER
		var n := _menschen()
		for t: Tier in tiere.values():
			if not _ist_mensch(t) and t.helfer_zeit <= 0.0:
				if n > 0:
					t.zustand = TOT
					t.uhr = wartet + n * Regeln.NEU_NACHEINANDER
				n += 1
	rat.aus()
	if _ist_neu() and not _geuebt and not optionen.has("auto"):
		rat.ueben()
	if test:
		test.start()
	_effekt("start", {})
	Klang.vorladen()
	var erster := ""
	for t: Tier in tiere.values():
		if erster == "" or t.peer != 0:
			erster = t.b.art
	_spruch_pause = 0.0
	_mensch_redet = false
	klang.dialog("start", erster, spinnen_art, 1, "s", Regeln.NESTER.get(erster, Vector3.ZERO), true, 1.2)
	print("START")

func _ende() -> void:
	phase = ENDE
	rat.aus()
	_wissen = Regeln.wissen(["spinne", spinnen_art, spinnen_art].pick_random())
	_ende_uhr = 2.5
	var bester := ""
	var best := 0
	var redner: Tier = null                    # Für den Schwarm spricht der beste Dieb, sonst ein echter Mitspieler
	for t: Tier in tiere.values():
		t.ladung = -1
		if t.helfer_zeit <= 0.0 and (redner == null or t.geklaut > redner.geklaut or (t.geklaut == redner.geklaut and t.peer != 0 and redner.peer == 0)):
			redner = t
		if t.geklaut > best and t.titel != "":
			best = t.geklaut
			bester = t.titel
	_effekt("ende", {"gerettet": gestohlen < Regeln.FUTTER.size(), "gestohlen": gestohlen, "bester": bester, "beute": best, "erlegt": erlegt, "gefangen": gefangen})
	_bester = bester
	if redner:
		klang.dialog("insekten_sieg" if gestohlen >= Regeln.FUTTER.size() else "spinnen_sieg", redner.b.art, spinnen_art, 1, "s", redner.b.pos, true, 1.2)
	if test:
		test.ende()
	_dazulernen()
	print("ENDE gestohlen=", gestohlen, " gerettet=", gerettet, " zeit=", int(zeit), " gefressen=", gefressen, " erlegt=", erlegt, " gefangen=", gefangen, " bester=", bester)

var _bester := ""
var _spruch_pause := 0.0
var _mensch_redet := false       # Im letzten Wortwechsel ging es um einen echten Mitspieler

func _ende_tafel() -> String:
	var kopf := Sprache.t("GEWONNEN! DEIN SCHATZ IST SICHER!", "YOU WIN! YOUR TREASURE IS SAFE!")
	if gestohlen >= Regeln.FUTTER.size():
		kopf = Sprache.t("ALLE SCHÄTZE GESTOHLEN! DIE INSEKTEN GEWINNEN!", "ALL TREASURES STOLEN! THE INSECTS WIN!")
	kopf += "\n" + Sprache.t("%d gestohlen, %d zurückgeholt", "%d stolen, %d rescued") % [gestohlen, gerettet]
	kopf += "\n" + Sprache.t("%d gefressen, %d erstochen", "%d eaten, %d stung") % [gefressen, erlegt]
	return kopf + ("\n" + Sprache.t("Meisterdieb: %s", "Master thief: %s") % Sprache.figur(_bester) if _bester != "" else "")

var _wissen := Regeln.wissen("spinne")

## Am Anfang der Runde warten die Insekten in ihren Nestern.
func _vorsprung() -> bool:
	return phase == SPIEL and zeit > Regeln.RUNDEN_DAUER

func _process(dt: float) -> void:
	if dt > 0.05 and _xr and OS.is_debug_build():
		print("HAENGER %d ms, Phase %d" % [dt * 1000.0, phase])
	dt = minf(dt, 0.05)
	if not _xr or optionen.has("auto"):
		_maus_haende()
	_beben_pause = maxf(0.0, _beben_pause - dt)
	_klebnetz_pause = maxf(0.0, _klebnetz_pause - dt)
	_klebnetz = maxf(0.0, _klebnetz - dt)
	_vergiftet = maxf(0.0, _vergiftet - dt)
	_ende_uhr = maxf(0.0, _ende_uhr - dt)
	_spruch_pause = maxf(0.0, _spruch_pause - dt)
	if _benommen > 0.0:
		_benommen -= dt
		if _benommen <= 0.0:
			spinnen_leben = Regeln.SPINNE_LEBEN
	var druck := _neu_gedrueckt("beben")
	if phase != SPIEL:
		_aussuchen()
		if druck and _ende_uhr <= 0.0 and not _waermt:
			if phase == ENDE:
				_zur_startseite()
				if test:
					test.weiter()
			else:
				_start()
	else:
		if druck:
			_beben()
		if _neu_gedrueckt("klebnetz"):
			_klebnetz_an()
		if rat.uebt():               # Die Insekten warten, bis die Spinne ihre Griffe kennt
			for t: Tier in tiere.values():
				if t.zustand == TOT:
					t.uhr += dt
			if rat.uebung_schritt(self, dt) and rat.alles_geschafft:
				_geuebt = true
				_merken()
		else:
			zeit -= dt
		if test and not rat.uebt():
			test.schritt(dt)
		if zeit <= 0.0 or gestohlen >= Regeln.FUTTER.size():
			zeit = maxf(0.0, zeit)
			_ende()
	_spinne_bewegen(dt)
	spinne.setze(_kopf.global_transform, _rechts.global_transform, _links.global_transform)
	_faden_ziehen(dt)
	for t: Tier in tiere.values():
		_tier_schritt(t, dt)
	_krallen_schlag(dt)
	_fressen_pruefen()
	_warnen(dt)
	feld.futter_zeigen(reste if phase != WARTEN else Regeln.kein_futter())
	klang.musik("musik_spiel" if phase == SPIEL else "musik_menue")
	_anzeigen()
	_sende_uhr -= dt
	if _sende_uhr <= 0.0:
		_sende_uhr = 1.0 / 30.0
		_welt_senden()

func _beben() -> void:
	if _beben_pause > 0.0:
		return
	_beben_pause = _pause(Regeln.BEBEN_PAUSE, "beben_pause")
	var weite := _wert(Regeln.BEBEN_WEITE, "beben_weite")
	var mitte := Vector3(_kopf.global_position.x, Regeln.BODEN + 0.3, _kopf.global_position.z)
	var betaeubt: Array[Tier] = []
	for t: Tier in tiere.values():
		var d := t.b.pos - mitte
		if t.zustand == FLIEGT and d.length() < weite and not _hoerner(t):
			if spinnen_art == "baboon":      # Betäubt lässt jedes Insekt los und fällt auf den Waldboden
				betaeubt.append(t)
			else:
				_stoss(t, _schubs(t, d, _wert(Regeln.BEBEN_KRAFT, "beben_kraft"), 2.6))
			t.biss_pause = maxf(t.biss_pause, 0.6)
	_erstarren(betaeubt, "betaeubt", Regeln.BETAEUBT_DAUER)
	_effekt("beben", {"pos": mitte, "weite": weite})
	_brummen(_rechts, 1.0, 0.25)
	_brummen(_links, 1.0, 0.25)

## Betäubt oder verliebt: Diese Insekten können sich eine Weile nicht rühren.
func _erstarren(wer: Array[Tier], wie: String, dauer: float) -> void:
	if wer.is_empty():
		return
	for t in wer:
		if wie == "betaeubt":
			_fallen_lassen(t)
		t.b.erstarren(dauer, wie == "betaeubt")
		t.modell.erstarren(dauer, wie)
	netz.ereignis.rpc("starr", {"nrs": wer.map(func(t: Tier) -> int: return t.nr), "wie": wie, "dauer": dauer})

func _klebnetz_an() -> void:
	if _klebnetz_pause > 0.0:
		return
	_klebnetz_pause = _pause(Regeln.KLEBNETZ_PAUSE, "klebnetz_pause")
	_klebnetz = Regeln.KLEBNETZ_DAUER
	if spinnen_art == "pfau":            # Sie tanzt, und alle im Netz bleiben verliebt stehen
		spinne.tanzen()
		var verliebt: Array[Tier] = []
		for t: Tier in tiere.values():
			if t.zustand == FLIEGT and t.b.starr <= 0.0 and Regeln.BODEN - t.b.pos.y < Regeln.VERLIEBT_TIEFE:
				verliebt.append(t)
		_erstarren(verliebt, "verliebt", Regeln.VERLIEBT_DAUER)
		_effekt("tanz", {"pos": Vector3(_kopf.global_position.x, Regeln.BODEN + 0.3, _kopf.global_position.z)})
		if not verliebt.is_empty():
			klang.dialog("tanz", "", spinnen_art, 1, "s", Vector3.ZERO)
	else:
		_effekt("klebnetz", {"pos": Vector3(0, Regeln.BODEN + 0.02, 0)})
	_brummen(_links, 0.6, 0.3)

func _faden_ziehen(dt: float) -> void:
	var kokon := _kokon() != null
	var will := _knopf("faden") and _benommen <= 0.0 and (not kokon or not _faden_opfer.is_empty())      # Erst fressen, dann wieder fangen
	if _faden_leer and (not will or _faden_rest > 1.5):
		_faden_leer = _faden_rest < 0.4
	_faden_an = will and not _faden_leer and _faden_rest > 0.0
	if _faden_an:
		_faden_rest -= dt
		if _faden_rest <= 0.0:
			_faden_leer = true
	else:
		_faden_rest = minf(_faden_voll(), _faden_rest + dt * _faden_voll() * _nachladen() / Regeln.FADEN_LADEN)
	if _faden_ton.playing != _faden_an:
		_faden_ton.playing = _faden_an
	var duese := _druese.to_global(Werkzeuge.DUESE)
	if not _faden_an:
		_faden_opfer.clear()
		_faden_lang = 0.0
		_faden_ende = duese
		_faeden_zeigen(duese)
		return
	var richtung := -_druese.global_basis.z
	var weite := _wert(Regeln.FADEN_WEITE, "faden_weite")
	if _faden_lang == 0.0:
		_effekt("schuss", {"pos": duese})
	_faden_lang = minf(_faden_lang + dt * 16.0, weite)     # Der Faden schießt hinaus
	# Was klebt noch? Was los ist, fällt weg.
	_faden_opfer = _faden_opfer.filter(func(n: int) -> bool: return tiere.has(n) and _faden_haelt(tiere[n]) and tiere[n].b.pos.distance_to(duese) <= weite + 0.8)
	while not kokon and _faden_opfer.size() < int(_wert(1.0, "faden_anzahl")):
		var neu := _faden_sucht(duese, richtung)
		if neu == null:
			break
		_faden_opfer.append(neu.nr)
		_effekt("klebt", {"pos": neu.b.pos})
		_brummen(_links, 0.7, 0.1)
	if _faden_opfer.is_empty():
		_faden_ende = duese + richtung * _faden_lang - Regeln.OBEN * 0.02 * _faden_lang * _faden_lang
		_faeden_zeigen(duese)
		return
	_brummen(_links, 0.2, 0.05)
	_faden_ende = tiere[_faden_opfer[0]].b.pos
	_faeden_zeigen(duese)
	for n: int in _faden_opfer.duplicate():
		_heranziehen(tiere[n], duese, dt)

## Das Tier, auf das der Faden am besten zielt. Hängt schon eins daran, fliegen die nächsten Fäden breit gefächert.
func _faden_sucht(duese: Vector3, richtung: Vector3) -> Tier:
	var t: Tier = null
	var best := deg_to_rad(Regeln.FADEN_WINKEL * _spinnen_hilfe() if _faden_opfer.is_empty() else Regeln.FADEN_FAECHER)
	for x: Tier in tiere.values():
		var w := richtung.angle_to(x.b.pos - duese) * Regeln.hilfe(_gerade(x), Regeln.HILFE_TREFFER)      # Auf Profis zielt der Faden leichter als auf Neue
		if w < best and x.b.pos.distance_to(duese) < _faden_lang + 0.2 and not x.nr in _faden_opfer and _faden_haelt(x):
			best = w
			t = x
	return t

func _heranziehen(t: Tier, duese: Vector3, dt: float) -> void:
	var d := t.b.pos - duese
	if d.length() >= 0.3:
		var zug := -d.normalized() * _wert(Regeln.FADEN_KRAFT, "faden_kraft")
		if t.peer == 0:
			t.b.pos += zug * dt
		else:
			netz.zug.rpc_id(t.peer, zug)
		return
	_faden_opfer.erase(t.nr)
	gefangen += 1
	if t.helfer_zeit > 0.0:
		_effekt("zack", {"pos": t.b.pos, "farbe": t.farbe})
		_erledigt(t)
		return
	t.zustand = GEFANGEN
	_fallen_lassen(t)
	t.zappeln = 0
	t.b.starr = 0.0
	t.uhr = _halten()
	_an(t, "gefangen", {})
	_effekt("schnapp", {"pos": t.b.pos, "farbe": t.farbe})
	_brummen(_links, 1.0, 0.2)

## Zeichnet alle Fäden. Den ersten kennt das iPhone aus der Lage der Welt, von den anderen erfährt es hier.
func _faeden_zeigen(duese: Vector3) -> void:
	feld.linie("faden", _faden_an, duese, _faden_ende, 0.006)
	var mehr := _faden_opfer.slice(1)
	for i in Regeln.FAEDEN_HOECHSTENS - 1:
		feld.linie("faden%d" % i, i < mehr.size(), duese, tiere[mehr[i]].b.pos if i < mehr.size() else duese, 0.006)
	if mehr != _faeden_alt:
		_faeden_alt = mehr
		netz.ereignis.rpc("faeden", {"nrs": mehr})

## So lange bleibt ein gefangenes Insekt eingewickelt.
func _halten() -> float:
	return _wert(Regeln.GEFANGEN_MAX, "halten")

func _faden_haelt(t: Tier) -> bool:
	return t.zustand == FLIEGT and t.schutz <= 0.0 and not _vorsprung() and not feld.in_wolke(t.b.pos) and not (t.b.art == "motte" and t.wirkt > 0.0 and spinnen_art != "bola") and not (_demo and _demo.held == t and _demo.uhr < 7.5)

## Der Minotauruskäfer stürmt gerade mit gesenkten Hörnern.
func _hoerner(t: Tier) -> bool:
	return t.b.art == "minotaurus" and t.wirkt > 0.0

func _kokon() -> Tier:
	for t: Tier in tiere.values():
		if t.zustand == GEFANGEN:
			return t
	return null

## Kokon zum Mund führen: Die Spinne frisst das Insekt und bekommt Leben zurück.
func _fressen_pruefen() -> void:
	var t := _kokon()
	if t == null or t.uhr > _halten() - 0.5:
		return
	var mund := _kopf.global_position - _kopf.global_basis.z * 0.1 - _kopf.global_basis.y * 0.1
	if t.b.pos.distance_to(mund) > Regeln.FRESSEN_NAH and not _knopf("fressen"):
		return
	gefressen += 1
	spinnen_leben = minf(Regeln.SPINNE_LEBEN, spinnen_leben + Regeln.FRESSEN_HEILT)
	_effekt("gefressen", {"pos": t.b.pos, "farbe": t.farbe})
	_brummen(_links, 1.0, 0.3)
	spinne.fressen()
	_erledigt(t, "gefressen")

func _spinne_verletzt(s: float) -> void:
	if _benommen > 0.0:
		return
	spinnen_leben = maxf(0.0, spinnen_leben - s)
	if spinnen_leben <= 0.0:                 # Kurz benommen, dann geht es weiter
		_benommen = Regeln.SPINNE_BENOMMEN
		_effekt("benommen", {"pos": _kopf.global_position})
	_brummen(_rechts, 0.9, 0.2)
	_brummen(_links, 0.9, 0.2)

## So stark ist ein Biss: So viel löst er einen Schatz, und so weh tut er der Spinne.
func _biss(t: Tier) -> float:
	var gebohrt := t.b.art == "eichelbohrer" and t.wirkt > 0.0
	return Regeln.ARTEN[t.b.art]["biss"] * (0.5 if t.helfer_zeit > 0.0 else 1.0) * (Regeln.BOHR_FAKTOR if gebohrt else 1.0)

## Ein Insekt beißt die Spinne selbst.
func _spinne_beissen(t: Tier) -> void:
	var s := _biss(t)
	_spinne_verletzt(s)
	t.schaden += s
	t.wirkt = 0.0 if t.b.art == "eichelbohrer" else t.wirkt
	t.biss_pause = Regeln.BISS_PAUSE
	t.flucht = randf_range(1.0, 2.0)
	var k := _kopf.global_position
	var weg := Vector3(t.b.pos.x - k.x, 0, t.b.pos.z - k.z)
	weg = weg.normalized() if weg.length() > 0.05 else Vector3.RIGHT
	t.ziel = t.b.pos + (Vector3(weg.x, -2.4, weg.z) if t.b.fliegt() else weg * 1.8)
	t.jagt = randf() < Regeln.JAGT_SPINNE
	_stoss(t, _schubs(t, weg, 3.5, 1.8))
	_an(t, "gebissen", {"schaden": s, "spinne": true})
	_effekt("spinnenbiss", {"pos": t.b.pos})

func _krallen_schlag(dt: float) -> void:
	var kopf := _kralle.to_global(Werkzeuge.KOPF)
	# Beim Laufen zählt nur die Hand, im Sprung auch der Schwung des ganzen Körpers.
	var in_hand := _rig.to_local(kopf)
	var tempo := (kopf.distance_to(_kopf_alt) if _springt else in_hand.distance_to(_stachel_alt)) / maxf(dt, 0.001)
	_stachel_alt = in_hand
	_schlag_tempo = lerpf(_schlag_tempo, tempo, 0.5)
	if _vergiftet <= 0.0 and _benommen <= 0.0 and _schlag_tempo > Regeln.KRALLE_TEMPO:
		for t: Tier in tiere.values():
			if t.zustand != FLIEGT or t.schutz > 0.0 or (_demo and _demo.held == t and _demo.uhr < 7.5):
				continue
			var nah := Geometry3D.get_closest_point_to_segment(t.b.pos, _kopf_alt, kopf)
			var weit := Regeln.KRALLE_RADIUS * _spinnen_hilfe(0.6) / Regeln.hilfe(_gerade(t), Regeln.HILFE_TREFFER)
			if nah.distance_to(t.b.pos) < weit and _hoerner(t):
				_vergiftet = Regeln.HORN_TAUB
				_effekt("abgeprallt", {"pos": t.b.pos})
				_brummen(_rechts, 1.0, 0.3)
				break
			if nah.distance_to(t.b.pos) < weit:
				erlegt += 1
				_effekt("zack", {"pos": t.b.pos, "farbe": t.farbe})
				_brummen(_rechts, 1.0, 0.15)
				_erledigt(t)
	_kopf_alt = kopf
	var taub := _vergiftet > 0.0 or _benommen > 0.0
	_kralle.get_node("Vergiftet").visible = taub
	_kralle.get_node("Scharf").visible = not taub

func _tier_schritt(t: Tier, dt: float) -> void:
	t.biss_pause = maxf(0.0, t.biss_pause - dt)
	t.kann_pause = maxf(0.0, t.kann_pause - dt)
	t.wirkt = maxf(0.0, t.wirkt - dt)
	t.schutz = maxf(0.0, t.schutz - dt)
	if t.helfer_zeit > 0.0:
		t.helfer_zeit -= dt
		if t.helfer_zeit <= 0.0:
			_entfernen(t)
			_liste_senden()
			return
	match t.zustand:
		TOT:
			t.uhr -= dt
			if t.uhr <= 0.0:
				t.zustand = FLIEGT
				if _ist_mensch(t):
					t.schutz = Regeln.SCHUTZ * Regeln.trost(_gerade(t), Regeln.HILFE_SCHUTZ)
				_an_rand(t)
				_an(t, "lebt", {"pos": t.b.pos, "yaw": t.b.yaw})
				t.modell.setze(t.b.pos, t.b.yaw, 0.0, true)
		GEFANGEN:
			if t.ki >= 0.0:
				Testmodus.tippen(self, t, dt)
				if t.zustand != GEFANGEN:
					return
			t.uhr -= dt
			t.b.pos = _druese.to_global(Vector3(0, 0.08, -0.02) + _platz(t))
			if t.uhr <= 0.0:
				_befreien(t)
		FLIEGT:
			if t.b.starr > 0.0:                # Betäubt oder verliebt: kein Laufen, kein Knabbern
				if t.peer == 0:
					t.b.schritt(dt, Vector2.ZERO)
				else:                          # Das iPhone rechnet den Sturz selbst
					t.b.starr -= dt
				t.b.haelt = false
				t.modell.visible = true
				t.modell.setze(t.b.pos, t.b.yaw, t.b.pitch)
				return
			if t.peer == 0 and not _vorsprung():
				_computer(t, dt)
			var f := Regeln.am_schatz(t.b.pos, reste) if phase == SPIEL and t.ladung < 0 else -1
			t.b.haelt = f >= 0
			if phase == SPIEL and t.ladung >= 0:
				if Regeln.am_bau(t.b.art, t.b.pos):
					_heimgebracht(t)
			elif phase == SPIEL and not _vorsprung() and t.biss_pause <= 0.0:
				if f >= 0:
					_knabbern(t, f)
				elif _an_der_spinne(t):
					_spinne_beissen(t)
	t.modell.visible = t.zustand != TOT and (t.schutz <= 0.0 or fmod(t.schutz, 0.24) > 0.08)      # Blinkt, solange es geschützt ist
	t.modell.verpacken(t.zustand == GEFANGEN)
	t.modell.scale = Vector3.ONE * (InsektModell.KOKON_GROSS if t.zustand == GEFANGEN else (0.6 if t.helfer_zeit > 0.0 else 1.0))
	t.modell.setze(t.b.pos, t.b.yaw, t.b.pitch)

## Hängen mehrere Kokons an der Drüse, liegen sie nebeneinander.
func _platz(t: Tier) -> Vector3:
	var i := 0
	for x: Tier in tiere.values():
		if x == t:
			break
		if x.zustand == GEFANGEN:
			i += 1
	return Vector3([0.0, 0.13, -0.13][i % 3], 0.02 * i, 0)

## Krabbler beißen von unten in die Beine, Flieger durch das Netz oder draußen im Wald.
func _an_der_spinne(t: Tier) -> bool:
	var d := t.b.pos - _kopf.global_position
	if _springt:
		return false
	if _draussen:
		return t.b.fliegt() and d.length() < 0.5
	return Vector2(d.x, d.z).length() < 0.45 and t.b.pos.y > Regeln.BODEN - 0.3

## Das Insekt knabbert die Fäden durch, an denen ein Schatz hängt. Ist er los, kommt er auf den Rücken.
func _knabbern(t: Tier, f: int) -> void:
	if not _alarm.has(f):
		_effekt("alarm", {"pos": Regeln.futter_ort(f), "futter": f})
		klang.spiele("alarm", Regeln.futter_ort(f))      # Nur die Spinne hört das Klopfen
		_brummen(_rechts, 0.5, 0.3)
		_brummen(_links, 0.5, 0.3)
	_alarm[f] = 1.5
	t.biss_pause = Regeln.KNABBER_TAKT
	var biss := _biss(t) * Regeln.hilfe(_gerade(t), Regeln.HILFE_BISS) / _festigkeit()
	if _ist_mensch(t):
		biss = minf(biss, Regeln.SCHATZ_FEST / Regeln.KNABBER_BISSE_MIN)
	elif t.helfer_zeit <= 0.0:
		biss /= 1.0 + Regeln.NEU_COMPUTER * _neu()
	var rest := maxf(0.0, reste[f] - biss)
	if rest < 0.01:
		rest = 0.0
	if t.helfer_zeit > 0.0:                    # Helfer knabbern mit, aber tragen darf nur, wer sie gerufen hat
		rest = maxf(0.5, rest)
	reste[f] = rest
	_effekt("biss", {"pos": Regeln.futter_ort(f), "farbe": t.farbe, "futter": f})
	_an(t, "knabbern", {"rest": rest / Regeln.SCHATZ_FEST})
	if rest <= 0.0:
		_aufladen(t, f)

func _aufladen(t: Tier, f: int) -> void:
	reste[f] = 0.0
	t.ladung = f
	t.jagt = false
	t.flucht = 0.0
	t.b.haelt = false
	t.b.schau(Regeln.bau_ort(t.b.art) - t.b.pos)
	_an(t, "ladung", {"futter": f, "yaw": t.b.yaw, "last": _last()})
	_effekt("gepackt", {"pos": t.b.pos, "farbe": t.farbe, "futter": f, "nr": t.nr})
	_brummen(_rechts, 0.9, 0.4)
	_brummen(_links, 0.9, 0.4)

func _heimgebracht(t: Tier) -> void:
	var f := t.ladung
	t.ladung = -1
	t.geklaut += 1
	_pech_setzen(t, 0)
	reste[f] = -1.0
	gestohlen += 1
	t.lieblings = randi() % Regeln.FUTTER.size()
	var n := _naechster_spruch(t)
	_effekt("gestohlen", {"pos": t.b.pos, "farbe": t.farbe, "futter": f, "nr": t.nr, "zahl": gestohlen, "n": n})
	_spruch("klau", t, n)
	print("GESTOHLEN ", Regeln.SCHATZ[f][0], " von ", t.b.art, " bei ", int(zeit))

## Erwischt: Der Schatz schnellt an seinem Faden zurück ins Netz.
func _fallen_lassen(t: Tier) -> void:
	if t.ladung < 0:
		return
	var f := t.ladung
	t.ladung = -1
	if phase != SPIEL:
		return
	reste[f] = Regeln.SCHATZ_FEST
	gerettet += 1
	_effekt("zurueck", {"pos": Regeln.futter_ort(f), "futter": f, "nr": t.nr})

## Warnt die Spinne: Wer knabbert, wer flieht gerade mit einem Schatz? Ein Pfeil zeigt hin.
func _warnen(dt: float) -> void:
	for f: int in _alarm.keys():
		_alarm[f] -= dt
		if _alarm[f] <= 0.0:
			_alarm.erase(f)
	var traeger := {}
	var dieb: Tier = null
	for t: Tier in tiere.values():
		if t.ladung >= 0 and phase == SPIEL:
			traeger[t.ladung] = t.modell
			if dieb == null or t.b.pos.distance_to(Regeln.bau_ort(t.b.art)) < dieb.b.pos.distance_to(Regeln.bau_ort(dieb.b.art)):
				dieb = t
	feld.traeger_setzen(traeger)
	var ort := Vector3.INF
	var text := ""
	if phase == SPIEL and _benommen > 0.0:
		text = Sprache.t("DIR IST SCHWINDELIG!", "YOU ARE DIZZY!")
	elif dieb:                                  # Wer dem Bau am nächsten ist, zählt zuerst
		ort = dieb.b.pos
		text = Sprache.t("HALTET DEN DIEB!\n%s hat %s!", "STOP THE THIEF!\n%s has %s!") % [Sprache.figur(dieb.titel if dieb.titel != "" else "#" + dieb.b.art), Regeln.schatz_wen(dieb.ladung)]
	elif phase == SPIEL and not _alarm.is_empty():
		var f: int = _alarm.keys()[0]
		ort = Regeln.futter_ort(f)
		text = Sprache.t("ALARM! Jemand will %s stehlen!", "ALARM! Somebody wants to steal %s!") % Regeln.schatz_wen(f)
	if phase == SPIEL and not rat.uebt() and _ist_neu():
		rat.spiel_schritt(self, dt)
		if dieb:                                # Neue sollen wenig lesen
			text = Sprache.t("HALTET DEN DIEB!", "STOP THE THIEF!")
		elif text != "" and _benommen <= 0.0:
			text = "ALARM!"
		if rat.ziel != Vector3.INF:
			ort = rat.ziel
	rat.vor_die_augen(_kopf.global_transform)
	_warnung.text = text
	var zeigen := text != "" and not (_demo and _demo.held)
	_warnung.visible = zeigen
	_zeiger.visible = (zeigen or rat.visible) and ort != Vector3.INF
	if not zeigen and not _zeiger.visible:
		return
	var puls := 1.0 + 0.06 * sin(Time.get_ticks_msec() * 0.012)
	var k := _kopf.global_transform
	_warnung.global_transform = Transform3D(k.basis.orthonormalized() * Basis.from_scale(Vector3.ONE * 0.62 * puls), k * Vector3(0, 0.46, -1.3))
	if _zeiger.visible:
		var z := k * Vector3(0, 0.19, -0.95)
		if z.distance_to(ort) > 0.1:
			_zeiger.look_at_from_position(z, ort, Regeln.OBEN if absf((ort - z).normalized().dot(Regeln.OBEN)) < 0.95 else Vector3.UP)

## So denken die Computer-Insekten.
func _computer(t: Tier, dt: float) -> void:
	if t.ki >= 0.0:
		Testmodus.spielen(self, t, dt)
		return
	t.laune += dt
	t.flucht = maxf(0.0, t.flucht - dt)
	if reste[t.lieblings] <= 0.0:
		t.lieblings = maxi(0, Regeln.naechstes_futter(t.b.pos, reste))
	var ziel := t.ziel if t.flucht > 0.0 else Regeln.futter_ort(t.lieblings)
	if t.ladung >= 0:
		ziel = Regeln.bau_ort(t.b.art)
	elif (t.jagt or reste[t.lieblings] <= 0.0) and t.flucht <= 0.0 and phase == SPIEL and not (_demo and _demo.held == t):
		if t.b.fliegt() or not _draussen:
			ziel = _kopf.global_position if _draussen else Vector3(_kopf.global_position.x, Regeln.BODEN, _kopf.global_position.z)
	var d := ziel - t.b.pos
	var winkel := t.b.winkel_zu(ziel)
	var lenk := t.b.lenk_zu(ziel)
	if t.b.fliegt():
		lenk += Vector2(sin(t.laune * 2.3) * 0.5, sin(t.laune * 1.7) * 0.25)
	else:
		lenk = lenk.rotated(sin(t.laune * 2.3) * 0.45) * 0.85
	t.lenk = lenk
	t.b.schritt(dt, lenk, _faktor() * 0.8, (Regeln.STURZFLUG_FAKTOR if t.b.art in Regeln.SCHNELL and t.wirkt > 0.0 else 1.0) * _trage_tempo(t))
	if phase == SPIEL and not (_demo and _demo.held == t) and t.kann_pause <= 0.0 and t.flucht <= 0.0 and (d.length() < 3.0 or t.ladung >= 0) and absf(winkel) < 0.5 and randf() < dt * 0.5:
		_faehigkeit(t)

## Beladen geht es langsamer. Hat eine Ameise Helfer dabei, schleppen alle zusammen.
func _trage_tempo(t: Tier) -> float:
	if t.ladung < 0:
		return 1.0
	var hilfe := t.b.art == "ameise" and tiere.values().any(func(x: Tier) -> bool: return x.helfer_zeit > 0.0 and x.farbe == t.farbe)
	return Regeln.trage_tempo(t.b.art, _gerade(t), hilfe, _last())

## Je mehr mitspielen, desto schwerer sind die Schätze.
func _last() -> float:
	var bremse := _neu() * (Regeln.NEU_TRAGEN + Regeln.NEU_EILIG * clampf(_zu_schnell() / 2.0, 0.0, 1.0))
	return Regeln.TRAGE_JE_SPIELER[clampi(_menschen(), 0, Regeln.TRAGE_JE_SPIELER.size() - 1)] * pow(2.0, -bremse)

func _faktor() -> float:
	return Regeln.KLEBNETZ_FAKTOR if _klebnetz > 0.0 else 1.0

## An den Händen steht nur, was man gerade tun kann: Knopf, Name und wie lange es noch dauert.
func _koennen_zeigen() -> void:
	_r_kann.visible = phase == SPIEL and not _demo
	_l_kann.visible = _r_kann.visible
	_r_info.text = ""
	_l_info.text = ""
	if phase != SPIEL:
		return
	if _seil_uhr > 0.0:
		_r_kann.setzen(0, Sprache.t("Zurück", "Back"), 1.0, 0.0)
	else:
		_r_kann.setzen(0, Sprache.t("Sprung", "Jump"), 1.0 - _sprung_pause / _pause(Regeln.SPINNE_SPRUNG_PAUSE, "sprung_pause"), _sprung_pause)
	_r_kann.setzen(1, Sprache.t("Beben", "Quake"), 1.0 - _beben_pause / _pause(Regeln.BEBEN_PAUSE, "beben_pause"), _beben_pause)
	_l_kann.setzen(0, Sprache.t("Faden", "Thread"), _faden_rest / _faden_voll(), 1.0 if _faden_leer else 0.0)
	_l_kann.setzen(1, Sprache.w(Regeln.SPINNEN[spinnen_art]["x"]), 1.0 - _klebnetz_pause / _pause(Regeln.KLEBNETZ_PAUSE, "klebnetz_pause"), _klebnetz_pause)
	_r_kann.hinweis(Sprache.t("BENOMMEN! %d", "DIZZY! %d") % ceili(_benommen) if _benommen > 0.0 else (Sprache.t("GELÄHMT!", "NUMB!") if _vergiftet > 0.0 else ""))
	_r_kann.betonen({"sprung": 0, "beben": 1}.get(rat.tipp, -1))
	_l_kann.betonen({"faden": 0, "halten": 0, "netz": 1}.get(rat.tipp, -1))
	_l_kann.hinweis(Sprache.t("ZUM MUND: FRESSEN!", "TO YOUR MOUTH: EAT!") if _kokon() else "")

func _anzeigen() -> void:
	_koennen_zeigen()
	# Die Tafel schwebt der Spinne voraus
	_vorn_nachfuehren(minf(get_process_delta_time(), 0.05))
	var g := _vorn
	var platz := Transform3D(g, _kopf.global_position + g * Vector3(0, 2.0 if phase == SPIEL else 0.7, -4.4))
	var nah := phase != SPIEL      # Startseite und Ergebnis: klein und nah, vor dem Netz und den Insekten
	_tafel.outline_size = 36 if nah else 14
	if nah:
		platz = Transform3D(g * Basis.from_scale(Vector3.ONE * 0.3), _kopf.global_position + g * Vector3(0, 0.17, -0.8))
	_tafel.transform = _tafel.transform.interpolate_with(platz, 1.0 - exp(-2.5 * get_process_delta_time()))
	_figur_zeigen(g)
	match phase:
		WARTEN:
			var leute := []
			for t: Tier in tiere.values():
				if _ist_mensch(t):
					leute.append(Sprache.figur(t.titel) + " " + Regeln.koennen_text(t.koennen).get_slice(" ", Regeln.koennen_text(t.koennen).get_slice_count(" ") - 1))
			_tafel.text = "%s\n%s\n%s\n\n%s: %s\n%s\n%s: %s" % [Sprache.w(Regeln.SPINNEN[spinnen_art]["titel"]).to_upper(), Sprache.w(Regeln.SPINNEN[spinnen_art]["info"]),
				Sprache.t("Rechter Stick: andere Spinne\nRechter Zeigefinger: Start", "Right stick: other spider\nRight index finger: start"),
				Sprache.t("Dein Können", "Your skill"), Regeln.koennen_text(koennen),
				test.start_text() if test else Sprache.t("Dabei: ", "Joined: ") + ", ".join(leute) if leute else Sprache.t("Warte auf Handys …", "Waiting for phones …"),
				Sprache.t("Handy-Code", "Phone code"), _adresse.get_slice(".", 3) if _adresse != "" else Sprache.t("kein WLAN", "no Wi-Fi")]
			_r_info.text = Sprache.t("START: Zeigefinger\nEnglish (B)\nKönnen (Stick ↕)", "START: index finger\nDeutsch (B)\nSkill (stick ↕)")
			_l_info.text = Sprache.t("Andere Spinne (X)\nGeschichte (Y)\n%s (Griff halten)" % ("Test beenden" if test else "Testmodus"), "Other spider (X)\nStory (Y)\n%s (hold grip)" % ("End test" if test else "Test mode"))
		SPIEL:
			_tafel.text = Sprache.t("Übe kurz!\nDie Insekten warten.", "Practise first!\nThe insects are waiting.") if rat.uebt() else Sprache.t("Die Insekten kommen in %d …", "The insects arrive in %d …") % ceili(zeit - Regeln.RUNDEN_DAUER) if _vorsprung() else Sprache.t("%d:%02d\nGestohlen: %d von %d   Leben %d", "%d:%02d\nStolen: %d of %d   Health %d") % [int(zeit) / 60, int(zeit) % 60, gestohlen, Regeln.FUTTER.size(), ceili(spinnen_leben)]
		ENDE:
			_tafel.text = (test.ende_text() if test else _ende_tafel() + "\n\n" + _wissen) + ("\n" + Sprache.t("Rechter Zeigefinger: Weiter", "Right index finger: continue") if _ende_uhr <= 0.0 else "")

## Startseite in der Brille: Die eigene Figur dreht sich langsam vor einem.
func _figur_zeigen(g: Basis) -> void:
	if phase != WARTEN or _demo:
		if _figur:
			_figur.queue_free()
			_figur = null
		return
	if _figur == null:
		_figur = Riesenspinne.new().bauen(false, spinnen_art)
		add_child(_figur)
		var licht := OmniLight3D.new()
		licht.position = Vector3(0.6, 2.6, -1.4)
		licht.light_color = Color(0.9, 1.0, 0.8)
		licht.light_energy = 2.2
		licht.omni_range = 1.4
		_figur.add_child(licht)
	var k := Transform3D(Basis.IDENTITY, Vector3(0, Regeln.BODEN + 0.75, 0))
	_figur.setze(k, Transform3D(Basis.from_euler(Vector3(0.5, -0.2, 0)), k.origin + Vector3(0.38, -0.3, -0.4)), Transform3D(Basis.from_euler(Vector3(0.1, 0.3, 0)), k.origin + Vector3(-0.36, -0.3, -0.4)))
	var dreh := g * Basis(Vector3.UP, PI + 0.6 * sin(Time.get_ticks_msec() * 0.0006)) * Basis.from_scale(Vector3.ONE * 0.28)
	var ort := _tafel.position + g * Vector3(0, -0.62, 0.02)
	_figur.transform = Transform3D(dreh, ort - dreh * Vector3(0, Regeln.BODEN, 0))

func _welt_senden() -> void:
	if multiplayer.get_peers().is_empty():
		return
	var w := PackedFloat32Array([phase, zeit, gestohlen, _klebnetz, maxf(_vergiftet, _benommen), 1.0 if _faden_an else 0.0])
	w.append_array(reste)
	w.append_array([_faden_ende.x, _faden_ende.y, _faden_ende.z, 1.0 if _seil_uhr > 0.0 else 0.0, _anker.x, _anker.y, _anker.z, spinnen_leben])
	for n: Node3D in [_kopf, _rechts, _links]:
		var q := n.global_basis.get_rotation_quaternion()
		w.append_array([n.global_position.x, n.global_position.y, n.global_position.z, q.x, q.y, q.z, q.w])
	for t: Tier in tiere.values():
		w.append_array([t.nr, t.b.pos.x, t.b.pos.y, t.b.pos.z, t.b.yaw, t.b.pitch, t.zustand, t.kann_pause, t.ladung])
	netz.welt.rpc(w)
