class_name Werkzeuge
## Giftstachel (rechts) und Spinndrüse (links). Quest und iPhone zeigen dieselben Modelle.

const KOPF := Vector3(0, 0.03, -0.5)     # Spitzer Teil des Stachels, gesehen von der Hand
const DUESE := Vector3(0, 0, -0.28)      # Hier kommt der Faden heraus
static var _bauteile := {}

static func _stoffe() -> Dictionary:
	return {
		"panzer": Bau.panzer(Color("5c4234"), 0.35), "dunkel": Bau.panzer(Color("241618"), 0.12), "haar": Formen.stoff(Color("6b4a35")),
		"klinge": Formen.stoff(Color("b4ff2a"), 0.9), "faden": Formen.stoff(Color(0.93, 0.95, 0.9), 0.35), "schleim": Bau.schleim(),
	}

static func kralle() -> Node3D:
	var n := Node3D.new()
	if not _bauteile.has("kralle"):
		var b := Bau.new(8)
		var bahn := [Vector3(0, 0, 0.02), Vector3(0, 0.03, -0.12), Vector3(0, 0.07, -0.25), Vector3(0, 0.085, -0.38), Vector3(0, 0.065, -0.5), Vector3(0, 0.02, -0.61), Vector3(0, -0.045, -0.71)]
		b.bogen("dunkel", bahn, 0.038, 0.002, 12)
		b.kugel("panzer", Vector3(0, 0.075, -0.27), Vector3(0.055, 0.05, 0.085), Vector3(0.1, 0, 0))   # Giftblase
		b.kugel("panzer", Vector3(0, 0.006, -0.03), Vector3(0.058, 0.055, 0.115))      # Gelenk: schließt das Bein ab
		b.haare(Vector3(0, 0.006, -0.03), Vector3(0.058, 0.055, 0.115), 200, 0.032, 0.0015)
		b.haare(Vector3(0, 0.02, -0.08), Vector3(0.03, 0.03, 0.11), 150, 0.035, 0.0015)
		for i in 9:
			var t := 1.4 + i * 0.48
			var j := mini(int(t), bahn.size() - 2)
			var p: Vector3 = bahn[j].lerp(bahn[j + 1], t - j)
			b.stab("dunkel", p, p + Vector3(0, -0.035 + i * 0.002, 0.03), 0.009, 0.0, 5)
		_bauteile["kralle"] = b.fertig()
		var s := Bau.new(1)
		var spitze: Vector3 = bahn[bahn.size() - 1]
		s.bogen("klinge", [bahn[5] + Vector3(0, -0.006, 0), bahn[5].lerp(spitze, 0.5) + Vector3(0, -0.004, 0), spitze + Vector3(0, -0.01, -0.01)], 0.009, 0.001, 6)
		s.bogen("schleim", [spitze, spitze + Vector3(0, -0.04, 0), spitze + Vector3(0, -0.08, 0)], 0.006, 0.002, 6)
		s.kugel("schleim", spitze + Vector3(0, -0.09, 0), Vector3(0.01, 0.016, 0.01), Vector3.ZERO, 8)
		_bauteile["scharf"] = s.fertig()
		var v := Bau.new(9)
		for i in 9:
			var j := mini(int(1 + i * 0.5), bahn.size() - 1)
			v.kugel("schleim", bahn[j] + Vector3(sin(i * 2.0) * 0.012, 0, 0), Vector3(0.045, 0.04, 0.05) * (1.1 - i * 0.05), Vector3.ZERO, 9)
			v.stab("schleim", bahn[j], bahn[j] + Vector3(0, -0.09 - (i % 3) * 0.03, 0), 0.01, 0.002, 5)
		_bauteile["vergiftet"] = v.fertig()
	Bau.zeigen(n, _bauteile["kralle"], _stoffe())
	Bau.zeigen(n, _bauteile["scharf"], _stoffe()).name = "Scharf"
	var g := Bau.zeigen(n, _bauteile["vergiftet"], _stoffe())
	g.name = "Vergiftet"
	g.visible = false
	return n

static func druese() -> Node3D:
	var n := Node3D.new()
	if not _bauteile.has("druese"):
		var b := Bau.new(12)
		b.kugel("panzer", Vector3(0, 0, -0.08), Vector3(0.05, 0.048, 0.11))
		b.haare(Vector3(0, 0, -0.08), Vector3(0.05, 0.048, 0.11), 200, 0.032, 0.0015)
		for i in 3:
			var a := TAU * i / 3.0 + 0.5
			b.stab("dunkel", Vector3(cos(a) * 0.022, sin(a) * 0.022, -0.15), Vector3(cos(a) * 0.026, sin(a) * 0.026, -0.26), 0.019, 0.007, 8)
			b.kugel("faden", Vector3(cos(a) * 0.026, sin(a) * 0.026, -0.265), Vector3.ONE * 0.009, Vector3.ZERO, 6)
		_bauteile["druese"] = b.fertig()
		var k := Bau.new(21)
		for i in 26:
			var u := Vector3(k._zufall.randfn(), k._zufall.randfn(), k._zufall.randfn()).normalized()
			var w := u.cross(Vector3(k._zufall.randfn(), k._zufall.randfn(), k._zufall.randfn())).normalized()
			var alt := u * 0.085
			for j in 7:
				var neu := (u * cos((j + 1) * 0.9) + w * sin((j + 1) * 0.9)) * 0.085
				k.stab("faden", alt, neu, 0.0022, 0.0022, 3)
				alt = neu
		_bauteile["kokon"] = k.fertig()
	Bau.zeigen(n, _bauteile["druese"], _stoffe())
	var ko := Bau.zeigen(n, _bauteile["kokon"], _stoffe(), Vector3(0, 0.1, -0.02))
	ko.name = "Kokon"
	ko.visible = false
	return n
