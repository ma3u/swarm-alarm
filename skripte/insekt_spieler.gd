class_name InsektSpieler
extends Node3D
## Läuft auf dem iPhone: Tier aussuchen, Spiel finden, steuern.
## Am Mac: Pfeiltasten und Leertaste, oder Maus statt Finger.

enum { MENUE, VERBINDET, DRIN }
const RUHE := Transform3D(Regeln.WALD, Vector3(0, Regeln.BODEN + Regeln.SPINNE_ABSTAND, 0))   # Kopf der Spinne in der Netzmitte
const MENUE_ORT := Vector3(0.1, -0.57, -2.62)      # Auf dem Ast vor dem Netz, aufrecht gemessen
const KOPF_LAENGE := 40          # 6 Werte Spielstand, 5 Leckerbissen, 7 Werte Fäden, Leben der Spinne, 3 x 7 Werte Spinne

var netz: Netz
var klang: Klang
var feld: Spielfeld
var optionen := {}

var modus := MENUE
var b := Bewegung.new()
var nr := -1
var zustand := Verteidiger.FLIEGT
var phase := 0
var klebnetz := 0.0
var liste := {}
var modelle := {}                  # nr -> InsektModell der anderen
var mein_modell: InsektModell
var spinne: Riesenspinne
var kamera: Camera3D
var _buehne: Node3D                # Startseite: Hier ist oben wirklich oben
var anzeige: HandyAnzeige

var _kralle: Node3D
var _druese: Node3D
var _schichten: CanvasLayer
var _menue: Control
var _name: LineEdit
var _code: LineEdit
var _los: Button
var _status: Label
var _info: Label
var _wissen: Label
var _karten := {}
var _art := "ameise"
var _gefunden := ""
var _finger_stick := -1
var _finger_knopf := -1
var _tasten := Vector2.ZERO
var _schub := 0.0
var _kann_pause := 0.0
var _gezappelt := 0
var _tot_uhr := 0.0
var _sende_uhr := 0.0
var _meldung_uhr := 0.0
var _versuch_uhr := 0.0
var _dreh := 0.0
var _statisten := []             # Insekten im Hintergrund der Startseite
var _zug := Vector3.ZERO
var _zug_uhr := 0.0
var _welt_alt := PackedFloat32Array()
var _ende_text := ""
var _tot_text := ""
var _spinnen_kopf := RUHE
var _faden_ende := Vector3.ZERO
var reste := Regeln.volles_futter()

func _ready() -> void:
	_buehne = Node3D.new()
	_buehne.transform = Transform3D(Regeln.WALD, Vector3(0, Regeln.BODEN, 0))
	add_child(_buehne)
	kamera = Camera3D.new()
	kamera.fov = 68
	kamera.near = 0.03
	kamera.far = 40
	add_child(kamera)
	spinne = Riesenspinne.new().bauen(false)
	add_child(spinne)
	_kralle = Werkzeuge.kralle()
	_druese = Werkzeuge.druese()
	add_child(_kralle)
	add_child(_druese)
	_spinne_ruhe()
	_schichten = CanvasLayer.new()
	add_child(_schichten)
	anzeige = HandyAnzeige.new()
	anzeige.visible = false
	_schichten.add_child(anzeige)
	_menue_bauen()
	netz.spiel_gefunden.connect(_spiel_gefunden)
	netz.verbunden.connect(func() -> void: netz.anmelden.rpc_id(1, _name.text, _art))
	netz.getrennt.connect(_getrennt)
	netz.welt_erhalten.connect(_welt)
	netz.ereignis_erhalten.connect(_ereignis)
	netz.zug_erhalten.connect(func(v: Vector3) -> void:
		_zug = v
		_zug_uhr = 0.1)
	netz.suche_starten()
	if optionen.has("art"):
		_waehlen(optionen["art"])
	if optionen.has("name"):
		_name.text = optionen["name"]

