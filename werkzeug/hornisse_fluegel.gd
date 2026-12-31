extends SceneTree
## Im Scan kleben die Flügel der Hornisse am Hinterleib. Dieses Werkzeug trennt sie:
## Haut bleibt am Körper, und unter den Flügeln kommen die Streifen dazu, die der Scan nicht sehen konnte.
## Einmal nach tiere_gelenke.gd aufrufen: godot --headless --path . -s werkzeug/hornisse_fluegel.gd [-- QUELLE.res]

const ZIEL := "res://modelle/tier_wespe.res"
const FLUEGEL := 3
var v: PackedVector3Array
var n: PackedVector3Array
var t: PackedFloat32Array
var u: PackedVector2Array
var c0: PackedFloat32Array
var c1: PackedFloat32Array
var neu := PackedInt32Array()

func _initialize() -> void:
	var w := OS.get_cmdline_user_args()
	var a := (ResourceLoader.load(w[0] if w.size() > 0 else ZIEL, "", ResourceLoader.CACHE_MODE_IGNORE) as ArrayMesh).surface_get_arrays(0)
	v = a[Mesh.ARRAY_VERTEX]; n = a[Mesh.ARRAY_NORMAL]; t = a[Mesh.ARRAY_TANGENT]; u = a[Mesh.ARRAY_TEX_UV]
	c0 = a[Mesh.ARRAY_CUSTOM0]; c1 = a[Mesh.ARRAY_CUSTOM1]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in v.size():                       # Innen auf dem Rücken liegt kein Flügel mehr, das ist Haut
		if _art(i) == FLUEGEL and absf(v[i].x) < 0.044 and v[i].z > -0.02:
			_ruhig(i)
	var haut := 0
	for d in ix.size() / 3:
		var e := [ix[d * 3], ix[d * 3 + 1], ix[d * 3 + 2]]
		var zerrt := false
		for k in 3:
			var x: int = e[k]
			var y: int = e[(k + 1) % 3]
			if (_art(x) == FLUEGEL or _art(y) == FLUEGEL) and _offen(x).distance_to(_offen(y)) > v[x].distance_to(v[y]) * 1.7 + 0.004:
				zerrt = true
		if zerrt and absf(v[e[0]].x + v[e[1]].x + v[e[2]].x) > 0.135:
			continue                         # Rand des Flügels: Darunter liegen gleich die neuen Streifen
		for x: int in e:
			neu.append(_kopie(x) if zerrt else x)
		haut += int(zerrt)
	var vorher := neu.size()
	_streifen()
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_TANGENT] = t; a[Mesh.ARRAY_TEX_UV] = u
	a[Mesh.ARRAY_CUSTOM0] = c0; a[Mesh.ARRAY_CUSTOM1] = c1; a[Mesh.ARRAY_INDEX] = neu
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	ResourceSaver.save(m, ZIEL, ResourceSaver.FLAG_COMPRESS)
	print("Haut zurückgelegt: %d Dreiecke, Streifen ergänzt: %d, gesamt %d" % [haut, (neu.size() - vorher) / 3, neu.size() / 3])
	quit()

func _art(i: int) -> int:
	return int(c0[i * 4 + 3] + 0.5)

func _ruhig(i: int) -> void:
	for k in 4:
		c0[i * 4 + k] = 0.0
		c1[i * 4 + k] = 0.0

## Hier ist der Punkt, wenn der Flügel offen steht (wie in TierScan).
func _offen(i: int) -> Vector3:
	if _art(i) != FLUEGEL:
		return v[i]
	var o := Vector3(c0[i * 4], c0[i * 4 + 1], c0[i * 4 + 2])
	return o + Basis(Vector3.UP, 1.05 * c1[i * 4 + 2] * c1[i * 4]) * (v[i] - o)

func _punkt(p: Vector3, normale: Vector3, uv: Vector2) -> int:
	v.append(p); n.append(normale); u.append(uv)
	var s := normale.cross(Vector3.BACK).normalized()
	t.append_array([s.x, s.y, s.z, 1.0])
	for k in 4:
		c0.append(0.0)
		c1.append(0.0)
	return v.size() - 1

