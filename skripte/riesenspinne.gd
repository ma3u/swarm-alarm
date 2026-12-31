class_name Riesenspinne
extends Node3D
## Die Verteidigerin. In der Brille sieht man nur die eigenen Vorderbeine,
## die iPhones sehen das ganze Tier.

const OBEN := 0.36
const UNTEN := 0.36
static var _bauteile := {}

var _ich := false
var _gesicht: Node3D
var _leib: Node3D
var _hinten: Node3D
var _kiefer: Array[Node3D] = []
var _arme := {}               # Seite -> [Oberes Glied, unteres Glied]
var _beine := []              # [Oberes Glied, unteres Glied, Fußwinkel]
var _fuesse := []             # [Ort, von, nach, Restzeit des Schritts]
var _yaw := 0.0
var _uhr := 0.0
var _stoffe := {}
var _ruf: AudioStreamPlayer3D
var _ruf_uhr := 2.5
var _fress_uhr := 0.0

func bauen(ich: bool) -> Riesenspinne:
	_ich = ich
	_stoffe = {
		"panzer": Bau.panzer(Color("6b4630"), 0.62), "dunkel": Bau.panzer(Color("33201a"), 0.4), "haar": Formen.stoff(Color("7a5b45")),
		"zeichen": Formen.stoff(Color("b3401c"), 0.15), "auge": InsektModell._augenstoff(), "schleim": Bau.schleim(),
	}
	if _bauteile.is_empty():
		_teile_bauen()
	_gesicht = Node3D.new()
	_leib = Node3D.new()
	add_child(_gesicht)
	add_child(_leib)
	_gesicht.visible = not ich
	_leib.visible = not ich
	if not ich:
		Bau.zeigen(_gesicht, _bauteile["gesicht"], _stoffe)
		for x: float in [-1.0, 1.0]:
			var k := Node3D.new()
			k.position = Vector3(x * 0.065, -0.08, -0.1)
			_gesicht.add_child(k)
			Bau.zeigen(k, _bauteile["kiefer_r" if x > 0 else "kiefer_l"], _stoffe)
			_kiefer.append(k)
		Bau.zeigen(_leib, _bauteile["brust"], _stoffe)
		_hinten = Node3D.new()
		_hinten.position = Vector3(0, 0.02, 0.42)
		_leib.add_child(_hinten)
		Bau.zeigen(_hinten, _bauteile["hinten"], _stoffe)
		for w: float in [0.85, 1.55, 2.3, -0.85, -1.55, -2.3]:
			_beine.append([Bau.zeigen(self, _bauteile["glied_dick"], _stoffe), Bau.zeigen(self, _bauteile["glied"], _stoffe), w])
	for seite: String in ["r", "l"]:
		var ober := Bau.zeigen(self, _bauteile["glied_dick"], _stoffe)
		ober.visible = not ich
		_arme[seite] = [ober, Bau.zeigen(self, _bauteile["glied"], _stoffe)]
	_ruf = AudioStreamPlayer3D.new()
	_ruf.stream = Klang.toene["laut_spinne"]
	_ruf.unit_size = 3.0
	_gesicht.add_child(_ruf)
	return self

