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
var heim := Vector3.INF             # Mit Beute: Dort ist der Bau. Die Kamera schaut dann dorthin
var haelt := false                # Flieger krallen sich beim Knabbern am Schatz fest

func fliegt() -> bool:
	return Regeln.ARTEN[art]["fliegt"]

## Krabbler laufen auf dem Netz. Flieger fliegen aufrecht durch den Wald auf das Netz zu.
static func grund(a: String) -> Basis:
	return Regeln.FLUG if Regeln.ARTEN[a]["fliegt"] else Basis.IDENTITY

func vorne() -> Vector3:
	return grund(art) * Basis.from_euler(Vector3(pitch, yaw, 0)) * Vector3.FORWARD

func schau(richtung: Vector3) -> void:
	var l := grund(art).inverse() * richtung
	yaw = atan2(-l.x, -l.z)

func winkel_zu(ziel: Vector3) -> float:
	var l := grund(art).inverse() * (ziel - pos)
	return wrapf(atan2(-l.x, -l.z) - yaw, -PI, PI)

## So muss man den Stick halten, um ans Ziel zu kommen.
func lenk_zu(ziel: Vector3) -> Vector2:
	var l := grund(art).inverse() * (ziel - pos)
	if fliegt():
		return Vector2(clampf(-winkel_zu(ziel) * 1.6, -1, 1), clampf(atan2(l.y, Vector2(l.x, l.z).length()) * 1.4, -1, 1))
	return Vector2(l.x, -l.z).normalized()

func springen() -> void:
	var v := Vector3(-sin(yaw), 0, -cos(yaw))
	impuls += v * Regeln.SPRUNG_WEITE
	steigen = Regeln.SPRUNG_HOEHE
	am_boden = false

## Hornstoß: mit Schwung geradeaus.
func rammen() -> void:
	impuls += Vector3(-sin(yaw), 0, -cos(yaw)) * Regeln.HORN_SCHUB

func stossen(v: Vector3) -> void:
	impuls += Vector3(v.x, v.y if fliegt() else 0.0, v.z)
	if not fliegt() and v.y > 0.0:
		steigen = maxf(steigen, v.y)
		am_boden = false

## Krabbler laufen dorthin, wohin der Stick zeigt. Flieger lenken mit x zur Seite und mit y hoch und runter.
## faktor: Zeitlupe durch das Klebnetz. schub: Sturzflug.
func schritt(dt: float, lenk: Vector2, faktor := 1.0, schub := 1.0) -> void:
	dt *= faktor
	var max_tempo: float = Regeln.ARTEN[art]["tempo"]
	if fliegt():
		yaw = wrapf(yaw - lenk.x * Regeln.LENKEN * dt, -PI, PI)
		pitch = lerpf(pitch, lenk.y * 0.95, 1.0 - exp(-6.0 * dt))
		tempo = 0.0 if haelt else max_tempo
		pos += (vorne() * tempo * schub + impuls) * dt
	else:
		if lenk.length() > 0.1:
			yaw = rotate_toward(yaw, yaw + wrapf(atan2(-lenk.x, lenk.y) - yaw, -PI, PI), 8.0 * dt)
		pitch = clampf(steigen * 0.12, -0.6, 0.6) if not am_boden else 0.0
		tempo = lerpf(tempo, max_tempo * minf(lenk.length(), 1.0), 1.0 - exp(-10.0 * dt))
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
	if fliegt():                      # Das Netz hält Flieger auf der Waldseite
		pos = Vector3(flach.x, clampf(pos.y, Regeln.BODEN - Regeln.FELD_TIEFE, Regeln.BODEN - 0.08), flach.y)
		return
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