func _spinne_ruhe() -> void:
	var k := RUHE
	k.origin += Regeln.WALD * Vector3(sin(_dreh * 0.7) * 0.15, sin(_dreh * 0.5) * 0.1, 0)
	var r := k * Transform3D(Basis.from_euler(Vector3(0.5 + sin(_dreh * 1.3) * 0.2, -0.2, 0)), Vector3(0.42, -0.25, -0.42))
	var l := k * Transform3D(Basis.from_euler(Vector3(0.1, 0.3 + sin(_dreh * 1.1) * 0.2, 0)), Vector3(-0.42, -0.25, -0.42))
	spinne.setze(k, r, l)
	_kralle.transform = r
	_druese.transform = l

# ---------- Menü ----------
func _menue_bauen() -> void:
	_menue = Control.new()
	_schichten.add_child(_menue)
	_menue.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fett: Font = load("res://schrift/oxanium-latin-800-normal.woff2")
	var titel := _schrift("SWARM ALARM", fett, 58, Color("c8f03c"), Vector2(80, 26))
	titel.add_theme_constant_override("outline_size", 14)
	titel.add_theme_color_override("font_outline_color", Color("081008"))
	_name = LineEdit.new()
	_name.placeholder_text = "Dein Name"
	_name.max_length = 12
	_name.position = Vector2(80, 122)
	_name.size = Vector2(360, 64)
	_name.add_theme_font_size_override("font_size", 28)
	_menue.add_child(_name)
	_info = _schrift("", null, 24, Color.WHITE, Vector2(80, 204))
	_info.size = Vector2(380, 120)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wissen = _schrift("", null, 20, Color("d8e86a"), Vector2(80, 312))
	_wissen.size = Vector2(360, 120)
	_wissen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var wf := _flaeche(Color(0.02, 0.05, 0.03, 0.8), 12)
	wf.set_content_margin_all(12)
	_wissen.add_theme_stylebox_override("normal", wf)
	var reihe := HBoxContainer.new()
	reihe.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	reihe.offset_left = 80
	reihe.offset_right = -80
	reihe.offset_top = -130
	reihe.offset_bottom = -42
	reihe.add_theme_constant_override("separation", 14)
	_menue.add_child(reihe)
	for a: String in Regeln.REIHENFOLGE:
		var k := Button.new()
		k.text = Regeln.ARTEN[a]["titel"]
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.add_theme_font_override("font", fett)
		k.add_theme_font_size_override("font_size", 22)
		k.focus_mode = Control.FOCUS_NONE
		k.pressed.connect(_waehlen.bind(a))
		reihe.add_child(k)
		_karten[a] = k
	_los = Button.new()
	_los.text = "Mitmachen"
	_los.anchor_left = 1.0
	_los.anchor_right = 1.0
	_los.offset_left = -400
	_los.offset_right = -80
	_los.offset_top = 122
	_los.offset_bottom = 212
	_los.focus_mode = Control.FOCUS_NONE
	_los.add_theme_font_override("font", fett)
	_los.add_theme_font_size_override("font_size", 34)
	_los.pressed.connect(_mitmachen)
	_menue.add_child(_los)
	_status = _schrift("", null, 22, Color("d8e86a"), Vector2.ZERO)
	_status.anchor_left = 1.0
	_status.anchor_right = 1.0
	_status.offset_left = -400
	_status.offset_right = -80
	_status.offset_top = 226
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_code = LineEdit.new()
	_code.placeholder_text = "Code aus der Brille"
	_code.max_length = 15
	_code.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	_code.anchor_left = 1.0
	_code.anchor_right = 1.0
	_code.offset_left = -400
	_code.offset_right = -80
	_code.offset_top = 320
	_code.offset_bottom = 376
	_code.add_theme_font_size_override("font_size", 24)
	_menue.add_child(_code)
	for feldchen: LineEdit in [_name, _code]:
		for z: String in ["normal", "focus"]:
			var s := _flaeche(Color(0.05, 0.09, 0.05, 0.92), 14)
			s.border_color = Color("d8e86a") if z == "focus" else Color("5f7a4a")
			s.set_border_width_all(3)
			s.content_margin_left = 18
			feldchen.add_theme_stylebox_override(z, s)
	var gemerkt := ConfigFile.new()
	if gemerkt.load("user://spieler.cfg") == OK:
		_name.text = gemerkt.get_value("ich", "name", "")
		_art = gemerkt.get_value("ich", "art", "ameise")
	if not Regeln.ARTEN.has(_art):
		_art = "ameise"
	_waehlen(_art)

