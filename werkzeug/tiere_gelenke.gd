extends SceneTree
## Findet Beine, Fühler und Flügel im Scan. Idee: Von der Körpermitte aus wird der Weg über die Haut gemessen.
## Alles, was wie eine Halbinsel weit hinausragt, ist ein Bein, ein Fühler oder ein Flügel.
## Aufruf: godot --path . -s werkzeug/tiere_gelenke.gd -- ORDNER bild|fertig tier [tier ...]

const LANG := {"wespe": 0.50, "heuschrecke": 0.60, "wanze": 0.50, "hundertfuesser": 0.80, "ameise": 0.60, "spinne": 1.0, "motte": 0.66, "minotaurus": 0.52, "walker": 0.55, "sandlaeufer": 0.66, "eichelbohrer": 0.62}
enum { RUMPF, BEIN, FUEHLER, FLUEGEL, GLIED, STARR, SCHWINGE }
const SOHLE := {"heuschrecke": -0.17, "wanze": -0.12, "ameise": -0.13, "minotaurus": -0.21, "walker": -0.27}      # So tief sollen alle Füße stehen
const VORNE := {"wespe": -1.0, "heuschrecke": -1.0, "wanze": -1.0, "hundertfuesser": -1.0, "ameise": 1.0, "spinne": 1.0, "minotaurus": 0.0, "walker": 1.0, "sandlaeufer": 1.0, "eichelbohrer": 2.0}

const SCHIEF := {"walker": [-16.0, 0.075]}      # Liegt schräg im Scan: Drehung in Grad, dann seitlich schieben
const FUEHLER_AB := {"sandlaeufer": [-0.2, -0.3], "minotaurus": [-0.25, -0.15], "walker": [-1.0, -1.0], "eichelbohrer": [-0.15, -0.2]}      # Fühler: Wurzel und Spitze liegen so weit vorn
const SAAT := {"walker": -0.08, "eichelbohrer": -0.05}      # Tiefer unten beginnt der Rumpf nicht: Füße unter dem Bauch

var p := PackedVector3Array()      # Verschweißte Punkte
var zu := PackedInt32Array()       # Ecke -> Punkt
var nachbarn: Array[PackedInt32Array] = []
var weg := PackedFloat32Array()
var zweige := []                   # {spitze, wurzel, lang, punkte}

func _initialize() -> void:
	var w := OS.get_cmdline_user_args()
	for art in w.slice(2):
		var a: Array = (load("%s/%s/klein.res" % [w[0], art]) as Mesh).surface_get_arrays(0)
		if art == "motte":
			_wenden(a, Basis(Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN))      # Im Scan steht sie aufrecht
			finden(a, 0.045, 0.03)
		else:
			drehen(a, VORNE[art])
			if SCHIEF.has(art):
				_wenden(a, Basis(Vector3.UP, deg_to_rad(SCHIEF[art][0])))
				var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				for i in v.size():
					v[i].x += SCHIEF[art][1]
				a[Mesh.ARRAY_VERTEX] = v
			if art == "eichelbohrer":
				_ruessel(a)
			finden(a, 0.03, 0.1, SAAT.get(art, -1.0))
		for i in zweige.size():
			var z: Dictionary = zweige[i]
			print("%s %d: spitze %.2v wurzel %.2v lang %.2f punkte %d" % [art, i, z.spitze, z.wurzel, z.lang, z.punkte.size()])
		if w[1] == "fertig" and art == "spinne":
			_spinne(a, w[0] + "/" + art)
		elif w[1] == "fertig" and art == "motte":
			_motte(a, w[0] + "/" + art)
		elif w[1] == "fertig":
			_fertig(a, art, w[0] + "/" + art)
		if w[1] == "bild":
			await _bild(a, "%s/%s_z.png" % [w[0], art])
	quit()

## Kopf nach -z drehen.
static func drehen(a: Array, vorne: float) -> void:
	_wenden(a, Basis(Vector3.UP, vorne * PI / 2))

