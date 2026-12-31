class_name Sparlicht
## Licht für den Wald auf der Quest. Godot rechnet sonst für jeden Bildpunkt drei Lampen, Glanz und Spiegelung aus.
## Hier geschieht dasselbe fast nur an den Ecken der Modelle: Sonne, Himmelslicht, Sonnenstrahl und Nebel.
## Solche einfachen Stoffe malt Godot ohne Umrechnung der Farben. Darum wird hier vor dem Licht malgenommen (f * f)
## und danach die Wurzel gezogen, sonst wäre alles Licht zu grell.
## Die Lampen im Spielfeld nehmen dieselben Werte, damit Tiere und Wald zusammenpassen.

const SONNE := Color(1.0, 0.94, 0.78)
const SONNE_STARK := 1.5
const HIMMEL := Color(0.75, 0.90, 1.0)
const HIMMEL_STARK := 0.45
const HIMMEL_DREH := Vector3(-0.35, -2.4, 0)
const RUNDUM := Color(0.93, 1.0, 0.88)
const RUNDUM_STARK := 0.8
const STRAHL := Color(1.0, 0.95, 0.78)
const STRAHL_STARK := 3.0
const STRAHL_ORT := Vector3(0.6, 7.0, 3.2)
const STRAHL_WEIT := 13.0
const STRAHL_WINKEL := 30.0
const STRAHL_RAND := 0.7
const STRAHL_ABFALL := 0.6
const NEBEL := Color(0.56, 0.70, 0.48)      # Helles Grün, zu dem die fernen Bäume verblassen
const NEBEL_DICHT := 0.85
const NEBEL_VON := 5.0
const NEBEL_BIS := 24.0

const KOPF := "
shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled%s;
const vec3 SONNE = %s; const vec3 SONNE_HIN = %s;
const vec3 HIMMEL = %s; const vec3 HIMMEL_HIN = %s;
const vec3 RUNDUM = %s; const vec3 STRAHL = %s; const vec3 STRAHL_ORT = %s; const vec3 STRAHL_HIN = %s;
const vec3 NEBEL = %s;
varying float nebel;
vec3 strahl(vec3 n, vec3 p) {
	vec3 d = STRAHL_ORT - p; float l = length(d); d /= l;
	float a = l / %f; a *= a; a *= a; a = max(1.0 - a, 0.0);
	float rand = clamp((1.0 - dot(d, STRAHL_HIN)) / (1.0 - %f), 0.0001, 1.0);
	return STRAHL * (a * a * pow(l, -%f) * (1.0 - pow(rand, %f)) * max(dot(n, d), 0.0));
}
float neblig(vec3 im_auge) { return smoothstep(%f, %f, length(im_auge)) * %f; }
"
## Pflanzen und Laub: alles Licht an den Ecken, ein einziges Bild
const BLATT := "
uniform sampler2D bild : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 licht;
void vertex() {
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	licht = (RUNDUM + SONNE * max(dot(n, SONNE_HIN), 0.0) + HIMMEL * max(dot(n, HIMMEL_HIN), 0.0) + strahl(n, p) + vec3(LEUCHTEN)) //FARBE
	;
	nebel = neblig((VIEW_MATRIX * vec4(p, 1.0)).xyz);
}
void fragment() {
	vec4 f = texture(bild, UV);
	//SCHERE
	ALBEDO = sqrt(mix(f.rgb * f.rgb * licht, NEBEL, nebel));
}
"
## Rinde, Boden und Steine: Die Buckel aus dem Foto-Scan bleiben, Sonne und Himmel werden dafür schräg gestellt
const FEST := "
uniform sampler2D buckel : hint_normal, repeat_enable, filter_linear_mipmap;
varying vec3 licht; varying vec3 sonne_t; varying vec3 himmel_t;
void vertex() {
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	vec3 t = normalize(MODEL_NORMAL_MATRIX * TANGENT);
	vec3 b = normalize(MODEL_NORMAL_MATRIX * BINORMAL);
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	sonne_t = vec3(dot(t, SONNE_HIN), dot(b, SONNE_HIN), dot(n, SONNE_HIN));
	himmel_t = vec3(dot(t, HIMMEL_HIN), dot(b, HIMMEL_HIN), dot(n, HIMMEL_HIN));
	licht = RUNDUM + strahl(n, p);
	nebel = neblig((VIEW_MATRIX * vec4(p, 1.0)).xyz);
}
vec3 beleuchtet(vec3 f, vec2 uv, float tief) {
	vec3 n = vec3((texture(buckel, uv).rg * 2.0 - 1.0) * tief, 1.0);
	n *= inversesqrt(dot(n, n));
	return sqrt(mix(f * f * (licht + SONNE * max(dot(n, sonne_t), 0.0) + HIMMEL * max(dot(n, himmel_t), 0.0)), NEBEL, nebel));
}
"
static var _shader := {}

