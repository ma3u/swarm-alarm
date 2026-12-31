class_name Bremsen
extends Node
## Nur zum Messen auf der Quest (--auto --bremsen, oder --bremsen=kurz nur für die drei Blicke): Das Spiel steht still, die Kamera schaut immer gleich.
## Dann wird ein Teil nach dem anderen ausgeblendet. So sieht man, was die Grafikkarte am meisten bremst.
## Ausgewertet wird das von werkzeug/quest_bremsen.sh.

const DAUER := 3.4
const BLICKE := {"Netz": 0.0, "Boden": -0.55, "Himmel": 0.45}

var feld: Spielfeld
var spieler: Verteidiger
var _teile := {}
var _blick := 0.0
var _haelt := false

func _ready() -> void:
	process_priority = 100
	while spieler.phase != Verteidiger.SPIEL or spieler._vorsprung():
		await get_tree().process_frame
	await get_tree().create_timer(1.5).timeout
	spieler.process_mode = Node.PROCESS_MODE_DISABLED
	_haelt = true
	_suchen(get_tree().root)
	for b: String in BLICKE:
		_blick = BLICKE[b]
		for t: String in [""] + _teile.keys() + ["Nebel", "Kanten", "Himmelsbild", "alles", ""]:
			if spieler.optionen["bremsen"] == "kurz" and t != "":
				continue
			if b != "Netz" and not t in ["", "Netz", "Pflanzen", "Laubdach", "Strahler", "Rinde", "Spinne", "Boden"]:
				continue
			_schalten(t, false)
			print("TEIL %s|ohne %s" % [b, t])
			await get_tree().create_timer(DAUER).timeout
			print("MENGE %d Aufrufe, %d Dreiecke, %s" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), get_viewport().get_visible_rect().size])
			_schalten(t, true)
	print("TEIL fertig")

func _dazu(name_: String, n: Node3D) -> void:
	if n.visible:
		_teile.get_or_add(name_, []).append(n)

func _suchen(n: Node) -> void:
	if n is Sonne: _dazu("Linsenlicht", n); return
	if n is Kokon: _dazu("Kokons", n); return
	if n is Riesenspinne: _dazu("Spinne", n); return
	if n is InsektModell: _dazu("Insekten", n); return
	if n is SpotLight3D: _dazu("Strahler", n)
	elif n is DirectionalLight3D: _dazu("Gegenlicht" if n.light_energy < 1.0 else "Sonnenlicht", n)
	elif n is MultiMeshInstance3D:
		_dazu("Laubdach" if n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON else "Pflanzen", n)
	elif n is MeshInstance3D:
		var m: Material = n.material_override
		var c: String = m.shader.code if m is ShaderMaterial else ""
		if "beleuchtet" in c:
			c = Wald.RINDE_SHADER if "rinde" in c else (Wald.BODEN_SHADER if "erde" in c else "")
		_dazu({Wald.RINDE_SHADER: "Rinde", Wald.BODEN_SHADER: "Boden", Spielfeld.NETZ_SHADER: "Netz", Spielfeld.LICHT_SHADER: "Lichtkegel"}.get(c, "Rest"), n)
	for k in n.get_children():
		_suchen(k)

func _schalten(t: String, an: bool) -> void:
	var u: Environment = feld.get_children().filter(func(n: Node) -> bool: return n is WorldEnvironment)[0].environment
	match t:
		"Nebel": u.fog_enabled = an
		"Kanten": get_viewport().msaa_3d = Viewport.MSAA_2X if an else Viewport.MSAA_DISABLED
		"Himmelsbild": u.background_mode = Environment.BG_SKY if an else Environment.BG_COLOR
		"alles": feld.visible = an; spieler.spinne.visible = an
	for n: Node3D in _teile.get(t, []):
		n.visible = an

func _process(_dt: float) -> void:
	if not _haelt:
		return
	var ziel := Transform3D(Regeln.WALD * Basis(Vector3.RIGHT, _blick), Vector3(0, Regeln.BODEN + Regeln.SPINNE_ABSTAND, 0))
	spieler._rig.global_transform = ziel * spieler._kopf.transform.affine_inverse()
	var hand := func(x: float) -> Transform3D: return ziel * Transform3D(Basis(Vector3.RIGHT, 0.3), Vector3(x, -0.28, -0.45))
	spieler.spinne.setze(ziel, hand.call(0.3), hand.call(-0.3))
