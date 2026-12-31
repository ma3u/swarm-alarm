class_name HandyAnzeige
extends Control
## Alles, was auf dem iPhone über dem 3D-Bild liegt: Futter, Zeit, Stick, Fähigkeit und Meldungen.

var fett: Font = load("res://schrift/oxanium-latin-800-normal.woff2")
var normal: Font = load("res://schrift/oxanium-latin-500-normal.woff2")
var art := "ameise"
var farbe := Color.WHITE
var leben := Regeln.FUTTER_LEBEN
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
var futter_sichtbar := true
var futter_seite := 1.0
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
	# Futter-Balken und Zeit
	var br := 420.0
	var teil := clampf(leben / Regeln.FUTTER_LEBEN, 0, 1)
	draw_style_box(_kasten(NACHT, 13), Rect2(m - br / 2 - 6, 22, br + 12, 38))
	if teil > 0.02:
		draw_style_box(_kasten(Color("ff2140").lerp(GELB, teil), 9), Rect2(m - br / 2, 28, br * teil, 26))
	_text(fett, Sprache.t("FUTTER %d", "FOOD %d") % ceili(leben), Vector2(m, 41), 22, Color.WHITE)
	# Leben der Spinne darunter
	var sp := clampf(spinnen_leben / Regeln.SPINNE_LEBEN, 0, 1)
	draw_style_box(_kasten(NACHT, 11), Rect2(m - 156, 64, 312, 28))
	if sp > 0.02:
		draw_style_box(_kasten(Color("d8263c"), 7), Rect2(m - 151, 69, 302 * sp, 18))
	_text(fett, "%s %d" % [Sprache.w(Regeln.SPINNEN[spinnen_art]["titel"]).to_upper(), ceili(spinnen_leben)], Vector2(m, 78), 17, Color.WHITE)
	if phase == 1:
		_text(fett, "%d:%02d" % [int(zeit) / 60, int(zeit) % 60], Vector2(m, 116), 34, Color.WHITE)
	if zappeln >= 0.0:
		_text(fett, Sprache.t("EINGESPONNEN!", "WRAPPED UP!"), Vector2(m, size.y * 0.36), 82, Color("38e1ff"))
		_text(fett, Sprache.t("Tippe schnell, sonst frisst sie dich!", "Tap fast or the spider will eat you!"), Vector2(m, size.y * 0.36 + 72), 34, Color.WHITE)
		draw_style_box(_kasten(NACHT, 16), Rect2(m - 220, size.y * 0.36 + 112, 440, 34))
		if zappeln > 0.03:
			draw_style_box(_kasten(GELB, 12), Rect2(m - 215, size.y * 0.36 + 117, 430 * minf(zappeln, 1.0), 24))
		return
	if gross_text != "":
		_text(fett, gross_text, Vector2(m, size.y * 0.33), 66, Color.WHITE)
	if klein_text != "":
		_text(normal, klein_text, Vector2(m, size.y * 0.33 + 62), 30, Color(1, 1, 1, 0.92))
	if wissen != "":
		var h := normal.get_multiline_string_size(wissen, HORIZONTAL_ALIGNMENT_CENTER, 560, 24).y
		draw_style_box(_kasten(Color(NACHT, 0.85), 16), Rect2(m - 300, size.y - 40 - h - 24, 600, h + 24))
		draw_multiline_string(normal, Vector2(m - 280, size.y - 40 - h - 12 + normal.get_ascent(24)), wissen, HORIZONTAL_ALIGNMENT_CENTER, 560, 24, -1, GELB)
	# Pfeil zum Futter, wenn es nicht im Bild ist
	if not futter_sichtbar:
		var x := size.x - 70.0 if futter_seite > 0 else 70.0
		var y := size.y * 0.42
		var s := futter_seite
		draw_colored_polygon(PackedVector2Array([Vector2(x + 26 * s, y), Vector2(x - 14 * s, y - 30), Vector2(x - 14 * s, y + 30)]), GELB)
		_text(fett, Sprache.t("FUTTER", "FOOD"), Vector2(x, y + 52), 20, GELB)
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

## Sagt der Anzeige, wo der nächste Leckerbissen im Bild liegt.
func futter_suchen(kamera: Camera3D, von: Vector3, reste: PackedFloat32Array) -> void:
	var f := Regeln.naechstes_futter(von, reste)
	if f < 0:
		futter_sichtbar = true
		return
	var ort := Regeln.futter_ort(f)
	var hinten := kamera.is_position_behind(ort)
	futter_sichtbar = not hinten and Rect2(Vector2.ZERO, size).grow(-20).has_point(kamera.unproject_position(ort))
	futter_seite = 1.0 if kamera.to_local(ort).x > 0 else -1.0
