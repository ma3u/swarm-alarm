class_name Klang
extends Node
## Geräusche und Musik. Liegt in toene/ eine passende Datei, wird sie benutzt.
## Sonst berechnet das Spiel den Ton beim Start selbst.

const RATE := 22050
const MUSIK_LAUT := -14.0
static var toene := {}
var _musik: AudioStreamPlayer
var _musik_name := ""
var _erzaehler: AudioStreamPlayer

## Lustige Sprüche: Wer Erfolg hat, gibt an. Der andere antwortet.
## "i" = das Insekt spricht, "s" = die Spinne spricht. Die Dateien heißen sprueche/de_wespe_klau1.mp3
const DIALOGE := {
	"start": [["s", "start"], ["i", "start"]],
	"klau": [["i", "klau"], ["s", "beklaut"]],
	"fang": [["s", "fang"], ["i", "erwischt"]],
	"frei": [["i", "frei"], ["s", "entwischt"]],
	"tanz": [["s", "tanz"]],
	"insekten_sieg": [["i", "sieg"], ["s", "niederlage"]],
	"spinnen_sieg": [["s", "sieg"], ["i", "niederlage"]],
}
const SPRUCH_LUFT := 0.12         # So viel Pause ist zwischen Spruch und Antwort.
const SPRUCH_LEISER := 7.0        # So viel leiser wird die Musik, während jemand spricht.
## So viele Millisekunden vergehen mindestens, bis derselbe Ton noch einmal kommt.
const PAUSEN := {"alarm": 5000, "biss": 450, "zack": 350, "gefangen": 350, "gift": 450, "horn": 500, "schuss": 250}
var _wieder := {}
var _sprecher: Node
var _reihe := []                  # Was noch gesagt wird: [Aufnahme, Ort oder null]
var _reihe_uhr := 0.0
static var _aufnahmen := {}
static var _bestellt := {}         # Sprachen, die schon geladen werden

