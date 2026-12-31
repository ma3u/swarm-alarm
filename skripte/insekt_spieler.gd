class_name InsektSpieler
extends Node3D
## Läuft auf dem iPhone: Tier aussuchen, Spiel finden, steuern.
## Am Mac: Pfeiltasten und Leertaste, oder Maus statt Finger.

enum { MENUE, VERBINDET, DRIN }
const RUHE := Transform3D(Regeln.WALD, Vector3(0, Regeln.BODEN + Regeln.SPINNE_ABSTAND, 0))   # Kopf der Spinne in der Netzmitte
const MENUE_ORT := Vector3(0.1, -0.57, -2.62)      # Auf dem Ast vor dem Netz, aufrecht gemessen
const MENUE_NAH := {"ameise": 0.72, "hundertfuesser": 0.9, "wanze": 0.62, "heuschrecke": 0.8, "wespe": 0.78, "motte": 1.0, "minotaurus": 0.72}      # Abstand der Kamera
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
var _faeden := []                 # Diese Tiere hängen an zusätzlichen Fäden
var ladung := -1                  # Dieser Schatz liegt auf dem eigenen Rücken
var _knabber_uhr := 0.0
var _last := 1.0                   # Je mehr mitspielen, desto schwerer ist der Schatz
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
var _titel: Label                  # Name der gewählten Figur
var _latein: Label                 # Wissenschaftlicher Name
var _info: Label
var _punkte: Label
var _code_zeigen: Button
var _wisch_start := Vector2.INF
var _suche_uhr := 0.0
var _art: String = Regeln.REIHENFOLGE[0]
var _spinnen_art := "baboon"        # Diese Spinne hat die Quest gewählt
var _sprache_knopf: Button
var _geschichte: Button
var _tempo_bild: ColorRect          # Beim Blitzlauf verschwimmt das Bild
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
var _licht: OmniLight3D          # Scheinwerfer auf die Figur der Startseite
var _zug := Vector3.ZERO
var _zug_uhr := 0.0
var _welt_alt := PackedFloat32Array()
var _ende_text := ""
var _tot_text := ""
var _spinnen_kopf := RUHE
var _faden_ende := Vector3.ZERO
var reste := Regeln.volles_futter()
var _koennen := 0.5               # 0 = ganz neu, 1 = Profi. Passt sich nach jeder Runde an
var _koennen_gerade := 0.5        # Mit der Hilfe, die man bekommt, wenn man oft erwischt wird
var _koennen_knopf: Button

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
	_tempo_bauen()
	anzeige = HandyAnzeige.new()
	anzeige.visible = false
	_schichten.add_child(anzeige)
	_licht = OmniLight3D.new()
	_licht.position = MENUE_ORT + Vector3(-0.35, 0.75, -0.75)
	_licht.light_color = Color(1.0, 0.97, 0.88)
	_licht.light_energy = 0.9
	_licht.omni_range = 1.8
	_buehne.add_child(_licht)
	_menue_bauen()
	netz.spiel_gefunden.connect(_spiel_gefunden)
	netz.verbunden.connect(func() -> void: netz.anmelden.rpc_id(1, _name.text, _art, _koennen))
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