static func _wenden(a: Array, b: Basis) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var t: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
	for i in v.size():
		v[i] = b * v[i]
		n[i] = b * n[i]
		var q := b * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])
		t[i * 4] = q.x
		t[i * 4 + 1] = q.y
		t[i * 4 + 2] = q.z
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TANGENT] = t

## Der Rüssel zeigt im Scan steil nach unten, tiefer als die Füße. Er wird nach vorn gehoben.
static func _ruessel(a: Array) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var t: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
	var wurzel := Vector3(0, 0.13, -0.21)
	for i in v.size():
		var g := smoothstep(-0.2, -0.32, v[i].z)
		if g > 0.0:
			var b := Basis(Vector3.RIGHT, deg_to_rad(32) * g)
			v[i] = wurzel + b * (v[i] - wurzel)
			n[i] = b * n[i]
			var q := b * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])
			t[i * 4] = q.x
			t[i * 4 + 1] = q.y
			t[i * 4 + 2] = q.z
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TANGENT] = t

func finden(a: Array, mitte := 0.03, mindest := 0.1, tief := -1.0) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	p.clear()
	zu.resize(v.size())
	var wo := {}
	for i in v.size():
		var s := Vector3i((v[i] * 50000.0).round())
		if not wo.has(s):
			wo[s] = p.size()
			p.append(v[i])
		zu[i] = wo[s]
	nachbarn.clear()
	nachbarn.resize(p.size())
	for t in ix.size() / 3:
		for e in 3:
			var x := zu[ix[t * 3 + e]]
			var y := zu[ix[t * 3 + (e + 1) % 3]]
			nachbarn[x].append(y)
			nachbarn[y].append(x)
	# Weg über die Haut ab der Körpermitte (einfacher Dijkstra mit Fächern)
	weg.resize(p.size())
	weg.fill(INF)
	var fach := {}
	for i in p.size():
		if absf(p[i].x) < mitte and absf(p[i].z) < 0.33 and p[i].y > tief:
			weg[i] = 0.0
	var offen: Array[int] = []
	for i in p.size():
		if weg[i] == 0.0:
			offen.append(i)
	while not offen.is_empty():
		var neu := {}
		for i in offen:
			for j in nachbarn[i]:
				var d := weg[i] + p[i].distance_to(p[j])
				if d < weg[j] - 1e-6:
					weg[j] = d
					neu[j] = true
		offen.assign(neu.keys())
	# Von außen nach innen wandern und zusammenwachsende Halbinseln erkennen
	var folge := range(p.size()).filter(func(i: int) -> bool: return weg[i] < 1e9)
	folge.sort_custom(func(x: int, y: int) -> bool: return weg[x] > weg[y])
	var chef := PackedInt32Array()
	chef.resize(p.size())
	chef.fill(-1)
	var teile := {}
	zweige.clear()
	for i: int in folge:
		var da := {}
		for j in nachbarn[i]:
			if chef[j] >= 0:
				var c := j
				while chef[c] != c:
					c = chef[c]
				da[c] = true
		var l := da.keys()
		if l.is_empty():
			chef[i] = i
			teile[i] = {"spitze": i, "punkte": [i], "fertig": false}
			continue
		l.sort_custom(func(x: int, y: int) -> bool: return weg[teile[x].spitze] > weg[teile[y].spitze])
		if l.size() > 1 and weg[teile[l[1]].spitze] - weg[i] > mindest:
			for c: int in l:
				_abschluss(teile[c], weg[i], mindest)
			teile[l[0]].fertig = true
		for c: int in l.slice(1):
			chef[c] = l[0]
			if not teile[l[0]].fertig:
				teile[l[0]].punkte.append_array(teile[c].punkte)
			teile.erase(c)
		chef[i] = l[0]
		if not teile[l[0]].fertig:
			teile[l[0]].punkte.append(i)
	for c: int in teile:
		_abschluss(teile[c], 0.0, mindest)

