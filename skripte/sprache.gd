class_name Sprache
## Deutsch oder Englisch. Jeder Text steht im Code gleich zweimal da: Sprache.t("Hallo", "Hello").
## Bei jedem Start gilt die Sprache des Geräts. Der Knopf auf der Startseite schaltet nur bis zum Beenden um.

static var _jetzt := ""

static func jetzt() -> String:
	if _jetzt == "":
		_jetzt = "de" if OS.get_locale_language() == "de" else "en"
	return _jetzt

static func setzen(s: String) -> void:
	_jetzt = s if s in ["de", "en"] else ""

static func wechseln() -> void:
	_jetzt = "en" if jetzt() == "de" else "de"

static func t(deutsch: String, englisch: String) -> String:
	return deutsch if jetzt() == "de" else englisch

## Für Textpaare aus den Regeln: ["Ameise", "Ant"]
static func w(paar: Array) -> String:
	return paar[0] if jetzt() == "de" else paar[1]

## Wer keinen Namen eintippt, heißt wie sein Tier. Die Quest schickt dann "#ameise", und jedes Gerät übersetzt es selbst.
static func figur(name_: String) -> String:
	var art := name_.trim_prefix("#")
	return w(Regeln.ARTEN[art]["titel"]) if name_.begins_with("#") and Regeln.ARTEN.has(art) else name_

## So wurde ein Insekt erwischt.
static func erwischt(wie: String) -> String:
	return t("GEFRESSEN!", "EATEN!") if wie == "gefressen" else t("GESTOCHEN!", "STUNG!")
