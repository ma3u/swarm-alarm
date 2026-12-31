class_name HandyAnzeige
extends Control
## Alles, was auf dem iPhone über dem 3D-Bild liegt: Futter, Zeit, Stick, Fähigkeit und Meldungen.

var fett: Font = load("res://schrift/oxanium-latin-800-normal.woff2")
var normal: Font = load("res://schrift/oxanium-latin-500-normal.woff2")
var art := "ameise"
var farbe := Color.WHITE
var reste := Regeln.volles_futter()
var gestohlen := 0
var ladung := -1                  # Dieser Schatz liegt auf dem eigenen Rücken
var lose := -1.0                  # 0..1: So weit ist der Schatz schon losgeknabbert
var spinnen_art := "baboon"
var spinnen_leben := Regeln.SPINNE_LEBEN
var zeit := 0.0
var phase := 0
var bereit := 1.0                  # 0..1: Fähigkeit geladen
var stick_mitte := Vector2.ZERO
var stick := Vector2.ZERO          # -1..1, y nach oben
var stick_an := false
var knopf_an := false
var gross_text := ""
var klein_text := ""
var wissen := ""
var ziel_ort := Vector2.INF       # Dort ist das Ziel im Bild
var ziel_da := true               # false: außerhalb, dann zeigt ein Pfeil am Rand
var ziel_text := ""
var zappeln := -1.0                # 0..1, wenn gefangen
var blitz := 0.0
var blitz_farbe := Color.RED

const GELB := Color("c8f03c")
const NACHT := Color(0.02, 0.05, 0.03, 0.72)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func stick_ruhe() -> Vector2:
	return Vector2(190, size.y - 170)

func knopf_ort() -> Vector2:
	return Vector2(size.x - 180, size.y - 165)

func _process(dt: float) -> void:
	blitz = maxf(0.0, blitz - dt * 2.5)
	queue_redraw()

func _text(f: Font, t: String, mitte: Vector2, gr: int, c: Color) -> void:
	var b := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr)
	var p := mitte + Vector2(-b.x / 2, gr * 0.35)
	draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, maxi(6, int(gr / 5.0)), Color(0.02, 0.05, 0.03, 0.9))
	draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, c)

func _draw() -> void:
	var m := size.x / 2
	if blitz > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(blitz_farbe, blitz * 0.4))
	# Die fünf Schätze: farbig = noch im Netz, blinkt = unterwegs, Haken = gestohlen
	draw_style_box(_kasten(NACHT, 19), Rect2(m - 212, 18, 424, 42))
	_text(fett, Sprache.t("GESTOHLEN %d", "STOLEN %d") % gestohlen, Vector2(m - 106, 39), 22, Color.WHITE)
	for i in Regeln.FUTTER.size():
		var p := Vector2(m + 32 + i * 38, 39)
		var c: Color = Spielfeld.FUTTER_FARBEN[i]
		if reste[i] < 0.0:
			draw_circle(p, 14, GELB)
			draw_polyline(PackedVector2Array([p + Vector2(-7, 0), p + Vector2(-2, 6), p + Vector2(8, -6)]), NACHT, 4.0, true)
		elif reste[i] == 0.0:
			draw_circle(p, 11 + 4 * absf(sin(Time.get_ticks_msec() * 0.008)), c)
			draw_arc(p, 16, 0, TAU, 24, Color.WHITE, 2.0, true)
		else:
			draw_circle(p, 12, c)
	# Leben der Spinne darunter
	var sp := clampf(spinnen_leben / Regeln.SPINNE_LEBEN, 0, 1)
	draw_style_box(_kasten(NACHT, 11), Rect2(m - 156, 64, 312, 28))
	if sp > 0.02:
		draw_style_box(_kasten(Color("d8263c"), 7), Rect2(m - 151, 69, 302 * sp, 18))
	_text(fett, "%s %d" % [Sprache.w(Regeln.SPINNEN[spinnen_art]["titel"]).to_upper(), ceili(spinnen_leben)], Vector2(m, 78), 17, Color.WHITE)
	if phase == 1 and zeit <= Regeln.RUNDEN_DAUER:
		_text(fett, "%d:%02d" % [int(zeit) / 60, int(zeit) % 60], Vector2(m, 116), 34, Color.WHITE)
	if zappeln >= 0.0:
		_text(fett, Sprache.t("EINGESPONNEN!", "WRAPPED UP!"), Vector2(m, size.y * 0.36), 82, Color("38e1ff"))
		_text(fett, Sprache.t("Tippe schnell, sonst frisst sie dich!", "Tap fast or the spider will eat you!"), Vector2(m, size.y * 0.36 + 72), 34, Color.WHITE)
		draw_style_box(_kasten(NACHT, 16), Rect2(m - 220, size.y * 0.36 + 112, 440, 34))
		if zappeln > 0.03:
			draw_style_box(_kasten(GELB, 12), Rect2(m - 215, size.y * 0.36 + 117, 430 * minf(zappeln, 1.0), 24))
		return
	_ziel_malen()
	if lose >= 0.0:                          # So weit ist der Schatz schon los
		draw_style_box(_kasten(NACHT, 14), Rect2(m - 160, size.y * 0.33 + 44, 320, 28))
		if lose > 0.04:
			draw_style_box(_kasten(GELB, 10), Rect2(m - 155, size.y * 0.33 + 49, 310 * lose, 18))
	if gross_text != "":
		_text(fett, gross_text, Vector2(m, size.y * 0.33), 66, Color.WHITE)
	if klein_text != "":
		_text(normal, klein_text, Vector2(m, size.y * 0.33 + 62), 30, Color(1, 1, 1, 0.92))
	if wissen != "":
		var h := normal.get_multiline_string_size(wissen, HORIZONTAL_ALIGNMENT_CENTER, 560, 24).y
		draw_style_box(_kasten(Color(NACHT, 0.85), 16), Rect2(m - 300, size.y - 40 - h - 24, 600, h + 24))
		draw_multiline_string(normal, Vector2(m - 280, size.y - 40 - h - 12 + normal.get_ascent(24)), wissen, HORIZONTAL_ALIGNMENT_CENTER, 560, 24, -1, GELB)
	# Stick
	var sm := stick_mitte if stick_an else stick_ruhe()
	draw_circle(sm, 92, Color(1, 1, 1, 0.1))
	draw_arc(sm, 92, 0, TAU, 48, Color(1, 1, 1, 0.45), 4.0, true)
	draw_circle(sm + Vector2(stick.x, -stick.y) * 62, 40, Color(farbe, 0.92))
	# Fähigkeit
	var k := knopf_ort()
	var voll := bereit >= 1.0
	draw_circle(k, 84 if knopf_an else 90, Color(farbe, 0.95) if voll else NACHT)
	if not voll:
		draw_arc(k, 84, -PI / 2, -PI / 2 + TAU * bereit, 48, farbe, 12.0, true)
	var name_k := Sprache.w(Regeln.ARTEN[art]["kann"])
	_text(fett, name_k, k, 26, Color.WHITE)

