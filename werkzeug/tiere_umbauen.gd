extends SceneTree
## Macht aus großen Foto-Scans von Tieren kleine Modelle: Form verkleinern, neue Haut auslegen, Farbe und Poren neu aufmalen.
## Aufruf: godot --headless --path . -s werkzeug/tiere_umbauen.gd -- ORDNER HAUT_BACKEN tier [tier ...]
## ORDNER/<tier>/m.glb ist der Scan, HAUT_BACKEN das Programm aus werkzeug/haut_backen.c, daneben liegt form_verkleinern.

const DREIECKE := {"nest": 3500, "spinne": 11000}
const BILD := {"nest": 1024}

func _init() -> void:
	var w := OS.get_cmdline_user_args()
	for art in w.slice(2):
		_tier(w[0] + "/" + art, w[1], art)
	quit()

func _tier(ordner: String, backen: String, art: String) -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(ordner + "/m.glb", st)
	var szene := doc.generate_scene(st)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var u := PackedVector2Array()
	var ix := PackedInt32Array()
	var bild: Image
	var bilder: Array[Texture2D] = []                      # Manche Scans haben mehrere Farbbilder
	var welches := PackedInt32Array()
	for mi: MeshInstance3D in szene.find_children("*", "MeshInstance3D", true, false):
		var mat: BaseMaterial3D = mi.mesh.surface_get_material(0)
		if mat.resource_name == "Material.001":            # Farbtafel des Fotografen
			continue
		if not mat.albedo_texture in bilder:
			bilder.append(mat.albedo_texture)
		var g := mi.transform
		var el: Node = mi.get_parent()
		while el is Node3D:
			g = el.transform * g
			el = el.get_parent()
		var a := mi.mesh.surface_get_arrays(0)
		var o := v.size()
		for p: Vector3 in a[Mesh.ARRAY_VERTEX]:
			v.append(g * p)
		for p: Vector3 in a[Mesh.ARRAY_NORMAL]:
			n.append((g.basis * p).normalized())
		u.append_array(a[Mesh.ARRAY_TEX_UV])
		welches.resize(u.size())
		for i in range(o, u.size()):
			welches[i] = bilder.find(mat.albedo_texture)
		for i: int in a[Mesh.ARRAY_INDEX]:
			ix.append(o + i)
	szene.free()
	bild = bilder[0].get_image()
	if bilder.size() > 1:                                  # Nebeneinander in ein Bild legen
		var kante := 2048
		bild = Image.create_empty(kante * bilder.size(), kante, false, Image.FORMAT_RGB8)
		for k in bilder.size():
			var b := bilder[k].get_image()
			b.decompress()
			b.convert(Image.FORMAT_RGB8)
			b.resize(kante, kante, Image.INTERPOLATE_LANCZOS)
			bild.blit_rect(b, Rect2i(0, 0, kante, kante), Vector2i(k * kante, 0))
		for i in u.size():
			u[i].y = fposmod(u[i].y, 1.0)
			u[i].x = (clampf(fposmod(u[i].x, 1.0), 0.0005, 0.9995) + welches[i]) / bilder.size()
	# Auf Länge 1 bringen, Mitte in den Nullpunkt
	var lo := v[0]
	var hi := v[0]
	for p in v:
		lo = lo.min(p)
		hi = hi.max(p)
	var gr := hi - lo
	for i in v.size():
		v[i] = (v[i] - (lo + hi) / 2) / maxf(gr.x, maxf(gr.y, gr.z))
	# Nähte verschweißen, dann verkleinern
	var wo := {}
	var p1 := PackedVector3Array()
	var i1 := PackedInt32Array()
	var neu := PackedInt32Array()
	neu.resize(v.size())
	for i in v.size():
		var s := Vector3i((v[i] * 200000.0).round())
		if not wo.has(s):
			wo[s] = p1.size()
			p1.append(v[i])
		neu[i] = wo[s]
	for t in ix.size() / 3:
		var a := neu[ix[t * 3]]
		var b := neu[ix[t * 3 + 1]]
		var c := neu[ix[t * 3 + 2]]
		if a != b and b != c and a != c:
			i1.append_array([a, b, c])
	var ziel: int = DREIECKE.get(art, 9000)
	_schreiben(ordner + "/form.bin", p1, [], [], null, i1)
	OS.execute(backen.get_base_dir() + "/form_verkleinern", [ordner + "/form.bin", ordner + "/form2.bin", str(ziel)])
	var ff := FileAccess.open(ordner + "/form2.bin", FileAccess.READ)
	var nv := ff.get_32()
	var ni := ff.get_32()
	p1 = ff.get_buffer(nv * 12).to_vector3_array()
	var klein := ff.get_buffer(ni * 4).to_int32_array()
	if art == "motte":
		_flicken(p1, klein)
	if art == "eichelbohrer":
		klein = _ohne_zacken(p1, klein)
	var fein := _packen(p1, klein)
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, fein)
	var e := m.lightmap_unwrap(Transform3D.IDENTITY, 0.0035)
	if e != OK:
		push_error("Haut auslegen: %d" % e)
	var a2 := m.surface_get_arrays(0)
	a2[Mesh.ARRAY_TEX_UV] = a2[Mesh.ARRAY_TEX_UV2]
	a2[Mesh.ARRAY_TEX_UV2] = null
	var stool := SurfaceTool.new()
	stool.create_from_arrays(a2)
	stool.generate_tangents()
	a2 = stool.commit_to_arrays()
	_schreiben(ordner + "/gross.bin", v, n, u, null, ix)
	_schreiben(ordner + "/klein.bin", a2[Mesh.ARRAY_VERTEX], a2[Mesh.ARRAY_NORMAL], a2[Mesh.ARRAY_TEX_UV], a2[Mesh.ARRAY_TANGENT], a2[Mesh.ARRAY_INDEX])
	bild.decompress()
	bild.convert(Image.FORMAT_RGB8)
	bild.clear_mipmaps()
	var f := FileAccess.open(ordner + "/bild.rgb", FileAccess.WRITE)
	f.store_buffer(bild.get_data())
	f.close()
	var gross: int = BILD.get(art, 1024)
	var aus := []
	OS.execute(backen, [ordner + "/gross.bin", ordner + "/klein.bin", ordner + "/bild.rgb", str(bild.get_width()), str(bild.get_height()), ordner + "/farbe.rgb", ordner + "/normal.rgb", str(gross)], aus, true)
	for k: String in ["farbe", "normal"]:
		var b := Image.create_from_data(gross, gross, false, Image.FORMAT_RGB8, FileAccess.get_file_as_bytes(ordner + "/" + k + ".rgb"))
		if art == "eichelbohrer" and k == "farbe":
			_braun(b)
		b.save_jpg(ordner + "/" + k + ".jpg", 0.9)
	var fertig := ArrayMesh.new()
	fertig.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2)
	ResourceSaver.save(fertig, ordner + "/klein.res", ResourceSaver.FLAG_COMPRESS)
	print(art, ": ", ix.size() / 3, " -> ", a2[Mesh.ARRAY_INDEX].size() / 3, " Dreiecke, ", a2[Mesh.ARRAY_VERTEX].size(), " Ecken ", fertig.get_aabb().size, " ", aus)