static func _teile_bauen() -> void:
	# Glieder sind 1 lang (von y = -0.5 bis 0.5) und werden auf Länge gezogen.
	for art: String in ["glied_dick", "glied"]:
		var d := 0.05 if art == "glied_dick" else 0.036
		var b := Bau.new(4)
		# Muskulös am Anfang, dünn zum Gelenk hin, mit hellen und dunklen Ringen
		b.kugel("panzer", Vector3(0, -0.2, 0), Vector3(d * 1.15, 0.36, d * 1.15), Vector3.ZERO, 16)
		b.stab("panzer", Vector3(0, -0.5, 0), Vector3(0, 0.5, 0), d * 0.8, d * 0.5, 12)
		b.kugel("panzer", Vector3(0, 0.27, 0), Vector3(d * 0.78, 0.2, d * 0.78), Vector3.ZERO, 12)
		b.kugel("dunkel", Vector3(0, 0.5, 0), Vector3(d * 0.85, 0.06, d * 0.85), Vector3.ZERO, 12)
		b.kugel("panzer", Vector3(0, -0.5, 0), Vector3(d * 0.95, 0.06, d * 0.95), Vector3.ZERO, 12)
		for y: float in [-0.42, 0.06, 0.42]:
			b.kugel("dunkel", Vector3(0, y, 0), Vector3(d * 0.92, 0.05, d * 0.92), Vector3.ZERO, 12)
		b.haare(Vector3.ZERO, Vector3(d * 0.85, 0.5, d * 0.85), 420, 0.06, 0.0015)
		_bauteile[art] = b.fertig()
	var g := Bau.new(2)
	g.kugel("panzer", Vector3(0, 0, 0.05), Vector3(0.17, 0.145, 0.18))
	g.haare(Vector3(0, 0, 0.05), Vector3(0.17, 0.145, 0.18), 420, 0.05, 0.002)
	for x: float in [-1.0, 1.0]:
		g.kugel("auge", Vector3(x * 0.047, 0.045, -0.115), Vector3.ONE * 0.036, Vector3.ZERO, 12)
		g.kugel("auge", Vector3(x * 0.1, 0.06, -0.07), Vector3.ONE * 0.022, Vector3.ZERO, 8)
		g.kugel("auge", Vector3(x * 0.038, 0.105, -0.075), Vector3.ONE * 0.019, Vector3.ZERO, 8)
		g.kugel("auge", Vector3(x * 0.085, 0.112, -0.025), Vector3.ONE * 0.015, Vector3.ZERO, 8)
	_bauteile["gesicht"] = g.fertig()
	for x: float in [-1.0, 1.0]:
		var k := Bau.new(3)
		k.kugel("panzer", Vector3(0, -0.07, 0), Vector3(0.055, 0.11, 0.06))
		k.haare(Vector3(0, -0.07, 0), Vector3(0.055, 0.11, 0.06), 130, 0.04, 0.0018)
		k.bogen("dunkel", [Vector3(0, -0.15, -0.01), Vector3(x * 0.015, -0.21, -0.03), Vector3(0, -0.265, -0.025), Vector3(-x * 0.025, -0.31, 0.0)], 0.024, 0.002, 7)
		k.bogen("schleim", [Vector3(-x * 0.025, -0.3, 0), Vector3(-x * 0.025, -0.37, 0), Vector3(-x * 0.024, -0.43, 0)], 0.006, 0.002, 5)
		k.kugel("schleim", Vector3(-x * 0.024, -0.44, 0), Vector3(0.008, 0.013, 0.008), Vector3.ZERO, 7)
		_bauteile["kiefer_r" if x > 0 else "kiefer_l"] = k.fertig()
	var b := Bau.new(5)
	b.kugel("panzer", Vector3.ZERO, Vector3(0.25, 0.17, 0.29))
	b.kugel("dunkel", Vector3(0, 0.05, 0.03), Vector3(0.14, 0.14, 0.2))
	b.haare(Vector3.ZERO, Vector3(0.25, 0.17, 0.29), 320, 0.06, 0.0022)
	_bauteile["brust"] = b.fertig()
	var h := Bau.new(6)
	h.kugel("panzer", Vector3(0, 0.14, 0.3), Vector3(0.4, 0.37, 0.5), Vector3(0.25, 0, 0), 22)
	h.haare(Vector3(0, 0.14, 0.3), Vector3(0.4, 0.37, 0.5), 900, 0.085, 0.0026)
	for i in 4:
		var gr := 0.1 - i * 0.017
		for x: float in [-1.0, 1.0]:
			h.kugel("zeichen", Vector3(x * gr * 0.75, 0.485 - i * i * 0.022, 0.1 + i * 0.16), Vector3(gr, 0.03, gr * 0.55), Vector3(0.1 - i * 0.2, x * 0.5, -x * 0.25), 10)
	for x: float in [-0.05, 0.05]:
		h.stab("dunkel", Vector3(x, -0.02, 0.74), Vector3(x * 1.5, -0.07, 0.86), 0.035, 0.012)
	_bauteile["hinten"] = h.fertig()

func setze(kopf: Transform3D, rechts: Transform3D, links: Transform3D) -> void:
	_gesicht.transform = kopf
	var v := -kopf.basis.z + kopf.basis.y * 0.5      # Sie schaut aufs Netz: Oben am Kopf ist im Netz vorne
	if Vector2(v.x, v.z).length() > 0.2:
		_yaw = lerp_angle(_yaw, atan2(-v.x, -v.z), 0.1)
	var dreh := Basis(Vector3.UP, _yaw)
	var mitte := kopf.origin + dreh * Vector3(0, -0.16, 0.3)
	_leib.transform = Transform3D(dreh, mitte)
	_glied(_arme["r"], kopf.origin + Regeln.WALD * Vector3(0.18, -0.2, 0.04), rechts.origin + rechts.basis.z * 0.02, Regeln.WALD * Vector3(0.9, 0.2, 0.4), OBEN, UNTEN)
	_glied(_arme["l"], kopf.origin + Regeln.WALD * Vector3(-0.18, -0.2, 0.04), links.origin + links.basis.z * 0.02, Regeln.WALD * Vector3(-0.9, 0.2, 0.4), OBEN, UNTEN)
	_beine_setzen(mitte, dreh, absf(kopf.origin.y - Regeln.BODEN - Regeln.SPINNE_ABSTAND) > 0.55)

