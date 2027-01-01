class_name Riesenspinne
extends Node3D
## Die Verteidigerin. In der Brille sieht man nur die eigenen Vorderbeine,
## die iPhones sehen das ganze Tier: eine echte Vogelspinne aus dem Foto-Scan (siehe werkzeug/tiere_gelenke.gd).

const OBEN := 0.36
const DICK_ICH := 0.55         # Die eigenen Beine sind schlanker, sonst verdecken sie die Sicht
const WEIT := 1.35             # So weit außen stehen die Füße
const AUGEN := Vector3(0, 0.222, -0.225)
const HUEFTEN := [[0.95, Vector3(0.34, -0.03, -0.02)], [1.6, Vector3(0.34, -0.04, 0.13)], [2.35, Vector3(0.29, -0.08, 0.29)], [-0.95, Vector3(-0.29, -0.06, -0.02)], [-1.6, Vector3(-0.27, -0.07, 0.14)], [-2.35, Vector3(-0.24, -0.06, 0.29)]]   # Fußwinkel, Hüfte im Scan
static var _bauteile := {}

var _ich := false
var _art := "baboon"          # Aussehen, siehe Regeln.SPINNEN
var _leib: Node3D
var _haut: ShaderMaterial
var _kiefer: Array[Node3D] = []
var _arme := {}               # Seite -> [Oberes Glied, unteres Glied]
var _beine := []              # [Oberes Glied, unteres Glied, Fußwinkel, Hüfte]
var _fuesse := []             # [Ort, von, nach, Restzeit des Schritts]
var _yaw := 0.0
var _uhr := 0.0
var _stoffe := {}
var _ruf: AudioStreamPlayer3D
var _ruf_uhr := 2.5
static var _gegruesst := false      # Ihr „Hello!“ kommt nur einmal, gleich nach dem Öffnen der App
var _fress_uhr := 0.0
var _faecher: Node3D
var _tanz_uhr := 0.0

func bauen(ich: bool, art := "baboon") -> Riesenspinne:
	_ich = ich
	_art = art
	_haut = TierScan.stoff("spinne", Color.BLACK, not ich)
	_haut.set_shader_parameter("pumpen", 0.022)
	_haut.set_shader_parameter("muster", TierScan.KLEID[art])
	_stoffe = {"dunkel": Bau.panzer(Color("1a0f0c"), 0.12), "auge": Bau.panzer(Color("070506"), 0.04), "schleim": Bau.schleim(), "glanz": Formen.stoff(Color.WHITE, 1.0)}
	if _bauteile.is_empty():
		_teile_bauen()
	_leib = Node3D.new()
	add_child(_leib)
	_leib.visible = not ich
	if not ich:
		Formen.teil(_leib, load("res://modelle/tier_spinne.res"), _haut)
		Bau.zeigen(_leib, _bauteile["augen"], _stoffe)
		if art == "pfau":
			Bau.zeigen(_leib, _bauteile["knopfaugen"], _stoffe)
			_faecher_bauen()
		for x: float in [-1.0, 1.0]:
			var k := Node3D.new()
			k.position = Vector3(x * 0.075, -0.16, -0.46)
			_leib.add_child(k)
			Bau.zeigen(k, _bauteile["kiefer_r" if x > 0 else "kiefer_l"], _stoffe)
			_kiefer.append(k)
		for h: Array in HUEFTEN:
			_beine.append([_bein(0), _bein(1), h[0], h[1]])
	for seite: String in ["r", "l"]:
		_arme[seite] = [_bein(0), _bein(1)]
	_ruf = AudioStreamPlayer3D.new()
	_ruf.stream = Klang.toene["laut_spinne"]
	_ruf.unit_size = 3.0
	_leib.add_child(_ruf)
	return self

## Oberes (0) oder unteres (1) Beinteil aus dem Scan, 1 lang.
func _bein(teil: int) -> Node3D:
	return Formen.teil(self, load("res://modelle/tier_spinne_bein%d.res" % teil), _haut)

