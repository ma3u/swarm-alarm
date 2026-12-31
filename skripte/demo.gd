class_name Demo
extends Node
## Vorführung für die Vorschau-Videos: Die Riesenspinne spielt selbst, die Kamera folgt ihr oder einem Tier.
##   --demo=quest   oder   --demo=ameise / heuschrecke / wespe / motte / wanze

var v: Verteidiger
var held: Verteidiger.Tier
var anzeige: HandyAnzeige
var kamera: Camera3D
var uhr := 0.0
var _text := ""
var _text_uhr := 0.0
var _ladung_alt := -1
var _blick := Vector3(0, Regeln.BODEN - 0.6, 0)

func beginnen(vert: Verteidiger, was: String) -> void:
	v = vert
	v._start()
	v._tafel.visible = was == "quest"
	var arten := ["ameise", "wespe", "heuschrecke", "hundertfuesser", "wanze", "motte"]
	if was in Regeln.ARTEN and not was in arten:      # Die seltenen Käfer tauschen mit der Ameise
		arten[0] = was
	var namen := ["Mia", "Leo", "Kim", "Ben", "Zoe", "Tom"]
	for t: Verteidiger.Tier in v.tiere.values():
		v._entfernen(t)
	for i in arten.size():
		var t := v._neues_tier(arten[i], namen[i], 0, i)
		if t.b.fliegt():
			t.b.pos = Vector3(-1.2 + i * 0.5, Regeln.BODEN - 3.4 - (i % 3) * 0.6, -0.6 + (i % 2) * 0.7)
		else:                                      # Schon ein Stück vom Nest weg, damit gleich etwas los ist
			t.b.pos = Regeln.NESTER[arten[i]] * Vector3(0.75, 0, 0.75) + Vector3(0, Regeln.BODEN + 0.07, 0)
		if held == null and arten[i] == was:
			held = t
			t.b.pos = Regeln.NESTER[was]
			t.b._grenzen()
			t.kann_pause = 0.8
		t.lieblings = [1, 2, 4, 0, 3, 3][i]
		t.b.schau(Regeln.futter_ort(t.lieblings) - t.b.pos)
		v._modell_dazu(t)
	if held:
		held.modell.schild.visible = false
		held.modell.licht_an()
		v.spinne.queue_free()
		v.spinne = Riesenspinne.new().bauen(false, v.spinnen_art)
		v.add_child(v.spinne)
		v._r_info.visible = false
		v._l_info.visible = false
		kamera = Camera3D.new()
		kamera.fov = 68
		kamera.near = 0.03
		add_child(kamera)
		kamera.make_current()
		InsektSpieler.kamera_folgen(kamera, held.b, 1000.0, v._kopf.global_position)
		var c := CanvasLayer.new()
		add_child(c)
		anzeige = HandyAnzeige.new()
		anzeige.art = held.b.art
		anzeige.farbe = Regeln.FARBEN[held.farbe]
		anzeige.spinnen_art = v.spinnen_art
		c.add_child(anzeige)

func _process(dt: float) -> void:
	if v == null:
		return
	uhr += dt
	if held == null:
		var nah := v._auto_ziel(9.0)
		var ort := v._kopf.global_position
		var ziel := Vector3(ort.x * 0.6, Regeln.BODEN - 0.6, ort.z * 0.6)      # Geradeaus durch das Netz
		if nah:
			ziel = ziel.lerp(nah.b.pos, 0.4)
		_blick = _blick.lerp(ziel, 1.0 - exp(-2.8 * dt))
		v._kopf.look_at(_blick, Regeln.OBEN)
		return
	if held.zustand == Verteidiger.FLIEGT:
		if held.kann_pause <= 0.0 and held.flucht <= 0.0:
			var d := held.b.pos.distance_to(Regeln.futter_ort(held.lieblings))
			if d < 3.4 and d > 1.0:
				v._faehigkeit(held)
		InsektSpieler.kamera_folgen(kamera, held.b, dt, v._kopf.global_position)
	anzeige.phase = v.phase
	anzeige.zeit = v.zeit
	anzeige.gestohlen = v.gestohlen
	anzeige.reste = v.reste
	anzeige.ladung = held.ladung
	var am := Regeln.am_schatz(held.b.pos, v.reste) if held.ladung < 0 and held.zustand == Verteidiger.FLIEGT else -1
	anzeige.lose = 1.0 - v.reste[am] / Regeln.SCHATZ_FEST if am >= 0 else -1.0
	InsektSpieler.heimweg_zeigen(v.feld, held.b, held.ladung >= 0)
	_text_uhr -= dt
	if held.ladung != _ladung_alt:
		_text_uhr = 1.8
		_text = Sprache.t("GEPACKT!", "GOT IT!") if held.ladung >= 0 else (Sprache.t("GESTOHLEN! %d von %d", "STOLEN! %d of %d") % [v.gestohlen, v.reste.size()] if held.zustand == Verteidiger.FLIEGT else "")
		_ladung_alt = held.ladung
	anzeige.spinnen_leben = v.spinnen_leben
	anzeige.stick = anzeige.stick.lerp(held.lenk, 0.3)
	anzeige.bereit = 1.0 - held.kann_pause / float(Regeln.ARTEN[held.b.art]["kann_pause"])
	anzeige.knopf_an = held.wirkt > 0.0
	anzeige.zappeln = clampf((Regeln.GEFANGEN_MAX - held.uhr) / 2.4, 0, 1) if held.zustand == Verteidiger.GEFANGEN else -1.0
	if held.zustand == Verteidiger.GEFANGEN:
		InsektSpieler.kamera_folgen(kamera, held.b, dt, v._kopf.global_position)
	anzeige.gross_text = ""
	if held.zustand != Verteidiger.TOT:
		anzeige.wissen = ""
	anzeige.klein_text = ""
	if held.zustand == Verteidiger.TOT:
		anzeige.gross_text = Sprache.erwischt(held.ende_text)
		if anzeige.wissen == "":
			anzeige.wissen = Regeln.wissen(held.b.art)
		anzeige.klein_text = Sprache.t("In %d wieder in deinem Bau", "Back in your nest in %d") % maxi(1, ceili(held.uhr))
	elif am >= 0:
		anzeige.gross_text = Sprache.t("KNABBER, KNABBER!", "NIBBLE, NIBBLE!")
	elif _text_uhr > 0.0:
		anzeige.gross_text = _text
		if held.ladung >= 0:
			anzeige.klein_text = Sprache.t("Trag %s in deinen Bau!", "Carry %s to your nest!") % Regeln.schatz_wen(held.ladung)
	anzeige.ziel_suchen(kamera, held.b.pos)
