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
			feld.funken(ort, Spielfeld.FUTTER_FARBEN[d["futter"]], 40 if d["weg"] else 16)
			klang.spiele("biss", ort)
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
			feld.welle(ort, Color("c9a26a"), Regeln.BEBEN_WEITE)
			klang.spiele("beben", ort)
		"klebnetz":
			feld.klebnetz(ort)
			klang.spiele("klebnetz", ort)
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
