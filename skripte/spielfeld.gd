class_name Spielfeld
extends Node3D
## Der düstere Riesenwald: Spinnennetz am Boden, Leckerbissen, eingesponnene Beute und alle Effekte.

const BODEN_SHADER := "
shader_type spatial;
render_mode unshaded, cull_back;
varying vec3 welt;
float zufall(vec2 p) { return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(zufall(i), zufall(i + vec2(1, 0)), f.x), mix(zufall(i + vec2(0, 1)), zufall(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = length(welt.xz);
	float licht = 0.08 + 1.35 * exp(-r * r / 9.0);       // Hell ist es nur in der Mitte
	float w = atan(welt.x, welt.z) / 6.2831853 * 26.0;
	float f = fract(w);
	float speiche = min(f, 1.0 - f) * 6.2831853 / 26.0 * r;
	float durchhang = r + 0.10 * sin(3.14159 * f) * (0.3 + r * 0.25);
	float g = fract(durchhang / 0.36);
	float quer = min(g, 1.0 - g) * 0.36;
	float dicke = 0.005 + 0.002 * r;
	float netz = 1.0 - smoothstep(6.9, 7.3, r);
	float faden = netz * max(1.0 - smoothstep(dicke * 0.5, dicke * 1.6, speiche), 0.85 * (1.0 - smoothstep(dicke * 0.4, dicke * 1.4, quer)));
	// Der Waldboden liegt tief unter dem Netz. Der Blick geht durch die Maschen hindurch.
	vec3 blick = normalize(welt - (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
	vec2 unten = welt.xz + blick.xz * min(2.4 / max(0.05, -blick.y), 9.0);
	float n = rauschen(unten * 1.6) * 0.6 + rauschen(unten * 5.5) * 0.4;
	float ru = length(unten);
	vec3 erde = mix(vec3(0.012, 0.03, 0.012), vec3(0.09, 0.14, 0.045), n * n) * (0.30 + 2.2 * exp(-ru * ru / 9.0) + 2.4 * exp(-r * r / 8.0));
	float tau = pow(rauschen(welt.xz * 16.0 + TIME * 0.25), 5.0);
	vec3 seide = mix(vec3(0.60, 0.66, 0.56), vec3(1.0, 1.0, 0.86), tau) * (licht * 0.85 + 0.05 + tau * 0.35);
	ALBEDO = mix(erde, seide, faden * 0.92);
}
"
const LICHT_SHADER := "
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
void fragment() {
	float rand = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 2.0);
	ALBEDO = vec3(0.55, 0.85, 0.45) * rand * smoothstep(1.0, 0.15, UV.y * 2.0) * 0.2;
}
"
const FUTTER_FARBEN := [Color("ff7fb8"), Color("ffb01e"), Color("d9342b"), Color("ffd23c"), Color("ff2f45")]

var _happen: Array[Node3D] = []
var _zucken := PackedFloat32Array([0, 0, 0, 0, 0])
var _reste := Regeln.volles_futter()
var _uhr := 0.0
var _funken_mesh := Formen.kugel(0.018, 6)
var _klebnetz_mesh: ArrayMesh
var _linien := {}
var _wolken := []          # [Ort, Restzeit]

func _ready() -> void:
	var u := Environment.new()
	u.background_mode = Environment.BG_COLOR
	u.background_color = Color(0.012, 0.045, 0.022)
	u.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	u.ambient_light_color = Color(0.68, 0.9, 0.66)
	u.ambient_light_energy = 0.42
	var himmel := ProceduralSkyMaterial.new()       # Nur für Spiegelungen auf den nassen Panzern
	himmel.sky_top_color = Color(0.42, 0.50, 0.34)
	himmel.sky_horizon_color = Color(0.03, 0.10, 0.05)
	himmel.sky_curve = 0.045
	himmel.ground_bottom_color = Color(0.01, 0.03, 0.01)
	himmel.ground_horizon_color = Color(0.03, 0.10, 0.05)
	u.sky = Sky.new()
	u.sky.sky_material = himmel
	u.sky.radiance_size = Sky.RADIANCE_SIZE_128
	u.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	u.fog_enabled = true
	u.fog_light_color = Color(0.02, 0.07, 0.035)
	u.fog_density = 0.075
	u.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = u
	add_child(we)
	var mond := DirectionalLight3D.new()
	mond.rotation = Vector3(-0.85, 0.7, 0)
	mond.light_color = Color(0.86, 0.97, 0.9)
	mond.light_energy = 0.4
	add_child(mond)
	var gegen := DirectionalLight3D.new()      # Kaltes Gegenlicht, damit die Panzer glänzen
	gegen.rotation = Vector3(-0.35, -2.4, 0)
	gegen.light_color = Color(0.45, 0.75, 1.0)
	gegen.light_energy = 0.35
	add_child(gegen)
	var strahl := SpotLight3D.new()                 # Ein Lichtkegel fällt durch das Blätterdach
	strahl.position = Vector3(0, 7.5, -0.2)
	strahl.rotation.x = -PI / 2
	strahl.light_color = Color(0.96, 1.0, 0.82)
	strahl.light_energy = 9.0
	strahl.spot_range = 11.0
	strahl.spot_angle = 27.0
	strahl.spot_angle_attenuation = 0.7
	strahl.spot_attenuation = 0.6
	add_child(strahl)
	var kegel := Formen.rohr(0.9, 3.3, 7.0, 40)
	kegel.cap_top = false
	kegel.cap_bottom = false
	var km := ShaderMaterial.new()
	km.shader = Shader.new()
	km.shader.code = LICHT_SHADER
	Formen.teil(self, kegel, km, Vector3(0, Regeln.BODEN + 3.5, -0.1))
	_boden_bauen()
	_wald_bauen()
	_futter_bauen()

func _boden_bauen() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 64
	var radien := [0.0, 2.0, 4.0, Regeln.FELD_RADIUS + 3.5]
	for j in 3:
		for i in n:
			var a := TAU * i / n
			var b := TAU * (i + 1) / n
			var p := [_kreis(a, radien[j]), _kreis(b, radien[j]), _kreis(b, radien[j + 1]), _kreis(a, radien[j + 1])]
			for q: int in [0, 2, 1, 0, 3, 2]:
				st.set_normal(Vector3.UP)
				st.add_vertex(p[q])
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = BODEN_SHADER
	Formen.teil(self, st.commit(), mat, Vector3(0, Regeln.BODEN, 0))

static func _blattstoff() -> StandardMaterial3D:
	var m := Formen.stoff(Color("3f8f30"))
	m.roughness = 0.8
	return m

static func _kreis(a: float, r: float) -> Vector3:
	return Vector3(cos(a) * r, 0, sin(a) * r)

func _wald_bauen() -> void:
	var stoffe := {
		"stein": Bau.panzer(Color("6d6a5c"), 0.7), "moos": Bau.panzer(Color("5f7a2c"), 0.8), "stiel": Bau.panzer(Color("b8ac8c"), 0.5),
		"hut": Bau.panzer(Color("7c2b3f"), 0.25), "rinde": Bau.panzer(Color("4a4a2e"), 0.85, 1.3), "laub": Bau.panzer(Color("2f6b2a"), 0.7, 1.1), "farn": Formen.stoff(Color("4c9a35")), "halm": _blattstoff(), "tropfen": Formen.stoff(Color("e6ffd0"), 0.6), "warze": Formen.stoff(Color("d8e86a"), 0.7), "holz": Bau.panzer(Color("5b4632"), 0.75),
		"faden": Formen.stoff(Color(0.85, 0.88, 0.8), 0.15), "beute": Bau.panzer(Color("e3e2d2"), 0.6), "dunkel": Bau.panzer(Color("2a1a14"), 0.2),
	}
	var z := RandomNumberGenerator.new()
	z.seed = 11
	var b := Bau.new(31)
	for s: Vector3 in Regeln.STEINE:
		var o := Vector3(s.x, Regeln.BODEN, s.y)
		# Morsche Baumstümpfe ragen von unten durch das Netz und halten es
		b.bogen("rinde", [o + Vector3(0, -2.4, 0), o + Vector3(0, -0.2, 0), o + Vector3(0, 0.36, 0)], s.z * 1.15, s.z * 0.86, 12)
		b.kugel("moos", o + Vector3(0, 0.34, 0), Vector3(s.z * 0.95, 0.12, s.z * 0.95), Vector3.ZERO, 14)
		for j in 6:
			var w := TAU * j / 6.0
			b.stab("faden", o + Vector3(0, 0.22, 0) + _kreis(w, s.z * 0.9), o + _kreis(w + 0.3, s.z + 0.45), 0.004, 0.003, 3)
	# Riesige kranke Pilze
	var spitzen := []
	for i in 6:
		var o := _kreis(TAU * i / 6.0 + z.randf_range(-0.2, 0.2), z.randf_range(7.6, 8.4)) + Vector3(0, Regeln.BODEN, 0)
		var h := z.randf_range(1.0, 2.3)
		var schief := Vector3(z.randf_range(-0.3, 0.3), 0, z.randf_range(-0.3, 0.3)) * h * 0.5
		var kopf := o + schief + Vector3(0, h, 0)
		b.bogen("stiel", [o, o + schief * 0.2 + Vector3(0, h * 0.4, 0), kopf], h * 0.09, h * 0.05, 9)
		b.kugel("hut", kopf, Vector3(h * 0.36, h * 0.2, h * 0.36), Vector3(z.randf_range(-0.2, 0.2), 0, z.randf_range(-0.2, 0.2)), 16)
		for j in 7:
			var a := z.randf() * TAU
			var r := z.randf_range(0.1, 0.8)
			b.kugel("warze", kopf + Vector3(cos(a) * r * h * 0.34, sqrt(1.0 - r * r) * h * 0.2, sin(a) * r * h * 0.34), Vector3.ONE * h * z.randf_range(0.014, 0.034), Vector3.ZERO, 7)
		spitzen.append(kopf)
	# Tote Äste, die sich über das Feld krallen
	for i in 9:
		var a := TAU * i / 9.0 + 0.3
		var p := [_kreis(a, 8.6) + Vector3(0, 0.6, 0)]
		for j in 4:
			p.append(_kreis(a + z.randf_range(-0.12, 0.12), 8.4 - j * z.randf_range(0.5, 0.95)) + Vector3(0, 2.0 + j * 0.95 + z.randf_range(-0.2, 0.3), 0))
		b.bogen("holz", p, 0.2, 0.02, 7)
		spitzen.append(p[4])
		# Eingesponnene Beute hängt herunter
		if i % 2 == 0:
			var hang: Vector3 = p[3]
			var u := hang - Vector3(0, z.randf_range(0.7, 1.4), 0)
			b.stab("faden", hang, u, 0.008, 0.008, 4)
			b.kugel("beute", u - Vector3(0, 0.26, 0), Vector3(0.12, 0.28, 0.12), Vector3(0, 0, z.randf_range(-0.15, 0.15)), 12)
			for j in 5:
				b.stab("faden", u + Vector3(-0.11, -0.12 - j * 0.07, 0.07), u + Vector3(0.11, -0.16 - j * 0.07, 0.07), 0.006, 0.006, 3)
			for j in 3:
				b.stab("dunkel", u + Vector3(0.09, -0.2 - j * 0.07, 0), u + Vector3(0.25, -0.28 - j * 0.09, 0.05), 0.012, 0.002, 4)
	_baeume(b, z)
	_farne(b, z)
	# Große klebrige Netze zwischen den Bäumen
	for a: float in [-PI / 2, PI * 0.12, PI * 0.86]:
		_haengenetz(b, _kreis(a, 7.0) + Vector3(0, Regeln.BODEN + 2.5, 0), 2.7, z)
	for i in 26:                                   # Tragseile vom Netzrand zu den Bäumen
		var w := PI / 2 - TAU * i / 26.0
		b.stab("faden", _kreis(w, 6.9) + Vector3(0, Regeln.BODEN, 0), _kreis(w + z.randf_range(-0.12, 0.12), 9.4) + Vector3(0, Regeln.BODEN + z.randf_range(0.6, 2.6), 0), 0.007, 0.005, 3)
	for i in spitzen.size():
		var ende: Vector3 = spitzen[(i * 5 + 3) % spitzen.size()]
		if spitzen[i].distance_to(ende) < 9.0:
			b.stab("faden", spitzen[i], ende, 0.007, 0.007, 3)
		b.stab("faden", spitzen[i], spitzen[(i + 1) % spitzen.size()], 0.007, 0.007, 3)
	Bau.zeigen(self, b.fertig(), stoffe)

func _baeume(b: Bau, z: RandomNumberGenerator) -> void:
	for i in 12:
		var a := TAU * i / 12.0 + 0.24
		var o := _kreis(a, z.randf_range(8.6, 10.4)) + Vector3(0, Regeln.BODEN - 2.0, 0)
		var d := z.randf_range(0.45, 0.85)
		var s := Vector3(z.randf_range(-0.6, 0.6), 0, z.randf_range(-0.6, 0.6))
		b.bogen("rinde", [o, o + s * 0.4 + Vector3(0, 2.6, 0), o + s + Vector3(0, 5.6, 0), o + s * 1.2 + Vector3(0, 11.0, 0)], d, d * 0.55, 11)
		for j in 5:                                # Wurzeln
			var w := TAU * j / 5.0 + z.randf()
			b.bogen("rinde", [o + Vector3(0, 0.9, 0) + _kreis(w, d * 0.7), o + Vector3(0, 0.4, 0) + _kreis(w, d * 1.5), o + Vector3(0, 0.1, 0) + _kreis(w + 0.2, d * 2.6)], d * 0.3, 0.04, 6)
		for j in 4:                                # Moos
			var w := z.randf() * TAU
			b.kugel("moos", o + s * 0.3 + Vector3(0, z.randf_range(0.5, 3.6), 0) + _kreis(w, d * 0.8), Vector3(d * 0.42, z.randf_range(0.25, 0.7), d * 0.42), Vector3.ZERO, 9)
		for j in 3:                                # Blätterdach
			b.kugel("laub", o + s + Vector3(z.randf_range(-1.6, 1.6), z.randf_range(7.4, 9.4), z.randf_range(-1.6, 1.6)), Vector3(2.0, 0.9, 2.0) * z.randf_range(0.7, 1.15), Vector3.ZERO, 12)
		var r := o + s + _kreis(a + PI, 1.4) + Vector3(0, 7.4, 0)      # Ranken
		b.bogen("farn", [r, r + Vector3(0.1, -1.2, 0.1), r + Vector3(-0.1, -2.4, 0), r + Vector3(0.05, -3.3, 0.05)], 0.02, 0.008, 4)
		for j in 9:
			var p := r + Vector3(0, -0.35 * j - 0.2, 0)
			b.blatt("halm", p, p + _kreis(j * 2.4, 0.24) + Vector3(0, -0.12, 0), 0.06)

func _farne(b: Bau, z: RandomNumberGenerator) -> void:
	for i in 30:
		var o := _kreis(TAU * i / 30.0 + z.randf_range(-0.1, 0.1), z.randf_range(7.4, 8.8)) + Vector3(0, Regeln.BODEN, 0)
		var g := z.randf_range(0.7, 1.5)
		for j in 7:
			var w := TAU * j / 7.0 + z.randf_range(-0.3, 0.3)
			var alt := o
			for k in range(1, 7):
				var q := k / 6.0
				var p := o + _kreis(w, g * q * 0.9) + Vector3(0, g * (1.25 * q - 1.0 * q * q), 0)
				var quer := _kreis(w + PI / 2, g * 0.22 * (1.15 - q))
				b.blatt("halm", alt, p, 0.012 * g)
				b.blatt("halm", p, p + quer + _kreis(w, 0.08 * g), 0.035 * g)
				b.blatt("halm", p, p - quer + _kreis(w, 0.08 * g), 0.035 * g)
				alt = p

## Ein senkrechtes Radnetz mit klebrigen Tropfen, das zur Spinne zeigt.
func _haengenetz(b: Bau, mitte: Vector3, gross: float, z: RandomNumberGenerator) -> void:
	var rechts := Vector3(mitte.x, 0, mitte.z).normalized().cross(Vector3.UP)
	var n := 17
	var ecken := []
	for i in n:
		var a := TAU * i / n
		ecken.append((rechts * cos(a) + Vector3.UP * sin(a) * 0.85) * gross * z.randf_range(0.85, 1.12))
	for i in n:
		b.stab("faden", mitte, mitte + ecken[i] * 1.25, 0.009, 0.009, 3)
		for j in 11:
			var q := (j + 1.5) / 12.0
			var p: Vector3 = mitte + ecken[i] * q
			var p2: Vector3 = mitte + ecken[(i + 1) % n] * q
			if z.randf() < 0.05:
				continue                           # Ein paar Fäden sind gerissen
			var m := p.lerp(p2, 0.5).lerp(mitte, 0.05) - Vector3(0, 0.03, 0)
			b.stab("faden", p, m, 0.0065, 0.0065, 3)
			b.stab("faden", m, p2, 0.0065, 0.0065, 3)
			if z.randf() < 0.4:
				b.kugel("tropfen", m, Vector3(0.016, 0.024, 0.016), Vector3.ZERO, 5)

func _futter_bauen() -> void:
	var stoffe := {
		"teig": Bau.panzer(Color("d99a4e"), 0.6, 0.35), "guss": Bau.panzer(Color("ff6fb0"), 0.12, 0.35), "bunt1": Formen.stoff(Color("fff35a"), 0.4), "bunt2": Formen.stoff(Color("5ae0ff"), 0.4),
		"wabe": Bau.panzer(Color("e08a10"), 0.35, 0.35), "honig": Formen.stoff(Color(1.0, 0.68, 0.08, 0.82), 0.5), "apfel": Bau.panzer(Color("d0261f"), 0.15, 0.35), "fleisch": Bau.panzer(Color("f4e3a8"), 0.4, 0.35), "faul": Bau.panzer(Color("5d3a1a"), 0.5, 0.35),
		"kaese": Bau.panzer(Color("ffcf3a"), 0.4, 0.35), "loch": Bau.panzer(Color("c98a14"), 0.6, 0.35), "beere": Bau.panzer(Color("ff2438"), 0.12, 0.35), "kern": Formen.stoff(Color("ffe08a"), 0.3), "blatt": Bau.panzer(Color("4f9a2e"), 0.5, 0.35),
		"faden": Formen.stoff(Color(0.92, 0.95, 0.88), 0.25),
	}
	stoffe["honig"].transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stoffe["honig"].roughness = 0.05
	for i in Regeln.FUTTER.size():
		var b := Bau.new(40 + i)
		match i:
			0:
				for r: Array in [["teig", 0.0, 0.062, 0.115], ["guss", 0.022, 0.056, 0.115]]:
					for j in 18:
						var a := TAU * j / 18.0
						b.kugel(r[0], _kreis(a, r[3]) + Vector3(0, r[1], 0), Vector3(0.05, r[2], 0.05) * (1.0 + (0.07 * sin(j * 2.6) if r[0] == "guss" else 0.0)), Vector3.ZERO, 10)
				for j in 26:
					var a := j * 2.4
					var p := _kreis(a, 0.115 + 0.028 * sin(j * 1.7)) + Vector3(0, 0.076, 0)
					b.stab("bunt1" if j % 2 == 0 else "bunt2", p, p + Vector3(sin(j * 3.1), 0.1, cos(j * 3.1)) * 0.02, 0.005, 0.005, 5)
			1:
				for q in range(-2, 3):
					for r in range(-2, 3):
						if absi(q + r) <= 2:
							var p := Vector3((q + r * 0.5) * 0.066, (r * 0.057) + 0.03, 0)
							b.stab("wabe", p + Vector3(0, 0, -0.035), p + Vector3(0, 0, 0.035), 0.037, 0.037, 6)
							b.kugel("honig", p + Vector3(0, 0, 0.034), Vector3(0.027, 0.027, 0.016), Vector3.ZERO, 8)
				for x: float in [-0.08, 0.01, 0.07]:
					b.bogen("honig", [Vector3(x, -0.04, 0.045), Vector3(x, -0.09, 0.05), Vector3(x + 0.005, -0.135, 0.055)], 0.013, 0.006, 6)
				b.kugel("honig", Vector3(0, -0.14, 0.05), Vector3(0.15, 0.012, 0.1), Vector3.ZERO, 14)
			2:
				b.kugel("apfel", Vector3.ZERO, Vector3(0.145, 0.135, 0.145), Vector3.ZERO, 20)
				b.kugel("fleisch", Vector3(0.075, 0.025, 0.075), Vector3(0.075, 0.09, 0.075), Vector3(0, 0.78, 0), 12)
				b.kugel("faul", Vector3(-0.09, 0.03, 0.09), Vector3(0.05, 0.055, 0.045), Vector3.ZERO, 10)
				b.stab("faul", Vector3(0, 0.11, 0), Vector3(0.02, 0.2, 0), 0.01, 0.007, 6)
				b.kugel("blatt", Vector3(0.06, 0.18, 0), Vector3(0.05, 0.006, 0.024), Vector3(0, 0.3, 0.35), 8)
			3:
				var keil := PrismMesh.new()
				keil.size = Vector3(0.3, 0.32, 0.17)
				b._fuer("kaese").append_from(keil, 0, Transform3D(Basis.from_euler(Vector3(-PI / 2, 0.5, 0)), Vector3(0, -0.02, 0)))
				for p: Vector3 in [Vector3(0.0, 0.066, 0.06), Vector3(-0.08, 0.066, 0.09), Vector3(0.055, 0.066, 0.11), Vector3(0.01, 0.066, -0.04)]:
					b.kugel("loch", p, Vector3(0.026, 0.008, 0.026), Vector3.ZERO, 9)
			4:
				for j in 7:
					var g: float = [0.055, 0.1, 0.122, 0.12, 0.1, 0.07, 0.035][j]
					b.kugel("beere", Vector3(0, 0.08 - j * 0.034, 0), Vector3(g, 0.045, g), Vector3.ZERO, 14)
				for j in 40:
					var h := 0.09 - (j % 8) * 0.026
					var g := 0.124 * sqrt(maxf(0.08, 1.0 - pow((h - 0.02) / 0.15, 2)))
					b.kugel("kern", _kreis(j * 2.4, g) + Vector3(0, h, 0), Vector3(0.006, 0.009, 0.006), Vector3.ZERO, 5)
				for j in 6:
					var a := TAU * j / 6.0
					b.stab("blatt", Vector3(0, 0.12, 0), _kreis(a, 0.09) + Vector3(0, 0.135, 0), 0.022, 0.002, 5)
		var n := Node3D.new()
		n.position = Regeln.futter_ort(i)
		n.rotation.y = -deg_to_rad(Regeln.FUTTER[i][1])
		add_child(n)
		Bau.zeigen(n, b.fertig(), stoffe)
		_happen.append(n)
		# Fäden, mit denen das Futter im Netz klebt. Sie bleiben, auch wenn es weg ist.
		var f := Bau.new(60 + i)
		for j in 9:
			var a := TAU * j / 9.0
			f.stab("faden", _kreis(a, 0.1) + Vector3(0, 0.06, 0), _kreis(a + 0.25, 0.34) + Vector3(0, -0.135, 0), 0.004, 0.003, 3)
			f.stab("faden", _kreis(a, 0.2) + Vector3(0, -0.02, 0), _kreis(a + TAU / 9.0, 0.2) + Vector3(0, -0.02, 0), 0.003, 0.003, 3)
		Bau.zeigen(self, f.fertig(), stoffe, Regeln.futter_ort(i))

func futter_zeigen(reste: PackedFloat32Array) -> void:
	for i in _happen.size():
		if reste[i] < _reste[i] - 0.01:
			_zucken[i] = 1.0
	_reste = reste.duplicate()

func _process(dt: float) -> void:
	_uhr += dt
	var voll := Regeln.FUTTER_LEBEN / Regeln.FUTTER.size()
	for i in _happen.size():
		_zucken[i] = maxf(0.0, _zucken[i] - dt * 3.0)
		var teil := clampf(_reste[i] / voll, 0, 1)
		_happen[i].visible = teil > 0.0
		_happen[i].scale = _happen[i].scale.lerp(Vector3.ONE * (0.45 + 0.6 * teil), 1.0 - exp(-10.0 * dt))
		_happen[i].position = Regeln.futter_ort(i) + Vector3(sin(_zucken[i] * 40.0), absf(sin(_uhr * 1.5 + i)) * 0.3, cos(_zucken[i] * 33.0)) * 0.03 * Vector3(_zucken[i], 0.3, _zucken[i])
	for w in _wolken:
		w[1] -= dt
	_wolken = _wolken.filter(func(w: Array) -> bool: return w[1] > 0.0)

## Zeigt einen Spinnenfaden zwischen zwei Punkten, solange "an" wahr ist.
func linie(name_: String, an: bool, a: Vector3, b: Vector3, dick: float) -> void:
	if not _linien.has(name_):
		if not an:
			return
		_linien[name_] = Formen.teil(self, Formen.rohr(1.0, 1.0, 1.0, 5), Formen.stoff(Color(0.96, 1.0, 0.92), 0.7))
	var m: MeshInstance3D = _linien[name_]
	m.visible = an and a.distance_to(b) > 0.02
	if m.visible:
		m.transform = Formen.stab_lage(a, b) * Transform3D(Basis.from_scale(Vector3(dick / a.distance_to(b), 1, dick)), Vector3.ZERO)

func in_wolke(p: Vector3) -> bool:
	return _wolken.any(func(w: Array) -> bool: return p.distance_to(w[0]) < Regeln.WOLKE_RADIUS)

# ---------- Effekte ----------
func funken(ort: Vector3, farbe: Color, menge := 18) -> void:
	var p := CPUParticles3D.new()
	p.mesh = _funken_mesh
	p.material_override = Formen.stoff(farbe, 1.5)
	p.amount = menge
	p.lifetime = 0.6
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 3.2
	p.gravity = Vector3(0, -5, 0)
	p.position = ort
	add_child(p)
	p.emitting = true
	_weg_nach(p, 1.2)

func welle(ort: Vector3, farbe: Color, weite: float) -> void:
	var m := Formen.stoff(Color(farbe, 0.75), 0.0, true)
	var k := Formen.teil(self, Formen.ring(0.9, 1.0), m, ort, Vector3.ZERO, Vector3.ONE * 0.1)
	var t := create_tween().set_parallel()
	t.tween_property(k, "scale", Vector3(weite, weite * 0.6, weite), 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	t.tween_property(m, "albedo_color:a", 0.0, 0.5)
	t.chain().tween_callback(k.queue_free)

func wolke(ort: Vector3) -> void:
	_wolken.append([ort, Regeln.WOLKE_DAUER])
	var m := Formen.stoff(Color(0.45, 0.85, 0.2, 0.0), 0.0, true)
	var n := Node3D.new()
	n.position = ort
	add_child(n)
	for i in 7:
		var r := Regeln.WOLKE_RADIUS * randf_range(0.4, 0.62)
		Formen.teil(n, Formen.kugel(r, 10), m, Vector3(randf_range(-1, 1), randf_range(-0.2, 0.7), randf_range(-1, 1)) * Regeln.WOLKE_RADIUS * 0.5)
	var t := create_tween()
	t.tween_property(m, "albedo_color:a", 0.34, 0.3)
	t.parallel().tween_property(n, "rotation:y", 1.5, Regeln.WOLKE_DAUER)
	t.tween_property(m, "albedo_color:a", 0.0, 0.5)
	t.tween_callback(n.queue_free)

func faden(von: Vector3, nach: Vector3) -> void:
	var m := Formen.stoff(Color(0.7, 1.0, 0.2, 0.95), 0.0, true)
	var mi := Formen.teil(self, Formen.rohr(0.014, 0.014, 1.0, 5), m)
	mi.transform = Formen.stab_lage(von, nach)
	var t := create_tween()
	t.tween_property(m, "albedo_color:a", 0.0, 0.7)
	t.tween_callback(mi.queue_free)

## Klebnetz: Fäden schießen aus der Mitte über den ganzen Boden.
func klebnetz(ort: Vector3) -> void:
	if _klebnetz_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 18:
			var a := TAU * i / 18.0
			st.append_from(Formen.rohr(0.0012, 0.0012, 1.0, 3), 0, Formen.stab_lage(Vector3.ZERO, _kreis(a, 1.0)))
			for j in 9:
				var r := (j + 1) / 9.0
				st.append_from(Formen.rohr(0.0012, 0.0012, 1.0, 3), 0, Formen.stab_lage(_kreis(a, r), _kreis(a + TAU / 18.0, r)))
		_klebnetz_mesh = st.commit()
	var m := Formen.stoff(Color(1, 1, 0.95, 0.95), 0.0, true)
	var n := Formen.teil(self, _klebnetz_mesh, m, ort, Vector3(0, 0.1, 0), Vector3(0.2, 3, 0.2))
	var t := create_tween()
	t.tween_property(n, "scale", Vector3(Regeln.FELD_RADIUS, 6, Regeln.FELD_RADIUS), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_interval(Regeln.KLEBNETZ_DAUER - 0.9)
	t.tween_property(m, "albedo_color:a", 0.0, 0.5)
	t.tween_callback(n.queue_free)

func _weg_nach(n: Node, s: float) -> void:
	get_tree().create_timer(s).timeout.connect(n.queue_free)
