extends SceneTree
## Baut das Logo aus den echten Tieren des Spiels: Die Spinne steht auf der Schrift, die Hornisse greift an.
##   godot --path . --resolution 640x400 -s werkzeug/logo.gd

const GROSS := Vector2i(1240, 1100)
const GRUEN := Color("0b2413")

var _bild: SubViewport

func _initialize() -> void:
	root.add_child(Klang.new())
	for i in 3:
		await process_frame
	var spinne := await _spinne()
	var wespe := await _wespe()
	_bild = SubViewport.new()
	_bild.size = GROSS
	_bild.transparent_bg = true
	_bild.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_bild)
	var zeilen := [["SWARM", 348.0, Color("fff3b0"), Color("f59a0c")], ["ALARM", 602.0, Color("ff8a5c"), Color("b5101f")]]
	for z: Array in zeilen:                 # Erst alle dunklen Ränder, dann die Farben
		_schrift(z[0], z[1] + 12, 74, GRUEN, GRUEN)
	for z: Array in zeilen:
		_schrift(z[0], z[1], 46, Color("fff8dc"), Color("d9c58a"))
		_schrift(z[0], z[1], 32, GRUEN, GRUEN)
		_schrift(z[0], z[1], 0, z[2], z[3])
	_tier(spinne, Rect2(178, 6, 900, 0), 0.0)
	_tier(wespe, Rect2(905, 655, 330, 0), 0.0)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var fertig := _bild.get_texture().get_image()
	fertig = fertig.get_region(fertig.get_used_rect())
	fertig.resize(720, roundi(720.0 * fertig.get_height() / fertig.get_width()), Image.INTERPOLATE_LANCZOS)
	fertig.save_png("res://logo.png")
	fertig.resize(520, roundi(520.0 * fertig.get_height() / fertig.get_width()), Image.INTERPOLATE_LANCZOS)
	fertig.save_webp("res://docs/bilder/logo.webp", true, 0.9)
	print("LOGO ", fertig.get_size())
	quit()

func _schrift(text: String, oben: float, rand: int, farbe: Color, unten: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load("res://schrift/oxanium-latin-800-normal.woff2"))
	l.add_theme_font_size_override("font_size", 300)
	l.add_theme_constant_override("outline_size", rand)
	l.add_theme_color_override("font_outline_color", Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, oben - 75)
	l.size = Vector2(GROSS.x, 375)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type canvas_item;
uniform vec4 oben : source_color; uniform vec4 unten : source_color; varying float y;
void vertex() { y = VERTEX.y; }
void fragment() { COLOR = vec4(mix(oben.rgb, unten.rgb, smoothstep(75.0, 290.0, y)), COLOR.a); }"
	m.set_shader_parameter("oben", farbe)
	m.set_shader_parameter("unten", unten)
	l.material = m
	_bild.add_child(l)

func _tier(bild: Image, wo: Rect2, dreh: float) -> void:
	var t := ImageTexture.create_from_image(bild)
	for schatten: bool in [true, false]:
		var s := Sprite2D.new()
		s.texture = t
		s.centered = false
		s.scale = Vector2.ONE * wo.size.x / bild.get_width()
		s.rotation = dreh
		s.position = wo.position + (Vector2(8, 16) if schatten else Vector2.ZERO)
		s.modulate = Color(0.02, 0.06, 0.03, 0.5) if schatten else Color.WHITE
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_bild.add_child(s)

func _studio() -> SubViewport:
	var w := SubViewport.new()
	w.size = Vector2i(1800, 1350)
	w.transparent_bg = true
	w.msaa_3d = Viewport.MSAA_8X
	w.own_world_3d = true
	w.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(w)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0, 0, 0, 0)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color(0.95, 0.92, 0.85)
	e.environment.ambient_light_energy = 1.3
	w.add_child(e)
	for d: Array in [[Vector3(-45, 145, 0), 2.6, Color(1, 0.93, 0.78)], [Vector3(-30, -20, 0), 2.2, Color(1, 0.8, 0.5)], [Vector3(-20, -130, 0), 1.0, Color(0.8, 0.9, 1)]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = d[0]
		l.light_energy = d[1]
		l.light_color = d[2]
		w.add_child(l)
	return w

func _foto(w: SubViewport, von: Vector3, nach: Vector3, winkel: float) -> Image:
	var k := Camera3D.new()
	k.fov = winkel
	w.add_child(k)
	k.current = true
	k.look_at_from_position(von, nach, Vector3.UP)
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var b := w.get_texture().get_image()
	b = b.get_region(b.get_used_rect())
	b.generate_mipmaps()
	return b

func _spinne() -> Image:
	var w := _studio()
	var s := Riesenspinne.new().bauen(false, "baboon")
	w.add_child(s)
	var k := Transform3D(Basis.IDENTITY, Vector3(0, Regeln.BODEN + 0.75, 0))
	for i in 60:
		s.setze(k, Transform3D(Basis.from_euler(Vector3(0.5, -0.2, 0)), k.origin + Vector3(0.38, -0.3, -0.4)), Transform3D(Basis.from_euler(Vector3(0.1, 0.3, 0)), k.origin + Vector3(-0.36, -0.3, -0.4)))
		await process_frame
	return await _foto(w, k.origin + Vector3(0, 2.7, -5.0), k.origin + Vector3(0, -0.35, 0.3), 24.0)

func _wespe() -> Image:
	var w := _studio()
	var h := InsektModell.new().bauen("wespe", Color.WHITE, "")
	h.echte_farben()
	h.aufrecht = true
	w.add_child(h)
	for i in 14:
		h.setze(Vector3.ZERO, 0.75, 0.0)
		await process_frame
	return await _foto(w, Vector3(0.1, 0.55, -1.1), Vector3.ZERO, 40.0)