func _abschluss(t: Dictionary, bis: float, mindest: float) -> void:
	if t.fertig or weg[t.spitze] - bis < mindest:
		return
	var m := Vector3.ZERO
	var n := 0
	for i: int in t.punkte:
		if weg[i] < bis + 0.025:
			m += p[i]
			n += 1
	zweige.append({"spitze": p[t.spitze], "wurzel": m / maxi(1, n), "lang": weg[t.spitze] - bis, "ab": bis, "punkte": PackedInt32Array(t.punkte)})
	t.fertig = true

func _bild(a: Array, pfad: String) -> void:
	var f := PackedColorArray()
	f.resize(a[Mesh.ARRAY_VERTEX].size())
	f.fill(Color(0.75, 0.75, 0.75))
	var farbe := PackedColorArray()
	farbe.resize(p.size())
	farbe.fill(Color(0.8, 0.8, 0.8))
	for i in zweige.size():
		for j: int in zweige[i].punkte:
			farbe[j] = Color.from_hsv(fposmod(i * 0.381, 1.0), 0.9, 0.6 + 0.4 * (i % 2))
	for i in f.size():
		f[i] = farbe[zu[i]]
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = a[Mesh.ARRAY_VERTEX]
	b[Mesh.ARRAY_NORMAL] = a[Mesh.ARRAY_NORMAL]
	b[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]
	b[Mesh.ARRAY_COLOR] = f
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
	var sv := SubViewport.new()
	sv.size = Vector2i(1500, 750)
	sv.own_world_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.size = 1.1
	c.position.z = 5
	sv.add_child(c)
	var l := DirectionalLight3D.new()
	l.rotation = Vector3(-0.5, 0.5, 0)
	l.light_energy = 0.7
	sv.add_child(l)
	var u := WorldEnvironment.new()
	u.environment = Environment.new()
	u.environment.background_mode = Environment.BG_COLOR
	u.environment.background_color = Color.BLACK
	u.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	u.environment.ambient_light_color = Color.WHITE
	u.environment.ambient_light_energy = 0.6
	sv.add_child(u)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	for i in 2:                                # links von oben, rechts von der Seite
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = mat
		mi.position.x = -0.55 + i * 1.1
		mi.basis = [Basis(Vector3.RIGHT, PI / 2), Basis(Vector3.UP, PI / 2)][i]
		sv.add_child(mi)
		for j in zweige.size():
			var t := Label3D.new()
			t.text = str(j)
			t.pixel_size = 0.0012
			t.outline_size = 10
			t.no_depth_test = true
			t.position = mi.transform * (zweige[j].spitze as Vector3) + Vector3(0, 0, 1)
			sv.add_child(t)
	for i in 4:
		await process_frame
	sv.get_texture().get_image().save_png(pfad)
	sv.free()