func _schrift(t: String, f: Font, gr: int, c: Color, p: Vector2) -> Label:
	var l := Label.new()
	l.text = t
	l.position = p
	if f:
		l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", gr)
	l.add_theme_color_override("font_color", c)
	_menue.add_child(l)
	return l

func _flaeche(c: Color, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	return s

func _knopf_faerben(k: Button, c: Color, text: Color) -> void:
	for z: String in ["normal", "hover", "pressed", "disabled"]:
		k.add_theme_stylebox_override(z, _flaeche(c.darkened(0.2) if z == "pressed" else c, 18))
	for z: String in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		k.add_theme_color_override(z, text)

func _waehlen(a: String) -> void:
	_art = a
	_mein_modell_neu(Regeln.FARBEN[0])
	for x: String in _karten:
		_knopf_faerben(_karten[x], Color("b9e03a") if x == a else Color("22301f"), Color("0b140a") if x == a else Color.WHITE)
	_info.text = "%s\nFähigkeit: %s" % [Regeln.ARTEN[a]["info"], Regeln.ARTEN[a]["kann"]]
	_wissen.text = Regeln.wissen(a)

func _mein_modell_neu(f: Color) -> void:
	if mein_modell:
		mein_modell.queue_free()
	mein_modell = InsektModell.new().bauen(_art, f, "")
	mein_modell.licht_an()
	mein_modell.aufrecht = modus != DRIN
	(self if modus == DRIN else _buehne).add_child(mein_modell)

func _spiel_gefunden(adresse: String) -> void:
	_gefunden = adresse
	if optionen.has("auto"):
		_mitmachen()

func _mitmachen() -> void:
	var ziel := _code.text if _code.text.strip_edges() != "" else _gefunden
	if ziel == "":
		_melde_menue("Noch kein Spiel gefunden. Läuft es auf der Quest, und sind alle im selben WLAN?")
		return
	if netz.beitreten(ziel) != OK:
		_melde_menue("Der Code passt nicht. Er steht in der Brille auf der großen Tafel.")
		return
	var c := ConfigFile.new()
	c.set_value("ich", "name", _name.text)
	c.set_value("ich", "art", _art)
	c.save("user://spieler.cfg")
	modus = VERBINDET
	_versuch_uhr = 6.0
	netz.suche_beenden()

func _melde_menue(t: String) -> void:
	_status.text = t
	_meldung_uhr = 5.0

func _getrennt() -> void:
	var war := modus
	modus = MENUE
	nr = -1
	_menue.visible = true
	anzeige.visible = false
	for m: InsektModell in modelle.values():
		m.queue_free()
	modelle.clear()
	_spinne_ruhe()
	_mein_modell_neu(Regeln.FARBEN[0])
	_gefunden = ""
	netz.suche_starten()
	_melde_menue("Verbindung zur Quest verloren." if war == DRIN else "Die Quest hat nicht geantwortet. Versuch es noch einmal.")

# ---------- Nachrichten von der Quest ----------
func _welt(w: PackedFloat32Array) -> void:
	if modus != DRIN or w.size() < KOPF_LAENGE:
		return
	phase = int(w[0])
	anzeige.phase = phase
	anzeige.zeit = w[1]
	anzeige.leben = w[2]
	anzeige.spinnen_leben = w[18]
	reste = w.slice(6, 11)
	feld.futter_zeigen(reste)
	klebnetz = w[3]
	_kralle.get_node("Vergiftet").visible = w[4] > 0.0
	_kralle.get_node("Scharf").visible = w[4] <= 0.0
	_welt_alt = w
	var kokon := zustand == Verteidiger.GEFANGEN
	var i := KOPF_LAENGE
	while i + 7 < w.size():
		var n := int(w[i])
		if n == nr:
			_kann_pause = maxf(w[i + 7], _kann_pause - 0.04)
		elif modelle.has(n):
			var m: InsektModell = modelle[n]
			var z := int(w[i + 6])
			if z == Verteidiger.FLIEGT and not m.visible:
				m.schluepfen()
			kokon = kokon or z == Verteidiger.GEFANGEN
			m.visible = z != Verteidiger.TOT
			m.scale = Vector3.ONE * (0.35 if z == Verteidiger.GEFANGEN else (0.6 if m.get_meta("helfer") else 1.0))
			m.setze(Vector3(w[i + 1], w[i + 2], w[i + 3]), w[i + 4], w[i + 5])
		i += 8
	_druese.get_node("Kokon").visible = kokon

static func lage_aus(w: PackedFloat32Array, i: int) -> Transform3D:
	return Transform3D(Basis(Quaternion(w[i + 3], w[i + 4], w[i + 5], w[i + 6]).normalized()), Vector3(w[i], w[i + 1], w[i + 2]))

func _liste_neu(l: Dictionary) -> void:
	liste = l
	for n: int in modelle.keys():
		if not l.has(n):
			modelle[n].queue_free()
			modelle.erase(n)
	for n: int in l:
		if n != nr and not modelle.has(n):
			var d: Array = l[n]
			var m := InsektModell.new().bauen(d[1], Regeln.FARBEN[d[2]], d[0], 0.6 if d[3] else 1.0)
			m.set_meta("helfer", d[3])
			m.visible = false
			add_child(m)
			m.ton_an()
			modelle[n] = m

func _ereignis(was: String, d: Dictionary) -> void:
	if optionen.has("auto"):
		print("EREIGNIS ", was)
	match was:
		"liste":
			_liste_neu(d)
		"du":
			nr = d["nr"]
			if modelle.has(nr):
				modelle[nr].queue_free()
				modelle.erase(nr)
			modus = DRIN
			_menue.visible = false
			_statisten_weg()
			kamera.fov = 68
			anzeige.visible = true
			anzeige.art = _art
			anzeige.farbe = Regeln.FARBEN[liste[nr][2]] if liste.has(nr) else Regeln.FARBEN[0]
			b = Bewegung.new()
			b.art = _art
			_mein_modell_neu(anzeige.farbe)
			_erscheinen(d)
			print("DRIN als ", _art)
		"lebt":
			anzeige.wissen = ""
			_ende_text = ""
			_erscheinen(d)
		"tot":
			zustand = Verteidiger.TOT
			_tot_uhr = d["zeit"]
			_tot_text = d["wie"]
			anzeige.wissen = Regeln.wissen("spinne" if randf() < 0.4 else _art)
			mein_modell.visible = false
			anzeige.blitz = 1.0
			anzeige.blitz_farbe = Color("ff2140")
			anzeige.zappeln = -1.0
			Input.vibrate_handheld(200)
		"gefangen":
			zustand = Verteidiger.GEFANGEN
			_gezappelt = 0
			anzeige.zappeln = 0.0
			Input.vibrate_handheld(120)
		"befreit":
			_erscheinen(d)
			b.stossen(d["v"])
		"stoss":
			b.stossen(d["v"])
			Input.vibrate_handheld(50)
		"gebissen":
			_melde(("ZUGEBISSEN! −%d" if d.has("spinne") else "MAMPF! −%d") % int(d["schaden"]), "", 0.8)
			Input.vibrate_handheld(60)
		"ende":
			anzeige.wissen = Regeln.wissen(_art)
			_ende_text = "DIE SPINNE GEWINNT!" if d["gerettet"] else ("SPINNE BESIEGT!" if d["spinne_tot"] else "IHR SEID SATT!")
			anzeige.gross_text = _ende_text
			anzeige.klein_text = "Größter Vielfraß: %s" % d["bester"] if d["bester"] != "" else ""
			Effekte.zeigen(was, d, feld, klang)
		"gefressen":
			spinne.fressen()
			Effekte.zeigen(was, d, feld, klang)
		_:
			Effekte.zeigen(was, d, feld, klang)

func _erscheinen(d: Dictionary) -> void:
	zustand = Verteidiger.FLIEGT
	b.pos = d["pos"]
	b.yaw = d["yaw"]
	b.impuls = Vector3.ZERO
	b.steigen = 0.0
	mein_modell.visible = true
	mein_modell.setze(b.pos, b.yaw, 0.0, true)
	mein_modell.schluepfen()
	anzeige.zappeln = -1.0
	kamera_folgen(kamera, b, 1000.0, _spinnen_kopf.origin)

func _melde(gross: String, klein: String, dauer: float) -> void:
	anzeige.gross_text = gross
	anzeige.klein_text = klein
	_meldung_uhr = dauer

# ---------- Steuerung ----------
func _input(e: InputEvent) -> void:
	if modus != DRIN:
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			if zustand == Verteidiger.GEFANGEN:
				_zappeln()
			elif e.position.x < anzeige.size.x * 0.5:
				_finger_stick = e.index
				anzeige.stick_mitte = e.position
				anzeige.stick_an = true
			else:
				_finger_knopf = e.index
				anzeige.knopf_an = true
				_kann()
		else:
			if e.index == _finger_stick:
				_finger_stick = -1
				anzeige.stick_an = false
				anzeige.stick = Vector2.ZERO
			if e.index == _finger_knopf:
				_finger_knopf = -1
				anzeige.knopf_an = false
	elif e is InputEventScreenDrag and e.index == _finger_stick:
		var v: Vector2 = (e.position - anzeige.stick_mitte) / 80.0
		anzeige.stick = Vector2(v.x, -v.y).limit_length(1.0)
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_SPACE:
		if zustand == Verteidiger.GEFANGEN:
			_zappeln()
		else:
			_kann()

func _zappeln() -> void:
	_gezappelt += 1
	anzeige.zappeln = float(_gezappelt) / Regeln.ZAPPELN_NOETIG
	netz.zappeln.rpc_id(1)
	Input.vibrate_handheld(20)

func _kann() -> void:
	if zustand != Verteidiger.FLIEGT or _kann_pause > 0.0:
		return
	_kann_pause = Regeln.ARTEN[_art]["kann_pause"]
	netz.faehigkeit.rpc_id(1)
	if _art == "heuschrecke":
		b.springen()
	elif _art == "wespe":
		_schub = Regeln.ARTEN[_art]["kann_dauer"]

## Bei Krabblern schaut man schräg auf das Netz: Hoch am Stick heißt hoch im Baum.
## Fliegern fliegt die Kamera hinterher.
static func kamera_folgen(k: Camera3D, t: Bewegung, dt: float, spinne_: Vector3) -> void:
	var ziel: Vector3
	var blick: Vector3
	if t.fliegt():
		var hinten := Regeln.FLUG * Vector3(sin(t.yaw), 0, cos(t.yaw))
		ziel = t.pos + hinten * 0.95 + Regeln.OBEN * 0.36
		blick = t.pos - hinten * 0.8 + Regeln.OBEN * 0.14
	else:
		var aussen := Vector3(t.pos.x, 0, t.pos.z)
		aussen /= maxf(aussen.length(), 0.9)
		ziel = t.pos + aussen * 0.62 + Vector3(0, 0.78, 0)
		blick = t.pos - aussen * 0.45
	var ab := ziel - spinne_                       # Nicht durch die Spinne hindurchfilmen
	if not t.fliegt():
		ab.y = 0.0
	if ab.length() < 1.25:
		ziel += (ab.normalized() if ab.length() > 0.05 else -Regeln.OBEN) * (1.25 - ab.length())
	k.position = k.position.lerp(ziel, 1.0 - exp(-9.0 * dt))
	if k.position.distance_to(blick) > 0.05:
		k.look_at_from_position(k.position, blick, Regeln.OBEN)

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_meldung_uhr -= dt
	klang.musik("musik_spiel" if modus == DRIN and phase == Verteidiger.SPIEL else "musik_menue")
	match modus:
		MENUE:
			_menue_schritt(dt)
		VERBINDET:
			_status.text = "Verbinde …"
			_versuch_uhr -= dt
			if _versuch_uhr <= 0.0:
				multiplayer.multiplayer_peer.close()
				netz._verloren()
		DRIN:
			_spiel_schritt(dt)

## Startseite: Das gewählte Insekt läuft, bäumt sich auf und schnappt nach der Kamera.
func _menue_schritt(dt: float) -> void:
	_dreh += dt
	var t := fmod(_dreh, 5.5)
	var fliegt: bool = Regeln.ARTEN[_art]["fliegt"]
	var ort := MENUE_ORT + Vector3(0, 0.18 if fliegt else 0.07, 0)
	var dreh := 0.45 * sin(_dreh * 0.9)
	var kippen := 0.0
	mein_modell.gang = 1.6
	mein_modell.maul = 0.0
	if t > 3.0 and t < 4.0:                    # Aufbäumen
		var q := (t - 3.0) / 1.0
		kippen = 0.75 * smoothstep(0.0, 0.5, q)
		ort.y += 0.07 * smoothstep(0.0, 0.5, q)
		dreh = -0.1
		mein_modell.gang = 3.0
		mein_modell.maul = 1.0
	elif t >= 4.0 and t < 4.5:                 # Zuschnappen
		var q := sin((t - 4.0) / 0.5 * PI)
		ort += Vector3(0.04, 0.05, -0.3) * q
		dreh = -0.1
		mein_modell.maul = 1.0 - q
		if t - dt < 4.0:
			klang.spiele("biss")
			feld.funken(_buehne.to_global(ort + Vector3(0, 0.02, -0.3)), Color("a8e02a"), 14)
	mein_modell.setze(ort, dreh, kippen)
	_schwarm_im_hintergrund(dt)
	kamera.fov = 60
	kamera.look_at_from_position(_buehne.to_global(MENUE_ORT + Vector3(0.1 + sin(_dreh * 0.4) * 0.12, 0.2, -0.88)), _buehne.to_global(MENUE_ORT + Vector3(0, 0.2, 0)), Regeln.OBEN)
	_spinne_ruhe()
	_knopf_faerben(_los, Color("d8263c") if _gefunden != "" or _code.text != "" else Color("2f3b2a"), Color.WHITE)
	if _meldung_uhr <= 0.0:
		_status.text = "Spiel gefunden!" if _gefunden != "" else "Suche die Quest im WLAN …"

func _schwarm_im_hintergrund(dt: float) -> void:
	if _statisten.is_empty():
		for i in 5:
			var m := InsektModell.new().bauen(Regeln.REIHENFOLGE[(i * 2 + 1) % 6], Regeln.FARBEN[i + 1], "")
			add_child(m)
			var g := Bewegung.new()
			g.art = m.art
			g.pos = Vector3(-1.6 + i * 0.8, Regeln.BODEN - 1.0 if g.fliegt() else Regeln.BODEN + 0.07, 1.0)
			g.yaw = i * 1.3
			_statisten.append([m, g, i * 1.9])
	for s: Array in _statisten:
		var g: Bewegung = s[1]
		var w: float = _dreh * 0.45 + s[2]
		var ziel := Vector3(cos(w) * 1.9, Regeln.BODEN - 1.2 - 0.5 * sin(w * 2.0) if g.fliegt() else Regeln.BODEN, sin(w * 1.7) * 1.3)
		g.schritt(dt, g.lenk_zu(ziel) * Vector2(1.0, 1.0 if g.fliegt() else 0.6), 0.7)
		s[0].setze(g.pos, g.yaw, g.pitch)

func _statisten_weg() -> void:
	for s: Array in _statisten:
		s[0].queue_free()
	_statisten.clear()

func _spiel_schritt(dt: float) -> void:
	if _welt_alt.size() >= KOPF_LAENGE:
		var w := 1.0 - exp(-16.0 * dt)
		var k := lage_aus(_welt_alt, KOPF_LAENGE - 21)
		_kralle.transform = _kralle.transform.interpolate_with(lage_aus(_welt_alt, KOPF_LAENGE - 14), w)
		_druese.transform = _druese.transform.interpolate_with(lage_aus(_welt_alt, KOPF_LAENGE - 7), w)
		_spinnen_kopf = _spinnen_kopf.interpolate_with(k, w)
		spinne.setze(_spinnen_kopf, _kralle.transform, _druese.transform)
		var a := _welt_alt
		_faden_ende = _faden_ende.lerp(Vector3(a[11], a[12], a[13]), w)
		feld.linie("faden", a[5] > 0.5, _druese.to_global(Werkzeuge.DUESE), _faden_ende, 0.008)
		feld.linie("seil", a[14] > 0.5, spinne.spinnwarze(), Vector3(a[15], a[16], a[17]), 0.006)
	_kann_pause = maxf(0.0, _kann_pause - dt)
	_schub = maxf(0.0, _schub - dt)
	_zug_uhr -= dt
	anzeige.bereit = 1.0 - _kann_pause / float(Regeln.ARTEN[_art]["kann_pause"])
	var lenk := anzeige.stick
	if _finger_stick < 0:
		_tasten = Input.get_vector("ui_left", "ui_right", "ui_down", "ui_up")
		if optionen.has("auto"):
			_tasten = _auto()
		lenk = _tasten
		anzeige.stick = _tasten
	match zustand:
		Verteidiger.FLIEGT:
			b.schritt(dt, lenk, Regeln.KLEBNETZ_FAKTOR if klebnetz > 0.0 else 1.0, Regeln.STURZFLUG_FAKTOR if _schub > 0.0 else 1.0)
			if _zug_uhr > 0.0:
				b.pos += _zug * dt
			mein_modell.scale = Vector3.ONE
			mein_modell.setze(b.pos, b.yaw, b.pitch)
			_sende_uhr -= dt
			if _sende_uhr <= 0.0:
				_sende_uhr = 1.0 / 30.0
				netz.lage.rpc_id(1, b.pos, b.yaw, b.pitch)
		Verteidiger.GEFANGEN:
			b.pos = _druese.to_global(Vector3(0, 0.08, -0.02))
			mein_modell.scale = Vector3.ONE * 0.35
			mein_modell.setze(b.pos, b.yaw, 0.0, true)
		Verteidiger.TOT:
			_tot_uhr -= dt
			if phase == Verteidiger.SPIEL:
				anzeige.gross_text = _tot_text
				anzeige.klein_text = "Neuer Angriff in %d" % maxi(1, ceili(_tot_uhr))
				_meldung_uhr = 0.05
	kamera_folgen(kamera, b, dt, _spinnen_kopf.origin)
	anzeige.futter_suchen(kamera, b.pos, reste)
	if _meldung_uhr <= 0.0:
		anzeige.gross_text = _ende_text
		if _ende_text == "":
			anzeige.klein_text = "Übt schon mal! Die Spinne wacht gleich auf." if phase == Verteidiger.WARTEN else ("DU KLEBST FEST" if klebnetz > 0.0 else "")

## Nur zum Testen: Das Handy spielt selbst.
func _auto() -> Vector2:
	if zustand == Verteidiger.GEFANGEN and randf() < 6.0 * get_process_delta_time():   # Etwa 6 Mal tippen pro Sekunde
		_zappeln()
	var ziel := Regeln.futter_ort(maxi(0, Regeln.naechstes_futter(b.pos, reste)))
	if b.pos.distance_to(ziel) < 2.5 and randf() < get_process_delta_time():
		_kann()
	return b.lenk_zu(ziel)
