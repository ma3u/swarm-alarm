class_name Vorwaermer
extends Node3D
## Zeigt alle Tiere und Effekte einmal winzig klein hinter einer grünen Fläche.
## So lädt die Brille sie vor dem Spiel und das Bild bleibt später nicht stehen.

const NAH := -3.0                 # Hier trifft sie der Sonnenstrahl auf dem Netz ...
const FERN := -16.0               # ... und hier nicht. Dafür braucht die Grafikkarte zwei Programme.
const WARTEN_HOECHSTENS := 5.0    # Meldet sich die Brille nicht, geht es trotzdem los

signal fertig

var _schritte: Array[Callable] = []
var _teile: Array[Node3D] = []
var _deckel: MeshInstance3D
var _bereit := false
var _uhr := 0.0
var _bild := 0

func beginnen(kopf: Node3D, feld: Spielfeld, xr: XRInterface) -> void:
	kopf.add_child(self)
	position.z = NAH
	_deckel_bauen(kopf)
	_bereit = xr == null
	if xr:                         # Vorher zeichnet die Brille nichts, dann hilft das Vorwärmen nicht
		xr.connect("session_visible", func() -> void: _bereit = true)
		xr.connect("session_focussed", func() -> void: _bereit = true)
	for art: String in Regeln.ARTEN:
		_schritte.append(func() -> void: _tier(art))
	_schritte.append(func() -> void: _effekte(feld))
	_schritte.append(func() -> void: position.z = FERN)

func _process(dt: float) -> void:
	_uhr += dt
	if not _bereit and _uhr < WARTEN_HOECHSTENS:
		return
	_bild += 1
	if _bild % 3 != 0:             # Jeder Schritt braucht ein paar Bilder
		return
	if not _schritte.is_empty():
		_schritte.pop_front().call()
		return
	# Die Tiere bleiben unsichtbar da, damit ihre Bilder im Speicher bleiben
	for t in _teile:
		t.visible = false
		t.process_mode = Node.PROCESS_MODE_DISABLED
	_deckel.queue_free()
	set_process(false)
	fertig.emit()

func _dazu(t: Node3D, i: int) -> void:
	t.scale = Vector3.ONE * 0.02
	t.position = Vector3(-0.3 + i * 0.05, 0, 0)
	_teile.append(t)

func _tier(art: String) -> void:
	var m := InsektModell.new().bauen(art, Color.WHITE, "ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜabcdefghijklmnopqrstuvwxyzäöüß0123456789.,:!?-")
	m.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(m)
	_dazu(m, _teile.size())
	var k := Kokon.new().bauen(art)
	k.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(k)
	_dazu(k, _teile.size())

func _effekte(feld: Spielfeld) -> void:
	var hell := Formen.stoff(Color.WHITE, 1.5)
	var klar := Formen.stoff(Color(1, 1, 1, 0.5), 0.0, true)
	var p := feld.funken_bauen(hell, 4)
	p.one_shot = false
	add_child(p)
	_dazu(p, _teile.size())
	for a: Array in [[Formen.ring(0.9, 1.0), klar], [feld.klebnetz_mesh(), klar], [Formen.rohr(1, 1, 1, 5), hell], [Formen.kugel(0.4, 20), Spielfeld.dunst(0.4)], [QuadMesh.new(), Zeichen.stoff("verliebt")], [QuadMesh.new(), Zeichen.stoff("betaeubt")]]:
		_dazu(Formen.teil(self, a[0], a[1]), _teile.size())

func _deckel_bauen(kopf: Node3D) -> void:
	var m := Formen.stoff(Color(0.3, 0.5, 0.2), 0.0, true)
	m.no_depth_test = true
	m.disable_fog = true
	m.render_priority = 110
	var q := QuadMesh.new()
	q.size = Vector2(12, 12)
	_deckel = Formen.teil(kopf, q, m, Vector3(0, 0, -1))
	var s := Formen.schild(_deckel, Sprache.t("Der Wald wacht auf …", "The forest is waking up …"), Vector3(0, 0, -0.4), 0.07, Color.WHITE, false)
	s.no_depth_test = true
	s.render_priority = 112
	s.outline_render_priority = 111
