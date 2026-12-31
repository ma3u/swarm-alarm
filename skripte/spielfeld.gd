class_name Spielfeld
extends Node3D
## Das große klebrige Netz zwischen den Bäumen: Leckerbissen, eingesponnene Beute, Licht und alle Effekte.

const NETZ_SHADER := "
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
varying vec3 ort;
uniform float netz_radius = 3.75;
uniform sampler2D zufall : repeat_enable, filter_linear;      // 64 x 64 Zufallszahlen
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return textureLod(zufall, (i + f + 0.5) / 64.0, 0.0).r;
}
void vertex() { ort = VERTEX; }
void fragment() {
	float r = length(ort.xz);
	float w = atan(ort.x, ort.z) / 6.2831853 * 30.0;
	float f = fract(w);
	float speiche = min(f, 1.0 - f) * 6.2831853 / 30.0 * r;
	float durchhang = r + 0.10 * sin(3.14159 * f) * (0.2 + r * 0.22) + 0.04 * rauschen(vec2(floor(w), r * 1.5));
	float g = fract(durchhang / 0.21);
	float quer = min(g, 1.0 - g) * 0.21;
	float punkt = length(fwidth(ort.xz)) * 0.8;               // So groß ist ein Bildpunkt auf dem Netz
	float dick_s = 0.0075; float dick_q = 0.0048;
	float bs = max(dick_s, punkt); float bq = max(dick_q, punkt);
	float s = (1.0 - smoothstep(bs * 0.4, bs * 1.3, speiche)) * clamp(dick_s / bs * 1.5, 0.3, 1.0);
	float q = (1.0 - smoothstep(bq * 0.4, bq * 1.3, quer)) * clamp(dick_q / bq * 1.5, 0.22, 1.0) * step(0.25, r);
	float perle = pow(0.5 + 0.5 * sin(f * 6.2831853 / 30.0 * r * 90.0 + floor(durchhang / 0.21) * 2.1), 6.0);   // Klebetropfen
	float tau = pow(rauschen(ort.xz * 9.0 + TIME * 0.2), 4.0);
	float rand = 1.0 - smoothstep(netz_radius, netz_radius + 0.2, r + rauschen(vec2(w * 0.7, 1.0)) * 0.25);
	float licht = 0.30 + 0.85 * exp(-r * r / 9.0);            // Hell ist es nur in der Mitte
	ALBEDO = mix(vec3(0.72, 0.80, 0.70), vec3(1.0, 1.0, 0.9), max(tau, perle * 0.6)) * (licht + tau * 0.5);
	ALPHA = clamp(max(s, q * (0.75 + 0.5 * perle)), 0.0, 1.0) * rand;
}
"
const DUNST_SHADER := "
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform float dicht = 0.0;
void fragment() {
	float mitte = max(0.0, dot(NORMAL, VIEW));                // Zum Rand hin wird die Wolke dünn
	ALBEDO = mix(vec3(0.20, 0.32, 0.05), vec3(0.50, 0.72, 0.16), mitte);
	ALPHA = pow(mitte, 2.2) * dicht;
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
const DUNST := Sparlicht.NEBEL
const BEUTE := ["wespe", "heuschrecke", "minotaurus", "ameise", "wespe", "heuschrecke"]      # Schon gefangen und eingewickelt
const BEUTE_GROSS := [5.2, 4.6, 4.8, 5.4, 5.0, 4.6]
const FUTTER_FARBEN := [Color("ff7fb8"), Color("ffb01e"), Color("d9342b"), Color("ffd23c"), Color("ff2f45")]

var _happen: Array[Node3D] = []
var _zucken := PackedFloat32Array([0, 0, 0, 0, 0])
var _reste := Regeln.volles_futter()
var _uhr := 0.0
var _funken_mesh := Formen.kugel(0.014, 10)
var _klebnetz_mesh: ArrayMesh
var _linien := {}
var _wolken := []          # [Ort, Restzeit]
var _traeger := {}         # Schatz -> InsektModell, das ihn auf dem Rücken trägt
var _ruhe_lage := []       # So liegt jeder Schatz im Netz
var _spuren := {}          # Leuchtende Duftspuren
var _bau_licht: Node3D
static var _dunst: Shader

func _ready() -> void:
	# Ein sonniger Sommertag: blauer Himmel, warmes Licht, heller Dunst zwischen den Bäumen
	var u := Environment.new()
	var himmel := ProceduralSkyMaterial.new()
	himmel.sky_top_color = Color(0.22, 0.52, 0.90)
	himmel.sky_horizon_color = DUNST.lightened(0.15)
	himmel.sky_curve = 0.22
	himmel.ground_bottom_color = Color(0.34, 0.50, 0.22)
	himmel.ground_horizon_color = DUNST
	himmel.sun_angle_max = 12.0
	u.sky = Sky.new()
	u.sky.sky_material = himmel
	u.sky.radiance_size = Sky.RADIANCE_SIZE_128
	u.background_mode = Environment.BG_SKY
	u.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	u.ambient_light_color = Sparlicht.RUNDUM
	u.ambient_light_energy = Sparlicht.RUNDUM_STARK
	u.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	u.fog_enabled = true
	u.fog_light_color = DUNST
	u.fog_mode = Environment.FOG_MODE_DEPTH
	u.fog_density = Sparlicht.NEBEL_DICHT
	u.fog_depth_begin = Sparlicht.NEBEL_VON
	u.fog_depth_end = Sparlicht.NEBEL_BIS
	u.fog_depth_curve = 1.0
	u.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = u
	add_child(we)
	u.sky_rotation = Regeln.WALD.get_euler()
	var wald := Wald.new()                          # Im Wald ist oben wirklich oben
	wald.transform = Transform3D(Regeln.WALD, Vector3(0, Regeln.BODEN, 0))
	add_child(wald)
	var sonne := DirectionalLight3D.new()
	sonne.basis = Basis.looking_at(-Sonne.RICHTUNG)
	sonne.shadow_enabled = not Sparlicht.an()      # Die Quest 2 braucht ihre Kraft für zwei Bilder
	sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sonne.directional_shadow_max_distance = 16.0
	sonne.shadow_opacity = 0.7
	wald.add_child(sonne)
	wald.add_child(Sonne.new())
	var gegen := DirectionalLight3D.new()      # Licht vom Himmel, damit die Panzer glänzen
	gegen.rotation = Sparlicht.HIMMEL_DREH
	gegen.light_color = Sparlicht.HIMMEL
	gegen.light_energy = Sparlicht.HIMMEL_STARK
	gegen.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	wald.add_child(gegen)
	var strahl := SpotLight3D.new()                 # Ein Sonnenstrahl fällt durch das Blätterdach aufs Netz
	strahl.position = Sparlicht.STRAHL_ORT
	strahl.basis = Basis.looking_at(-strahl.position)
	strahl.light_color = Sparlicht.STRAHL
	strahl.light_energy = Sparlicht.STRAHL_STARK
	strahl.spot_range = Sparlicht.STRAHL_WEIT
	strahl.spot_angle = Sparlicht.STRAHL_WINKEL
	strahl.spot_angle_attenuation = Sparlicht.STRAHL_RAND
	strahl.spot_attenuation = Sparlicht.STRAHL_ABFALL
	wald.add_child(strahl)
	var kegel := Formen.rohr(0.5, 2.7, 8.0, 40)
	kegel.cap_top = false
	kegel.cap_bottom = false
	var km := ShaderMaterial.new()
	km.shader = Shader.new()
	km.shader.code = LICHT_SHADER
	var k := Formen.teil(wald, kegel, km, Vector3(0.3, 3.0, 1.2))
	k.basis = Basis(Quaternion(Vector3.UP, strahl.position.normalized()))
	_netz_bauen()
	_futter_bauen()

static func _kreis(a: float, r: float) -> Vector3:
	return Vector3(cos(a) * r, 0, sin(a) * r)

## Zeigt diese Richtung auf ein Nest? Dann spannt sich dort kein Haltefaden über das Loch.
static func _am_nest(w: float) -> bool:
	for art: String in Regeln.NESTER:
		var p: Vector3 = Regeln.NESTER[art]
		if not Regeln.ARTEN[art]["fliegt"] and absf(wrapf(atan2(p.z, p.x) - w, -PI, PI)) < 0.1:
			return true
	return false

func _netz_bauen() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 48:
		for p: Vector3 in [Vector3.ZERO, _kreis(TAU * i / 48, 4.8), _kreis(TAU * (i + 1) / 48, 4.8)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(p)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = NETZ_SHADER
	var wuerfel := RandomNumberGenerator.new()
	wuerfel.seed = 7
	var bild := Image.create(64, 64, false, Image.FORMAT_R8)
	for i in 64 * 64:
		bild.set_pixel(i % 64, i / 64, Color(wuerfel.randf(), 0, 0))
	mat.set_shader_parameter("netz_radius", Regeln.NETZ_RADIUS)
	mat.set_shader_parameter("zufall", ImageTexture.create_from_image(bild))
	Formen.teil(self, st.commit(), mat, Vector3(0, Regeln.BODEN, 0))
	var stoffe := {
		"faden": Formen.stoff(Color(0.80, 0.86, 0.78), 0.12),
	}
	var z := RandomNumberGenerator.new()
	z.seed = 11
	var b := Bau.new(31)
	for i in 30:                                   # Haltefäden vom Netzrand zu Stämmen und Ästen
		var w := PI / 2 - TAU * i / 30.0
		var weit := minf(4.7 / maxf(0.01, absf(cos(w))), 4.6 / maxf(0.01, absf(sin(w))))
		if weit > 4.4 and not _am_nest(w):
			b.stab("faden", _kreis(w, Regeln.NETZ_RADIUS - 0.2) + Vector3(0, Regeln.BODEN, 0), _kreis(w + z.randf_range(-0.04, 0.04), weit + 0.2) + Vector3(0, Regeln.BODEN + z.randf_range(-0.15, 0.15), 0), 0.008, 0.01, 4)
	for i in Regeln.STEINE.size():                 # Eingewickelte Insekten kleben im Netz und geben Deckung
		var s: Vector3 = Regeln.STEINE[i]
		var o := Vector3(s.x, Regeln.BODEN + 0.04, s.y)
		var k := Kokon.new().bauen(BEUTE[i])
		var platz := Node3D.new()
		platz.position = o
		platz.basis = Basis.from_euler(Vector3(0.12, z.randf_range(-0.9, 0.9), z.randf_range(-0.35, 0.35))).scaled(Vector3.ONE * s.z * BEUTE_GROSS[i])      # Der Kopf zeigt nach oben
		platz.add_child(k)
		add_child(platz)
		for j in 12:                               # So hängt die Beute im Netz
			var a := TAU * j / 12.0 + z.randf_range(-0.2, 0.2)
			b.stab("faden", o + _kreis(a, s.z * 0.45) + Vector3(0, 0.05, 0), o + _kreis(a + z.randf_range(-0.3, 0.3), s.z + z.randf_range(0.2, 0.4)) - Vector3(0, 0.04, 0), 0.004, 0.003, 3)
	Bau.zeigen(self, b.fertig(), stoffe)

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
					b.kugel("honig", Vector3(x, -0.075 - absf(x) * 0.2, 0.045), Vector3(0.013, 0.03, 0.012), Vector3.ZERO, 10)      # Honigtropfen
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
		if i in [1, 2, 4]:                          # Donut und Käse zeigen der Spinne ihre Oberseite
			n.basis = Regeln.WALD
		add_child(n)
		Bau.zeigen(n, b.fertig(), stoffe)
		_happen.append(n)
		_ruhe_lage.append(n.basis)
		# Fäden, mit denen das Futter im Netz klebt. Sie bleiben, auch wenn es weg ist.
		var f := Bau.new(60 + i)
		for j in 9:
			var a := TAU * j / 9.0
			f.stab("faden", _kreis(a, 0.13) + Vector3(0, 0.0, 0), _kreis(a + 0.25, 0.42) + Vector3(0, -0.03, 0), 0.0025, 0.0015, 3)
			f.stab("faden", _kreis(a, 0.2) + Vector3(0, -0.02, 0), _kreis(a + TAU / 9.0, 0.2) + Vector3(0, -0.02, 0), 0.003, 0.003, 3)
		Bau.zeigen(self, f.fertig(), stoffe, Regeln.futter_ort(i))

## Wer trägt welchen Schatz? Schatz -> InsektModell
func traeger_setzen(t: Dictionary) -> void:
	_traeger = t

func futter_zeigen(reste: PackedFloat32Array) -> void:
	for i in _happen.size():
		if reste[i] < _reste[i] - 0.01:
			_zucken[i] = 1.0
	_reste = reste.duplicate()

func _process(dt: float) -> void:
	_uhr += dt
	for i in _happen.size():
		_zucken[i] = maxf(0.0, _zucken[i] - dt * 3.0)
		var dieb: Variant = _traeger.get(i)
		if is_instance_valid(dieb):               # Auf dem Rücken nach Hause
			var m: InsektModell = dieb
			_happen[i].visible = m.visible
			_happen[i].transform = Transform3D(m.global_basis.orthonormalized().scaled_local(Vector3.ONE * 0.68), m.to_global(Vector3(0, m.ruecken() + 0.08, 0.04)))
			continue
		_happen[i].visible = _reste[i] > 0.0
		_happen[i].basis = _ruhe_lage[i].scaled_local(Vector3.ONE * 1.05)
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

## Duftspur aus leuchtenden Punkten, die zum Ziel wandern.
func spur(name_: String, an: bool, a := Vector3.ZERO, b := Vector3.ZERO, farbe := Color("ffc400")) -> void:
	if not _spuren.has(name_):
		if not an:
			return
		var neu := MultiMeshInstance3D.new()
		neu.multimesh = MultiMesh.new()
		neu.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		neu.multimesh.mesh = Formen.kugel(0.045, 10)
		neu.multimesh.instance_count = 24
		neu.material_override = Formen.stoff(farbe, 0.0, true)
		neu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		neu.custom_aabb = AABB(Vector3.ONE * -12.0, Vector3.ONE * 24.0)
		add_child(neu)
		_spuren[name_] = neu
	var s: MultiMeshInstance3D = _spuren[name_]
	s.visible = an
	if not an:
		return
	var weg := b - a
	var n := clampi(int(weg.length() / 0.22), 1, 24)
	s.multimesh.visible_instance_count = n
	for i in n:
		var q := fmod((i + fmod(_uhr * 2.2, 1.0)) / n, 1.0)
		var gross := (0.6 + 0.5 * q) * smoothstep(0.0, 0.12, q)
		s.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * gross), a + weg * q))