func _ready() -> void:
	vorladen()
	if not toene.is_empty():
		return
	toene["zack"] = _ton(0.22, func(t: float) -> float: return (randf_range(-1, 1) * 0.6 + signf(sin(t * TAU * 95.0)) * 0.5) * exp(-t * 14.0))
	toene["biss"] = _ton(0.3, func(t: float) -> float: return sin(TAU * (900.0 * t - 1100.0 * t * t)) * exp(-t * 9.0))
	toene["beben"] = _ton(0.8, func(t: float) -> float: return (sin(TAU * (120.0 * t - 60.0 * t * t)) + randf_range(-0.3, 0.3)) * exp(-t * 4.0))
	toene["klebnetz"] = _ton(0.9, func(t: float) -> float: return (sin(TAU * 1760.0 * t) + sin(TAU * 2217.0 * t) + sin(TAU * 2637.0 * t)) * 0.3 * exp(-t * 4.0))
	toene["gefangen"] = _mischen([_ton(0.4, func(t: float) -> float: return sin(TAU * (190.0 * t - 130.0 * t * t)) * 0.7 * exp(-t * 7.0) * minf(1.0, t * 200.0)), _schmatzen(0.45, 16, 110.0, 380.0, 0.3)])
	toene["frei"] = _ton(0.25, func(t: float) -> float: return sin(TAU * (400.0 * t + 1600.0 * t * t)) * exp(-t * 6.0))
	toene["gift"] = _schmatzen(0.35, 14, 120.0, 420.0, 0.5)
	toene["wolke"] = _ton(0.7, func(t: float) -> float: return (randf_range(-0.5, 0.5) + sin(TAU * 70.0 * t + sin(t * 60.0) * 3.0) * 0.6) * exp(-t * 3.5))
	toene["sprung"] = _ton(0.25, func(t: float) -> float: return sin(TAU * (180.0 * t + 900.0 * t * t)) * exp(-t * 8.0))
	toene["ruf"] = _holz([165.0, 196.0, 165.0], 0.12)
	toene["schuppen"] = _ton(0.6, func(t: float) -> float: return randf_range(-1, 1) * 0.35 * sin(PI * t / 0.6) * (0.6 + 0.4 * sin(t * 150.0)))
	# Laute der Tiere (nur Ersatz, falls eine Datei in toene/ fehlt)
	toene["laut_ameise"] = _klackern(0.55, 55.0, 3300.0, 0.05)
	toene["laut_hundertfuesser"] = _klackern(0.9, 130.0, 1900.0, 0.22)
	toene["laut_wanze"] = _schmatzen(0.8, 22, 90.0, 420.0, 0.35)
	toene["laut_heuschrecke"] = _ton(0.7, func(t: float) -> float: return sin(TAU * 560.0 * t) * 0.35 * pow(absf(sin(TAU * 8.0 * t)), 2.0) * sin(PI * t / 0.7))
	toene["laut_wespe"] = _ton(0.6, func(t: float) -> float: return (fmod(t * (210.0 + 90.0 * sin(t * 14.0)), 1.0) - 0.5) * (0.7 + 0.3 * randf()) * sin(PI * t / 0.6))
	toene["laut_motte"] = _ton(0.9, func(t: float) -> float: return randf_range(-1, 1) * pow(absf(sin(TAU * 11.0 * t)), 6.0) * 0.5 * exp(-t) + sin(TAU * (2600.0 + 500.0 * sin(t * 60.0)) * t) * 0.12 * sin(PI * t / 0.9))
	toene["laut_sandlaeufer"] = _klackern(0.5, 90.0, 2600.0, 0.05)
	toene["laut_walker"] = _ton(0.8, func(t: float) -> float: return randf_range(-1, 1) * sin(TAU * 2500.0 * t) * pow(absf(sin(TAU * 7.0 * t)), 2.0) * sin(PI * t / 0.8))
	toene["laut_minotaurus"] = _klackern(0.7, 30.0, 800.0, 0.1)
	toene["laut_eichelbohrer"] = _klackern(0.6, 60.0, 1500.0, 0.05)
	toene["zirpen"] = _ton(0.8, func(t: float) -> float: return sin(TAU * 640.0 * t) * 0.35 * pow(absf(sin(TAU * 7.0 * t)), 2.0) * sin(PI * t / 0.8))
	toene["bohren"] = _ton(0.8, func(t: float) -> float: return (fmod(t * (90.0 + 60.0 * t), 1.0) - 0.5) * sin(PI * t / 0.8))
	toene["blitz"] = _ton(0.5, func(t: float) -> float: return sin(TAU * (500.0 + 1500.0 * t) * t) * exp(-t * 5.0))
	toene["horn"] = _ton(0.6, func(t: float) -> float: return sin(TAU * 220.0 * t + sin(TAU * 220.0 * t)) * exp(-t * 3.0))
	toene["tanz"] = _melodie([523.0, 659.0, 587.0, 784.0], 0.16)
	toene["laut_spinne"] = _mischen([_klackern(1.4, 24.0, 900.0, 0.5), _schmatzen(1.4, 14, 60.0, 200.0, 0.25)])
	toene["biss"] = _mischen([_klackern(0.4, 90.0, 1300.0, 0.3), _schmatzen(0.45, 16, 180.0, 800.0, 0.5)])
	toene["zack"] = _mischen([toene["zack"], _klackern(0.4, 160.0, 1100.0, 0.5), _schmatzen(0.6, 22, 120.0, 600.0, 0.6)])
	toene["wolke"] = _mischen([toene["wolke"], _schmatzen(0.9, 20, 55.0, 160.0, 0.4)])
	toene["fressen"] = _mischen([_klackern(1.3, 26.0, 620.0, 0.4), _schmatzen(1.4, 46, 90.0, 700.0, 0.8)])
	toene["schuss"] = _ton(0.35, func(t: float) -> float: return randf_range(-1, 1) * exp(-t * 16.0) + sin(TAU * (900.0 - 1500.0 * t) * t) * 0.4 * exp(-t * 9.0))
	toene["absprung"] = _ton(0.6, func(t: float) -> float: return randf_range(-1, 1) * 0.5 * sin(PI * t / 0.6) * (0.3 + t) + sin(TAU * (90.0 + 260.0 * t) * t) * exp(-t * 6.0))
	toene["rueckzug"] = _ton(0.45, func(t: float) -> float: return sin(TAU * (260.0 + 1900.0 * t) * t) * 0.5 * exp(-t * 3.0) + randf_range(-1, 1) * 0.4 * t * 2.0 * exp(-t * 2.0))
	toene["landung"] = _mischen([_ton(0.5, func(t: float) -> float: return sin(TAU * (75.0 - 50.0 * t) * t) * exp(-t * 9.0)), _klackern(0.35, 120.0, 700.0, 0.2)])
	toene["alarm"] = _holz([196.0, 165.0], 0.14)      # Jemand geht an den Schatz
	toene["gepackt"] = _holz([196.0, 262.0], 0.1)
	toene["gestohlen"] = _holz([196.0, 247.0, 294.0], 0.11)
	toene["zurueck"] = _holz([247.0, 196.0], 0.12)
	toene["start"] = _melodie([392.0, 523.0, 659.0, 784.0], 0.12)
	toene["gerettet"] = _melodie([523.0, 659.0, 784.0, 1047.0, 784.0, 1047.0], 0.14)
	toene["schwarm"] = _melodie([392.0, 370.0, 349.0, 262.0], 0.2)
	toene["summen"] = _schleife(0.2, func(t: float) -> float: return (fmod(t * 180.0, 1.0) - 0.5) * 0.7 + sin(TAU * 365.0 * t) * 0.15)
	toene["krabbeln"] = _schleife(0.24, func(t: float) -> float: return randf_range(-1, 1) * exp(-fmod(t, 0.06) * 160.0) * 0.6)
	toene["faden"] = _schleife(0.5, func(t: float) -> float: return randf_range(-0.35, 0.35) + sin(TAU * 220.0 * t) * 0.18)

	for name_: String in toene.keys() + ["musik_menue", "musik_spiel"]:
		var pfad := "res://toene/%s.mp3" % name_
		if ResourceLoader.exists(pfad):
			var s: AudioStreamMP3 = load(pfad)
			s.loop = name_ in ["summen", "krabbeln", "faden"] or name_.begins_with("musik")
			toene[name_] = s