## Speichert das Modell mit Gelenkdaten.
## CUSTOM0 = Gelenkpunkt und Art, CUSTOM1 = Gewicht, Phase, Seite, Entfernung vom Gelenk
func _fertig(a: Array, art: String, ordner: String) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c0 := PackedFloat32Array()
	var c1 := PackedFloat32Array()
	c0.resize(v.size() * 4)
	c1.resize(v.size() * 4)
	if art == "hundertfuesser":
		_gerade(a)
		v = a[Mesh.ARRAY_VERTEX]
		for i in v.size():
			c0[i * 4 + 3] = GLIED
			c1[i * 4] = smoothstep(0.022, 0.06, absf(v[i].x))
			c1[i * 4 + 2] = signf(v[i].x)
	else:
		var gelenk := {}                         # Punkt -> [Wurzel, Art, Gewicht, Phase, Seite, weit]
		var reihe := {1.0: [], -1.0: []}
		zweige = zweige.filter(func(z: Dictionary) -> bool: return not _starr(art, z.spitze))
		var ab: Array = FUEHLER_AB.get(art, [-0.3, -0.3])
		for z: Dictionary in zweige:
			z.art = FUEHLER if z.wurzel.z < ab[0] and z.spitze.z < ab[1] and z.punkte.size() < 600 and z.lang < 0.4 else BEIN
			if art == "wespe" and z.spitze.y > 0.15 and z.spitze.z > 0.3:
				z.art = FLUEGEL
			_kuerzen(z)
			if z.art == BEIN and z.lang > 0.12:
				reihe[signf(z.wurzel.x)].append(z)
		for x: float in reihe:
			reihe[x].sort_custom(func(m: Dictionary, n: Dictionary) -> bool: return m.wurzel.z < n.wurzel.z)
			for i in reihe[x].size():
				reihe[x][i].phase = 0.0 if (i + (0 if x > 0 else 1)) % 2 == 0 else PI
		for z: Dictionary in zweige:
			if z.lang < 0.1 or z.art == FLUEGEL:
				continue
			for i: int in z.punkte:
				if weg[i] >= z.ab:
					var q: float = (weg[i] - z.ab) / z.lang
					gelenk[i] = [z.wurzel, z.art, smoothstep(0.0, 0.18, q), z.get("phase", z.wurzel.x * 20.0), signf(z.spitze.x), q, z.spitze]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var t: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
		for i in v.size():
			var g: Array = gelenk.get(zu[i], [])
			if SOHLE.has(art) and not g.is_empty() and g[1] == BEIN:
				var r: Vector3 = g[6] - g[0]                  # Bein im Ganzen drehen, bis der Fuß unten steht
				var ziel := asin(clampf((SOHLE[art] - g[0].y) / r.length(), -0.95, 0.95))
				var achse := Vector3(-r.z, 0, r.x).normalized()
				var b := Basis(achse, (ziel - asin(r.y / r.length())) * float(g[2]))
				v[i] = g[0] + b * (v[i] - g[0])
				n[i] = b * n[i]
				var u := b * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])
				t[i * 4] = u.x
				t[i * 4 + 1] = u.y
				t[i * 4 + 2] = u.z
			if art == "wespe" and g.is_empty() and v[i].y > 0.178 and absf(v[i].x) > 0.078 and v[i].z > -0.1:
				var x := signf(v[i].x)
				g = [Vector3(x * 0.085, 0.235, -0.1), FLUEGEL, smoothstep(-0.1, 0.02, v[i].z), 0.0, x, clampf((v[i].z + 0.1) / 0.6, 0, 1)]
			if g.is_empty():
				continue
			c0[i * 4] = g[0].x
			c0[i * 4 + 1] = g[0].y
			c0[i * 4 + 2] = g[0].z
			c0[i * 4 + 3] = g[1]
			c1[i * 4] = g[2]
			c1[i * 4 + 1] = g[3]
			c1[i * 4 + 2] = g[4]
			c1[i * 4 + 3] = g[5]
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_TANGENT] = t
	var unten := INF
	for i in v.size():
		unten = minf(unten, v[i].y)
	var g: float = LANG[art]
	var hoch := -unten * g - 0.055 if art != "wespe" else 0.02
	for i in v.size():
		v[i] = v[i] * g + Vector3(0, hoch, 0)
		var o := Vector3(c0[i * 4], c0[i * 4 + 1], c0[i * 4 + 2]) * g + Vector3(0, hoch, 0)
		c0[i * 4] = o.x
		c0[i * 4 + 1] = o.y
		c0[i * 4 + 2] = o.z
	a[Mesh.ARRAY_VERTEX] = v
	print("  tiefster Punkt vorher ", unten)
	a[Mesh.ARRAY_CUSTOM0] = c0
	a[Mesh.ARRAY_CUSTOM1] = c1
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	ResourceSaver.save(m, "res://modelle/tier_%s.res" % art, ResourceSaver.FLAG_COMPRESS)
	for k: String in ["farbe", "normal"]:
		DirAccess.copy_absolute(ordner + "/" + k + ".jpg", ProjectSettings.globalize_path("res://modelle/tier_%s_%s.jpg" % [art, k]))
	print("  gespeichert ", art, " ", m.get_aabb(), " hoch ", hoch)

