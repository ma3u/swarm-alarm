class_name Zeichen
extends Node3D
## Sterne oder Herzen über einem Insekt, das betäubt oder verliebt ist.

const ANZAHL := 5
static var _stoffe := {}
static var _flaeche: QuadMesh

var _uhr := 0.0
var _wie := ""

## Malt einmal ein Herz und einen Stern. Alle Insekten teilen sich die Bilder.
static func stoff(wie: String) -> StandardMaterial3D:
	if not _stoffe.has(wie):
		var bild := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var p := Vector2(x - 31.5, 31.5 - y) / 27.0
				var rand: float                  # < 0: innen
				if wie == "verliebt":
					var q := Vector2(absf(p.x) * 1.12, p.y * 1.08 + 0.12)
					var h := q.x * q.x + q.y * q.y - 0.62
					rand = h * h * h - q.x * q.x * q.y * q.y * q.y
					rand = signf(rand) * pow(absf(rand), 0.33) * 0.6
				else:
					var w := fposmod(atan2(p.x, p.y), TAU / 5.0) / (TAU / 5.0)
					rand = p.length() - lerpf(0.42, 1.0, pow(absf(w - 0.5) * 2.0, 1.5))
				var innen := Color("ff3b7a") if wie == "verliebt" else Color("ffd83a")
				var f := innen.lerp(Color.WHITE, clampf(rand * 6.0 + 1.0, 0.0, 1.0) * 0.75)
				f.a = clampf(-rand * 14.0 + 0.5, 0.0, 1.0)
				bild.set_pixel(x, y, f)
		bild.generate_mipmaps()
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(bild)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.disable_fog = true
		_stoffe[wie] = m
	return _stoffe[wie]

func _init() -> void:
	top_level = true                    # Dreht sich nicht mit, wenn das Insekt auf dem Rücken liegt
	if _flaeche == null:
		_flaeche = QuadMesh.new()
		_flaeche.size = Vector2.ONE * 0.13
	for i in ANZAHL:
		Formen.teil(self, _flaeche, stoff("verliebt"))

func zeigen(wie: String, _dauer: float) -> void:
	_wie = wie
	_uhr = 0.0
	visible = true
	for k: MeshInstance3D in get_children():
		k.material_override = stoff(wie)
	_process(0.0)

func _process(dt: float) -> void:
	if not visible:
		return
	_uhr += dt
	global_position = (get_parent() as Node3D).global_position
	for i in ANZAHL:
		var k := get_child(i) as Node3D
		if _wie == "verliebt":              # Herzen steigen auf und werden größer
			var q := fmod(_uhr * 0.55 + float(i) / ANZAHL, 1.0)
			k.position = Regeln.WALD * Vector3(sin(i * 2.4 + _uhr * 1.5) * 0.12, 0.2 + q * 0.45, 0.15 + cos(i * 2.4) * 0.08)
			k.scale = Vector3.ONE * sin(PI * minf(1.0, q * 1.05 + 0.02)) * minf(1.0, _uhr * 4.0)
		else:                               # Sterne kreisen um den Kopf
			var a := TAU * i / ANZAHL + _uhr * 4.0
			k.position = Regeln.WALD * Vector3(cos(a) * 0.24, 0.3 + sin(_uhr * 5.0 + i) * 0.03, sin(a) * 0.24)
			k.scale = Vector3.ONE * 0.75 * minf(1.0, _uhr * 4.0)
