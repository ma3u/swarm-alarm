extends SceneTree
## Wickelt jedes gescannte Insekt in Spinnenseide ein und speichert modelle/kokon_*.res.
## Aufruf:  godot --headless --path . -s werkzeug/kokons_bauen.gd   danach einmal  godot --headless --path . --import

const RINGE := 44
const FEIN := 40
const FREI := {"sandlaeufer": 0.045, "minotaurus": 0.08, "eichelbohrer": 0.02, "wanze": 0.035, "motte": 0.03, "heuschrecke": 0.03, "walker": 0.03}      # Hier schaut mehr heraus
const HALS_DAZU := 0.012          # So weit reicht die Seide über den Hals

func _init() -> void:
	_bilder()
	for art: String in Regeln.ARTEN:
		_wickeln(art)
	quit()

## Tausende Fäden kreuz und quer, an den Rändern nahtlos.
func _bilder() -> void:
	var n := 512
	var h := PackedFloat32Array()
	h.resize(n * n)
	var z := RandomNumberGenerator.new()
	z.seed = 4
	for i in 620:
		var w := z.randfn(0.0, 0.16) + (0.55 if i % 7 == 0 else (-0.5 if i % 7 == 1 else 0.0))      # Meist rund um den Körper
		var p := Vector2(z.randf(), z.randf()) * n
		var v := Vector2(cos(w), sin(w))
		var bogen := z.randfn(0.0, 0.0012)
		var hell := z.randf_range(0.35, 1.0)
		var dick := z.randf_range(0.7, 1.9)
		for j in int(z.randf_range(160, 620)):
			for q in range(-2, 3):
				var o := p + v.orthogonal() * q
				var k := posmod(int(o.x), n) + posmod(int(o.y), n) * n
				h[k] = maxf(h[k] * 0.995, hell * maxf(0.0, 1.0 - absf(q) / (dick + 0.4)))
			p += v
			v = v.rotated(bogen)
	var farbe := Image.create(n, n, false, Image.FORMAT_RGB8)
	var hoch := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for i in n * n:
		var t := h[i]
		var c := Color(0.25, 0.19, 0.13).lerp(Color(0.43, 0.39, 0.32), smoothstep(0.0, 0.3, t)).lerp(Color(0.66, 0.64, 0.58), smoothstep(0.3, 1.0, t))
		farbe.set_pixel(i % n, i / n, c)
		hoch.set_pixel(i % n, i / n, Color(t, t, t))
	hoch.bump_map_to_normal_map(5.0)
	hoch.convert(Image.FORMAT_RGB8)
	farbe.save_jpg("res://modelle/kokon_farbe.jpg", 0.88)
	hoch.save_jpg("res://modelle/kokon_normal.jpg", 0.9)