## Sucht die Aufnahme. Von manchen Sprüchen gibt es zwei, von manchen nur einen, von manchen keinen.
static func aufnahme(art: String, was: String, n: int) -> AudioStream:
	for endung: String in [str(n), str(3 - n), ""]:
		var pfad := "res://sprueche/%s_%s_%s%s.mp3" % [Sprache.jetzt(), art, was, endung]
		if not _aufnahmen.has(pfad):
			if ResourceLoader.load_threaded_get_status(pfad) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				_aufnahmen[pfad] = ResourceLoader.load_threaded_get(pfad)
			else:
				_aufnahmen[pfad] = load(pfad) if ResourceLoader.exists(pfad) else null
		if _aufnahmen[pfad] != null:
			return _aufnahmen[pfad]
	return null

## Lädt alle Sprüche der Sprache nebenbei, gleich beim Öffnen der App. So ruckelt im Spiel nichts.
static func vorladen() -> void:
	if _bestellt.has(Sprache.jetzt()):
		return
	_bestellt[Sprache.jetzt()] = true
	for datei in ResourceLoader.list_directory("res://sprueche"):
		if datei.begins_with(Sprache.jetzt() + "_") and datei.ends_with(".mp3"):
			ResourceLoader.load_threaded_request("res://sprueche/" + datei)

## Spielt Spruch und Antwort. Die eigene Figur hört man nah am Ohr, den Gegner von dort, wo er gerade ist.
## vorrang: Unterbricht, was gerade gesagt wird. Sonst fällt der neue Spruch aus, wenn schon jemand spricht.
func dialog(was: String, insekt: String, spinne: String, n: int, ich: String, gegner_ort: Vector3, vorrang := false, warten := 0.35) -> bool:
	if spricht() and not vorrang:
		return false
	sprueche_aus()
	for z: Array in DIALOGE[was]:
		var a := aufnahme(insekt if z[0] == "i" else spinne, z[1], clampi(n, 1, 2))
		if a:
			_reihe.append([a, null if z[0] == ich else gegner_ort])
	_reihe_uhr = warten
	return not _reihe.is_empty()