func _kasten(c: Color, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	return s

## Wohin jetzt? Mit Beute zum eigenen Bau, sonst zum nächsten Schatz.
func ziel_suchen(kamera: Camera3D, von: Vector3) -> void:
	ziel_ort = Vector2.INF
	if phase != Verteidiger.SPIEL or zappeln >= 0.0 or lose >= 0.0:
		return
	var ort := Regeln.bau_ort(art)
	ziel_text = Sprache.t("DEIN BAU", "YOUR NEST")
	if ladung < 0:
		var f := Regeln.naechstes_futter(von, reste)
		if f < 0:
			return
		ort = Regeln.futter_ort(f)
		ziel_text = Sprache.w(Regeln.SCHATZ[f]).to_upper()
	var hinten := kamera.is_position_behind(ort)
	var p := kamera.unproject_position(ort) - size / 2
	if hinten:                               # Liegt es hinter einem, zeigt der Pfeil zur richtigen Seite
		p = Vector2(-p.x, absf(p.y) + 1.0) * 1000.0
	var platz := Vector2(size.x / 2 - 300, size.y / 2 - (170 if p.y < 0.0 else 75))      # Oben ist die Anzeige, unten sind die Knöpfe
	ziel_da = not hinten and absf(p.x) < size.x / 2 - 40 and p.y > 215 - size.y / 2 and p.y < size.y / 2 - 40
	if not ziel_da:
		p *= minf(platz.x / maxf(absf(p.x), 0.01), platz.y / maxf(absf(p.y), 0.01))
	ziel_ort = p + size / 2

func _ziel_malen() -> void:
	if ziel_ort == Vector2.INF:
		return
	var c := Color("ffd23c") if ladung >= 0 else GELB
	var huepf := 6.0 * sin(Time.get_ticks_msec() * 0.008)
	if ziel_da:
		var p := ziel_ort + Vector2(0, -58 + huepf)
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, 22), p + Vector2(-20, -8), p + Vector2(20, -8)]), c)
		_text(fett, ziel_text, p + Vector2(0, -26), 22, c)
	else:
		var r := (ziel_ort - size / 2).normalized()
		var q := r.orthogonal()
		var p := ziel_ort + r * huepf
		draw_colored_polygon(PackedVector2Array([p + r * 38, p - r * 16 + q * 34, p - r * 16 - q * 34]), c)
		_text(fett, ziel_text, ziel_ort - r * 52 * Vector2(1.6, 1.0), 24, c)
