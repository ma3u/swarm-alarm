class_name Kokon
extends Node3D
## Ein Insekt, das die Spinne eingewickelt hat. Der Kopf ist der echte Foto-Scan und bewegt sich noch.
## Die Seide liegt eng am Körper an, die Beine drücken sich darunter ab. Gebaut von werkzeug/kokons_bauen.gd.

static var _seide: StandardMaterial3D

var _kopf: ShaderMaterial
var _zeit := randf() * 10.0
var _frisch := 1.0                # 0..1: wird gerade eingewickelt

static func seide() -> StandardMaterial3D:
	if _seide == null:
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://modelle/kokon_farbe.jpg")
		m.normal_enabled = true
		m.normal_texture = load("res://modelle/kokon_normal.jpg")
		m.normal_scale = 0.9
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.5
		m.metallic_specular = 0.45
		m.rim_enabled = true              # Licht scheint durch die feinen Fäden am Rand
		m.rim = 0.35
		m.rim_tint = 0.6
		_seide = m
	return _seide

func bauen(art: String) -> Kokon:
	var mi := MeshInstance3D.new()
	mi.mesh = load("res://modelle/kokon_%s.res" % art)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_kopf = TierScan.stoff(art, Color.BLACK)
	_kopf.set_shader_parameter("pumpen", 0.0)
	mi.set_surface_override_material(0, seide())
	mi.set_surface_override_material(1, _kopf)
	add_child(mi)
	return self

func einwickeln() -> void:
	_frisch = 0.0

## Es ruckt ab und zu und versucht freizukommen.
func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	_zeit += dt
	_frisch = minf(1.0, _frisch + dt / 0.35)
	var ruck := pow(maxf(0.0, sin(_zeit * 0.9)), 12.0)
	rotation = Vector3(sin(_zeit * 31.0) * 0.05, sin(_zeit * 23.0) * 0.07, sin(_zeit * 27.0) * 0.06) * ruck
	scale = Vector3(lerpf(0.4, 1.0, _frisch), lerpf(0.4, 1.0, _frisch), 1.0)
	_kopf.set_shader_parameter("zeit", _zeit)
	_kopf.set_shader_parameter("maul", ruck)
