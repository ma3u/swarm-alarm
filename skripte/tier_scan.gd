class_name TierScan
## Echte Insekten aus dem Foto-Scan. Die Bewegung rechnet die Grafikkarte:
## In jeder Ecke des Modells steht, zu welchem Gelenk sie gehört (siehe werkzeug/tiere_gelenke.gd).

const HALS := {"ameise": -0.15, "hundertfuesser": -0.25, "wanze": -0.13, "heuschrecke": -0.13, "wespe": -0.135, "spinne": -0.30, "motte": -0.022}   # Hier beginnt der Kopf
const MAUL := {"ameise": Vector3(0.026, 0.036, -0.208), "hundertfuesser": Vector3(0, -0.034, -0.345), "wanze": Vector3(0, 0.058, -0.16), "heuschrecke": Vector3(-0.004, 0.073, -0.175), "wespe": Vector3(0, 0.012, -0.203)}
const HELL := {"ameise": 1.0, "hundertfuesser": 0.8, "wanze": 0.7, "heuschrecke": 0.6, "wespe": 0.75, "spinne": 0.62, "motte": 0.62}      # Helle Tiere dunkler, sonst überstrahlt die Sonne
const SHADER := "
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D farbe : source_color, filter_linear_mipmap;
uniform sampler2D poren : hint_normal, filter_linear_mipmap;
uniform vec3 spieler : source_color = vec3(1.0);
uniform float uhr = 0.0;       // Schritt der Beine
uniform float zeit = 0.0;
uniform float stark = 0.1;     // Wie schnell es läuft
uniform float maul = 0.0;
uniform float hals = -0.15;
uniform float hell = 1.35;
uniform float pumpen = 0.004;
uniform float massstab = 1.0;
uniform float matt = 0.0;      // Pelz und Schuppen glänzen nicht
mat3 dreh(vec3 a, float w) {
	float s = sin(w); float c = cos(w); float o = 1.0 - c;
	return mat3(vec3(o*a.x*a.x+c, o*a.x*a.y+a.z*s, o*a.z*a.x-a.y*s), vec3(o*a.x*a.y-a.z*s, o*a.y*a.y+c, o*a.y*a.z+a.x*s), vec3(o*a.z*a.x+a.y*s, o*a.y*a.z-a.x*s, o*a.z*a.z+c));
}
void vertex() {
	int art = int(CUSTOM0.w + 0.5);
	float w = CUSTOM1.x; float seite = CUSTOM1.z; float weit = CUSTOM1.w;
	vec3 o = CUSTOM0.xyz;
	mat3 m = mat3(1.0);
	if (art == 1) {                                   // Bein: vor und zurück, beim Vorholen anheben
		float ph = uhr + CUSTOM1.y;
		m = dreh(vec3(0.0, 1.0, 0.0), sin(ph) * 0.34 * stark * w) * dreh(vec3(0.0, 0.0, 1.0), max(0.0, cos(ph)) * 0.32 * stark * seite * w);
		m = m * dreh(vec3(0.0, 0.0, 1.0), sin(zeit * 3.1 + CUSTOM1.y * 2.0) * 0.03 * w);
	} else if (art == 2) {                            // Fühler tasten
		m = dreh(vec3(0.0, 1.0, 0.0), sin(zeit * 3.3 + seite * 1.7) * 0.28 * w) * dreh(vec3(1.0, 0.0, 0.0), sin(zeit * 5.0 + seite) * 0.2 * w);
	} else if (art == 3) {                            // Flügel: aufspreizen und schlagen
		m = dreh(vec3(0.0, 0.0, 1.0), sin(zeit * 85.0) * 0.65 * seite * w) * dreh(vec3(0.0, 1.0, 0.0), 1.05 * seite * w);
	} else if (art == 6) {                            // Mottenflügel: langsamer Schlag, die Spitzen kommen später
		float ph = zeit * 26.0 - weit * 1.1;
		m = dreh(vec3(0.0, 0.0, 1.0), (0.18 + sin(ph) * 0.72) * seite * w) * dreh(vec3(1.0, 0.0, 0.0), cos(ph) * 0.16 * w);
	} else if (art == 4) {                            // Hundertfüßer: Körperwelle und Beinwelle
		float s = VERTEX.z;
		float ph = uhr * 0.55 + s * 11.0;
		float a = 0.028 * (0.35 + stark);
		VERTEX.z += sin(uhr * 1.6 + s * 60.0 + seite * 1.57) * 0.016 * w * (0.25 + stark);
		VERTEX.y += max(0.0, cos(uhr * 1.6 + s * 60.0 + seite * 1.57)) * 0.012 * w * (0.25 + stark);
		mat3 b = dreh(vec3(0.0, 1.0, 0.0), atan(cos(ph) * a * 11.0));
		vec3 mitte = vec3(0.0, 0.0, s);
		VERTEX = mitte + b * (VERTEX - mitte) + vec3(sin(ph) * a, 0.0, 0.0);
		NORMAL = b * NORMAL; TANGENT = b * TANGENT;
	}
	if (art != 4) {
		VERTEX = o + m * (VERTEX - o);
		NORMAL = m * NORMAL; TANGENT = m * TANGENT;
		if (art == 0) VERTEX += NORMAL * (0.5 + 0.5 * sin(zeit * 4.0)) * pumpen * smoothstep(0.02, 0.12, VERTEX.z);   // Der Hinterleib pumpt
		float k = art == 2 ? 1.0 : (art == 0 ? smoothstep(hals + 0.015, hals - 0.02, VERTEX.z) : 0.0);
		if (k > 0.0) {                                // Der Kopf schaut sich um und beißt zu
			vec3 h = vec3(0.0, 0.05, hals);
			mat3 q = dreh(vec3(0.0, 1.0, 0.0), sin(zeit * 1.4) * 0.12 * k) * dreh(vec3(1.0, 0.0, 0.0), (sin(zeit * 2.1) * 0.06 - maul * 0.35 * abs(sin(zeit * 14.0))) * k);
			VERTEX = h + q * (VERTEX - h);
			NORMAL = q * NORMAL; TANGENT = q * TANGENT;
		}
	}
}
void fragment() {
	//NAH
	vec3 f = texture(farbe, UV).rgb;
	ALBEDO = f * hell;
	NORMAL_MAP = texture(poren, UV).rgb;
	NORMAL_MAP_DEPTH = 1.25;
	float stumpf = matt * smoothstep(0.004, 0.02, f.r);
	ROUGHNESS = mix(0.36 + 0.25 * f.r, 0.92, stumpf); // Dunkler Panzer glänzt feucht
	SPECULAR = mix(0.55, 0.15, stumpf);
	EMISSION = spieler * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5) * 0.22;   // Hauch der Spielerfarbe am Rand
}
"
## Was der Kamera zu nahe kommt, löst sich in Punkte auf. So verdeckt die Spinne nie das Bild.
const NAH := "if (fract(52.98 * fract(dot(FRAGCOORD.xy, vec2(0.0671, 0.00584)))) > smoothstep(0.5, 1.15, -VERTEX.z / massstab)) discard;"
static var _shader := {}

static func stoff(art: String, spieler: Color, nah := false) -> ShaderMaterial:
	if not _shader.has(nah):
		_shader[nah] = Shader.new()
		_shader[nah].code = SHADER.replace("//NAH", NAH if nah else "")
	var m := ShaderMaterial.new()
	m.shader = _shader[nah]
	m.set_shader_parameter("farbe", load("res://modelle/tier_%s_farbe.jpg" % art))
	m.set_shader_parameter("poren", load("res://modelle/tier_%s_normal.jpg" % art))
	m.set_shader_parameter("spieler", spieler)
	m.set_shader_parameter("hals", HALS[art])
	m.set_shader_parameter("hell", HELL[art])
	m.set_shader_parameter("matt", 1.0 if art == "motte" else 0.0)
	return m