# ---------- Startseite ----------
## In der Mitte steht nur die gewählte Figur. Wischen oder die Pfeile wechseln sie.
func _menue_bauen() -> void:
	_menue = Control.new()
	_schichten.add_child(_menue)
	_menue.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menue.gui_input.connect(_wischen)
	var fett: Font = load("res://schrift/oxanium-latin-800-normal.woff2")
	_schrift_schatten()
	var logo := TextureRect.new()
	logo.texture = load("res://logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.position = Vector2(66, 14)
	logo.size = Vector2(190, 140)
	_menue.add_child(logo)

	_titel = _mittig(fett, 58, Color.WHITE, -226)
	_latein = _mittig(null, 20, Color("ffd98a"), -157)
	_info = _mittig(null, 24, Color.WHITE, -126)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_punkte = _mittig(null, 24, Color("c8f03c"), -58)
	for richtung: int in [-1, 1]:
		var k := _knopf("‹" if richtung < 0 else "›", fett, 64)
		_knopf_faerben(k, Color(0.02, 0.05, 0.03, 0.55), Color("c8f03c"))
		k.anchor_left = 0.5
		k.anchor_right = 0.5
		k.anchor_top = 0.45
		k.anchor_bottom = 0.45
		k.offset_left = richtung * 330 - 44
		k.offset_right = richtung * 330 + 44
		k.offset_top = -44
		k.offset_bottom = 44
		k.pressed.connect(_weiter.bind(richtung))

	_sprache_knopf = _knopf("", null, 20)
	_knopf_faerben(_sprache_knopf, Color(0.02, 0.05, 0.03, 0.55), Color.WHITE)
	_sprache_knopf.position = Vector2(106, 184)
	_sprache_knopf.custom_minimum_size = Vector2(150, 48)
	_sprache_knopf.pressed.connect(func() -> void:
		Sprache.wechseln()
		klang.schweig()
		_texte())

	_geschichte = _knopf("", fett, 24)
	_knopf_faerben(_geschichte, Color("f2b01e"), Color("2b1c05"))
	_geschichte.anchor_top = 1.0
	_geschichte.anchor_bottom = 1.0
	_geschichte.offset_left = 80
	_geschichte.offset_right = 340
	_geschichte.offset_top = -152
	_geschichte.offset_bottom = -68
	_geschichte.pressed.connect(func() -> void: klang.erzaehlen(_art))

	_los = _knopf("", fett, 32)
	_an_rechts(_los, -152, -68)
	_los.anchor_top = 1.0
	_los.anchor_bottom = 1.0
	_los.pressed.connect(_mitmachen)
	_status = _schrift("", null, 20, Color("fff7c2"), Vector2.ZERO)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_an_rechts(_status, -290, -164)
	_status.anchor_top = 1.0
	_status.anchor_bottom = 1.0

	# Name und Code stehen oben, damit die Tastatur sie nicht verdeckt
	_name = _eingabe("", 12, 30, 84)
	_koennen_knopf = _knopf("", null, 20)
	_knopf_faerben(_koennen_knopf, Color(0.02, 0.05, 0.03, 0.55), Color.WHITE)
	_an_rechts(_koennen_knopf, 92, 140)
	_koennen_knopf.pressed.connect(func() -> void:
		_koennen = Regeln.KOENNEN_WERT[(Regeln.stufe(_koennen) + 1) % 3]
		_koennen_zeigen()
		_spieler_merken())
	_code = _eingabe("", 15, 150, 204)
	_code.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	_code.visible = false
	_code_zeigen = _knopf("", null, 20)
	_knopf_faerben(_code_zeigen, Color.TRANSPARENT, Color(1, 1, 1, 0.75))
	_an_rechts(_code_zeigen, 148, 200)
	_code_zeigen.visible = false
	_code_zeigen.pressed.connect(func() -> void:
		_code.visible = true
		_code.grab_focus())

	var gemerkt := ConfigFile.new()
	if gemerkt.load("user://spieler.cfg") == OK:
		_name.text = gemerkt.get_value("ich", "name", "")
		_art = gemerkt.get_value("ich", "art", _art)
		_koennen = clampf(gemerkt.get_value("ich", "koennen", _koennen), 0.0, 1.0)
	if not Regeln.ARTEN.has(_art):
		_art = Regeln.REIHENFOLGE[0]
	_waehlen(_art)
	_texte()

## Alle festen Texte der Startseite in der gewählten Sprache.
func _texte() -> void:
	_sprache_knopf.text = Sprache.t("English", "Deutsch")
	_los.text = Sprache.t("Mitmachen", "Join in")
	_name.placeholder_text = Sprache.t("Dein Name", "Your name")
	_code.placeholder_text = Sprache.t("Code aus der Brille", "Code from the headset")
	_code_zeigen.text = Sprache.t("Code eingeben", "Enter code")
	_koennen_zeigen()
	_name_zeigen()
	_info.text = Sprache.w(Regeln.ARTEN[_art]["info"])
	_meldung_uhr = 0.0

func _koennen_zeigen() -> void:
	_koennen_knopf.text = Regeln.koennen_text(_koennen)

func _spieler_merken() -> void:
	var c := ConfigFile.new()
	c.set_value("ich", "name", _name.text)
	c.set_value("ich", "art", _art)
	c.set_value("ich", "koennen", _koennen)
	c.save("user://spieler.cfg")

## Der Sandlaufkäfer rennt schneller, als er sehen kann: Der Rand des Bildes verschwimmt.
func _tempo_bauen() -> void:
	_tempo_bild = ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "
shader_type canvas_item;
uniform sampler2D bild : hint_screen_texture, filter_linear;
uniform float staerke = 0.0;
void fragment() {
	vec2 weg = SCREEN_UV - vec2(0.5);
	float rand = smoothstep(0.05, 0.55, length(weg));
	vec3 f = vec3(0.0);
	for (int i = 0; i < 12; i++) f += texture(bild, SCREEN_UV - weg * rand * staerke * 0.45 * float(i) / 11.0).rgb;
	COLOR = vec4(mix(f / 12.0, vec3(1.0, 1.0, 0.85), rand * staerke * 0.35), 1.0);
}
"
	_tempo_bild.material = m
	_tempo_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tempo_bild.visible = false
	_schichten.add_child(_tempo_bild)
	_tempo_bild.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

## Unten liegt ein grüner Schatten, damit man die Schrift lesen kann.
func _schrift_schatten() -> void:
	var verlauf := Gradient.new()
	verlauf.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	verlauf.colors = PackedColorArray([Color(0.06, 0.18, 0.05, 0.0), Color(0.06, 0.18, 0.05, 0.08), Color(0.06, 0.18, 0.05, 0.72)])
	var bild := GradientTexture2D.new()
	bild.gradient = verlauf
	bild.fill_from = Vector2(0.5, 0.25)
	bild.fill_to = Vector2(0.5, 1.0)
	var rand := TextureRect.new()
	rand.texture = bild
	rand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menue.add_child(rand)
	rand.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _wischen(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_wisch_start = e.position
			_name.release_focus()
			_code.release_focus()
		elif _wisch_start != Vector2.INF:
			var weg: float = e.position.x - _wisch_start.x
			_wisch_start = Vector2.INF
			if absf(weg) > 60.0:
				_weiter(-1 if weg > 0 else 1)

func _weiter(richtung: int) -> void:
	var i := Regeln.REIHENFOLGE.find(_art)
	_waehlen(Regeln.REIHENFOLGE[posmod(i + richtung, Regeln.REIHENFOLGE.size())])

func _knopf(t: String, f: Font, gr: int) -> Button:
	var k := Button.new()
	k.text = t
	k.focus_mode = Control.FOCUS_NONE
	if f:
		k.add_theme_font_override("font", f)
	k.add_theme_font_size_override("font_size", gr)
	_menue.add_child(k)
	return k

func _mittig(f: Font, gr: int, c: Color, oben: float) -> Label:
	var l := _schrift("", f, gr, c, Vector2.ZERO)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.anchor_left = 0.5
	l.anchor_right = 0.5
	l.anchor_top = 1.0
	l.anchor_bottom = 1.0
	l.offset_left = -270
	l.offset_right = 270
	l.offset_top = oben
	l.offset_bottom = oben + gr * 1.3
	return l

func _an_rechts(k: Control, oben: float, unten: float) -> void:
	k.anchor_left = 1.0
	k.anchor_right = 1.0
	k.offset_left = -340
	k.offset_right = -80
	k.offset_top = oben
	k.offset_bottom = unten

func _eingabe(hinweis: String, lang: int, oben: float, unten: float) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = hinweis
	e.max_length = lang
	e.alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.add_theme_font_size_override("font_size", 24)
	for z: String in ["normal", "focus"]:
		var s := _flaeche(Color(0.05, 0.09, 0.05, 0.8), 14)
		s.border_color = Color("d8e86a") if z == "focus" else Color("3c4f30")
		s.set_border_width_all(2)
		e.add_theme_stylebox_override(z, s)
	_menue.add_child(e)
	_an_rechts(e, oben, unten)
	return e

func _schrift(t: String, f: Font, gr: int, c: Color, p: Vector2) -> Label:
	var l := Label.new()
	l.text = t
	l.position = p
	if f:
		l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", gr)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.16, 0.04, 0.9))
	l.add_theme_constant_override("outline_size", maxi(6, gr / 4))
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
	klang.schweig()
	_mein_modell_neu(Regeln.FARBEN[0])
	_name_zeigen()
	_info.text = Sprache.w(Regeln.ARTEN[a]["info"])
	var punkte := []
	for x: String in Regeln.REIHENFOLGE:
		punkte.append("●" if x == a else "○")
	_punkte.text = " ".join(punkte)

## Lange Tiernamen bekommen eine kleinere Schrift, damit sie zwischen die Knöpfe passen.
func _name_zeigen() -> void:
	_titel.text = Sprache.w(Regeln.ARTEN[_art]["titel"])
	_latein.text = Regeln.LATEIN[_art]
	var breit := _titel.get_theme_font("font").get_string_size(_titel.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x
	_titel.add_theme_font_size_override("font_size", int(58.0 * minf(1.0, 530.0 / breit)))

func _mein_modell_neu(f: Color) -> void:
	if mein_modell:
		mein_modell.queue_free()
	mein_modell = InsektModell.new().bauen(_art, f, "")
	if modus == DRIN:
		mein_modell.licht_an()
	else:
		mein_modell.echte_farben()
	mein_modell.aufrecht = modus != DRIN
	(self if modus == DRIN else _buehne).add_child(mein_modell)

func _spiel_gefunden(adresse: String) -> void:
	_gefunden = adresse
	if optionen.has("auto"):
		_mitmachen()

func _mitmachen() -> void:
	klang.schweig()
	var ziel := _code.text if _code.text.strip_edges() != "" else _gefunden
	if ziel == "":
		_melde_menue(Sprache.t("Noch kein Spiel gefunden. Läuft es auf der Quest, und sind alle im selben WLAN?", "No game found yet. Is it running on the Quest, and is everyone on the same Wi-Fi?"))
		return
	if netz.beitreten(ziel) != OK:
		_melde_menue(Sprache.t("Der Code passt nicht. Er steht in der Brille auf der großen Tafel.", "That code does not work. You can find it on the big board in the headset."))
		return
	_spieler_merken()
	modus = VERBINDET
	_versuch_uhr = 6.0
	netz.suche_beenden()

func _melde_menue(t: String) -> void:
	_status.text = t
	_meldung_uhr = 5.0

func _getrennt() -> void:
	var war := modus
	modus = MENUE
	klang.sprueche_aus()
	nr = -1
	ladung = -1
	feld.traeger_setzen({})
	heimweg_zeigen(feld, b, false)
	_schub = 0.0
	_tempo_bild.visible = false
	_menue.visible = true
	anzeige.visible = false
	for m: InsektModell in modelle.values():
		m.queue_free()
	modelle.clear()
	_spinne_ruhe()
	_mein_modell_neu(Regeln.FARBEN[0])
	_gefunden = ""
	netz.suche_starten()
	_melde_menue(Sprache.t("Verbindung zur Quest verloren.", "Lost the connection to the Quest.") if war == DRIN else Sprache.t("Die Quest hat nicht geantwortet. Versuch es noch einmal.", "The Quest did not answer. Please try again."))

# ---------- Nachrichten von der Quest ----------
func _welt(w: PackedFloat32Array) -> void:
	if modus != DRIN or w.size() < KOPF_LAENGE:
		return
	phase = int(w[0])
	anzeige.phase = phase
	anzeige.zeit = w[1]
	anzeige.gestohlen = int(w[2])
	anzeige.spinnen_leben = w[18]
	reste = w.slice(6, 11)
	anzeige.reste = reste
	feld.futter_zeigen(reste)
	klebnetz = w[3]
	_kralle.get_node("Vergiftet").visible = w[4] > 0.0
	_kralle.get_node("Scharf").visible = w[4] <= 0.0
	_welt_alt = w
	var traeger := {}
	var i := KOPF_LAENGE
	while i + 8 < w.size():
		var n := int(w[i])
		if w[i + 8] >= 0.0:
			traeger[int(w[i + 8])] = mein_modell if n == nr else modelle.get(n)
		if n == nr:
			_kann_pause = maxf(w[i + 7], _kann_pause - 0.04)
			ladung = int(w[i + 8])
		elif modelle.has(n):
			var m: InsektModell = modelle[n]
			var z := int(w[i + 6])
			if z == Verteidiger.FLIEGT and not m.visible:
				m.schluepfen()
			m.verpacken(z == Verteidiger.GEFANGEN)
			m.visible = z != Verteidiger.TOT
			m.scale = Vector3.ONE * (InsektModell.KOKON_GROSS if z == Verteidiger.GEFANGEN else (0.6 if m.get_meta("helfer") else 1.0))
			m.setze(Vector3(w[i + 1], w[i + 2], w[i + 3]), w[i + 4], w[i + 5])
		i += 9
	feld.traeger_setzen(traeger)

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

## Meine Figur und die Spinne sagen ihre Sprüche. Die Quest schickt mit, welchen, dann sagen alle Geräte denselben.
func _spruch(was: String, d: Dictionary, warten := 0.35) -> void:
	klang.dialog(was, _art, _spinnen_art, d.get("n", randi_range(1, 2)), "i", _spinnen_kopf.origin, true, warten)

func _ereignis(was: String, d: Dictionary) -> void:
	if optionen.has("auto"):
		print("EREIGNIS ", was)
	match was:
		"liste":
			_liste_neu(d)
		"spinne":
			_spinne_neu(d["art"])
		"du":
			nr = d["nr"]
			_koennen_gerade = _koennen
			if modelle.has(nr):
				modelle[nr].queue_free()
				modelle.erase(nr)
			modus = DRIN
			_menue.visible = false
			_nur_figur(false)
			kamera.fov = 68
			anzeige.visible = true
			anzeige.art = _art
			anzeige.farbe = Regeln.FARBEN[liste[nr][2]] if liste.has(nr) else Regeln.FARBEN[0]
			b = Bewegung.new()
			b.art = _art
			_mein_modell_neu(anzeige.farbe)
			_erscheinen(d)
			Klang.vorladen()
			print("DRIN als ", _art)
		"koennen":                                # Nach Pech wird es sofort leichter, nach der Runde für das nächste Mal angepasst
			_koennen_gerade = d["gerade"]
			if d.has("merken"):
				var besser: bool = Regeln.stufe(d["merken"]) > Regeln.stufe(_koennen)
				_koennen = d["merken"]
				_koennen_zeigen()
				if not optionen.has("auto"):
					_spieler_merken()
				if besser:
					anzeige.wissen = Sprache.t("Du bist besser geworden! Dein Können: %s", "You are getting better! Your skill: %s") % Regeln.koennen_text(_koennen)
		"lebt":
			anzeige.wissen = ""
			_ende_text = ""
			_erscheinen(d)
		"tot":
			zustand = Verteidiger.TOT
			_tot_uhr = d["zeit"]
			_tot_text = Sprache.erwischt(d["wie"])
			anzeige.wissen = Regeln.wissen([_art, _art, _spinnen_art, "spinne"].pick_random())
			mein_modell.visible = false
			anzeige.blitz = 1.0
			anzeige.blitz_farbe = Color("ff2140")
			anzeige.zappeln = -1.0
			Input.vibrate_handheld(200)
			if phase == Verteidiger.SPIEL:
				_spruch("fang", d)
		"gefangen":
			zustand = Verteidiger.GEFANGEN
			b.starr = 0.0
			mein_modell.verpacken(true)
			_gezappelt = 0
			anzeige.zappeln = 0.0
			Input.vibrate_handheld(120)
		"befreit":
			_erscheinen(d)
			b.stossen(d["v"])
			_spruch("frei", d)
		"starr":                                  # Betäubt vom Beben oder verliebt in die Tänzerin
			for n: int in d["nrs"]:
				if n == nr:
					b.erstarren(d["dauer"], d["wie"] == "betaeubt")
					mein_modell.erstarren(d["dauer"], d["wie"])
					_schub = 0.0
					Input.vibrate_handheld(200)
					if d["wie"] == "betaeubt":
						_melde(Sprache.t("BETÄUBT!", "STUNNED!"), Sprache.t("Das Beben hat dich vom Netz geworfen.", "The quake threw you off the web."), d["dauer"])
					else:
						_melde(Sprache.t("VERLIEBT!", "IN LOVE!"), Sprache.t("Was für ein Tanz! Du kannst dich nicht rühren.", "What a dance! You cannot move."), d["dauer"])
				elif modelle.has(n):
					modelle[n].erstarren(d["dauer"], d["wie"])
		"faeden":
			_faeden = d["nrs"]
		"stoss":
			b.stossen(d["v"])
			Input.vibrate_handheld(50)
		"gebissen":
			_melde((Sprache.t("ZUGEBISSEN! −%d", "GOTCHA! −%d")) % ceili(d["schaden"]), "", 0.8)
			Input.vibrate_handheld(60)
		"knabbern":
			_knabber_uhr = 0.8
			anzeige.lose = 1.0 - float(d["rest"])
			_melde(Sprache.t("KNABBER, KNABBER!", "NIBBLE, NIBBLE!"), "", 0.6)
			Input.vibrate_handheld(30)
		"ladung":
			ladung = d["futter"]
			_last = d.get("last", 1.0)
			b.haelt = false
			b.yaw = d["yaw"]
			_knabber_uhr = 0.0
			_melde(Sprache.t("GEPACKT!", "GOT IT!"), Sprache.t("Trag %s in deinen Bau! Folge der leuchtenden Spur.", "Carry %s to your nest! Follow the glowing trail.") % Regeln.schatz_wen(ladung), 2.6)
			Input.vibrate_handheld(150)
		"gestohlen":
			Effekte.zeigen(was, d, feld, klang)
			if d["nr"] == nr:
				ladung = -1
				Input.vibrate_handheld(250)
				_spruch("klau", d)
			_melde(Sprache.t("GESTOHLEN! %d von %d", "STOLEN! %d of %d") % [d["zahl"], Regeln.FUTTER.size()], Sprache.t("Super! Hol den nächsten Schatz!", "Great! Go and get the next treasure!") if d["nr"] == nr else Sprache.t("Dein Schwarm hat %s!", "Your swarm has got %s!") % Regeln.schatz_wen(d["futter"]), 2.2)
		"zurueck":
			Effekte.zeigen(was, d, feld, klang)
			if d["nr"] == nr:
				ladung = -1
		"ende":
			anzeige.wissen = Regeln.wissen(_art)
			ladung = -1
			_ende_text = Sprache.t("DIE SPINNE GEWINNT!", "THE SPIDER WINS!") if d["gerettet"] else Sprache.t("IHR HABT GEWONNEN!", "YOU WIN!")
			anzeige.gross_text = _ende_text
			anzeige.klein_text = Sprache.t("%d von %d Schätzen gestohlen", "%d of %d treasures stolen") % [d["gestohlen"], Regeln.FUTTER.size()] + (Sprache.t(". Meisterdieb: %s", ". Master thief: %s") % Sprache.figur(d["bester"]) if d["bester"] != "" else "")
			Effekte.zeigen(was, d, feld, klang)
			if modus == DRIN:
				_spruch("spinnen_sieg" if d["gerettet"] else "insekten_sieg", {"n": 1}, 1.2)
		"start":
			Effekte.zeigen(was, d, feld, klang)
			if modus == DRIN:
				_spruch("start", {"n": 1}, 1.2)
		"tanz":
			spinne.tanzen()
			if modus == DRIN and b.starr > 0.0:      # Nur wer verliebt ist, hört sie singen
				klang.dialog("tanz", _art, _spinnen_art, 1, "i", _spinnen_kopf.origin)
			Effekte.zeigen(was, d, feld, klang)
		"gefressen":
			spinne.fressen()
			Effekte.zeigen(was, d, feld, klang)
		_:
			Effekte.zeigen(was, d, feld, klang)

## Die Quest hat eine andere Spinne gewählt.
func _spinne_neu(a: String) -> void:
	if a == _spinnen_art or not Regeln.SPINNEN.has(a):
		return
	_spinnen_art = a
	anzeige.spinnen_art = a
	var sichtbar := spinne.visible
	spinne.queue_free()
	spinne = Riesenspinne.new().bauen(false, a)
	spinne.visible = sichtbar
	add_child(spinne)
	spinne.setze(_spinnen_kopf, _kralle.transform, _druese.transform)

func _erscheinen(d: Dictionary) -> void:
	zustand = Verteidiger.FLIEGT
	b.pos = d["pos"]
	b.yaw = d["yaw"]
	b.impuls = Vector3.ZERO
	b.steigen = 0.0
	b.haelt = false
	b.starr = 0.0
	ladung = -1
	mein_modell.visible = true
	mein_modell.verpacken(false)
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
	anzeige.zappeln = float(_gezappelt) / Regeln.zappeln_noetig(_koennen_gerade, _spinnen_art)
	netz.zappeln.rpc_id(1)
	Input.vibrate_handheld(20)

func _kann() -> void:
	if zustand != Verteidiger.FLIEGT or b.starr > 0.0 or _kann_pause > 0.0 or _vorsprung():
		return
	_kann_pause = Regeln.ARTEN[_art]["kann_pause"]
	netz.faehigkeit.rpc_id(1)
	if _art == "heuschrecke":
		b.springen()
	elif _art == "minotaurus":
		b.rammen()
	elif _art in Regeln.SCHNELL:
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
		if t.heim != Vector3.INF:                 # Mit Beute schaut man zum Bau, nicht zur Mitte
			var hin := Vector3(t.heim.x - t.pos.x, 0, t.heim.z - t.pos.z)
			aussen = -hin / maxf(hin.length(), 0.6)
		var beladen := t.heim != Vector3.INF
		ziel = t.pos + aussen * 0.62 + Vector3(0, 1.0 if beladen else 0.78, 0)
		blick = t.pos - aussen * (0.03 if beladen else 0.45)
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
			_status.text = Sprache.t("Verbinde …", "Connecting …")
			_versuch_uhr -= dt
			if _versuch_uhr <= 0.0:
				multiplayer.multiplayer_peer.close()
				netz._verloren()
		DRIN:
			_spiel_schritt(dt)

## Startseite: Das gewählte Insekt läuft, bäumt sich auf und schnappt nach der Kamera.
func _menue_schritt(dt: float) -> void:
	_dreh += dt
	var t := fmod(_dreh, 10.0)
	var fliegt: bool = Regeln.ARTEN[_art]["fliegt"]
	var ort := MENUE_ORT + Vector3(0, 0.18 if fliegt else 0.07, 0)
	var dreh := 0.5 * sin(t * 1.05)                    # Erst schaut es sich um ...
	mein_modell.gang = 1.6
	mein_modell.maul = 0.0
	if t > 3.0 and t < 8.5:                    # ... dann dreht es sich einmal im Kreis und zeigt seinen Rücken
		dreh = TAU * smoothstep(3.0, 8.5, t)
		mein_modell.gang = 2.4
	elif t >= 8.5 and t < 9.0:                 # Zuschnappen
		var q := sin((t - 8.5) / 0.5 * PI)
		ort += Vector3(0.04, 0.05, -0.2) * q * MENUE_NAH.get(_art, 0.8)
		dreh = -0.1
		mein_modell.maul = 1.0 - q
		if t - dt < 8.5:
			klang.spiele("biss")
			feld.funken(_buehne.to_global(ort + Vector3(0, 0.02, -0.3)), Color("a8e02a"), 14)
	elif t >= 9.0:
		dreh = 0.0
	mein_modell.setze(ort, dreh, 0.0)
	kamera.fov = 60
	var nah: float = MENUE_NAH.get(_art, 0.8)
	var mitte := 0.2 if fliegt else 0.09
	kamera.look_at_from_position(_buehne.to_global(MENUE_ORT + Vector3(0.1 + sin(_dreh * 0.4) * 0.12, mitte + 0.5 * nah, -0.9 * nah)), _buehne.to_global(MENUE_ORT + Vector3(0, mitte - 0.2 * nah, 0)), Regeln.OBEN)
	_nur_figur(true)
	_geschichte.text = Sprache.t("Stopp", "Stop") if klang.erzaehlt() else Sprache.t("Geschichte hören", "Hear my story")
	_suche_uhr = 0.0 if _gefunden != "" else _suche_uhr + dt
	_code_zeigen.visible = _suche_uhr > 6.0 and not _code.visible      # Erst anbieten, wenn die Suche nichts findet
	_knopf_faerben(_los, Color("d8263c") if _gefunden != "" or _code.text != "" else Color("2f3b2a"), Color.WHITE)
	if _meldung_uhr <= 0.0:
		_status.text = Sprache.t("Spiel gefunden!", "Game found!") if _gefunden != "" else Sprache.t("Suche die Quest …", "Looking for the Quest …")

## Auf der Startseite sind Riesenspinne und Futter weg, im Spiel sind sie da.
func _nur_figur(an: bool) -> void:
	for n: Node3D in [spinne, _kralle, _druese]:
		n.visible = not an
	_licht.visible = an
	feld.futter_zeigen(Regeln.kein_futter() if an else reste)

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
		for i in Regeln.FAEDEN_HOECHSTENS - 1:
			var m: InsektModell = null
			if a[5] > 0.5 and i < _faeden.size():
				m = mein_modell if _faeden[i] == nr else modelle.get(_faeden[i])
			var duese := _druese.to_global(Werkzeuge.DUESE)
			feld.linie("faden%d" % i, m != null, duese, m.global_position if m else duese, 0.008)
		feld.linie("seil", a[14] > 0.5, spinne.spinnwarze(), Vector3(a[15], a[16], a[17]), 0.006)
	_kann_pause = maxf(0.0, _kann_pause - dt)
	_schub = maxf(0.0, _schub - dt)
	_zug_uhr -= dt
	_tempo_bild.visible = _schub > 0.0 and _art == "sandlaeufer" and zustand == Verteidiger.FLIEGT
	_tempo_bild.material.set_shader_parameter("staerke", minf(1.0, _schub * 4.0))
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
			b.haelt = phase == Verteidiger.SPIEL and ladung < 0 and Regeln.am_schatz(b.pos, reste) >= 0
			b.schritt(dt, lenk, 0.0 if _vorsprung() else Regeln.KLEBNETZ_FAKTOR if klebnetz > 0.0 else 1.0, (Regeln.STURZFLUG_FAKTOR if _schub > 0.0 else 1.0) * _trage_tempo())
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
			mein_modell.scale = Vector3.ONE * InsektModell.KOKON_GROSS
			mein_modell.setze(b.pos, b.yaw, 0.0, true)
		Verteidiger.TOT:
			_tot_uhr -= dt
			if phase == Verteidiger.SPIEL:
				anzeige.gross_text = _tot_text
				anzeige.klein_text = Sprache.t("In %d wieder in deinem Bau", "Back in your nest in %d") % maxi(1, ceili(_tot_uhr))
				_meldung_uhr = 0.05
	kamera_folgen(kamera, b, dt, _spinnen_kopf.origin)
	_knabber_uhr = maxf(0.0, _knabber_uhr - dt)
	if _knabber_uhr <= 0.0:
		anzeige.lose = -1.0
	anzeige.ladung = ladung
	anzeige.ziel_suchen(kamera, b.pos)
	heimweg_zeigen(feld, b, ladung >= 0 and zustand == Verteidiger.FLIEGT and phase == Verteidiger.SPIEL)
	if _meldung_uhr <= 0.0:
		anzeige.gross_text = _ende_text
		if _ende_text == "":
			anzeige.klein_text = Sprache.t("Übt schon mal! Gleich stehlt ihr der Spinne ihre fünf Schätze.", "Practise a little! Soon you will steal the spider's five treasures.") if phase == Verteidiger.WARTEN else Sprache.t("Gleich geht es los: %d", "Get ready: %d") % ceili(anzeige.zeit - Regeln.RUNDEN_DAUER) if _vorsprung() else (_langsam_text() if klebnetz > 0.0 else "")

## Am Anfang der Runde warten alle Insekten im Nest.
func _vorsprung() -> bool:
	return phase == Verteidiger.SPIEL and anzeige.zeit > Regeln.RUNDEN_DAUER

## Mit Beute: Eine leuchtende Spur führt zum Bau, und dort laufen Ringe zusammen.
static func heimweg_zeigen(f: Spielfeld, t: Bewegung, an: bool) -> void:
	var heim := Regeln.bau_ort(t.art)
	t.heim = heim if an else Vector3.INF
	var hoch := Vector3.ZERO if t.fliegt() else Vector3(0, 0.05, 0)
	var weg := (heim - t.pos).normalized() * 0.2
	f.spur("heim", an, t.pos + weg + hoch, heim + hoch)
	f.bau_zeigen(an, heim + hoch)

func _trage_tempo() -> float:
	if ladung < 0:
		return 1.0
	var meine: int = liste[nr][2] if liste.has(nr) else -1
	var hilfe := _art == "ameise" and liste.values().any(func(d: Array) -> bool: return d[3] and d[2] == meine)
	return Regeln.trage_tempo(_art, _koennen_gerade, hilfe, _last)

func _langsam_text() -> String:
	return Sprache.t("WAS FÜR EIN TANZ!", "WHAT A DANCE!") if _spinnen_art == "pfau" else Sprache.t("DU KLEBST FEST", "YOU ARE STUCK")

## Nur zum Testen: Das Handy spielt selbst.
func _auto() -> Vector2:
	if zustand == Verteidiger.GEFANGEN and randf() < 6.0 * get_process_delta_time():   # Etwa 6 Mal tippen pro Sekunde
		_zappeln()
	var ziel := Regeln.bau_ort(_art) if ladung >= 0 else Regeln.futter_ort(maxi(0, Regeln.naechstes_futter(b.pos, reste)))
	if b.pos.distance_to(ziel) < 2.5 and randf() < get_process_delta_time():
		_kann()
	return b.lenk_zu(ziel)
