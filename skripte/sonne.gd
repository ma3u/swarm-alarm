class_name Sonne
extends Node3D
## Die Sonne am Himmel und die Lichtflecken, die sie in ein Objektiv zaubert (Linsenlicht, englisch lens flare).
## Alles steckt in einem einzigen Bild-Durchgang. Stämme und die Hand vor der Sonne löschen die Flecken weich aus.

const RICHTUNG := Vector3(0.36, 0.60, -0.715)      # Dort steht sie, vom Netz aus gesehen (x rechts, y oben, -z in den Wald)
const WEIT := 34.0
## Art (0 Sonne, 1 Schein, 2 Fleck, 3 Ring), Ort auf der Linie (0 = Sonne, 1 = Bildmitte, 2 = gegenüber), Größe, Farbe
const TEILE := [
	[0, 0.0, 0.52, Color(1.0, 0.93, 0.72)],
	[1, 0.0, 1.1, Color(1.0, 0.80, 0.45, 0.42)],
	[2, 0.55, 0.055, Color(1.0, 0.75, 0.35, 0.5)],
	[2, 0.80, 0.030, Color(0.55, 1.0, 0.55, 0.55)],
	[2, 1.25, 0.075, Color(0.45, 0.85, 1.0, 0.36)],
	[2, 1.45, 0.038, Color(1.0, 0.55, 0.75, 0.5)],
	[3, 1.80, 0.17, Color(0.75, 0.85, 1.0, 0.42)],
	[2, 2.05, 0.10, Color(1.0, 0.82, 0.45, 0.3)],
]
const SHADER := "
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
varying flat vec4 was;                 // Art, Zeit
varying flat vec4 farbe;
void vertex() { was = INSTANCE_CUSTOM; farbe = COLOR; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = 0.0;
	vec3 f = farbe.rgb;
	if (was.x < 0.5) {                 // Sonnenscheibe mit feinen Strahlen
		float w = atan(p.y, p.x);
		float strahl = pow(abs(sin(w * 4.0 + 0.4)), 26.0) * 0.8 + pow(abs(sin(w * 7.0 + was.y * 0.05)), 40.0) * 0.45;
		float weich = max(0.0, 1.0 - r);
		a = smoothstep(0.17, 0.13, r) * 1.2 + exp(-r * r * 26.0) * 0.8 + strahl * pow(weich, 2.6) * 0.75 + pow(weich, 3.0) * 0.35;
		f = mix(f, vec3(1.0), smoothstep(0.24, 0.10, r));
	} else if (was.x < 1.5) {          // Warmer Schein
		a = pow(max(0.0, 1.0 - r), 2.4);
	} else if (was.x < 2.5) {          // Sechseckiger Fleck wie von einer Blende
		vec2 q = abs(p);
		float s = max(q.x * 0.866 + q.y * 0.5, q.y);
		a = smoothstep(0.86, 0.78, s) * (0.55 + 0.45 * smoothstep(0.3, 0.84, s));
	} else {                           // Regenbogenring
		a = smoothstep(0.72, 0.84, r) * smoothstep(1.0, 0.90, r);
		f = 0.55 + 0.45 * cos(6.2831853 * ((r - 0.72) * 3.2 + vec3(0.0, 0.33, 0.67)));
	}
	ALBEDO = f * a * farbe.a;
}
"
static var _staemme := []              # [Anfang, Ende, Dicke] in Wald-Koordinaten

var _bild: MultiMesh
var _hell := 0.0
var _uhr := 0.0

## Der Wald meldet hier seine Stämme und Äste an.
static func stamm(punkte: Array, dick: float, ende: float) -> void:
	for i in punkte.size() - 1:
		_staemme.append([punkte[i], punkte[i + 1], lerpf(dick, ende, (i + 0.5) / (punkte.size() - 1))])

static func vergessen() -> void:
	_staemme.clear()

func _ready() -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SHADER
	m.render_priority = 100
	_bild = MultiMesh.new()
	_bild.transform_format = MultiMesh.TRANSFORM_3D
	_bild.use_colors = true
	_bild.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 2.0
	_bild.mesh = q
	_bild.instance_count = TEILE.size()
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _bild
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3.ONE * -60.0, Vector3.ONE * 120.0)
	add_child(mi)

## Wie viel von der Sonne sieht man? Misst den Abstand der Blicklinie zu jedem Stamm.
func _frei(auge: Vector3) -> float:
	var frei := 1.0
	var fern := auge + RICHTUNG * 40.0
	for s: Array in _staemme:
		var p := Geometry3D.get_closest_points_between_segments(auge, fern, s[0], s[1])
		var weg := p[0].distance_to(auge)
		if weg > 0.3:
			var breit := 0.035 * weg + 0.02
			frei *= smoothstep(-breit, breit, p[0].distance_to(p[1]) - float(s[2]))
			if frei <= 0.0:
				return 0.0
	return frei

func _process(dt: float) -> void:
	_uhr += dt
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var lage := global_transform.affine_inverse() * k.global_transform
	var auge := lage.origin
	var vorne := -lage.basis.z.normalized()
	var mitte := vorne.dot(RICHTUNG)          # 1 = genau in die Sonne geschaut
	# Blätter im Wind lassen das Licht flackern
	var ziel := _frei(auge) * (0.88 + 0.12 * sin(_uhr * 2.3 + auge.x * 3.0) * sin(_uhr * 3.7 + auge.y * 2.0)) if mitte > 0.2 else 0.0
	_hell = lerpf(_hell, ziel, 1.0 - exp(-10.0 * dt))
	visible = mitte > 0.2 and _hell > 0.01
	if not visible:
		return
	var fleck := _hell * smoothstep(0.45, 0.85, mitte)      # Am Bildrand verschwinden die Flecken
	var achse := vorne * mitte - RICHTUNG
	for i in TEILE.size():
		var t: Array = TEILE[i]
		var hin := (RICHTUNG + achse * float(t[1])).normalized()
		var gross: float = t[2] * WEIT * (1.0 if i > 1 else lerpf(0.75, 1.0, smoothstep(0.6, 1.0, mitte)))
		var b := Basis.looking_at(hin, lage.basis.y)
		_bild.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * gross), auge + hin * WEIT))
		var f: Color = t[3]
		f.a *= _hell if i < 2 else fleck
		_bild.set_instance_color(i, f)
		_bild.set_instance_custom_data(i, Color(float(t[0]), _uhr, 0, 0))