## Hörner und Flügelspitzen ragen auch weit hinaus, bleiben aber still.
static func _starr(art: String, spitze: Vector3) -> bool:
	match art:
		"minotaurus":
			return spitze.z < -0.39 and spitze.y > -0.05
		"walker":
			return spitze.y > 0.05 or spitze.z > 0.38
		"eichelbohrer":
			return spitze.z < -0.42 and absf(spitze.x) < 0.05
	return false

## Ein Bein ist dünn. Sobald es zum Rumpf hin breit wird, ist das Gelenk erreicht.
func _kuerzen(z: Dictionary) -> void:
	var breite := 0.055 if z.art != FUEHLER else 0.03
	var spitze: float = z.ab + z.lang
	var d := spitze - 0.02
	var ab: float = z.ab
	while d > z.ab:
		var m := Vector3.ZERO
		var ring := []
		for i: int in z.punkte:
			if weg[i] > d - 0.02 and weg[i] <= d:
				ring.append(p[i])
				m += p[i]
		if ring.size() > 0:
			m /= ring.size()
			var weit := 0.0
			for q: Vector3 in ring:
				weit = maxf(weit, q.distance_to(m))
			if weit > breite and d < spitze - z.lang * 0.3:
				ab = d
				break
			z.wurzel = m
		d -= 0.02
	z.lang = spitze - ab
	z.ab = ab

## Der Hundertfüßer liegt im Scan in einer Kurve. Fürs Schlängeln wird er gerade gebogen.
func _gerade(a: Array) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var t: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
	var kurve := Curve3D.new()
	var fach := []
	for k in 25:
		var z := -0.36 + k * 0.03
		var l := []
		for q in v:
			if absf(q.z - z) < 0.02:
				l.append(q)
		l.sort_custom(func(x: Vector3, y: Vector3) -> bool: return x.y > y.y)
		var m := 0.0
		var menge := maxi(1, l.size() / 5)
		for i in menge:
			m += l[i].x
		fach.append(Vector3(m / menge, 0, z))
	for r in 2:
		var g := fach.duplicate()
		for k in range(1, fach.size() - 1):
			g[k] = Vector3((fach[k - 1].x + fach[k].x * 2.0 + fach[k + 1].x) / 4.0, 0, fach[k].z)
		fach = g
	fach.push_front(fach[0] * 6.0 - fach[1] * 5.0)
	fach.append(fach[-1] * 6.0 - fach[-2] * 5.0)
	for q: Vector3 in fach:
		kurve.add_point(q)
	var gesamt := kurve.get_baked_length()
	for i in v.size():
		var s := kurve.get_closest_offset(Vector3(v[i].x, 0, v[i].z))
		var o := kurve.sample_baked(s)
		var r := (kurve.sample_baked(minf(gesamt, s + 0.02)) - kurve.sample_baked(maxf(0, s - 0.02))).normalized()
		var b := Basis(Vector3(r.z, 0, -r.x), Vector3.UP, r).transposed()
		var q := b * Vector3(v[i].x - o.x, 0, v[i].z - o.z)
		v[i] = Vector3(q.x, v[i].y, s - gesamt / 2 + q.z)
		n[i] = b * n[i]
		var u := b * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])
		t[i * 4] = u.x
		t[i * 4 + 1] = u.y
		t[i * 4 + 2] = u.z
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TANGENT] = t

const GROSS := 2.45                   # Die Spinne im Spiel ist so viel größer als der Scan