func _wickeln(art: String) -> void:
	var tier: ArrayMesh = load("res://modelle/tier_%s.res" % art)
	var a := tier.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c0: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM0]
	var hals: float = TierScan.HALS[art]
	var vorn: float = hals - HALS_DAZU + FREI.get(art, 0.0)
	var hinten := -INF
	var rumpf := PackedVector3Array()
	for i in v.size():
		var teil := int(c0[i * 4 + 3] + 0.5)
		if teil == 0 or (teil == 4 and v[i].y > -0.04) :
			rumpf.append(v[i])
			hinten = maxf(hinten, v[i].z)
	var lang := hinten - vorn
	# Mitte und Umriss des Körpers in jeder Scheibe
	var mitte := []
	var weit := []
	for r in RINGE + 1:
		var z := vorn + lang * r / RINGE
		var box := Rect2()
		var da := false
		var rand := PackedFloat32Array()
		rand.resize(FEIN)
		for p in rumpf:
			if absf(p.z - z) < lang / RINGE * 1.2:
				box = box.expand(Vector2(p.x, p.y)) if da else Rect2(p.x, p.y, 0, 0)
				da = true
		var m: Vector2 = box.get_center() if da else (mitte[-1] if mitte else Vector2(0, 0.05))
		m.x *= 0.3
		for p in rumpf:
			if absf(p.z - z) < lang / RINGE * 1.2:
				var d: Vector2 = Vector2(p.x, p.y) - m
				var k := posmod(roundi(d.angle() / TAU * FEIN), FEIN)
				for q in range(-2, 3):
					rand[posmod(k + q, FEIN)] = maxf(rand[posmod(k + q, FEIN)], d.length() * (1.0 - absf(q) * 0.03))
		# Was weit absteht (Beine, Flügel), bindet die Seide an den Körper
		var schnitt := 0.0
		for g in rand:
			schnitt += g / FEIN
		for k in FEIN:
			rand[k] = minf(rand[k], schnitt * 1.18)
		mitte.append(m)
		weit.append(rand)
	for _i in 9:                               # Stramme Seide glättet alle Dellen
		var neu_m := mitte.duplicate()
		var neu := []
		for r in RINGE + 1:
			var rand := PackedFloat32Array()
			rand.resize(FEIN)
			for k in FEIN:
				var s := 0.0
				for q: Array in [[0, 0, 2.0], [1, 0, 1.0], [-1, 0, 1.0], [0, 1, 1.0], [0, -1, 1.0]]:
					s += weit[clampi(r + q[0], 0, RINGE)][posmod(k + q[1], FEIN)] * q[2]
				rand[k] = maxf(s / 6.0, weit[r][k] * 0.86)
			neu.append(rand)
			neu_m[r] = (mitte[maxi(0, r - 1)] + mitte[r] * 2.0 + mitte[mini(RINGE, r + 1)]) / 4.0
		weit = neu
		mitte = neu_m
	var hals_dick := 0.0
	for k in FEIN:
		hals_dick += weit[2][k] / FEIN
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var zuf := RandomNumberGenerator.new()
	zuf.seed = art.hash()
	var fest := FastNoiseLite.new()
	fest.seed = 3
	fest.frequency = 9.0
	for r in RINGE + 1:
		var t := float(r) / RINGE
		var z := vorn + lang * t + 0.03 * smoothstep(0.85, 1.0, t)
		for k in FEIN + 1:
			var w := TAU * k / FEIN
			var g: float = weit[r][k % FEIN]
			g = maxf(g, 0.03) + 0.006
			g += 0.006 * fest.get_noise_3d(cos(w) * 0.12, sin(w) * 0.12, z * 1.4)
			# Drei Beinpaare liegen angelegt unter der Seide
			var rippe := 0.0
			if t > 0.06 and t < 0.80:
				for b in 3:
					var ort := (-0.62 + b * 0.36) + (t - 0.4) * (0.9 - b * 0.35)
					for seite: float in [1.0, -1.0]:
						var x := wrapf(w - (PI / 2 - seite * (PI / 2 - ort)), -PI, PI)
						rippe = maxf(rippe, exp(-pow(x / 0.12, 2.0)) * smoothstep(0.06, 0.16, t) * smoothstep(0.80, 0.62 - b * 0.06, t))
			g += rippe * 0.02
			var zu := smoothstep(0.0, 0.05, t) * 0.12 + 0.88      # Am Hals eng gebunden
			g *= zu * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (t - 0.86) / 0.14), 2.2)) + 0.004)
			if r == 0:                               # Kragen schließt am Hals ab
				g = minf(g, hals_dick) * 0.55
			var p: Vector2 = mitte[r] + Vector2(cos(w), sin(w)) * g
			var falte := 1.0 - 0.28 * exp(-pow((rippe - 0.45) / 0.22, 2.0)) - 0.35 * (1.0 - smoothstep(0.0, 0.07, t)) - 0.15 * smoothstep(0.9, 1.0, t)
			st.set_color(Color(falte, falte, falte))
			st.set_uv(Vector2(float(k) / FEIN, t * lang * 1.9))
			st.add_vertex(Vector3(p.x, p.y, z))
	for r in RINGE:
		for k in FEIN:
			var o := r * (FEIN + 1) + k
			for q: int in [o, o + FEIN + 1, o + 1, o + 1, o + FEIN + 1, o + FEIN + 2]:
				st.add_index(q)
	# Ein paar grobe Fäden: über den Hals, um den Körper und lose Enden
	st.generate_normals()
	st.generate_tangents()
	var fertig := st.commit()
	# Der Kopf: nur die Dreiecke vor dem Kragen
	var alt: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var wohin := {}
	var idx := PackedInt32Array()
	for i in range(0, alt.size(), 3):
		var gut := true
		for j in 3:
			var e := alt[i + j]
			var teil := int(c0[e * 4 + 3] + 0.5)
			gut = gut and v[e].z < vorn + 0.05 and teil in [0, 2, 4]
		if gut:
			for j in 3:
				var e := alt[i + j]
				if not wohin.has(e):
					wohin[e] = wohin.size()
				idx.append(wohin[e])
	var neu := []
	neu.resize(Mesh.ARRAY_MAX)
	for q in Mesh.ARRAY_MAX:
		if a[q] == null or q == Mesh.ARRAY_INDEX:
			continue
		var je: int = a[q].size() / v.size()
		var ziel: Variant = a[q].slice(0, 0)
		for e: int in wohin:
			ziel.append_array(a[q].slice(e * je, (e + 1) * je))
		neu[q] = ziel
	neu[Mesh.ARRAY_INDEX] = idx
	var maske := (Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	fertig.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, neu, [], {}, tier.surface_get_format(0) & maske)
	ResourceSaver.save(fertig, "res://modelle/kokon_%s.res" % art, ResourceSaver.FLAG_COMPRESS)
	print(art, ": Seide ", RINGE * FEIN * 2, ", Kopf ", idx.size() / 3, " Dreiecke, Länge ", snappedf(lang, 0.01))
