extends Node3D
## Startpunkt: Auf der Quest spielt man den Verteidiger, auf dem iPhone ein Insekt.
## Am Mac zum Testen:  godot -- --rolle=verteidiger   oder   godot -- --rolle=insekt

var optionen := {}

func _ready() -> void:
	var angaben := OS.get_cmdline_user_args()
	if OS.is_debug_build() and FileAccess.file_exists("user://optionen.txt"):      # Zum Messen auf der Quest, siehe werkzeug/quest_messen.sh
		angaben.append_array(FileAccess.get_file_as_string("user://optionen.txt").strip_edges().split(" ", false))
	for a in angaben:
		var t := a.trim_prefix("--").split("=", true, 1)
		optionen[t[0]] = t[1] if t.size() > 1 else "ja"

	if optionen.has("sprache"):
		Sprache.setzen(optionen["sprache"])

	var netz := Netz.new()
	netz.name = "Netz"
	add_child(netz)
	var klang := Klang.new()
	klang.name = "Klang"
	add_child(klang)
	var feld := Spielfeld.new()
	feld.name = "Spielfeld"
	add_child(feld)

	var rolle: String = optionen.get("rolle", "verteidiger" if ist_quest() else "insekt")
	var spieler: Node = Verteidiger.new() if rolle == "verteidiger" else InsektSpieler.new()
	spieler.name = "Spieler"
	spieler.netz = netz
	spieler.klang = klang
	spieler.feld = feld
	spieler.optionen = optionen
	add_child(spieler)
	if optionen.has("bremsen"):
		var b := Bremsen.new()
		b.feld = feld
		b.spieler = spieler
		add_child(b)

	if optionen.has("bild"):
		_bild_machen()
	elif optionen.has("ende_nach"):
		await get_tree().create_timer(float(optionen["ende_nach"])).timeout
		get_tree().quit()

## Auch Android-Handys melden sich als Android. Ihre Version trägt deshalb das Merkmal "handy" (export_presets.cfg).
## In project.godot muss openxr/enabled.handy vor openxr/enabled.android stehen, denn der erste Treffer gilt.
static func ist_quest() -> bool:
	return OS.get_name() == "Android" and not OS.has_feature("handy")

## Nur zum Testen: speichert nach einigen Sekunden ein Bildschirmfoto und beendet sich.
func _bild_machen() -> void:
	await get_tree().create_timer(float(optionen.get("nach", "4"))).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(optionen["bild"])
	get_tree().quit()
