class_name Effekte
## Was man bei einem Ereignis sieht und hört. Gleich auf Quest und iPhone.

static func zeigen(was: String, d: Dictionary, feld: Spielfeld, klang: Klang) -> void:
	var ort: Vector3 = d.get("pos", Vector3(0, 1, 0))
	var farbe: Color = Regeln.FARBEN[d.get("farbe", 6)]
	match was:
		"zack":
			feld.funken(ort, farbe, 26)
			feld.funken(ort, Color("a8e02a"), 22)
			klang.spiele("zack", ort)
		"biss":
			feld.funken(ort, Spielfeld.FUTTER_FARBEN[d["futter"]], 7)
			klang.spiele("biss", ort, -5.0)
		"alarm":                                  # Das Netz zittert
			feld.welle(ort, Color("ff4d3a"), 0.75)
			klang.spiele("alarm", ort)
		"gepackt":
			feld.funken(ort, Spielfeld.FUTTER_FARBEN[d["futter"]], 40)
			feld.welle(ort, Color("ff4d3a"), 1.2)
			klang.spiele("gepackt", ort)
		"gestohlen":
			for i in 6:
				feld.funken(ort + Vector3(cos(TAU * i / 6.0), 0.0, sin(TAU * i / 6.0)) * 0.3, Color.from_hsv(i / 6.0, 0.7, 1.0), 10)
			feld.welle(ort, Color("ffd23c"), 1.6)
			klang.spiele("gestohlen", ort, 4.0)
			klang.spiele("gestohlen")
		"zurueck":
			feld.funken(ort, Color("fff7c2"), 24)
			feld.welle(ort, Color("dfe8d0"), 0.8)
			klang.spiele("zurueck", ort)
		"benommen":
			feld.welle(ort, Color("ffd23c"), 1.4)
			klang.spiele("horn", ort)
		"schuss":
			klang.spiele("schuss", ort)
		"klebt":
			feld.funken(ort, Color("f2f4ea"), 10)
			klang.spiele("gefangen", ort)
		"absprung":
			feld.funken(ort, Color("dfe8d0"), 14)
			klang.spiele("absprung", ort)
		"rueckzug":
			klang.spiele("rueckzug", ort)
		"landung":
			feld.welle(ort, Color("dfe8d0"), 1.1)
			klang.spiele("landung", ort)
		"gefressen":
			feld.funken(ort, farbe, 20)
			feld.funken(ort, Color("a8e02a"), 34)
			klang.spiele("fressen", ort)
		"spinnenbiss":
			feld.funken(ort, Color("d8263c"), 22)
			klang.spiele("biss", ort)
		"beben":
			feld.welle(ort, Color("c9a26a"), d.get("weite", Regeln.BEBEN_WEITE))
			klang.spiele("beben", ort)
		"klebnetz":
			feld.klebnetz(ort)
			klang.spiele("klebnetz", ort)
		"tanz":                                   # Bunte Funken im Kreis
			for i in 8:
				feld.funken(ort + Vector3(cos(TAU * i / 8.0), 0.0, sin(TAU * i / 8.0)) * 0.9, Color.from_hsv(i / 8.0, 0.75, 1.0), 9)
			feld.welle(ort, Color("38a8ff"), 2.4)
			klang.spiele("tanz", ort)
		"blitz":
			feld.funken(ort, Color("f5e6a8"), 14)
			klang.spiele("blitz", ort)
		"zirpen":
			for w: float in [0.8, 1.6, 2.6]:
				feld.welle(ort, Color("fff2b0"), w)
			klang.spiele("zirpen", ort)
		"hornstoss":
			feld.funken(ort, Color("d8b98a"), 12)
			klang.spiele("horn", ort)
		"abgeprallt":
			feld.funken(ort, Color("fff7c2"), 24)
			klang.spiele("gift", ort)
		"bohren":
			feld.funken(ort, Color("c98a4a"), 16)
			klang.spiele("bohren", ort)
		"schnapp":
			feld.funken(ort, Color("f2f4ea"), 20)
			klang.spiele("gefangen", ort)
		"frei":
			feld.funken(ort, farbe, 16)
			klang.spiele("frei", ort)
		"gift":
			feld.funken(d["nach"], Color("a8e02a"), 30)
			klang.spiele("gift", d["von"])
		"wolke":
			feld.wolke(ort)
			klang.spiele("wolke", ort)
		"sprung":
			klang.spiele("sprung", ort)
		"sturz":
			feld.funken(ort, farbe, 8)
			klang.spiele("frei", ort)
		"schuppen":
			feld.funken(ort, Color("d8d0b0"), 60)
			klang.spiele("schuppen", ort)
		"ruf":
			feld.welle(ort, farbe, 0.6)
			klang.spiele("ruf", ort)
		"start":
			klang.spiele("start")
		"ende":
			klang.spiele("gerettet" if d["gerettet"] else "schwarm")