## Jeder Fuß bleibt kleben, bis er zu weit weg ist. Dann macht er einen schnellen Schritt.
func _beine_setzen(mitte: Vector3, dreh: Basis, luft: bool) -> void:
	var dt := minf(get_process_delta_time(), 0.05)
	for i in _beine.size():
		var w: float = _beine[i][2]
		var aus := Vector3(-sin(_yaw - w), 0, -cos(_yaw - w))
		var soll := Vector3(mitte.x, Regeln.BODEN, mitte.z) + aus * 1.15
		var huefte := mitte + dreh * Vector3(signf(w) * 0.2, -0.02, (absf(w) - 1.5) * 0.16)
		if _fuesse.size() <= i:
			_fuesse.append([soll, soll, soll, 0.0])
		var f: Array = _fuesse[i]
		if luft:                                   # Im Sprung hängen die Beine angezogen in der Luft
			f[0] = f[0].lerp(huefte + aus * 0.7 + Vector3(0, -0.45, 0), 1.0 - exp(-14.0 * dt))
			f[3] = 0.0
		elif f[3] > 0.0:
			f[3] = maxf(0.0, f[3] - dt)
			var q: float = 1.0 - f[3] / 0.15
			f[0] = f[1].lerp(f[2], q) + Vector3(0, sin(PI * q) * 0.17, 0)
		else:
			var weg: float = f[0].distance_to(soll)
			var ruhig: bool = _fuesse[(i + 1) % _fuesse.size()][3] <= 0.0 and _fuesse[i - 1][3] <= 0.0
			if weg > 0.75 or (weg > 0.26 and ruhig):
				f[1] = f[0]
				f[2] = soll + ((soll - f[0]) * Vector3(1, 0, 1)).limit_length(0.22)
				f[3] = 0.15
		var tasten := maxf(0.0, sin(_uhr * 1.3 + i * 2.1) - 0.93) * 1.5
		var fuss: Vector3 = f[0] + Vector3(0, 0.0 if luft else tasten, 0)
		var l := maxf(0.62, huefte.distance_to(fuss) * 0.62)
		_glied(_beine[i], huefte, fuss, Vector3(aus.x * 0.35, 1, aus.z * 0.35), l, l)

## Hier kommt der Sicherheitsfaden aus dem Hinterleib.
func spinnwarze() -> Vector3:
	return _hinten.to_global(Vector3(0, -0.07, 0.86)) if _hinten else global_position

## Zwei Glieder von a nach b, mit dem Knie in Richtung "knick".
static func _glied(g: Array, a: Vector3, b: Vector3, knick: Vector3, l1: float, l2: float) -> void:
	var d := b - a
	var l := clampf(d.length(), 0.05, l1 + l2 - 0.01)
	var x := (l1 * l1 - l2 * l2 + l * l) / (2.0 * l)
	var r := d.normalized()
	var k := (knick - r * knick.dot(r)).normalized()
	var knie := a + r * x + k * sqrt(maxf(0.0, l1 * l1 - x * x))
	g[0].transform = Formen.stab_lage(a, knie)
	g[1].transform = Formen.stab_lage(knie, b)

## Die Kiefer mahlen eine Weile.
func fressen() -> void:
	_fress_uhr = 1.3

func _process(dt: float) -> void:
	_uhr += dt
	_fress_uhr = maxf(0.0, _fress_uhr - dt)
	_ruf_uhr -= dt
	if _ruf_uhr <= 0.0:
		_ruf_uhr = randf_range(5.0, 10.0)
		_ruf.play()
	for i in _kiefer.size():
		_kiefer[i].rotation.z = (0.12 + 0.12 * sin(_uhr * 2.6) + (0.35 * absf(sin(_uhr * 17.0)) if _fress_uhr > 0.0 else 0.0)) * (1.0 if i == 1 else -1.0)
		_kiefer[i].rotation.x = 0.1 * sin(_uhr * 1.9 + i)
	if _hinten:
		_hinten.scale = Vector3.ONE * (1.0 + sin(_uhr * 1.6) * 0.025)
		_hinten.rotation.x = sin(_uhr * 0.9) * 0.04
