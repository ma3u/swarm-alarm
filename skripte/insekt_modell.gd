class_name InsektModell
extends Node3D
## Aussehen eines Insekts: ein echter Foto-Scan mit beweglichen Beinen, Fühlern und Flügeln (siehe TierScan).
## Die Farbe des Spielers steckt im Rand-Schimmer und im Namensschild.

const PANZER := Color("a8957a")
const DUNKEL := Color("54453a")
const BEIN := Color("6f5d4a")
static var _lager := {}           # Fertige Modelle, damit neue Tiere sofort da sind

var art := ""
var farbe := Color.WHITE
var schild: Label3D
var gang := -1.0                  # >= 0: Beine laufen, auch wenn das Tier steht (Startseite)
var maul := 0.0                   # 0..1: Kiefer weit auf
var _koerper: Node3D
var _hinten: Node3D
var _kopf: Node3D
var _kiefer: Array[Node3D] = []
var _fuehler: Array[Node3D] = []
var _beine := []                  # [Knoten, Seite, Phase]
var _fluegel: Array[Node3D] = []
var _haut: ShaderMaterial        # Nur bei echten Scans
var _stoffe := {}
var _uhr := randf() * 10.0
var _zeit := randf() * 10.0
var _v := 0.0
var _letzte := Vector3.ZERO
var _ziel_pos := Vector3.ZERO
var _ziel_dreh := Quaternion.IDENTITY
var _schlupf := 1.0               # 0..1: kommt gerade aus dem Nest
var aufrecht := false              # Startseite: steht auf einem Ast statt im Netz
var _laut: AudioStreamPlayer3D
var _ruf: AudioStreamPlayer3D     # Klackern, Schmatzen, Zischen
var _ruf_uhr := randf_range(0.5, 4.0)
var _erste := true


func bauen(a: String, f: Color, titel: String, gross := 1.0) -> InsektModell:
	art = a
	farbe = f
	scale = Vector3.ONE * gross
	_stoffe = {
		"panzer": Bau.panzer(PANZER), "dunkel": Bau.panzer(DUNKEL, 0.15), "haar": Formen.stoff(DUNKEL.lightened(0.25)),
		"zeichen": Formen.stoff(f, 0.45), "auge": _augenstoff(), "schleim": Bau.schleim(),
		"haut": Formen.stoff(Color(0.85, 0.8, 0.55, 0.42), 0.0, true), "bein": Bau.panzer(BEIN, 0.28),
	}
	_koerper = Node3D.new()
	add_child(_koerper)
	if TierScan.gibt_es(art):
		_scan()
	else:
		_motte()
	if titel != "":
		schild = Formen.schild(self, titel, Vector3(0, 0.36, 0), 0.07, farbe)
	return self

## Das echte Tier aus dem Foto-Scan, dazu Schleim am Maul.
func _scan() -> void:
	_haut = TierScan.stoff(art, farbe)
	Formen.teil(_koerper, load("res://modelle/tier_%s.res" % art), _haut)
	_teil("sabber", _koerper, TierScan.MAUL[art], func(b: Bau) -> void:
		for x: float in [-0.012, 0.014]:
			var l := 0.045 + x
			b.bogen("schleim", [Vector3(x, 0, 0), Vector3(x * 1.1, -l * 0.5, 0.002), Vector3(x * 1.2, -l, 0)], 0.0035, 0.0012, 5)
			b.kugel("schleim", Vector3(x * 1.2, -l - 0.004, 0), Vector3(0.0045, 0.007, 0.0045), Vector3.ZERO, 7))

func _teil(name_: String, eltern: Node3D, pos: Vector3, bauplan: Callable) -> Node3D:
	var s := art + "/" + name_
	if not _lager.has(s):
		var b := Bau.new(s.hash())
		bauplan.call(b)
		_lager[s] = b.fertig()
	var n := Node3D.new()
	n.position = pos
	eltern.add_child(n)
	Bau.zeigen(n, _lager[s], _stoffe)
	return n

