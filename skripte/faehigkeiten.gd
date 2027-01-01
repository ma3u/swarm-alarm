class_name Faehigkeiten
extends Node3D
## Zeigt der Spinne an der Hand, was sie kann: ein Knopf mit der Taste, daneben der Name.
## Hell heißt bereit. Dunkel heißt warten, dann füllt sich der Ring und die Sekunden zählen herunter.

const KNOPF := "
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform float stand = 1.0;             // So voll ist der Ring
uniform float bereit = 1.0;
uniform vec3 farbe : source_color = vec3(1.0, 0.8, 0.2);
uniform float finger = 0.0;            // 0 = Buchstabe, 1 = rechter, -1 = linker Zeigefinger
float kapsel(vec2 p, vec2 a, vec2 b, float r) {
	vec2 h = b - a; p -= a;
	return length(p - h * clamp(dot(p, h) / dot(h, h), 0.0, 1.0)) - r;
}
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(1.0, -1.0);
	float r = length(p);
	float w = fract(atan(p.x, p.y) / 6.2831853);       // Der Ring beginnt oben und läuft wie eine Uhr
	vec3 innen = mix(vec3(0.05, 0.07, 0.06), farbe, bereit);
	vec3 ring = w < stand ? mix(farbe, vec3(1.0), bereit) : vec3(0.22, 0.25, 0.23);
	vec3 c = mix(innen, ring, smoothstep(0.76, 0.80, r));
	if (finger != 0.0) {                               // Eine Hand, die mit dem Zeigefinger drückt
		vec2 q = vec2(p.x * finger, p.y) / 0.62;
		float h = kapsel(q, vec2(-0.24, 0.86), vec2(-0.24, -0.3), 0.17);
		vec2 k = abs(q - vec2(0.10, -0.42)) - vec2(0.36, 0.26);
		h = min(h, length(max(k, 0.0)) + min(max(k.x, k.y), 0.0) - 0.18);      // Faust
		h = min(h, kapsel(q, vec2(-0.40, -0.55), vec2(-0.72, -0.12), 0.13));     // Daumen
		h = max(h, 0.045 - kapsel(q, vec2(0.04, 0.1), vec2(0.04, -0.28), 0.0));  // Die anderen Finger sind eingerollt
		h = max(h, 0.045 - kapsel(q, vec2(0.33, 0.1), vec2(0.33, -0.28), 0.0));
		c = mix(mix(vec3(0.85), vec3(0.08, 0.06, 0.02), bereit), c, smoothstep(-0.03, 0.03, h));
	}
	ALBEDO = c;
	ALPHA = smoothstep(1.0, 0.95, r) * mix(0.85, 1.0, bereit);
}
"
const HOCH := 0.056                    # Abstand der Zeilen
static var _shader: Shader

var _zeilen := []                      # [Knopf-Stoff, Buchstabe, Name]
var _hinweis: Label3D
var _platz := Vector3.ZERO

## tasten: ein Buchstabe oder "rechts"/"links" für den Zeigefinger
func bauen(tasten: Array, farbe: Color, platz: Vector3) -> Faehigkeiten:
	_platz = platz
	for i in tasten.size():
		var ort := Vector3(-0.05, -i * HOCH, 0)
		var bild := symbol(self, tasten[i], farbe, ort, 0.05, 5)
		var n := Formen.schild(self, "", ort + Vector3(0.034, 0, 0.001), 0.026, Color.WHITE, false)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		n.render_priority = 7
		n.outline_render_priority = 6
		_zeilen.append([bild[0], bild[1], n, bild[2]])
	_hinweis = Formen.schild(self, "", Vector3(0.01, HOCH, 0.001), 0.03, Color("ff8a5c"), false)
	_hinweis.render_priority = 7
	_hinweis.outline_render_priority = 6
	return self

## Ein einzelner Knopf: [Stoff, Buchstabe, Bild]
static func symbol(eltern: Node3D, taste: String, farbe: Color, ort: Vector3, groesse: float, rang: int) -> Array:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = KNOPF
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("farbe", farbe)
	var zeigefinger := taste in ["rechts", "links"]
	m.set_shader_parameter("finger", 0.0 if not zeigefinger else (1.0 if taste == "rechts" else -1.0))
	m.render_priority = rang
	var q := QuadMesh.new()
	q.size = Vector2.ONE * groesse
	var bild := Formen.teil(eltern, q, m, ort)
	var b := Formen.schild(eltern, "" if zeigefinger else taste, ort + Vector3(0, 0, 0.002), groesse * 0.64, Color("141008"), false)
	b.outline_size = 0
	b.render_priority = rang + 2
	return [m, b, bild]

## Der Knopf, der gerade am meisten hilft, pulsiert groß. -1 = keiner.
func betonen(i: int) -> void:
	for n in _zeilen.size():
		_zeilen[n][3].scale = Vector3.ONE * (1.3 + 0.12 * sin(Time.get_ticks_msec() * 0.01) if n == i else 1.0)

## Eine Zeile über den Knöpfen, wenn gerade etwas Besonderes los ist.
func hinweis(text: String) -> void:
	_hinweis.text = text

## stand: 0 leer bis 1 voll. warten: Sekunden, bis es wieder geht (0 = bereit).
func setzen(i: int, name_: String, stand: float, warten: float) -> void:
	var z: Array = _zeilen[i]
	var bereit := warten <= 0.0
	z[0].set_shader_parameter("stand", clampf(stand, 0.0, 1.0))
	z[0].set_shader_parameter("bereit", 1.0 if bereit else 0.0)
	z[1].modulate = Color("141008") if bereit else Color(0.85, 0.85, 0.85)
	z[2].text = name_ if bereit else "%s in %d" % [name_, ceili(warten)]
	z[2].modulate = Color.WHITE if bereit else Color(0.72, 0.76, 0.74)

func _process(_dt: float) -> void:
	var k := get_viewport().get_camera_3d()
	if k and visible:
		var b := k.global_basis.orthonormalized()          # Immer lesbar, egal wie man die Hand dreht
		global_transform = Transform3D(b, (get_parent() as Node3D).global_position + b * _platz)