func spricht() -> bool:
	return _sprecher != null or not _reihe.is_empty()

func sprueche_aus() -> void:
	_reihe.clear()
	if _sprecher:
		_sprecher.queue_free()
		_sprecher = null
	_musik_laut()

func _musik_laut() -> void:
	if _musik:
		_musik.volume_db = MUSIK_LAUT - (12.0 if erzaehlt() else SPRUCH_LEISER if _sprecher else 0.0)

func _process(dt: float) -> void:
	if _sprecher or _reihe.is_empty():
		return
	_reihe_uhr -= dt
	if _reihe_uhr > 0.0:
		return
	var z: Array = _reihe.pop_front()
	if z[1] == null:
		var p2 := AudioStreamPlayer.new()
		p2.stream = z[0]
		add_child(p2)
		p2.finished.connect(_ausgeredet.bind(p2))
		p2.play()
		_sprecher = p2
	else:
		var p3 := AudioStreamPlayer3D.new()
		p3.stream = z[0]
		p3.unit_size = 9.0
		add_child(p3)
		p3.global_position = z[1]
		p3.finished.connect(_ausgeredet.bind(p3))
		p3.play()
		_sprecher = p3
	_musik_laut()

func _ausgeredet(wer: Node) -> void:
	if wer != _sprecher:             # Er wurde schon unterbrochen
		return
	_sprecher.queue_free()
	_sprecher = null
	_reihe_uhr = SPRUCH_LUFT
	_musik_laut()

## Ein Kind erzählt die Geschichte des Tieres. Noch einmal gedrückt: Es hört auf.
func erzaehlen(art: String) -> void:
	if erzaehlt():
		schweig()
		return
	var pfad := "res://geschichten/%s_%s.mp3" % [Sprache.jetzt(), art]
	if not ResourceLoader.exists(pfad):
		return
	if _erzaehler == null:
		_erzaehler = AudioStreamPlayer.new()
		_erzaehler.finished.connect(schweig)
		add_child(_erzaehler)
	sprueche_aus()
	_erzaehler.stream = load(pfad)
	_erzaehler.play()
	if _musik:
		_musik.volume_db = MUSIK_LAUT - 12.0

func erzaehlt() -> bool:
	return _erzaehler != null and _erzaehler.playing

func schweig() -> void:
	if _erzaehler:
		_erzaehler.stop()
	_musik_laut()

## Wechselt die Hintergrundmusik. Gibt es keine Datei, bleibt es still.
func musik(was: String) -> void:
	if was == _musik_name:
		return
	_musik_name = was
	if _musik == null:
		_musik = AudioStreamPlayer.new()
		_musik.volume_db = MUSIK_LAUT
		add_child(_musik)
	_musik.stop()
	if toene.has(was):
		_musik.stream = toene[was]
		_musik.play()

func spiele(was: String, ort: Variant = null, laut := 0.0) -> void:
	if not toene.has(was) or Time.get_ticks_msec() < _wieder.get(was, 0):
		return
	_wieder[was] = Time.get_ticks_msec() + PAUSEN.get(was, 120)
	var p: Node
	if ort is Vector3:
		var p3 := AudioStreamPlayer3D.new()
		p3.stream = toene[was]
		p3.volume_db = laut
		p3.unit_size = 4.0
		add_child(p3)
		p3.global_position = ort
		p3.finished.connect(p3.queue_free)
		p3.play()
	else:
		var p2 := AudioStreamPlayer.new()
		p2.stream = toene[was]
		p2.volume_db = laut - 6.0
		add_child(p2)
		p2.finished.connect(p2.queue_free)
		p2.play()