## Kopf mit Kiefern, Schleimfaden und Fühlern.
func _kopf_bauen(pos: Vector3, breit: float, plan: Callable, fuehler: Array, kiefer_lang: float) -> void:
	_kopf = _teil("kopf", _koerper, pos, plan)
	for x: float in [1.0, -1.0]:
		var seite := "r" if x > 0 else "l"
		_kiefer.append(_teil("kiefer_" + seite, _kopf, Vector3(x * breit * 0.55, -0.018, -breit * 0.75), func(b: Bau) -> void:
			var l := kiefer_lang
			b.bogen("dunkel", [Vector3.ZERO, Vector3(x * l * 0.45, -0.004, -l * 0.45), Vector3(x * l * 0.3, -0.006, -l * 0.85), Vector3(-x * l * 0.25, -0.006, -l * 1.1)], l * 0.2, l * 0.03, 7)
			for i in 3:
				b.stab("dunkel", Vector3(x * l * (0.38 - i * 0.12), -0.004, -l * (0.5 + i * 0.18)), Vector3(x * l * (0.1 - i * 0.1), -0.006, -l * (0.55 + i * 0.18)), l * 0.07, 0.0, 4)
			b.bogen("schleim", [Vector3(0, -0.004, -l * 0.3), Vector3(0, -0.03, -l * 0.32), Vector3(0, -0.058, -l * 0.31)], 0.004, 0.0015, 4)
			b.kugel("schleim", Vector3(0, -0.061, -l * 0.31), Vector3(0.005, 0.008, 0.005), Vector3.ZERO, 6)))
		if fuehler.size() > 0:
			_fuehler.append(_teil("fuehler_" + seite, _kopf, Vector3(x * breit * 0.4, breit * 0.6, -breit * 0.5), func(b: Bau) -> void:
				b.bogen("dunkel", fuehler.map(func(p: Vector3) -> Vector3: return Vector3(p.x * x, p.y, p.z)), 0.006, 0.002, 4)))

## Beine: z-Ansatz, Reichweite, Kniehöhe, Spreizung.
func _beine_dran(reihen: Array, weite: float, knie: float, dick: float, hoehe := 0.04) -> void:
	for i in reihen.size():
		var z: float = reihen[i]
		var sp := (float(i) / maxf(1.0, reihen.size() - 1.0) - 0.5) * weite * 1.5
		for x: float in [1.0, -1.0]:
			var n := _teil("bein%d%s" % [i, "r" if x > 0 else "l"], _koerper, Vector3(x * 0.03, hoehe, z), func(b: Bau) -> void:
				var k := Vector3(x * weite * 0.5, knie, sp * 0.4)
				var f := Vector3(x * weite * 0.85, -hoehe * 0.6, sp * 0.85)
				var fuss := Vector3(x * weite * 1.05, -hoehe - 0.065, sp * 1.05)
				b.stab("bein", Vector3.ZERO, k, dick * 1.5, dick, 6)
				b.kugel("dunkel", k, Vector3.ONE * dick * 1.25, Vector3.ZERO, 6)
				b.stab("bein", k, f, dick, dick * 0.6, 6)
				b.stab("dunkel", f, fuss, dick * 0.6, dick * 0.2, 4)
				for j in 4:
					var p := k.lerp(f, 0.15 + j * 0.22)
					b.stab("haar", p, p + Vector3(x * 0.012, 0.02, 0.012), dick * 0.28, 0.0, 3))
			_beine.append([n, x, (0.0 if (i + (0 if x > 0 else 1)) % 2 == 0 else PI)])