## Vogelspinne: Körper ohne Beine, dazu ein gerade gebogenes Bein in zwei Teilen (Knie in der Mitte).
func _spinne(a: Array, ordner: String) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var bein := {}                      # Punkt -> Zweig
	var taster := {}
	var vorbild: Dictionary
	for z: Dictionary in zweige:
		var weit := Vector2(z.spitze.x, z.spitze.z).length()
		if z.wurzel.z < -0.18:                             # Taster neben dem Maul
			for i: int in z.punkte:
				if weg[i] >= z.ab:
					taster[i] = [z.wurzel, smoothstep(0.0, 0.2, (weg[i] - z.ab) / z.lang), signf(z.wurzel.x)]
		elif z.lang > 0.3 and weit > 0.3:
			print("  bein wurzel ", (z.wurzel - Vector3(0, 0, -0.06)) * GROSS)
			for i: int in z.punkte:
				if weg[i] >= z.ab + 0.012:
					bein[i] = true
			if z.wurzel.x < 0 and z.wurzel.z > 0.05:
				vorbild = z
	# Körper
	var koerper := _leer()
	var neu := {}
	for t in ix.size() / 3:
		var e := [ix[t * 3], ix[t * 3 + 1], ix[t * 3 + 2]]
		if e.all(func(i: int) -> bool: return bein.has(zu[i])):
			continue
		for i: int in e:
			if not neu.has(i):
				neu[i] = koerper.v.size()
				var g: Array = taster.get(zu[i], [Vector3.ZERO, 0.0, 0.0])
				_ecke(koerper, a, i, (v[i] - Vector3(0, 0, -0.06)) * GROSS, Basis.IDENTITY)
				var o: Vector3 = (g[0] - Vector3(0, 0, -0.06)) * GROSS
				koerper.c0.append_array([o.x, o.y, o.z, FUEHLER if g[1] > 0.0 else RUMPF])
				koerper.c1.append_array([g[1], 0.0, g[2], 0.0])
			koerper.ix.append(neu[i])
	_haare(koerper, 5200, 0.12, 0.0024, Vector3(0, 0.1, 0.9))
	_speichern(koerper, "spinne")
	# Mittellinie des Beins
	var linie := Curve3D.new()
	var d: float = vorbild.ab + 0.01
	while d < vorbild.ab + vorbild.lang:
		var m := Vector3.ZERO
		var n := 0
		for i: int in vorbild.punkte:
			if absf(weg[i] - d) < 0.028:
				m += p[i]
				n += 1
		if n > 5:
			linie.add_point(m / n)
		d += 0.03
	linie.add_point(vorbild.spitze)
	var lang := linie.get_baked_length()
	var sehne: Vector3 = (vorbild.spitze - vorbild.wurzel)
	var quer := Vector3(sehne.z, 0, -sehne.x).normalized()
	var ort := {}                       # Ecke -> [Vector3 gerade, Basis]
	for i in v.size():
		if not (bein.has(zu[i]) and vorbild.punkte.has(zu[i])):
			continue
		var s := linie.get_closest_offset(v[i])
		var y := (linie.sample_baked(minf(lang, s + 0.03)) - linie.sample_baked(maxf(0, s - 0.03))).normalized()
		var x := (quer - y * quer.dot(y)).normalized()
		var b := Basis(x, y, x.cross(y)).transposed()
		var q := b * (v[i] - linie.sample_baked(s))
		ort[i] = [Vector3(q.x, s + q.y, q.z), b]
	for teil in 2:
		var von := 0.0 if teil == 0 else lang * 0.5
		var bis := lang * 0.5 if teil == 0 else lang
		var r := 0.032                   # Runde Kappe am Knie
		var g := _leer()
		neu = {}
		for t in ix.size() / 3:
			var e := [ix[t * 3], ix[t * 3 + 1], ix[t * 3 + 2]]
			if not e.all(func(i: int) -> bool: return ort.has(i) and ort[i][0].y > von - r * 1.6 and ort[i][0].y < bis + r * 1.6):
				continue
			for i: int in e:
				if not neu.has(i):
					neu[i] = g.v.size()
					var q: Vector3 = ort[i][0]
					var ueber := maxf(0.0, maxf(von - q.y, q.y - bis if teil == 0 else 0.0)) / r
					var eng := sqrt(maxf(0.0, 1.0 - ueber * ueber))
					q.y = clampf(q.y, von - r, bis + r)
					_ecke(g, a, i, Vector3(q.x * eng * GROSS, (q.y - von) / (bis - von) - 0.5, q.z * eng * GROSS), ort[i][1])
					g.c0.append_array([0.0, 0.0, 0.0, 5.0])
					g.c1.append_array([0.0, 0.0, 0.0, 0.0])
				g.ix.append(neu[i])
		_haare(g, 900, 0.085, 0.002, Vector3(0, 0.35, 0), lang * 0.5 * GROSS)
		_speichern(g, "spinne_bein%d" % teil)
	for k: String in ["farbe", "normal"]:
		DirAccess.copy_absolute(ordner + "/" + k + ".jpg", ProjectSettings.globalize_path("res://modelle/tier_spinne_%s.jpg" % k))