static func _teile_bauen() -> void:
	var g := Bau.new(2)
	for x: float in [-1.0, 1.0]:             # Acht kleine Augen auf einem Hügel, wie bei echten Vogelspinnen
		for e: Array in [[0.02, 0.012, -0.02, 0.019], [0.05, 0.0, -0.022, 0.015], [0.048, 0.006, 0.014, 0.013], [0.026, 0.016, 0.014, 0.011]]:
			g.kugel("auge", AUGEN + Vector3(x * e[0], e[1], e[2]), Vector3.ONE * e[3], Vector3.ZERO, 10)
	_bauteile["augen"] = g.fertig()
	g = Bau.new(4)
	for x: float in [-1.0, 1.0]:             # Springspinnen haben vorne zwei riesige Augen
		g.kugel("auge", Vector3(x * 0.072, 0.09, -0.475), Vector3.ONE * 0.068, Vector3.ZERO, 16)
		g.kugel("auge", Vector3(x * 0.165, 0.11, -0.43), Vector3.ONE * 0.038, Vector3.ZERO, 12)
		g.kugel("glanz", Vector3(x * 0.072 + 0.022, 0.122, -0.528), Vector3.ONE * 0.014, Vector3.ZERO, 8)
	_bauteile["knopfaugen"] = g.fertig()
	for x: float in [-1.0, 1.0]:             # Giftklauen mit Tropfen
		var k := Bau.new(3)
		k.bogen("dunkel", [Vector3(0, 0.02, 0.0), Vector3(x * 0.012, -0.05, -0.03), Vector3(0, -0.12, -0.02), Vector3(-x * 0.02, -0.18, 0.02)], 0.03, 0.002, 9)
		k.bogen("schleim", [Vector3(-x * 0.02, -0.17, 0.02), Vector3(-x * 0.02, -0.23, 0.02), Vector3(-x * 0.02, -0.29, 0.02)], 0.006, 0.002, 5)
		k.kugel("schleim", Vector3(-x * 0.02, -0.3, 0.02), Vector3(0.008, 0.013, 0.008), Vector3.ZERO, 7)
		_bauteile["kiefer_r" if x > 0 else "kiefer_l"] = k.fertig()

## Der bunte Fächer der Pfauenspinne. Beim Tanzen stellt sie ihn auf und wackelt damit.
const FAECHER := "
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
void fragment() {
	vec2 p = vec2(abs(UV.x - 0.5) * 2.0, UV.y);
	float r = length(vec2(p.x, p.y));
	if (r > 1.0) discard;
	float band = fract(p.y * 3.2 - p.x * 0.8);
	vec3 c = mix(vec3(0.02, 0.30, 0.90), vec3(0.98, 0.26, 0.05), smoothstep(0.45, 0.50, band) * (1.0 - smoothstep(0.85, 0.90, band)));
	c = mix(c, vec3(0.05, 0.80, 0.65), smoothstep(0.24, 0.20, p.x));
	c = mix(c, vec3(1.0, 0.78, 0.15), smoothstep(0.80, 0.84, r));
	c = mix(c, vec3(0.98, 0.95, 0.88), smoothstep(0.93, 0.96, r));
	float schuppe = 0.8 + 0.2 * sin(UV.x * 160.0) * sin(UV.y * 110.0);
	ALBEDO = c * schuppe * 0.8;
	ROUGHNESS = 0.35;
	EMISSION = c * 0.12;
}
"

func _faecher_bauen() -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = FAECHER
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 0.62)
	q.center_offset = Vector3(0, 0.31, 0)
	_faecher = Formen.teil(_leib, q, m, Vector3(0, 0.12, 0.5), Vector3(-0.75, 0, 0))

## Die Spinne tanzt eine Weile (nur die Pfauenspinne).
func tanzen() -> void:
	_tanz_uhr = Regeln.KLEBNETZ_DAUER