func _motte() -> void:
	_teil("brust", _koerper, Vector3.ZERO, func(b: Bau) -> void:
		b.kugel("panzer", Vector3(0, 0.005, -0.02), Vector3(0.058, 0.055, 0.065))
		b.haare(Vector3(0, 0.005, -0.02), Vector3(0.058, 0.055, 0.065), 240, 0.045, 0.003))
	_hinten = _teil("hinten", _koerper, Vector3(0, -0.005, 0.04), func(b: Bau) -> void:
		for i in 6:
			var g: float = [0.05, 0.055, 0.052, 0.044, 0.033, 0.02][i]
			b.kugel("panzer" if i % 2 == 0 else "dunkel", Vector3(0, -i * 0.004, 0.01 + i * 0.032), Vector3(g, g, 0.026), Vector3.ZERO, 12)
		b.haare(Vector3(0, 0, 0.08), Vector3(0.053, 0.053, 0.1), 120, 0.03, 0.0025))
	_kopf_bauen(Vector3(0, 0.0, -0.095), 0.04, func(b: Bau) -> void:
		b.kugel("panzer", Vector3.ZERO, Vector3(0.042, 0.04, 0.036))
		_augen(b, Vector3(0.034, 0.006, -0.014), Vector3(0.023, 0.026, 0.023))
		b.haare(Vector3(0, 0.01, 0), Vector3(0.042, 0.04, 0.036), 60, 0.028, 0.0025)
		b.bogen("dunkel", [Vector3(0, -0.02, -0.03), Vector3(0, -0.05, -0.06), Vector3(0, -0.085, -0.05), Vector3(0, -0.085, -0.025), Vector3(0, -0.07, -0.03)], 0.006, 0.002, 5),
		[], 0.03)
	for x: float in [1.0, -1.0]:                      # Gefiederte Fühler
		_fuehler.append(_teil("feder" + ("r" if x > 0 else "l"), _kopf, Vector3(x * 0.018, 0.03, -0.02), func(b: Bau) -> void:
			var alt := Vector3.ZERO
			for i in 9:
				var p := Vector3(x * (0.012 * i), 0.014 * i - 0.0008 * i * i, -0.013 * i)
				b.stab("dunkel", alt, p, 0.003, 0.002, 4)
				var l := 0.03 * sin(PI * (i + 1) / 10.0)
				b.stab("haar", p, p + Vector3(x * l, -l * 0.3, l * 0.5), 0.002, 0.0005, 3)
				b.stab("haar", p, p + Vector3(-x * l * 0.6, l * 0.6, -l * 0.5), 0.002, 0.0005, 3)
				alt = p))
	_beine_dran([-0.055, -0.02, 0.015], 0.09, -0.03, 0.006, -0.02)
	for x: float in [1.0, -1.0]:                      # Flügel mit Augenflecken
		_fluegel.append(_teil("fluegel" + ("r" if x > 0 else "l"), _koerper, Vector3(x * 0.035, 0.03, 0), func(b: Bau) -> void:
			b.kugel("panzer", Vector3(x * 0.125, 0, -0.01), Vector3(0.14, 0.004, 0.075), Vector3(0, x * 0.35, 0), 14)
			b.kugel("dunkel", Vector3(x * 0.1, -0.004, 0.095), Vector3(0.105, 0.004, 0.075), Vector3(0, -x * 0.4, 0), 14)
			b.kugel("dunkel", Vector3(x * 0.15, 0.002, -0.015), Vector3(0.036, 0.005, 0.034), Vector3.ZERO, 12)
			b.kugel("zeichen", Vector3(x * 0.15, 0.004, -0.015), Vector3(0.024, 0.005, 0.022), Vector3.ZERO, 10)
			b.kugel("dunkel", Vector3(x * 0.15, 0.007, -0.015), Vector3(0.01, 0.004, 0.012), Vector3.ZERO, 8)
			b.kugel("zeichen", Vector3(x * 0.11, 0.0, 0.11), Vector3(0.02, 0.004, 0.018), Vector3.ZERO, 8)
			for i in 9:
				var a := -0.5 + i * 0.22
				b.stab("haar", Vector3(x * (0.12 + 0.11 * cos(a)), 0, 0.03 + 0.12 * sin(a)), Vector3(x * (0.12 + 0.15 * cos(a)), 0, 0.03 + 0.16 * sin(a)), 0.004, 0.0, 3)))

## Schwarz glänzende Facettenaugen mit rotem Schimmer.
static func _augenstoff() -> StandardMaterial3D:
	var m := Bau.panzer(Color("3a0d0a"), 0.04, 0.3)
	m.normal_scale = 1.1
	m.uv1_scale = Vector3(5, 3, 1)
	m.emission_enabled = true
	m.emission = Color("7a0f08")
	m.emission_energy_multiplier = 0.35
	return m

static func _augen(b: Bau, p: Vector3, g: Vector3) -> void:
	for x: float in [1.0, -1.0]:
		b.kugel("auge", Vector3(p.x * x, p.y, p.z), g, Vector3.ZERO, 12)

