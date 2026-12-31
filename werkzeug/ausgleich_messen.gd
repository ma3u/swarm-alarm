extends SceneTree
## Misst, wie ausgewogen das Spiel ist: Computer-Spinne gegen nachgeahmte Mitspieler, im Schnelldurchlauf.
##   godot --headless --fixed-fps 30 --path . -s werkzeug/ausgleich_messen.gd -- menschen=4 echt=0.2,0.8 k=0.5 runden=3 saat=1
## menschen: Zahl der Mitspieler, echt: wie gut sie wirklich spielen, k: welches Können sie angeben, spinne: Können der Spinne,
## art: welche Spinne, lernen: Können über die Runden behalten, alt: ohne Ausgleich
class Probe extends "res://skripte/verteidiger.gd":
	var o := {}
	func _festigkeit() -> float: return 1.0 if o.has("alt") else super()
	func _nachladen() -> float: return 1.0 if o.has("alt") else super()
	func _gerade(t: Tier) -> float:
		if o.has("alt"): t.schutz = 0.0
		return 0.5 if o.has("alt") else super(t)
var o := {}
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var t := a.split("="); o[t[0]] = t[1] if t.size() > 1 else "1"
	seed(int(o.get("saat", "1")))
	var v := Probe.new(); v.o = o; v.optionen = {"auto": "ja", "spinne": o.get("art", "baboon")}
	var netz := Netz.new(); root.add_child(netz)
	var klang := Klang.new(); root.add_child(klang)
	var feld := Spielfeld.new(); root.add_child(feld)
	await process_frame
	v.netz = netz; v.klang = klang; v.feld = feld; root.add_child(v)
	v.koennen = float(o.get("spinne", "0.5"))
	var arten := ["ameise", "wespe", "sandlaeufer", "motte", "walker", "heuschrecke", "minotaurus", "wanze"]
	var es: PackedStringArray = str(o.get("echt", "0.5")).split(",")
	var ks: PackedStringArray = str(o.get("k", "0.5")).split(",")
	for i in int(o.get("menschen", "4")):
		var t = v._neues_tier(arten[(i + int(o.get("saat", "1"))) % arten.size()], "P%d" % i, 0, i); t.koennen = float(ks[i % ks.size()]); t.ki = float(es[i % es.size()]); v._modell_dazu(t)
	v._auffuellen()
	while v._waermt: await process_frame
	for r in int(o.get("runden", "2")):
		if not o.has("lernen"):
			v.koennen = float(o.get("spinne", "0.5"))
			for t in v.tiere.values():
				if v._ist_mensch(t): t.koennen = float(ks[int(t.titel.substr(1)) % ks.size()])
		v._start()
		while v.phase == Verteidiger.SPIEL: await process_frame
		var l := []
		for t in v.tiere.values():
			if v._ist_mensch(t): l.append("%d/%d>%.2f" % [t.geklaut, t.erwischt, t.koennen])
		print("RUNDE m=%s gestohlen=%d dauer=%d gerettet=%d spinne>%.2f %s" % [o.get("menschen", "4"), v.gestohlen, 300 - v.zeit, v.gerettet, v.koennen, " ".join(l)])
	quit()