## Am Mac kann man mit "--spar" ansehen, wie es auf der Quest aussieht.
static func an() -> bool:
	return (OS.get_name() == "Android" and not OS.has_feature("handy")) or "--spar" in OS.get_cmdline_user_args()

static func _v(v: Vector3) -> String:
	return "vec3(%f, %f, %f)" % [v.x, v.y, v.z]

static func _f(f: Color, stark := 1.0) -> String:
	var l := f.srgb_to_linear()
	return _v(Vector3(l.r, l.g, l.b) * stark)

static func _kopf(beidseitig: bool) -> String:
	var w := Regeln.WALD
	return KOPF % [", cull_disabled" if beidseitig else "", _f(SONNE, SONNE_STARK), _v(w * Sonne.RICHTUNG.normalized()), _f(HIMMEL, HIMMEL_STARK), _v(w * Basis.from_euler(HIMMEL_DREH).z),
		_f(RUNDUM, RUNDUM_STARK), _f(STRAHL, STRAHL_STARK), _v(w * STRAHL_ORT + Vector3(0, Regeln.BODEN, 0)), _v(w * STRAHL_ORT.normalized()), _v(Vector3(NEBEL.r * NEBEL.r, NEBEL.g * NEBEL.g, NEBEL.b * NEBEL.b)),
		STRAHL_WEIT, cos(deg_to_rad(STRAHL_WINKEL)), STRAHL_ABFALL, STRAHL_RAND, NEBEL_VON, NEBEL_BIS, NEBEL_DICHT]

## leuchten: So viel Sonne scheint durch die Blätter. schere: durchsichtige Stellen ausschneiden. farbe: Eckenfarbe malnehmen
static func blatt(bild: Texture2D, leuchten: float, schere: bool, farbe: bool) -> ShaderMaterial:
	var name_ := "blatt%f%s%s" % [leuchten, schere, farbe]
	if not _shader.has(name_):
		var s := Shader.new()
		s.code = _kopf(true) + BLATT.replace("LEUCHTEN", "%f" % leuchten).replace("//FARBE", "* pow(COLOR.rgb, vec3(2.0))" if farbe else "").replace("//SCHERE", "if (f.a < 0.35) discard;" if schere else "")
		_shader[name_] = s
	var m := ShaderMaterial.new()
	m.shader = _shader[name_]
	m.set_shader_parameter("bild", bild)
	m.render_priority = 1                # Erst Stämme und Tiere, dann Blätter: Was verdeckt ist, wird nicht gemalt
	return m

## "malen" ist der Teil von fragment(), der die Farbe "vec3 f" bestimmt.
static func fest(buckel: Texture2D, bilder: Dictionary, malen: String, tief: float) -> ShaderMaterial:
	if not _shader.has(malen):
		var s := Shader.new()
		var c := _kopf(false) + FEST
		for b: String in bilder:
			c += "uniform sampler2D %s : source_color, repeat_enable, filter_linear_mipmap;\n" % b
		s.code = c + "void fragment() {\n" + malen + "\nALBEDO = beleuchtet(f, UV, %f);\n}" % tief
		_shader[malen] = s
	var m := ShaderMaterial.new()
	m.shader = _shader[malen]
	m.set_shader_parameter("buckel", buckel)
	for b: String in bilder:
		m.set_shader_parameter(b, bilder[b])
	return m
