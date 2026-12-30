class_name Bau
extends RefCounted
## Sammelt viele kleine Formen und macht daraus ein einziges Modell mit wenigen Oberflächen.
## So bleiben auch haarige Tiere mit vielen Einzelteilen schnell genug für die Quest 2.

var _st := {}               # Stoffname -> SurfaceTool
var _zufall := RandomNumberGenerator.new()

func _init(saat := 1) -> void:
	_zufall.seed = saat

func _fuer(stoff: String) -> SurfaceTool:
	if not _st.has(stoff):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[stoff] = s
	return _st[stoff]

func kugel(stoff: String, p: Vector3, g: Vector3, d := Vector3.ZERO, fein := 20) -> Bau:
	_fuer(stoff).append_from(Formen.kugel(1.0, fein), 0, Transform3D(Basis.from_euler(d) * Basis.from_scale(g), p))
	return self

func stab(stoff: String, a: Vector3, b: Vector3, dick_a: float, dick_b: float, fein := 6) -> Bau:
	_fuer(stoff).append_from(Formen.rohr(dick_b, dick_a, 1.0, fein), 0, Formen.stab_lage(a, b))
	return self

## Gebogener Stab durch mehrere Punkte, der zum Ende hin dünner wird.
func bogen(stoff: String, punkte: Array, dick: float, ende: float, fein := 6) -> Bau:
	var n := punkte.size() - 1
	for i in n:
		stab(stoff, punkte[i], punkte[i + 1], lerpf(dick, ende, float(i) / n), lerpf(dick, ende, float(i + 1) / n), fein)
		if i > 0:
			kugel(stoff, punkte[i], Vector3.ONE * lerpf(dick, ende, float(i) / n) * 1.12, Vector3.ZERO, 6)
	return self

## Flaches, von beiden Seiten sichtbares Blatt von a nach b.
func blatt(stoff: String, a: Vector3, b: Vector3, breit: float) -> Bau:
	var st := _fuer(stoff)
	var quer := (b - a).cross(Vector3.UP).normalized() * breit
	var m := a.lerp(b, 0.4)
	var n := quer.cross(b - a).normalized()
	if n.y < 0:
		n = -n
	for t: Array in [[a, m + quer, b], [a, b, m - quer], [a, b, m + quer], [a, m - quer, b]]:
		for v: Vector3 in t:
			st.set_normal(n)
			st.add_vertex(v)
	return self

## Borsten rund um eine Ellipse.
func haare(p: Vector3, g: Vector3, anzahl: int, laenge: float, dick := 0.003, stoff := "haar") -> Bau:
	for i in anzahl:
		var v := Vector3(_zufall.randfn(), _zufall.randfn() + 0.35, _zufall.randfn()).normalized()
		var fuss := p + v * g * 0.97
		var weg := (v / g).normalized()
		var spitze := fuss + (weg + Vector3(_zufall.randf_range(-0.3, 0.3), 0, _zufall.randf_range(0.0, 0.6))).normalized() * laenge * _zufall.randf_range(0.6, 1.3)
		stab(stoff, fuss, spitze, dick, 0.0, 3)
	return self

func fertig() -> Dictionary:
	var m := ArrayMesh.new()
	for s: String in _st:
		_st[s].commit(m)
	return {"mesh": m, "stoffe": _st.keys()}

static func zeigen(eltern: Node3D, fertig_: Dictionary, stoffe: Dictionary, pos := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = fertig_["mesh"]
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in fertig_["stoffe"].size():
		mi.set_surface_override_material(i, stoffe[fertig_["stoffe"][i]])
	eltern.add_child(mi)
	return mi

static var _flecken := {}
static var _poren: ImageTexture

## Nasser, fleckiger Chitinpanzer.
static func panzer(farbe: Color, nass := 0.22, fleckig := 0.75) -> StandardMaterial3D:
	if not _flecken.has(fleckig):
		var n := FastNoiseLite.new()
		n.frequency = 0.035
		n.fractal_octaves = 4
		n.seed = 5
		var b := n.get_seamless_image(128, 128)
		b.adjust_bcs(1.0, fleckig, 1.0)
		b.adjust_bcs(1.45, 1.0, 1.0)
		b.generate_mipmaps()
		_flecken[fleckig] = ImageTexture.create_from_image(b)
	var m := Formen.stoff(farbe)
	m.albedo_texture = _flecken[fleckig]
	m.uv1_scale = Vector3(3, 2, 1)
	if _poren == null:                 # Feine Poren und Runzeln
		var c := FastNoiseLite.new()
		c.noise_type = FastNoiseLite.TYPE_CELLULAR
		c.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
		c.frequency = 0.075
		var h := c.get_seamless_image(256, 256)
		h.convert(Image.FORMAT_RGBA8)
		h.bump_map_to_normal_map(5.0)
		h.generate_mipmaps()
		_poren = ImageTexture.create_from_image(h)
	m.normal_enabled = true
	m.normal_texture = _poren
	m.normal_scale = 0.55
	m.roughness = nass
	m.metallic = 0.15
	m.metallic_specular = 0.8
	m.rim_enabled = true
	m.rim = 0.35
	m.rim_tint = 0.4
	return m

static func schleim() -> StandardMaterial3D:
	var m := Formen.stoff(Color(0.68, 1.0, 0.25, 0.6))
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	m.emission_enabled = true
	m.emission = Color(0.4, 0.75, 0.1)
	m.emission_energy_multiplier = 0.5
	return m