## Nachtpfauenauge: Flügel schwingen am Rücken, dazu echter Pelz und Augen.
func _motte(a: Array, ordner: String) -> void:
	var bild := Image.load_from_file(ordner + "/farbe.jpg")
	for y in bild.get_height():                            # Blauer Saum vom Hintergrund des Fotografen
		for x in bild.get_width():
			var f := bild.get_pixel(x, y)
			if f.b > f.r:
				bild.set_pixel(x, y, Color(f.g * 0.98, f.g * 0.86, f.g * 0.74))
	bild.save_jpg("res://modelle/tier_motte_farbe.jpg", 0.9)
	DirAccess.copy_absolute(ordner + "/normal.jpg", ProjectSettings.globalize_path("res://modelle/tier_motte_normal.jpg"))
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var g: float = LANG.motte
	var z := _leer()
	var pelz := PackedByteArray()
	var dunkel := uv[0]
	var tief := 9.0
	for i in v.size():
		var q := v[i]
		var x := absf(q.x)
		var s := signf(q.x)
		var f := bild.get_pixelv(Vector2i(uv[i] * 1023.0))
		if f.get_luminance() < tief:
			tief = f.get_luminance()
			dunkel = uv[i]
		var o := Vector3.ZERO
		var art := RUMPF
		var w := 0.0
		if q.z < -0.045 and x < 0.1 and f.r - f.b > 0.35 and f.g > 0.35:
			art = FUEHLER
			o = Vector3(s * 0.014, 0.005, -0.045)
			w = smoothstep(0.0, 0.04, q.distance_to(o))
		elif q.z < -0.05 and x < 0.075 and q.y < 0.012:
			art = BEIN
			o = Vector3(s * 0.045, 0.0, -0.05)
			w = smoothstep(-0.05, -0.08, q.z)
		elif x > 0.045 and q.y > -0.005:
			art = SCHWINGE
			o = Vector3(s * 0.046, 0.03, 0.0)
			w = smoothstep(0.045, 0.085, x) * smoothstep(-0.005, 0.012, q.y)
		pelz.append(1 if art == RUMPF or (art == SCHWINGE and w < 0.7) else 0)
		_ecke(z, a, i, q * g, Basis.IDENTITY)
		o *= g
		z.c0.append_array([o.x, o.y, o.z, art])
		z.c1.append_array([w, 0.0 if s > 0 else PI, s, x / 0.5])
	var rest := PackedInt32Array()
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for t in ix.size() / 3:
		var e := ix.slice(t * 3, t * 3 + 3)
		if pelz[e[0]] and pelz[e[1]] and pelz[e[2]]:
			z.ix.append_array(e)
		else:
			rest.append_array(e)
	_haare(z, 3000, 0.019, 0.0017, Vector3(0, 0.0, 2.6))
	z.ix.append_array(rest)
	for o: Vector3 in [Vector3(0.015, -0.019, -0.04), Vector3(-0.0195, -0.019, -0.04)]:       # Augen
		var k := SphereMesh.new()
		k.radius = 0.0105
		k.height = 0.021
		k.radial_segments = 14
		k.rings = 8
		var b := k.get_mesh_arrays()
		var ab: int = z.v.size()
		for i in (b[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
			z.v.append((b[Mesh.ARRAY_VERTEX][i] + o) * g)
			z.n.append(b[Mesh.ARRAY_NORMAL][i])
			z.t.append_array([1.0, 0.0, 0.0, 1.0])
			z.uv.append(dunkel)
			z.c0.append_array([0.0, 0.0, 0.0, RUMPF])
			z.c1.append_array([0.0, 0.0, 0.0, 0.0])
		for i: int in b[Mesh.ARRAY_INDEX]:
			z.ix.append(ab + i)
	_speichern(z, "motte")

func _leer() -> Dictionary:
	return {"v": PackedVector3Array(), "n": PackedVector3Array(), "t": PackedFloat32Array(), "uv": PackedVector2Array(), "c0": PackedFloat32Array(), "c1": PackedFloat32Array(), "ix": PackedInt32Array()}

func _ecke(z: Dictionary, a: Array, i: int, ort: Vector3, b: Basis) -> void:
	z.v.append(ort)
	z.n.append((b * (a[Mesh.ARRAY_NORMAL][i] as Vector3)).normalized())
	var t: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
	var q := b * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])
	z.t.append_array([q.x, q.y, q.z, t[i * 4 + 3]])
	z.uv.append(a[Mesh.ARRAY_TEX_UV][i])