## Leuchtende Ringe zeigen, wo der eigene Bau ist.
func bau_zeigen(an: bool, ort := Vector3.ZERO, farbe := Color("ffd23c")) -> void:
	if _bau_licht == null:
		if not an:
			return
		_bau_licht = Node3D.new()
		add_child(_bau_licht)
		for i in 3:
			Formen.teil(_bau_licht, Formen.ring(0.93, 1.0), Formen.stoff(Color(farbe, 0.9), 0.0, true))
	_bau_licht.visible = an
	_bau_licht.position = ort
	if an:
		for i in 3:
			var q := fmod(_uhr * 0.7 + i / 3.0, 1.0)
			var r := _bau_licht.get_child(i) as MeshInstance3D
			r.scale = Vector3.ONE * lerpf(0.75, 0.18, q)         # Die Ringe laufen auf den Bau zu
			(r.material_override as StandardMaterial3D).albedo_color.a = sin(PI * q)

func in_wolke(p: Vector3) -> bool:
	return _wolken.any(func(w: Array) -> bool: return p.distance_to(w[0]) < Regeln.WOLKE_RADIUS)

# ---------- Effekte ----------
func funken(ort: Vector3, farbe: Color, menge := 18) -> void:
	var p := funken_bauen(Formen.stoff(farbe, 1.5), menge)
	p.position = ort
	add_child(p)
	p.emitting = true
	_weg_nach(p, 1.2)