func setze(kopf: Transform3D, rechts: Transform3D, links: Transform3D) -> void:
	var v := -kopf.basis.z + kopf.basis.y * 0.5      # Sie schaut aufs Netz: Oben am Kopf ist im Netz vorne
	if Vector2(v.x, v.z).length() > 0.2:
		_yaw = lerp_angle(_yaw, atan2(-v.x, -v.z), 0.1)
	var dreh := Basis(Vector3.UP, _yaw)
	var mitte := kopf.origin + dreh * Vector3(0, -0.16, 0.3)
	_leib.transform = Transform3D(dreh, mitte)
	for x: float in [1.0, -1.0]:
		var hand := rechts if x > 0 else links
		var ziel := hand.origin + hand.basis.z * (-0.06 if _ich else 0.02)      # Das Bein umschließt die Klaue
		# In der Brille beginnen die Beine hinter dem Blickfeld. So sieht man nie ein loses Ende.
		var schulter := kopf.origin + kopf.basis * Vector3(x * 0.24, -0.34, 0.16)
		var l := maxf(OBEN, schulter.distance_to(ziel) * 0.54)
		var knick := kopf.basis * Vector3(x * 1.0, -0.25, 0.2)
		if not _ich:                               # Von außen sitzen die Vorderbeine an den echten Hüften
			schulter = mitte + dreh * Vector3(x * 0.3, -0.05, -0.19)
			l = maxf(0.5, schulter.distance_to(ziel) * 0.6)
			knick = dreh * Vector3(x * 0.6, 1.0, 0)
		_glied(_arme["r" if x > 0 else "l"], schulter, ziel, knick, l, l, DICK_ICH if _ich else 1.0)
	_beine_setzen(mitte, dreh, absf(kopf.origin.y - Regeln.BODEN - Regeln.SPINNE_ABSTAND) > 0.55)

## Jeder Fuß bleibt kleben, bis er zu weit weg ist. Dann macht er einen schnellen Schritt.
func _beine_setzen(mitte: Vector3, dreh: Basis, luft: bool) -> void:
	var dt := minf(get_process_delta_time(), 0.05)
	for i in _beine.size():
		var w: float = _beine[i][2]
		var aus := Vector3(-sin(_yaw - w), 0, -cos(_yaw - w))
		var soll := Vector3(mitte.x, Regeln.BODEN, mitte.z) + aus * WEIT
		var huefte: Vector3 = mitte + dreh * (_beine[i][3] as Vector3)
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
	return _leib.to_global(Vector3(0, -0.2, 1.16)) if _leib.visible else global_position

## Zwei Glieder von a nach b, mit dem Knie in Richtung "knick".
static func _glied(g: Array, a: Vector3, b: Vector3, knick: Vector3, l1: float, l2: float, dick := 1.0) -> void:
	var d := b - a
	var l := clampf(d.length(), 0.05, l1 + l2 - 0.01)
	var x := (l1 * l1 - l2 * l2 + l * l) / (2.0 * l)
	var r := d.normalized()
	var k := (knick - r * knick.dot(r)).normalized()
	var knie := a + r * x + k * sqrt(maxf(0.0, l1 * l1 - x * x))
	g[0].transform = Formen.stab_lage(a, knie) * Transform3D(Basis.from_scale(Vector3(dick * 0.95, 1, dick * 0.95)))
	g[1].transform = Formen.stab_lage(knie, b) * Transform3D(Basis.from_scale(Vector3(dick * 0.78, 1, dick * 0.78)))

## Die Kiefer mahlen eine Weile.
func fressen() -> void:
	_fress_uhr = 1.3

func _process(dt: float) -> void:
	_uhr += dt
	_fress_uhr = maxf(0.0, _fress_uhr - dt)
	_tanz_uhr = maxf(0.0, _tanz_uhr - dt)
	if _faecher:
		var hoch := -0.1 if _tanz_uhr > 0.0 else -0.75
		_faecher.rotation.x = lerpf(_faecher.rotation.x, hoch, 1.0 - exp(-8.0 * dt))
		_faecher.rotation.z = (0.3 * sin(_uhr * 11.0)) if _tanz_uhr > 0.0 else 0.05 * sin(_uhr * 1.5)
	_ruf_uhr -= dt
	if _ruf_uhr <= 0.0 and not _gegruesst:
		_gegruesst = true
		_ruf.play()
	for i in _kiefer.size():
		_kiefer[i].rotation.z = (0.12 + 0.12 * sin(_uhr * 2.6) + (0.35 * absf(sin(_uhr * 17.0)) if _fress_uhr > 0.0 else 0.0)) * (1.0 if i == 1 else -1.0)
		_kiefer[i].rotation.x = 0.1 * sin(_uhr * 1.9 + i)
	_haut.set_shader_parameter("zeit", _uhr * 0.6)
	_haut.set_shader_parameter("massstab", global_basis.get_scale().x)
	_haut.set_shader_parameter("maul", 1.0 if _fress_uhr > 0.0 else 0.0)