static func _ton(dauer: float, f: Callable) -> AudioStreamWAV:
	var n := int(dauer * RATE)
	var d := PackedByteArray()
	d.resize(n * 2)
	for i in n:
		d.encode_s16(i * 2, int(clampf(f.call(float(i) / RATE), -1, 1) * 26000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = d
	return w

static func _schleife(dauer: float, f: Callable) -> AudioStreamWAV:
	var w := _ton(dauer, f)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = int(dauer * RATE)
	return w

## Trockenes Klackern: viele kurze, harte Schläge auf einen hohlen Panzer.
static func _klackern(dauer: float, dichte: float, ton: float, zischen: float) -> AudioStreamWAV:
	var n := int(dauer * RATE)
	var b := PackedFloat32Array()
	b.resize(n)
	var t := 0.0
	while t < dauer * 0.92:
		var f := ton * randf_range(0.7, 1.35)
		var l := randf_range(0.4, 1.0) * sin(PI * clampf(t / dauer, 0.05, 1.0))
		var s := int(t * RATE)
		for i in mini(260, n - s):
			var x := float(i) / RATE
			b[s + i] += l * exp(-x * 520.0) * (sin(TAU * f * x) + 0.6 * sin(TAU * f * 1.73 * x))
		t += randf_range(0.4, 1.7) / dichte
	var alt := 0.0
	for i in n:
		var roh := randf_range(-1, 1)
		b[i] += (roh - alt) * 0.5 * zischen * sin(PI * float(i) / n)
		alt = roh
	return _aus_puffer(b)

## Nasses Schmatzen: platzende Blasen und schleimiges Rauschen.
static func _schmatzen(dauer: float, blasen: int, tief: float, hoch: float, rauschen: float) -> AudioStreamWAV:
	var n := int(dauer * RATE)
	var b := PackedFloat32Array()
	b.resize(n)
	for k in blasen:
		var s := int(randf() * dauer * 0.85 * RATE)
		var f := lerpf(tief, hoch, pow(randf(), 2.0))
		var lang := randf_range(0.02, 0.09)
		var l := randf_range(0.3, 1.0)
		for i in mini(int(lang * RATE), n - s):
			var x := float(i) / RATE
			b[s + i] += l * sin(TAU * (f * x + f * 9.0 * x * x)) * sin(PI * x / lang)
	var tp := 0.0
	for i in n:
		var t := float(i) / RATE
		var offen := 0.05 + 0.3 * pow(absf(sin(t * 17.0 + sin(t * 41.0) * 2.0)), 3.0)
		tp += (randf_range(-1, 1) - tp) * offen
		b[i] += tp * rauschen * 2.2 * sin(PI * t / dauer)
	return _aus_puffer(b)

static func _mischen(teile: Array) -> AudioStreamWAV:
	var n := 0
	for w: AudioStreamWAV in teile:
		n = maxi(n, w.data.size() / 2)
	var b := PackedFloat32Array()
	b.resize(n)
	for w: AudioStreamWAV in teile:
		for i in w.data.size() / 2:
			b[i] += w.data.decode_s16(i * 2) / 32768.0
	return _aus_puffer(b)

static func _aus_puffer(b: PackedFloat32Array) -> AudioStreamWAV:
	var laut := 0.001
	for x in b:
		laut = maxf(laut, absf(x))
	var d := PackedByteArray()
	d.resize(b.size() * 2)
	for i in b.size():
		d.encode_s16(i * 2, int(b[i] / laut * 26000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = d
	return w

## Weiches, tiefes Klopfen auf Holz. Helle Glöckchen nerven, wenn sie oft kommen.
static func _holz(noten: Array, laenge: float) -> AudioStreamWAV:
	return _ton(noten.size() * laenge + 0.25, func(t: float) -> float:
		var i := mini(int(t / laenge), noten.size() - 1)
		var lokal := t - i * laenge
		return (sin(TAU * noten[i] * t) * exp(-lokal * 13.0) + sin(TAU * noten[i] * 2.9 * t) * 0.12 * exp(-lokal * 40.0)) * 0.6 * minf(1.0, lokal * 250.0))

static func _melodie(noten: Array, laenge: float) -> AudioStreamWAV:
	return _ton(noten.size() * laenge + 0.3, func(t: float) -> float:
		var i := mini(int(t / laenge), noten.size() - 1)
		var lokal := t - i * laenge
		return (sin(TAU * noten[i] * t) + signf(sin(TAU * noten[i] * t)) * 0.25) * 0.6 * exp(-lokal * 5.0))