## Schließt Löcher: jeder offene Rand bekommt einen Deckel bis zu seiner Mitte.
static func _flicken(p: PackedVector3Array, ix: PackedInt32Array) -> void:
	var kanten := {}
	for t in ix.size() / 3:
		for e in 3:
			kanten[Vector2i(ix[t * 3 + e], ix[t * 3 + (e + 1) % 3])] = true
	var weiter := {}
	for k: Vector2i in kanten:
		if not kanten.has(Vector2i(k.y, k.x)):
			weiter[k.y] = k.x
	while not weiter.is_empty():
		var start: int = weiter.keys()[0]
		var rand := [start]
		var i: int = weiter[start]
		weiter.erase(start)
		while i != start and weiter.has(i):
			rand.append(i)
			var j: int = weiter[i]
			weiter.erase(i)
			i = j
		if i != start or rand.size() < 3:
			continue
		var m := Vector3.ZERO
		for r: int in rand:
			m += p[r]
		p.append(m / rand.size())
		for r in rand.size():
			ix.append_array([rand[r], rand[(r + 1) % rand.size()], p.size() - 1])
		print("  Loch geschlossen: ", rand.size(), " Ecken bei ", m / rand.size())

## Der Eichelbohrer ist im Foto violett angehaucht. In echt ist er braun.
static func _braun(b: Image) -> void:
	for y in b.get_height():
		for x in b.get_width():
			var c := b.get_pixel(x, y)
			var h := c.get_luminance()
			b.set_pixel(x, y, Color(lerpf(c.r, h * 1.3, 0.5), lerpf(c.g, h * 0.95, 0.5), minf(c.b, h * 0.62)))

## Lange, hauchdünne Dreiecke sind Fehler im Scan, zum Beispiel vom Fuß quer zum Bauch.
static func _ohne_zacken(p: PackedVector3Array, ix: PackedInt32Array) -> PackedInt32Array:
	var gut := PackedInt32Array()
	for t in ix.size() / 3:
		var a := p[ix[t * 3]]
		var b := p[ix[t * 3 + 1]]
		var c := p[ix[t * 3 + 2]]
		var lang := maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a)))
		if lang < 0.08 or (b - a).cross(c - a).length() / lang > 0.25 * lang:
			gut.append_array([ix[t * 3], ix[t * 3 + 1], ix[t * 3 + 2]])
	print("  Zacken entfernt: ", (ix.size() - gut.size()) / 3)
	return gut

static func _packen(p: PackedVector3Array, ix: PackedInt32Array) -> Array:
	var stool := SurfaceTool.new()
	stool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var neu := {}
	var z := 0
	for i in ix:
		if not neu.has(i):
			neu[i] = z
			z += 1
			stool.set_smooth_group(0)
			stool.add_vertex(p[i])
	for i in ix:
		stool.add_index(neu[i])
	stool.generate_normals()
	stool.index()
	return stool.commit_to_arrays()

static func _schreiben(pfad: String, v: PackedVector3Array, n: PackedVector3Array, u: PackedVector2Array, t: Variant, ix: PackedInt32Array) -> void:
	var f := FileAccess.open(pfad, FileAccess.WRITE)
	f.store_32(v.size())
	f.store_32(ix.size())
	f.store_buffer(v.to_byte_array())
	f.store_buffer(n.to_byte_array())
	f.store_buffer(u.to_byte_array())
	if t != null:
		f.store_buffer((t as PackedFloat32Array).to_byte_array())
	f.store_buffer(ix.to_byte_array())
