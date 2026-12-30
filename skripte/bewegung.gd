class_name Bewegung
extends RefCounted
## So bewegen sich alle Tiere. iPhone und Computer-Insekten benutzen dieselben Regeln.

var art := "ameise"
var pos := Vector3(0, Regeln.BODEN, -4)
var yaw := 0.0
var pitch := 0.0
var tempo := 0.0
var steigen := 0.0
var impuls := Vector3.ZERO
var am_boden := true

func fliegt() -> bool:
	return Regeln.ARTEN[art]["fliegt"]

func vorne() -> Vector3:
	return Basis.from_euler(Vector3(pitch, yaw, 0)) * Vector3.FORWARD

func springen() -> void:
	var v := Vector3(-sin(yaw), 0, -cos(yaw))
	impuls += v * Regeln.SPRUNG_WEITE
	steigen = Regeln.SPRUNG_HOEHE
	am_boden = false

func stossen(v: Vector3) -> void:
	impuls += Vector3(v.x, v.y if fliegt() else 0.0, v.z)
	if not fliegt() and v.y > 0.0:
		steigen = maxf(steigen, v.y)
		am_boden = false

## lenk.x: rechts/links, lenk.y: vorwärts bzw. hoch. faktor: Zeitlupe durch das Klebnetz. schub: Sturzflug.
func schritt(dt: float, lenk: Vector2, faktor := 1.0, schub := 1.0) -> void:
	dt *= faktor
	var max_tempo: float = Regeln.ARTEN[art]["tempo"]
	yaw = wrapf(yaw - lenk.x * Regeln.LENKEN * dt, -PI, PI)
	if fliegt():
		pitch = lerpf(pitch, lenk.y * 0.95, 1.0 - exp(-6.0 * dt))
		tempo = max_tempo
		pos += (vorne() * tempo * schub + impuls) * dt
		pos.y = clampf(pos.y, Regeln.BODEN + 0.12, Regeln.FELD_HOEHE)
	else:
		pitch = clampf(steigen * 0.12, -0.6, 0.6) if not am_boden else 0.0
		tempo = lerpf(tempo, max_tempo * clampf(lenk.y, -0.5, 1.0), 1.0 - exp(-10.0 * dt))
		pos += (Vector3(-sin(yaw), 0, -cos(yaw)) * tempo * schub + impuls) * dt
		steigen -= 9.8 * dt
		pos.y += steigen * dt
		if pos.y <= Regeln.BODEN + 0.07:
			pos.y = Regeln.BODEN + 0.07
			steigen = 0.0
			am_boden = true
	# In der Luft bremst ein Sprung kaum, am Boden schnell.
	impuls *= exp(-(0.4 if not fliegt() and not am_boden else 4.0) * dt)
	_grenzen()

func _grenzen() -> void:
	var flach := Vector2(pos.x, pos.z)
	if flach.length() > Regeln.FELD_RADIUS:
		flach = flach.normalized() * Regeln.FELD_RADIUS
	if pos.y < Regeln.BODEN + 0.45:
		for s: Vector3 in Regeln.STEINE:
			flach = _raus(flach, Vector2(s.x, s.y), s.z + 0.1)
	if pos.y < Regeln.BODEN + 0.35:
		for i in Regeln.FUTTER.size():
			var f := Regeln.futter_ort(i)
			flach = _raus(flach, Vector2(f.x, f.z), Regeln.FUTTER_RADIUS)
	pos.x = flach.x
	pos.z = flach.y

static func _raus(p: Vector2, mitte: Vector2, r: float) -> Vector2:
	var d := p - mitte
	if d.length() >= r:
		return p
	return mitte + (d.normalized() if d.length() > 0.001 else Vector2(0, 1)) * r