func licht_an() -> void:
	var l := OmniLight3D.new()
	l.position = Vector3(0.15, 0.5, 0.35)
	l.light_color = Color(0.9, 1.0, 0.8)
	l.light_energy = 0.9
	l.omni_range = 2.2
	add_child(l)

func ton_an() -> void:
	_laut = AudioStreamPlayer3D.new()
	_laut.stream = Klang.toene["summen" if art in ["wespe", "motte"] else "krabbeln"]
	_laut.unit_size = 1.2
	_laut.volume_db = -6.0
	_laut.max_distance = 6.0
	_laut.pitch_scale = randf_range(0.85, 1.2)
	add_child(_laut)
	_ruf = AudioStreamPlayer3D.new()
	_ruf.stream = Klang.toene["laut_" + art]
	_ruf.unit_size = 2.0
	_ruf.max_distance = 9.0
	add_child(_ruf)

## Neue Lage von außen. Das Modell gleitet weich dorthin.
func setze(p: Vector3, yaw: float, pitch: float, sofort := false) -> void:
	_ziel_pos = p
	_ziel_dreh = ((Basis.IDENTITY if aufrecht else Bewegung.grund(art)) * Basis.from_euler(Vector3(pitch, yaw, 0))).get_rotation_quaternion()
	if sofort or _erste or position.distance_to(p) > 2.5:
		position = p
		quaternion = _ziel_dreh
		_letzte = p
		_erste = false

## Kommt aus seinem Nest gekrochen.
func schluepfen() -> void:
	_schlupf = 0.0

func _process(dt: float) -> void:
	_zeit += dt
	_schlupf = minf(1.0, _schlupf + dt / 0.9)
	_koerper.scale = Vector3.ONE * lerpf(0.15, 1.0, smoothstep(0.0, 1.0, _schlupf))
	var w := 1.0 - exp(-18.0 * dt)
	position = position.lerp(_ziel_pos, w)
	quaternion = quaternion.slerp(_ziel_dreh, w)
	var echt := position.distance_to(_letzte) / maxf(dt, 0.001)
	_letzte = position
	_v = lerpf(_v, gang if gang >= 0.0 else minf(echt, 4.0), 0.25)
	_uhr += dt * (2.0 + _v * 9.0)
	var stark := clampf(_v, 0.12, 1.0)
	for b: Array in _beine:
		var phase: float = _uhr + b[2]
		b[0].rotation = Vector3(0, sin(phase) * 0.32 * stark, maxf(0.0, cos(phase)) * 0.3 * stark * b[1])
	if _haut:
		_haut.set_shader_parameter("uhr", _uhr)
		_haut.set_shader_parameter("zeit", _zeit)
		_haut.set_shader_parameter("stark", stark)
		_haut.set_shader_parameter("maul", maul)
	for i in _fluegel.size():
		_fluegel[i].rotation.z = (0.15 + sin(_zeit * 24.0) * 0.8) * (1.0 if i == 0 else -1.0)
	var auf := maxf(maul, 0.25 + 0.25 * sin(_zeit * 7.0))
	for i in _kiefer.size():
		_kiefer[i].rotation.y = auf * 0.7 * (-1.0 if i == 0 else 1.0)
	for i in _fuehler.size():
		_fuehler[i].rotation = Vector3(sin(_zeit * 5.0 + i * 1.7) * 0.22, sin(_zeit * 3.3 + i * 2.2) * 0.25, 0)
	if _kopf:
		_kopf.rotation = Vector3(sin(_zeit * 2.1) * 0.08 + maul * 0.2, sin(_zeit * 1.4) * 0.16, 0)
	if _hinten:
		_hinten.scale = Vector3.ONE * (1.0 + sin(_zeit * 4.0) * 0.035)
	_koerper.position.y = absf(sin(_uhr)) * 0.008 * stark
	if _ruf:
		_ruf_uhr -= dt
		if _ruf_uhr <= 0.0:
			_ruf_uhr = randf_range(2.0, 6.0)
			_ruf.pitch_scale = randf_range(0.85, 1.2)
			if visible:
				_ruf.play()
	if _laut:
		var soll := visible and (art in ["wespe", "motte"] or _v > 0.3)
		if soll != _laut.playing:
			_laut.playing = soll