## Feine Haare: schmale Dreiecke in der Farbe der Haut darunter. "strecken" gleicht die Länge gestreckter Beine aus.
func _haare(z: Dictionary, menge: int, lang: float, breit: float, richtung: Vector3, strecken := 1.0) -> void:
	seed(7)
	var ecken: int = z.ix.size() / 3
	var summe := PackedFloat32Array()
	var flaeche := 0.0
	var gut := Vector3(1, strecken, 1)
	for t in ecken:
		var e0: Vector3 = z.v[z.ix[t * 3]] * gut
		flaeche += ((z.v[z.ix[t * 3 + 1]] * gut - e0) as Vector3).cross(z.v[z.ix[t * 3 + 2]] * gut - e0).length()
		summe.append(flaeche)
	for i in menge:
		var t := mini(ecken - 1, summe.bsearch(randf() * flaeche))
		var e := [z.ix[t * 3], z.ix[t * 3 + 1], z.ix[t * 3 + 2]]
		var x := randf()
		var y := randf() * (1.0 - x)
		var o: Vector3 = (z.v[e[0]] + (z.v[e[1]] - z.v[e[0]]) * x + (z.v[e[2]] - z.v[e[0]]) * y) * gut
		var n: Vector3 = z.n[e[0]]
		var r := (n + richtung + Vector3(randfn(0, 0.25), randfn(0, 0.25), randfn(0, 0.25))).normalized()
		var s := r.cross(n + Vector3(0.01, 0.02, 0.03)).normalized() * breit
		var l := lang * randf_range(0.45, 1.2)
		var b: int = z.v.size()
		for q: Vector3 in [o - s, o + s, o + r * l]:
			z.v.append(q / gut)
			z.n.append((n + r * 0.5).normalized())
			z.t.append_array([1.0, 0.0, 0.0, 1.0])
			z.uv.append(z.uv[e[0]])
			for k in 4:
				z.c0.append(z.c0[e[0] * 4 + k])
				z.c1.append(z.c1[e[0] * 4 + k])
		z.ix.append_array([b, b + 1, b + 2, b, b + 2, b + 1])

func _speichern(z: Dictionary, name_: String) -> void:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = z.v
	a[Mesh.ARRAY_NORMAL] = z.n
	a[Mesh.ARRAY_TANGENT] = z.t
	a[Mesh.ARRAY_TEX_UV] = z.uv
	a[Mesh.ARRAY_CUSTOM0] = z.c0
	a[Mesh.ARRAY_CUSTOM1] = z.c1
	a[Mesh.ARRAY_INDEX] = z.ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	ResourceSaver.save(m, "res://modelle/tier_%s.res" % name_, ResourceSaver.FLAG_COMPRESS)
	print("  gespeichert ", name_, " ", m.get_aabb(), " ", z.ix.size() / 3, " Dreiecke")
