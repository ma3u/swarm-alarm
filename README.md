# Swarm Alarm

Ein Partyspiel für die ganze Familie: **Eine Person** trägt die Meta Quest und ist eine riesige Spinne. **Alle anderen** greifen mit dem iPhone als eklige Insekten an. Im Netz der Spinne kleben fünf Leckerbissen. Die Insekten wollen sie auffressen, die Spinne verteidigt sie zwei Minuten lang.

| Spinne in der Quest | Ameise am iPhone |
|---|---|
| [Video](docs/video/quest.mp4) | [Video](docs/video/ameise.mp4) |

Weitere Videos: [Wespe](docs/video/wespe.mp4), [Heuschrecke](docs/video/heuschrecke.mp4)

**Stand:** früher Prototyp. Getestet am Mac mit mehreren Spielen im selben Netzwerk, noch nicht auf einer echten Quest.

## So wird gespielt

### Spinne (Quest)

| Taste | Wirkung |
|---|---|
| Rechter Arm | Mit dem Giftstachel zustechen |
| Linker Zeigefinger | Faden feuern. Was daran klebt, wird herangezogen und eingesponnen |
| A | Großer Sprung dorthin, wo man hinschaut |
| Nochmal A | Der Sicherheitsfaden reißt die Spinne zurück |
| X | Klebnetz: Alle Insekten werden langsam |
| Rechter Zeigefinger | Start, im Spiel Netzbeben |
| Linker Stick / rechter Stick | Krabbeln / drehen |

### Insekten (iPhone)

Links lenken, rechts die Fähigkeit auslösen. Wer eingesponnen ist, tippt schnell, um sich zu befreien.

| Insekt | Fähigkeit |
|---|---|
| Ameise | ruft zwei Helfer |
| Hundertfüßer | spuckt Gift und lähmt den Stachel |
| Wanze | Stinkwolke, in der kein Faden klebt |
| Heuschrecke | Mega-Sprung |
| Wespe | Sturzflug |
| Motte | wird fast unsichtbar |

Alle Geräte müssen im selben WLAN sein. Das iPhone findet die Quest allein. Klappt das nicht, tippt man den Code ein, der in der Brille steht.

## Selbst verändern

Alle Zahlen, die das Spiel leichter oder schwerer machen, stehen in [`skripte/regeln.gd`](skripte/regeln.gd).

## Bauen

Nötig ist [Godot 4.8](https://godotengine.org) mit den Export-Vorlagen.

```bash
# Am Mac ausprobieren: Spinne mit der Maus, in einem zweiten Fenster ein Insekt
godot --path . -- --rolle=verteidiger
godot --path . -- --rolle=insekt

# Xcode-Projekt fürs iPhone in bau/ios erzeugen
TEAM_ID=ABCDE12345 ./werkzeug/iphone_projekt.sh

# Vorschau-Videos aufnehmen
./werkzeug/aufnehmen.sh docs/video
```

Mit der Maus: linke Taste Start und Beben, rechte Taste Faden, F Klebnetz, WASD laufen, Leertaste springen.

Die Simulator-Version lässt sich mit Godot 4.8 auf Macs mit Apple-Chip nicht bauen. Zum Testen braucht man ein echtes iPhone.

## Geräusche

Das Spiel erzeugt seine Geräusche selbst. Liegt in `toene/` eine MP3-Datei mit passendem Namen, wird sie stattdessen benutzt. `werkzeug/toene_erzeugen.py` kann solche Dateien mit ElevenLabs erzeugen. Der Schlüssel kommt nur aus der Umgebungsvariable `ELEVENLABS_API_KEY`.

## Schrift

[Oxanium](https://github.com/sevmeyer/oxanium), SIL Open Font License, siehe [`schrift/LICENSE-Oxanium.txt`](schrift/LICENSE-Oxanium.txt).
