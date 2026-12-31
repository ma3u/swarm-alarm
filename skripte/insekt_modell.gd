class_name InsektModell
extends Node3D
## Aussehen eines Insekts: ein echter Foto-Scan mit beweglichen Beinen, Fühlern und Flügeln (siehe TierScan).
## Die Farbe des Spielers steckt im Rand-Schimmer und im Namensschild.

const KOKON_GROSS := 0.5           # So klein ist ein eingewickeltes Insekt an der Drüse der Spinne
static var _lager := {}           # Fertige Modelle, damit neue Tiere sofort da sind

var art := ""
var farbe := Color.WHITE
var schild: Label3D
var gang := -1.0                  # >= 0: Beine laufen, auch wenn das Tier steht (Startseite)
var maul := 0.0                   # 0..1: Kiefer weit auf
var _koerper: Node3D
var _haut: ShaderMaterial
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
var _ruecken := -1.0
var _kokon: Kokon
var _starr := 0.0                 # > 0: betäubt oder verliebt
var _starr_wie := ""
var _liegt := randf() * TAU       # In diese Richtung liegt es, wenn es betäubt ist
var _zeichen: Zeichen             # Sterne oder Herzen über dem Kopf


func bauen(a: String, f: Color, titel: String, gross := 1.0) -> InsektModell:
	art = a
	farbe = f
	scale = Vector3.ONE * gross
	_stoffe = {"schleim": Bau.schleim()}
	_koerper = Node3D.new()
	add_child(_koerper)
	_scan()
	if titel != "":
		schild = Formen.schild(self, Sprache.figur(titel), Vector3(0, 0.36, 0), 0.07, farbe)
	return self

## Das echte Tier aus dem Foto-Scan, dazu Schleim am Maul.
func _scan() -> void:
	_haut = TierScan.stoff(art, farbe)
	Formen.teil(_koerper, load("res://modelle/tier_%s.res" % art), _haut)
	if not TierScan.MAUL.has(art):      # Das Nachtpfauenauge hat keinen Mund
		return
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

## So hoch ist der Rücken. Dort liegt der gestohlene Schatz.
func ruecken() -> float:
	if _ruecken < 0.0:
		_ruecken = minf((load("res://modelle/tier_%s.res" % art) as Mesh).get_aabb().end.y, 0.2)
	return _ruecken

## Auf der Startseite scheint die Sonne genau auf den Rücken. Weniger Licht zeigt die echten Farben.
func echte_farben() -> void:
	_haut.set_shader_parameter("hell", TierScan.HELL[art] * 0.9)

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

## Eingewickelt in Spinnenseide: Nur der Kopf schaut noch heraus.
func verpacken(an: bool) -> void:
	if an == (_kokon != null and _kokon.visible):
		return
	if an and _kokon == null:
		_kokon = Kokon.new().bauen(art)
		add_child(_kokon)
	_kokon.visible = an
	_koerper.visible = not an
	if an:
		_kokon.einwickeln()
		_starr = 0.0

## Betäubt: Es liegt auf dem Rücken und sieht Sterne. Verliebt: Es steht still, Herzen steigen auf.
func erstarren(dauer: float, wie: String) -> void:
	_starr = dauer
	_starr_wie = wie
	if _zeichen == null:
		_zeichen = Zeichen.new()
		add_child(_zeichen)
	_zeichen.zeigen(wie, dauer)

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
	if _starr > 0.0:
		_starr -= dt
		if _starr_wie == "betaeubt" and _starr > 0.35:      # Auf dem Rücken, die Beine nach oben
			_ziel_dreh = (Regeln.WALD * Basis.from_euler(Vector3(0, _liegt, PI))).get_rotation_quaternion()
		if _starr <= 0.0:
			_zeichen.visible = false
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
	_haut.set_shader_parameter("uhr", _uhr)
	_haut.set_shader_parameter("zeit", _zeit)
	_haut.set_shader_parameter("stark", stark)
	_haut.set_shader_parameter("maul", maul)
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