func _kopie(i: int) -> int:
	var k := _punkt(v[i], n[i], u[i])
	for q in 4:
		t[k * 4 + q] = t[i * 4 + q]
	return k

## Ein Stück runder Hinterleib unter den Flügeln. Die Farbe kommt von der Mitte des Rückens.
func _streifen() -> void:
	var fein := 44
	var rund := 12
	var von := -0.015
	var bis := 0.13
	var bild := (load("res://modelle/tier_wespe_farbe.jpg") as Texture2D).get_image()
	bild.decompress()
	var ton := func(i: int) -> Color: return bild.get_pixelv(Vector2i((u[i] * Vector2(bild.get_size())).clamp(Vector2.ZERO, Vector2(bild.get_size()) - Vector2.ONE)))
	var hell := []                           # Orange und dunkle Haut auf dem Rücken
	var dunkel := []
	for i in v.size():
		if _art(i) == 0 and v[i].z > 0.0 and v[i].z < 0.14 and absf(v[i].x) < 0.03 and n[i].y > 0.5:
			var c: Color = ton.call(i)
			(hell if c.r - c.b > 0.42 else dunkel).append([absf(c.r - (0.85 if c.r - c.b > 0.42 else 0.2)), i])
	hell.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	dunkel.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	print("orange %d, dunkel %d" % [hell.size(), dunkel.size()])
	var form := []
	for k in fein + 1:
		var z := lerpf(von, bis, float(k) / fein)
		var breit := 0.0
		var oben := -1.0
		var unten := 1.0
		var uv := Vector2.ZERO
		var orange := 0.0
		var menge := 0.001
		for i in v.size():
			if _art(i) != 0 or absf(v[i].z - z) > 0.012 or absf(v[i].x) > 0.075:
				continue
			if absf(v[i].x) < 0.02:
				oben = maxf(oben, v[i].y)
				unten = minf(unten, v[i].y)
			if n[i].y > 0.5 and absf(v[i].x) < 0.03:
				var c: Color = ton.call(i)
				var g := maxf(0.0, 1.0 - absf(v[i].z - z) / 0.007)
				orange += g * (c.r - c.b)
				menge += g
		uv = u[(hell if orange / menge > 0.42 else dunkel)[0][1]]
		for i in v.size():
			if _art(i) == 0 and absf(v[i].z - z) < 0.012 and absf(v[i].x) < 0.075 and v[i].y < lerpf(unten, oben, 0.75):
				breit = maxf(breit, absf(v[i].x))
		form.append([z, breit, oben, unten, uv])
	for r in 3:                              # Glätten
		var g := form.duplicate(true)
		for k in range(1, form.size() - 1):
			for q in [1, 2, 3]:
				g[k][q] = (form[k - 1][q] + form[k][q] + form[k + 1][q]) / 3.0
		form = g
	for k in form.size():                    # An den Enden schlüpft das Stück unter die echte Haut
		var ende := 0.92 * lerpf(0.72, 1.0, smoothstep(0.0, 0.3, minf(float(k) / fein, 1.0 - float(k) / fein)))
		form[k][1] *= ende
		var m: float = (form[k][2] + form[k][3]) * 0.5
		form[k][2] = lerpf(m, form[k][2], ende)
	for x: float in [-1.0, 1.0]:
		for k in fein:
			for j in rund:
				var p := []
				for e: Array in [[k, j], [k + 1, j], [k + 1, j + 1], [k, j + 1]]:
					var f: Array = form[e[0]]
					var w := lerpf(0.0, PI * 0.55, float(e[1]) / rund)
					var hoch: float = (f[2] - f[3]) * 0.5
					p.append([Vector3(x * sin(w) * f[1] * 0.96, f[3] + hoch + cos(w) * hoch * 0.96, f[0]), Vector3(x * sin(w), cos(w), 0)])
				for e: Array in ([[0, 1, 2], [0, 2, 3]] if x < 0 else [[0, 2, 1], [0, 3, 2]]):
					for q: int in e:
						neu.append(_punkt(p[q][0], p[q][1], form[k][4]))