func funken_bauen(stoff: Material, menge: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = _funken_mesh
	p.material_override = stoff
	p.amount = menge
	p.lifetime = 0.6
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Regeln.OBEN
	p.spread = 180.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 3.2
	p.gravity = -Regeln.OBEN * 5.0
	return p

func welle(ort: Vector3, farbe: Color, weite: float) -> void:
	var m := Formen.stoff(Color(farbe, 0.75), 0.0, true)
	var k := Formen.teil(self, Formen.ring(0.9, 1.0), m, ort, Vector3.ZERO, Vector3.ONE * 0.1)
	var t := create_tween().set_parallel()
	t.tween_property(k, "scale", Vector3(weite, weite * 0.6, weite), 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	t.tween_property(m, "albedo_color:a", 0.0, 0.5)
	t.chain().tween_callback(k.queue_free)

## Alle Wolken teilen sich ein Grafikprogramm, sonst stockt das Bild bei jeder neuen Wolke.
static func dunst(dicht: float) -> ShaderMaterial:
	if _dunst == null:
		_dunst = Shader.new()
		_dunst.code = DUNST_SHADER
	var m := ShaderMaterial.new()
	m.shader = _dunst
	m.set_shader_parameter("dicht", dicht)
	return m

func wolke(ort: Vector3) -> void:
	_wolken.append([ort, Regeln.WOLKE_DAUER])
	var m := dunst(0.0)
	var n := Node3D.new()
	n.position = ort
	add_child(n)
	for i in 11:
		var r := Regeln.WOLKE_RADIUS * randf_range(0.35, 0.62)
		Formen.teil(n, Formen.kugel(r, 20), m, Vector3(randf_range(-1, 1), randf_range(-0.2, 0.7), randf_range(-1, 1)) * Regeln.WOLKE_RADIUS * 0.5)
	var t := create_tween()
	t.tween_property(m, "shader_parameter/dicht", 0.4, 0.3)
	t.parallel().tween_property(n, "rotation:y", 1.5, Regeln.WOLKE_DAUER)
	t.tween_property(m, "shader_parameter/dicht", 0.0, 0.5)
	t.tween_callback(n.queue_free)

func faden(von: Vector3, nach: Vector3) -> void:
	var m := Formen.stoff(Color(0.7, 1.0, 0.2, 0.95), 0.0, true)
	var mi := Formen.teil(self, Formen.rohr(0.014, 0.014, 1.0, 5), m)
	mi.transform = Formen.stab_lage(von, nach)
	var t := create_tween()
	t.tween_property(m, "albedo_color:a", 0.0, 0.7)
	t.tween_callback(mi.queue_free)

func klebnetz_mesh() -> ArrayMesh:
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
	return _klebnetz_mesh

## Klebnetz: Fäden schießen aus der Mitte über den ganzen Boden.
func klebnetz(ort: Vector3) -> void:
	var m := Formen.stoff(Color(1, 1, 0.95, 0.95), 0.0, true)
	var n := Formen.teil(self, klebnetz_mesh(), m, ort, Vector3(0, 0.1, 0), Vector3(0.2, 3, 0.2))
	var t := create_tween()
	t.tween_property(n, "scale", Vector3(Regeln.FELD_RADIUS, 6, Regeln.FELD_RADIUS), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_interval(Regeln.KLEBNETZ_DAUER - 0.9)
	t.tween_property(m, "albedo_color:a", 0.0, 0.5)
	t.tween_callback(n.queue_free)

func _weg_nach(n: Node, s: float) -> void:
	get_tree().create_timer(s).timeout.connect(n.queue_free)
