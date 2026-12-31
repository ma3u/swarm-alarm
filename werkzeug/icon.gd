extends "res://werkzeug/logo.gd"
## Baut das App-Symbol aus den echten Tieren des Spiels: Spinne im Netz, davor die Hornisse.
##   godot --path . --resolution 640x400 -s werkzeug/icon.gd

const SEITE := 1024

func _initialize() -> void:
	root.add_child(Klang.new())
	for i in 3:
		await process_frame
	var spinne := await _spinne()
	var wespe := await _wespe()
	_bild = SubViewport.new()
	_bild.size = Vector2i(SEITE, SEITE)
	_bild.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_bild)
	_grund()
	_netz(Vector2(512, 430))
	_tier(spinne, Rect2(-298, 40, 1620, 0), 0.0)
	_tier(wespe, Rect2(225, 640, 600, 0), 0.0)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var b := _bild.get_texture().get_image()
	b.convert(Image.FORMAT_RGB8)            # Apple erlaubt keine Transparenz
	b.save_png("res://icon-1024.png")
	b.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	b.save_png("res://icon.png")
	b.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	b.save_png("res://docs/bilder/icon.png")
	print("ICON fertig")
	quit()

func _grund() -> void:
	var r := ColorRect.new()
	r.size = Vector2(SEITE, SEITE)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type canvas_item;
void fragment() {
	float d = distance(UV, vec2(0.5, 0.36));
	vec3 f = mix(vec3(1.0, 0.97, 0.72), vec3(0.74, 0.86, 0.32), smoothstep(0.1, 0.5, d));
	COLOR = vec4(mix(f, vec3(0.05, 0.27, 0.13), smoothstep(0.42, 0.95, d)), 1.0);
}"
	r.material = m
	_bild.add_child(r)

func _netz(mitte: Vector2) -> void:
	var n := 14
	for i in n:
		var w := TAU * (i + 0.35) / n
		_faden([mitte, mitte + Vector2.from_angle(w) * 1100.0], 5.0)
		for ring in range(1, 8):
			var weit := 95.0 * ring + 9.0 * ring * ring
			var a := mitte + Vector2.from_angle(w) * weit
			var b := mitte + Vector2.from_angle(w + TAU / n) * weit
			var tief := (a + b) * 0.5 + (mitte - (a + b) * 0.5) * 0.13
			var p: Array = []
			for s in 13:
				p.append(a.bezier_interpolate(a.lerp(tief, 0.66), b.lerp(tief, 0.66), b, s / 12.0))
			_faden(p, 4.0)

func _faden(punkte: Array, breit: float) -> void:
	var l := Line2D.new()
	l.points = PackedVector2Array(punkte)
	l.width = breit
	l.antialiased = true
	l.default_color = Color(1, 1, 1, 0.6)
	_bild.add_child(l)
