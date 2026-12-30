class_name Formen
## Kleine Helfer, um Modelle aus einfachen Formen zu bauen.

static func stoff(farbe: Color, leuchten := 0.0, durchsichtig := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = 0.55
	if leuchten > 0.0:
		m.emission_enabled = true
		m.emission = farbe
		m.emission_energy_multiplier = leuchten
	if durchsichtig:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

static func teil(eltern: Node3D, mesh: Mesh, mat: Material, pos := Vector3.ZERO, dreh := Vector3.ZERO, gross := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = dreh
	mi.scale = gross
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eltern.add_child(mi)
	return mi

static func kugel(r := 1.0, fein := 12) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = fein
	s.rings = maxi(3, int(fein / 2.0))
	return s

static func rohr(oben: float, unten: float, h: float, fein := 10) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = oben
	c.bottom_radius = unten
	c.height = h
	c.radial_segments = fein
	c.rings = 1
	return c

static func ring(innen: float, aussen: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = innen
	t.outer_radius = aussen
	t.rings = 24
	t.ring_segments = 8
	return t

## Lage eines Stabs der Länge 1, der von a nach b reicht.
static func stab_lage(a: Vector3, b: Vector3) -> Transform3D:
	var y := b - a
	var hilfe := Vector3.RIGHT if absf(y.normalized().y) > 0.9 else Vector3.UP
	var x := y.cross(hilfe).normalized()
	var z := x.cross(y.normalized())
	return Transform3D(Basis(x, y, z), (a + b) * 0.5)

static func schild(eltern: Node3D, text: String, pos: Vector3, groesse: float, farbe := Color.WHITE, zur_kamera := true) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://schrift/oxanium-latin-800-normal.woff2")
	l.font_size = 64
	l.outline_size = 14
	l.outline_modulate = Color(0.02, 0.05, 0.03)
	l.pixel_size = groesse / 64.0
	l.modulate = farbe
	l.position = pos
	if zur_kamera:
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	eltern.add_child(l)
	return l
