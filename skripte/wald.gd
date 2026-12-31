class_name Wald
extends Node3D
## Der Wald rund um das Netz: Bäume mit echter Rinde, Gräser, Farne, Blumen und die Nester der Insekten.
## Hier ist alles aufrecht: y ist oben, das Netz hängt bei z = 0, davor (z < 0) liegt der tiefe Wald.
## Die Pflanzen, Steine und Rinden sind Foto-Scans von polyhaven.com (CC0).

const GRUND := -5.0
const RINDE_SHADER := "
shader_type spatial;
uniform sampler2D rinde : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rinde_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D moos : source_color, repeat_enable, filter_linear_mipmap;
void fragment() {
	vec3 a = texture(rinde, UV).rgb;
	vec3 m = texture(moos, UV * 1.3).rgb * vec3(0.62, 0.78, 0.42);
	float w = smoothstep(0.45, 0.85, COLOR.r + (a.g - 0.3) * 0.9);
	ALBEDO = mix(a, m, w) * COLOR.g;
	NORMAL_MAP = texture(rinde_n, UV).rgb;
	NORMAL_MAP_DEPTH = 1.6;
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
"

## Waldboden: Moos und Klee überwachsen die Erde
const BODEN_SHADER := "
shader_type spatial;
uniform sampler2D erde : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D erde_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D moos : source_color, repeat_enable, filter_linear_mipmap;
void fragment() {
	vec3 a = texture(erde, UV).rgb;
	vec3 m = texture(moos, UV * 1.7).rgb;
	m = mix(m, vec3(dot(m, vec3(0.4))), 0.3) * vec3(0.92, 1.22, 0.42);
	ALBEDO = mix(a * vec3(0.72, 0.78, 0.5), m, smoothstep(0.25, 0.6, COLOR.r + (0.45 - a.g) * 0.8));
	NORMAL_MAP = texture(erde_n, UV).rgb;
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
"
## Dasselbe für die Quest, siehe Sparlicht
const RINDE_SPAR := "vec3 f = texture(rinde, UV).rgb;
	vec3 m = texture(moos, UV * 1.3).rgb * vec3(0.62, 0.78, 0.42);
	f = mix(f, m, smoothstep(0.45, 0.85, COLOR.r + (f.g - 0.3) * 0.9)) * COLOR.g;"
const BODEN_SPAR := "vec3 f = texture(erde, UV).rgb;
	vec3 m = texture(moos, UV * 1.7).rgb;
	m = mix(m, vec3(dot(m, vec3(0.4))), 0.3) * vec3(0.92, 1.22, 0.42);
	f = mix(f * vec3(0.72, 0.78, 0.5), m, smoothstep(0.25, 0.6, COLOR.r + (0.45 - f.g) * 0.8));"

var _z := RandomNumberGenerator.new()
var _rausch := FastNoiseLite.new()
var _dichte := 1.0
var _kronen := []                # Wo Blätterbüschel hängen

func _ready() -> void:
	Sonne.vergessen()
	_z.seed = 11
	_rausch.frequency = 0.35
	_dichte = 0.35 if Sparlicht.an() else 1.0      # Die Quest 2 schafft weniger Pflanzen
	_boden()
	_baeume()
	_laubdach()
	_pflanzen()
	_nester()

static func stoff(name_: String, blatt := false) -> Material:
	var m := StandardMaterial3D.new()
	for e: String in ["png", "jpg"]:
		if ResourceLoader.exists("res://modelle/%s_farbe.%s" % [name_, e]):
			m.albedo_texture = load("res://modelle/%s_farbe.%s" % [name_, e])
	if Sparlicht.an():
		if blatt:
			return Sparlicht.blatt(m.albedo_texture, 0.35, true, false)
		return Sparlicht.fest(load("res://modelle/%s_normal.jpg" % name_), {"farbe": m.albedo_texture}, "vec3 f = texture(farbe, UV).rgb;", 1.0)
	m.roughness = 0.85
	m.metallic_specular = 0.3
	if blatt:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.35
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		m.emission_enabled = true                # Die Sonne scheint durch die Blätter
		m.emission_texture = m.albedo_texture
		m.emission_energy_multiplier = 0.35
	else:
		m.normal_enabled = true
		m.normal_texture = load("res://modelle/%s_normal.jpg" % name_)
	return m

## Stellt ein einzelnes Modell auf.
func _stellen(name_: String, nr: int, p: Vector3, gross: float, dreh := Vector3.ZERO, blatt := false) -> MeshInstance3D:
	return Formen.teil(self, load("res://modelle/%s_%d.res" % [name_, nr]), stoff(name_, blatt), p, dreh, Vector3.ONE * gross)

## Pflanzt viele gleiche Pflanzen auf einmal. So bleibt der Wald schnell.
func _viele(name_: String, nr: int, lagen: Array) -> void:
	_beete(load("res://modelle/%s_%d.res" % [name_, nr]), stoff(name_, true), lagen, false)

## Teilt die Pflanzen in sechs Beete: links, Mitte, rechts, vor und hinter dem Netz. Was hinter einem liegt, wird so nicht gemalt.
func _beete(mesh: Mesh, mat: Material, lagen: Array, schatten: bool) -> void:
	var beete := {}
	for l: Transform3D in lagen:
		var o := l.origin
		beete.get_or_add(Vector2i(int(o.x > 2.5) - int(o.x < -2.5), int(o.z > 0.8)), []).append(l)
	for b: Array in beete.values():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = b.size()
		for i in b.size():
			mm.set_instance_transform(i, b[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mat
		if not schatten:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)

func _hoehe(x: float, z: float) -> float:
	return GRUND + _rausch.get_noise_2d(x, z) * 0.9 + maxf(0.0, Vector2(x, z + 3.0).length() - 9.0) * 0.12

func _boden() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 30
	var g := 1.7
	for i in n + 1:
		for j in n + 1:
			var x := (i - n / 2.0) * g
			var z := (j - n / 2.0) * g - 4.0
			st.set_uv(Vector2(x, z) * 0.33)
			st.set_color(Color(0.55 + _rausch.get_noise_2d(x * 1.7 + 40.0, z * 1.7) * 0.9, 0, 0))
			st.add_vertex(Vector3(x, _hoehe(x, z), z))
	for i in n:
		for j in n:
			var a := i * (n + 1) + j
			for k: int in [a, a + n + 1, a + 1, a + 1, a + n + 1, a + n + 2]:
				st.add_index(k)
	st.generate_normals()
	st.generate_tangents()
	if Sparlicht.an():
		var spar := Sparlicht.fest(load("res://modelle/forest_ground_04_normal.jpg"), {"erde": load("res://modelle/forest_ground_04_farbe.jpg"), "moos": load("res://modelle/moss_wood_farbe.jpg")}, BODEN_SPAR, 1.0)
		spar.render_priority = 2          # Unter dem Gras sieht man wenig Boden, darum kommt er zuletzt
		Formen.teil(self, st.commit(), spar)
		return
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = BODEN_SHADER
	m.set_shader_parameter("erde", load("res://modelle/forest_ground_04_farbe.jpg"))
	m.set_shader_parameter("erde_n", load("res://modelle/forest_ground_04_normal.jpg"))
	m.set_shader_parameter("moos", load("res://modelle/moss_wood_farbe.jpg"))
	Formen.teil(self, st.commit(), m)

# ---------- Bäume ----------
## Ein Stamm oder Ast durch mehrere Punkte, mit Buckeln, Rinde und Moos auf der Oberseite.
func _stamm(st: SurfaceTool, punkte: Array, dick: float, ende: float, moos := 0.3, fein := 16, licht := 1.0) -> void:
	Sonne.stamm(punkte, dick, ende)
	var kurve := Curve3D.new()
	for i in punkte.size():
		var t: Vector3 = (punkte[mini(i + 1, punkte.size() - 1)] - punkte[maxi(i - 1, 0)]) * 0.17
		kurve.add_point(punkte[i], -t, t)
	var lang := kurve.get_baked_length()
	var ringe := clampi(int(lang / maxf(dick * 0.7, 0.12)), 5, 30)
	var u_mal := maxf(1.0, roundf(dick * 3.2))
	var start := 0
	if not st.has_meta("ecken"):
		st.set_meta("ecken", 0)
	start = st.get_meta("ecken")
	var quer := Vector3.RIGHT
	for r in ringe + 1:
		var q := float(r) / ringe
		var p := kurve.sample_baked(q * lang)
		var vor := (kurve.sample_baked(minf(lang, q * lang + 0.05)) - kurve.sample_baked(maxf(0.0, q * lang - 0.05))).normalized()
		quer = (quer - vor * quer.dot(vor)).normalized() if absf(quer.dot(vor)) < 0.95 else vor.cross(Vector3.FORWARD).normalized()
		var hoch := vor.cross(quer)
		for i in fein + 1:
			var a := TAU * i / fein
			var aus := quer * cos(a) + hoch * sin(a)
			var d := lerpf(dick, ende, pow(q, 0.8))
			var buckel := 1.0 + _rausch.get_noise_3dv((p + aus * d) * 3.0) * 0.34 + 0.05 * sin(a * 5.0 + q * 4.0)
			st.set_uv(Vector2(u_mal * i / fein, q * lang / (TAU * dick) * u_mal))
			st.set_normal(aus)
			st.set_color(Color(moos + aus.y * 0.45 + _rausch.get_noise_3dv(p * 2.0 + aus) * 0.5, licht, 0))
			st.add_vertex(p + aus * d * buckel)
	for r in ringe:
		for i in fein:
			var a := start + r * (fein + 1) + i
			for k: int in [a, a + 1, a + fein + 1, a + 1, a + fein + 2, a + fein + 1]:
				st.add_index(k)
	st.set_meta("ecken", start + (ringe + 1) * (fein + 1))

func _baeume() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var zweige := []
	# Zwischen diesen beiden alten Bäumen hängt das Netz
	for s: float in [-1.0, 1.0]:
		_stamm(st, [Vector3(s * 5.5, GRUND - 0.6, 0.3), Vector3(s * 5.2, -2.6, 0.1), Vector3(s * 5.05, 0.2, -0.1), Vector3(s * 5.3, 3.4, 0.1), Vector3(s * 6.0, 8.5, 0.4), Vector3(s * 6.8, 13.5, 0.2)], 0.95, 0.3, 0.32, 24)
		for j in 7:
			_kronen.append([Vector3(s * 6.4, 8.0 + j * 0.8, 0.3) + _kreis(j * 2.4, 2.4 - j * 0.15), 1.9])
		for j in 6:                                # Wurzeln
			var w := TAU * j / 6.0 + 0.4
			var o := Vector3(s * 5.45, GRUND, 0.3)
			_stamm(st, [o + _kreis(w, 0.35) + Vector3(0, 1.3, 0), o + _kreis(w, 0.95) + Vector3(0, 0.45, 0), o + _kreis(w + 0.2, 2.0) + Vector3(0, 0.05, 0), o + _kreis(w + 0.35, 3.0) + Vector3(0, -0.35, 0)], 0.36, 0.09, 0.5, 10)
		_stamm(st, [Vector3(s * 5.25, 3.0, 0), Vector3(s * 3.4, 4.35, -0.15), Vector3(s * 1.4, 4.75, 0.05), Vector3(s * -0.6, 5.1, 0.2)], 0.34, 0.07, 0.45, 12)
		_stamm(st, [Vector3(s * 5.2, -2.8, 0), Vector3(s * 3.6, -4.1, 0.1), Vector3(s * 1.6, -4.55, -0.05), Vector3(s * -0.4, -4.75, 0)], 0.26, 0.06, 0.6, 10)
		for q: float in [0.25, 0.5, 0.75, 1.0]:
			zweige.append([Vector3(s * lerpf(4.6, 0.4, q), lerpf(3.7, 4.95, q), 0.0), Vector3(s * 0.3, 0.9 if q > 0.4 else -0.6, 0.5 if q < 0.6 else -0.6)])
	# Äste im Wald: für die Startseite, das Wespennest und die Motte
	_stamm(st, [Vector3(-5.4, -1.7, -3.4), Vector3(-2.6, -0.98, -2.8), Vector3(0.2, -0.8, -2.6), Vector3(2.4, -0.95, -2.7), Vector3(4.6, -0.5, -3.3)], 0.24, 0.1, 0.55, 14)
	_stamm(st, [Vector3(6.4, 1.6, -6.4), Vector3(4.6, 2.5, -5.7), Vector3(2.9, 2.75, -5.2), Vector3(1.4, 2.7, -5.4)], 0.22, 0.05, 0.4, 10)
	_stamm(st, [Vector3(-3.3, GRUND - 0.5, -5.9), Vector3(-3.0, -1.0, -5.7), Vector3(-3.2, 2.6, -5.9), Vector3(-2.8, 8.0, -6.4), Vector3(-2.6, 13.0, -6.6)], 0.55, 0.2, 0.3, 16)
	for j in 6:
		_kronen.append([Vector3(-2.7, 8.2 + j * 0.9, -6.5) + _kreis(j * 2.4, 2.0), 1.8])
	for i in 5:
		zweige.append([Vector3(1.6 + i * 0.8, 2.75, -5.3), Vector3(_z.randf_range(-0.5, 0.5), 0.8, _z.randf_range(-0.6, 0.6))])
	# Der tiefe Wald
	var orte := [Vector2(-8.6, -4.6), Vector2(8.4, -5.4), Vector2(-6.2, -9.0), Vector2(6.0, -10.2), Vector2(-1.6, -11.4), Vector2(2.4, -13.0), Vector2(-10.5, -11.0), Vector2(11.0, -12.0), Vector2(-4.4, -14.5),
		Vector2(-8.8, 3.4), Vector2(8.8, 3.8), Vector2(-4.8, 7.6), Vector2(4.4, 8.2), Vector2(0.4, 10.5)]
	for o: Vector2 in orte:
		var d := _z.randf_range(0.4, 0.8)
		var s := Vector3(_z.randf_range(-0.9, 0.9), 0, _z.randf_range(-0.5, 0.5))
		var f := Vector3(o.x, GRUND - 0.5, o.y)
		_stamm(st, [f, f + s * 0.3 + Vector3(0, 4, 0), f + s + Vector3(0, 8.5, 0), f + s * 1.5 + Vector3(0, 17, 0)], d, d * 0.25, 0.25, 12)
		for j in 7:
			_kronen.append([f + s + Vector3(0, 8.5 + j * 1.15, 0) + _kreis(j * 2.4 + d * 9.0, 2.6 - j * 0.2), _z.randf_range(1.7, 2.4)])
		for j in 3:
			var w := _z.randf() * TAU
			var an := f + s * (0.5 + j * 0.2) + Vector3(0, 5.5 + j * 1.5, 0)
			_stamm(st, [an, an + _kreis(w, 1.3) + Vector3(0, 0.7, 0), an + _kreis(w + 0.3, 2.6) + Vector3(0, 0.9, 0)], d * 0.3, 0.04, 0.4, 7)
			zweige.append([an + _kreis(w + 0.3, 2.5) + Vector3(0, 0.9, 0), _kreis(w, 0.7) + Vector3(0, 0.5, 0)])
			_kronen.append([an + _kreis(w + 0.3, 2.7) + Vector3(0, 0.9, 0), 0.95])
	st.generate_tangents()
	var m := ShaderMaterial.new()
	if Sparlicht.an():
		m = Sparlicht.fest(load("res://modelle/bark_brown_02_normal.jpg"), {"rinde": load("res://modelle/bark_brown_02_farbe.jpg"), "moos": load("res://modelle/moss_wood_farbe.jpg")}, RINDE_SPAR, 1.6)
	else:
		m.shader = Shader.new()
		m.shader.code = RINDE_SHADER
		m.set_shader_parameter("rinde", load("res://modelle/bark_brown_02_farbe.jpg"))
		m.set_shader_parameter("rinde_n", load("res://modelle/bark_brown_02_normal.jpg"))
		m.set_shader_parameter("moos", load("res://modelle/moss_wood_farbe.jpg"))
	Formen.teil(self, st.commit(), m)
	# Belaubte Zweige
	var laub := [[], []]
	for i in zweige.size():
		var hin: Vector3 = zweige[i][1].normalized()
		var b := Basis(Quaternion(Vector3.UP, hin)) * Basis(Vector3.UP, _z.randf() * TAU)
		laub[i % 2].append(Transform3D(b.scaled(Vector3.ONE * _z.randf_range(5.0, 8.0)), zweige[i][0]))
	_viele("periwinkle_plant", 4, laub[0])
	_viele("periwinkle_plant", 1, laub[1])

## Ein Büschel aus geknickten Blättern, Halbmesser 1. Ohne durchsichtige Bilder, das ist schnell.
func _bueschel(blaetter: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in blaetter:
		var aus := Vector3(_z.randfn(0, 1), _z.randfn(0, 0.8), _z.randfn(0, 1)).normalized()
		var o := aus * sqrt(_z.randf_range(0.12, 1.0))
		var vor := (aus + Vector3(_z.randfn(0, 0.7), _z.randfn(-0.35, 0.5), _z.randfn(0, 0.7))).normalized()
		var quer := vor.cross(Vector3.UP + aus * 0.3).normalized()
		var hoch := quer.cross(vor)
		var l := _z.randf_range(0.26, 0.42)
		var b := l * 0.27
		var hell := clampf(_z.randf() * 0.6 + o.y * 0.35 + 0.15, 0.0, 1.0)      # Oben scheint die Sonne drauf
		var f := Color(0.62, 0.66, 0.60).lerp(Color(1.25, 1.12, 0.95), hell)
		# Zwei Blattfotos aus dem Immergrün: Stiel und Spitze im Bild
		var stiel: Vector2 = [Vector2(0.321, 0.964), Vector2(0.609, 0.966)][i % 2]
		var spitze: Vector2 = [Vector2(0.606, 0.806), Vector2(0.872, 0.802)][i % 2]
		var seite := (spitze - stiel).orthogonal().normalized() * 0.044
		var uv := [stiel, stiel.lerp(spitze, 0.3) + seite, stiel.lerp(spitze, 0.7) + seite * 0.95, spitze, stiel.lerp(spitze, 0.7) - seite * 0.95, stiel.lerp(spitze, 0.3) - seite]
		var p := [o, o + vor * l * 0.3 + quer * b + hoch * b * 0.35, o + vor * l * 0.7 + quer * b * 0.75 + hoch * b * 0.2, o + vor * l - hoch * l * 0.08, o + vor * l * 0.7 - quer * b * 0.75 + hoch * b * 0.2, o + vor * l * 0.3 - quer * b + hoch * b * 0.35]
		for j in 6:
			st.set_color(f)
			st.set_uv(uv[j])
			st.set_normal((hoch * 0.6 + aus * 0.7 + Vector3(0, 0.4, 0)).normalized())
			st.add_vertex(p[j])
		for k: int in [0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5]:
			st.add_index(i * 6 + k)
	return st.commit()

## Kronen über den Bäumen und Büsche als grüner Rand um den Wald.
func _laubdach() -> void:
	for i in 44:
		var w := TAU * i / 44.0
		var p := _kreis(w, 17.0 + 3.0 * sin(i * 2.7)) + Vector3(0, 0, -4)
		_kronen.append([p + Vector3(0, _hoehe(p.x, p.z) + 1.4 + 1.6 * absf(sin(i * 1.9)), 0), 3.6 + sin(i * 4.1)])
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://modelle/periwinkle_plant_farbe.png")
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.roughness = 0.8
	m.metallic_specular = 0.2
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = 0.25
	var laub: Material = Sparlicht.blatt(m.albedo_texture, 0.25, false, true) if Sparlicht.an() else m
	for t in 2:
		var mesh := _bueschel(int(130 * _dichte))
		var lagen := []
		for i in range(t, _kronen.size(), 2):
			var k: Array = _kronen[i]
			lagen.append(Transform3D(Basis(Vector3.UP, _z.randf() * TAU).scaled(Vector3(1, 0.8, 1) * float(k[1])), k[0]))
		_beete(mesh, laub, lagen, true)

static func _kreis(a: float, r: float) -> Vector3:
	return Vector3(cos(a) * r, 0, sin(a) * r)

# ---------- Pflanzen ----------
## Zufällige Plätze auf dem Waldboden in einem Rechteck.
func _wiese(menge: int, gross_von: float, gross_bis: float, x := 8.5, z_von := -10.0, z_bis := 5.0) -> Array:
	var l := []
	for i in int(ceil(menge * _dichte)):
		var p := Vector2(_z.randf_range(-x, x), _z.randf_range(z_von, z_bis))
		var b := Basis.from_euler(Vector3(_z.randf_range(-0.12, 0.12), _z.randf() * TAU, _z.randf_range(-0.12, 0.12)))
		var gross := _z.randf_range(gross_von, gross_bis)
		if p.x > -0.8 and p.x < 2.7 and p.y > -0.5 and p.y < 2.2:      # Freie Sicht aus den Nestern am Boden
			continue
		l.append(Transform3D(b.scaled(Vector3.ONE * gross), Vector3(p.x, _hoehe(p.x, p.y) - 0.04, p.y)))
	return l

func _pflanzen() -> void:
	# Hier ist man so klein wie ein Insekt: Halme sind so hoch wie Bäume
	_viele("grass_medium_01", 3, _wiese(70, 7.0, 13.0))
	_viele("grass_medium_01", 4, _wiese(60, 7.0, 12.0))
	_viele("grass_medium_01", 5, _wiese(60, 7.0, 13.0))
	_viele("grass_medium_01", 0, _wiese(45, 9.0, 14.0, 6.5, -7.0, 2.0))
	_viele("grass_medium_02", 0, _wiese(30, 9.0, 14.0))
	_viele("grass_medium_02", 2, _wiese(14, 7.0, 10.0))
	_viele("fern_02", 2, _wiese(16, 4.0, 6.5))
	_viele("fern_02", 3, _wiese(14, 4.0, 6.5))
	_viele("fern_02", 1, _wiese(5, 4.0, 5.5, 6.0, -6.0, -2.0))
	_viele("celandine_01", 0, _wiese(14, 7.0, 11.0, 6.0, -6.0, 0.5))
	_viele("celandine_01", 1, _wiese(14, 7.0, 11.0, 6.0, -6.0, 0.5))
	_viele("dandelion_01", 2, _wiese(8, 11.0, 16.0, 5.0, -6.0, 0.0))
	_viele("periwinkle_plant", 0, _wiese(9, 7.0, 12.0, 5.5, -6.0, 0.0))
	_viele("shrub_sorrel_01", 1, _wiese(16, 14.0, 24.0, 5.0, -5.0, 1.5))
	_viele("nettle_plant", 4, _wiese(8, 11.0, 17.0, 7.0, -8.0, -1.0))
	# Farne und Kräuter wachsen auch auf den bemoosten Stämmen neben dem Netz
	var auf := []
	for p: Vector3 in [Vector3(-4.75, -1.9, 0.35), Vector3(4.7, 0.9, 0.3), Vector3(4.65, -2.6, -0.4), Vector3(-4.8, 2.5, -0.3), Vector3(-3.3, 4.55, 0), Vector3(2.6, -4.2, 0)]:
		auf.append(Transform3D(Basis.from_euler(Vector3(0, _z.randf() * TAU, signf(p.x) * 0.7)).scaled(Vector3.ONE * _z.randf_range(1.5, 2.3)), p))
	_viele("fern_02", 3, auf)
	for p: Array in [[0, Vector3(-6.4, GRUND, -2.6), 0.9], [3, Vector3(6.6, GRUND, -1.8), 0.8], [4, Vector3(1.5, GRUND - 0.2, -7.5), 0.9]]:
		_stellen("rock_moss_set_01", p[0], p[1] + Vector3(0, -0.3, 0), p[2], Vector3(0, p[0] * 1.3, 0))
	_stellen("tree_stump_01", 0, Vector3(-1.6, _hoehe(-1.6, -3.6) - 0.1, -3.6), 1.5, Vector3(0, 0.8, 0))
	_stellen("dead_tree_trunk_02", 0, Vector3(2.4, _hoehe(2.4, -2.2) - 0.15, -2.2), 1.25, Vector3(0, 0.35, 0))
	_stellen("root_cluster_01", 0, Vector3(-5.2, GRUND - 0.1, 1.4), 1.0, Vector3(0, 1.0, 0))
	for p: Array in [[1, Vector3(0.6, GRUND, -5.2), 2.4], [2, Vector3(-3.6, GRUND, -1.4), 2.0], [2, Vector3(4.6, GRUND, -4.4), 2.2]]:
		_stellen("dry_branches_medium_01", p[0], p[1] + Vector3(0, 0.15, 0), p[2], Vector3(0.1, p[1].x * 2.0, 0.1))

# ---------- Nester ----------
static func nest_ort(art: String) -> Vector3:
	var p: Vector3 = Regeln.NESTER[art]
	return Vector3(p.x, -p.z, p.y - Regeln.BODEN)

func _nester() -> void:
	var stoffe := {
		"loch": Formen.stoff(Color("060403")), "rand": Bau.panzer(Color("6e4a2c"), 0.9, 1.0), "mehl": Bau.panzer(Color("a9814f"), 1.0, 0.6),
		"papier": Bau.panzer(Color("a79a86"), 0.95, 0.7), "streifen": Bau.panzer(Color("6f6353"), 0.95, 0.6), "seide": Kokon.seide(), "ei": Formen.stoff(Color("dfe6b4")),
		"erde": Bau.panzer(Color("8a6440"), 1.0, 0.8), "eichel": Bau.panzer(Color("a8743a"), 0.35, 0.3),
	}
	stoffe["loch"].shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var b := Bau.new(70)
	# Ameisen: Loch im morschen Stamm, davor das ausgenagte Holzmehl
	var a := nest_ort("ameise") + Vector3(-0.02, 0, 0.05)
	b.kugel("loch", a, Vector3(0.14, 0.24, 0.2), Vector3(0, 0, 0.15), 14)
	for i in 14:
		var w := TAU * i / 14.0
		b.kugel("rand", a + Vector3(0.02, sin(w) * 0.27, cos(w) * 0.23), Vector3(0.09, 0.07, 0.07) * _z.randf_range(0.8, 1.3), Vector3.ZERO, 8)
	for i in 60:
		b.kugel("mehl", a + Vector3(0.14 + _z.randf() * 0.12, -0.3 - _z.randf() * 0.3, _z.randf_range(-0.22, 0.22)), Vector3.ONE * _z.randf_range(0.012, 0.035), Vector3.ZERO, 5)
	# Hundertfüßer: Spalt unter loser Rinde
	var h := nest_ort("hundertfuesser") + Vector3(0.05, 0, 0.05)
	b.kugel("loch", h, Vector3(0.12, 0.13, 0.36), Vector3(0.2, 0, 0), 14)
	for i in 7:
		b.stab("rand", h + Vector3(-0.05, 0.36, -0.3 + i * 0.1), h + Vector3(-0.2 - 0.03 * sin(i * 2.0), -0.02 + 0.05 * sin(i * 3.0), -0.3 + i * 0.1), 0.07, 0.03, 6)
	# Wanze: Eier auf der Unterseite der Blätter
	var w_ := nest_ort("wanze")
	for i in 19:
		var r := sqrt(i / 19.0) * 0.13
		b.kugel("ei", w_ + _kreis(i * 2.4, r) + Vector3(0, 0.12, 0), Vector3(0.022, 0.032, 0.022), Vector3.ZERO, 8)
	# Wespen: graues Papiernest mit Einflugloch
	var n := nest_ort("wespe") + Vector3(0, 0.45, -1.5)
	b.stab("papier", n + Vector3(0, 1.15, 0), n + Vector3(0, 0.55, 0), 0.09, 0.2, 10)
	b.kugel("loch", n + Vector3(0.19, -0.3, 0.44), Vector3(0.1, 0.1, 0.09), Vector3.ZERO, 12)
	_stellen("tier_nest", 0, n + Vector3(0, 0.1, 0), 1.75, Vector3(PI, PI, 0))      # Echtes Nest, das Einflugloch zeigt zum Netz
	# Motte: Kokons an der Rinde
	var m := nest_ort("motte") + Vector3(0, 0, -1.42)
	for i in 4:
		var o := m + Vector3(-0.3 + i * 0.2, 0.3 * sin(i * 2.2), 0)
		b.kugel("seide", o, Vector3(0.085, 0.19, 0.085), Vector3(0.1, 0, 0.3 * sin(i * 3.0)), 12)
		if i == 1:
			b.kugel("loch", o + Vector3(0, -0.15, 0.03), Vector3(0.05, 0.05, 0.05), Vector3.ZERO, 8)
	# Walker: ausgefranstes Loch im rechten Stamm
	var k := nest_ort("walker") + Vector3(0.14, 0, 0)
	b.kugel("loch", k, Vector3(0.14, 0.2, 0.17), Vector3.ZERO, 14)
	for i in 16:
		var w2 := TAU * i / 16.0
		b.kugel("rand", k + Vector3(0.0, sin(w2) * 0.23, cos(w2) * 0.2), Vector3(0.09, 0.07, 0.07) * _z.randf_range(0.8, 1.3), Vector3.ZERO, 8)
	# Minotaurus: Erdhaufen mit tiefem Gang
	var e := nest_ort("minotaurus") + Vector3(0, -0.12, 0)
	b.kugel("erde", e + Vector3(0, -0.42, 0), Vector3(0.42, 0.52, 0.42), Vector3.ZERO, 14)
	for i in 90:
		var r2 := 0.17 + 0.2 * sqrt(_z.randf())
		b.kugel("erde", e + _kreis(_z.randf() * TAU, r2) + Vector3(0, 0.12 - (r2 - 0.17) * 0.75, 0), Vector3.ONE * _z.randf_range(0.03, 0.07), Vector3.ZERO, 6)
	b.kugel("loch", e + Vector3(0, 0.06, 0), Vector3(0.17, 0.08, 0.17), Vector3.ZERO, 14)
	# Eichelbohrer: Eicheln, eine davon mit Bohrloch
	var c := nest_ort("eichelbohrer")
	b.stab("rand", c + Vector3(-1.15, 0.8, 0), c + Vector3(0.45, 0.42, 0), 0.05, 0.015, 8)
	for i in 5:
		var o2 := c + Vector3(-0.3 + i * 0.15, 0.22 + 0.07 * sin(i * 2.3), 0.05 * sin(i * 4.0))
		b.stab("rand", o2, Vector3(o2.x, c.y + 0.42 - (o2.x - c.x - 0.45) * 0.24, c.z), 0.012, 0.012, 5)
		b.kugel("eichel", o2, Vector3(0.062, 0.1, 0.062), Vector3(0, 0, 0.3 * sin(i * 3.0)), 12)
		b.kugel("rand", o2 + Vector3(0, 0.07, 0), Vector3(0.072, 0.045, 0.072), Vector3.ZERO, 10)
		if i == 2:
			b.kugel("loch", o2 + Vector3(0, -0.02, 0.055), Vector3(0.018, 0.018, 0.012), Vector3.ZERO, 8)
	Bau.zeigen(self, b.fertig(), stoffe)
	var blatt := []
	for i in 5:
		blatt.append(Transform3D(Basis.from_euler(Vector3(_z.randf_range(-0.8, 0.8), i * 1.3, _z.randf_range(-0.8, 0.8))).scaled(Vector3.ONE * 4.0), w_ + Vector3(0, -0.25, -0.1)))
	for i in 6:
		blatt.append(Transform3D(Basis.from_euler(Vector3(_z.randf_range(-0.6, 0.6), i * 1.1, _z.randf_range(-0.6, 0.6))).scaled(Vector3.ONE * 3.4), c + Vector3(-0.35 + i * 0.14, 0.12, -0.18)))
	_viele("periwinkle_plant", 1, blatt)
	# Heuschrecke: ein dichtes Grasbüschel am unteren Netzrand
	var gras := []
	for i in 9:
		gras.append(Transform3D(Basis.from_euler(Vector3(_z.randf_range(-0.3, 0.3), i * 0.9, _z.randf_range(-0.4, 0.4))).scaled(Vector3.ONE * _z.randf_range(3.0, 4.2)), nest_ort("heuschrecke") + Vector3(_z.randf_range(-0.4, 0.4), -0.75, _z.randf_range(-0.25, 0.2))))
	# Sandlaufkäfer: ein lockeres Grasbüschel am Wegrand
	for i in 6:
		gras.append(Transform3D(Basis.from_euler(Vector3(_z.randf_range(-0.3, 0.3), i * 1.1, _z.randf_range(-0.4, 0.4))).scaled(Vector3.ONE * _z.randf_range(2.4, 3.4)), nest_ort("sandlaeufer") + Vector3(_z.randf_range(-0.35, 0.35), -0.65, _z.randf_range(-0.25, 0.1))))
	_viele("grass_medium_01", 5, gras)
