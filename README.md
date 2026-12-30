# Swarm Alarm

Ein Partyspiel für die ganze Familie: **Eine Person** trägt die Meta Quest und ist eine riesige Spinne. **Alle anderen** greifen mit dem iPhone als eklige Insekten an. Im Netz der Spinne kleben fünf Leckerbissen. Die Insekten wollen sie auffressen, die Spinne verteidigt sie zwei Minuten lang.

Die Spinne fängt Insekten mit ihrem Faden und rollt sie ein. Beißen die Insekten sie, verliert sie Leben. Frisst sie einen Kokon, bekommt sie Leben zurück. Sie verliert, wenn das Futter weg ist oder ihr Leben auf null fällt.

| Spinne in der Quest | Ameise am iPhone |
|---|---|
| [Video](docs/video/quest.mp4) | [Video](docs/video/ameise.mp4) |

Weitere Videos: [Wespe](docs/video/wespe.mp4), [Heuschrecke](docs/video/heuschrecke.mp4)

**Stand:** früher Prototyp. Getestet am Mac mit mehreren Spielen im selben Netzwerk, noch nicht auf einer echten Quest.

## So wird gespielt

### Spinne (Quest)

| Taste | Wirkung |
|---|---|
| Rechter Arm | Mit der Giftklaue zustechen |
| Linker Zeigefinger | Faden feuern. Was daran klebt, wird herangezogen und eingerollt |
| Linke Hand zum Mund | Den Kokon fressen und Leben zurückbekommen |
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
| Hundertfüßer | packt mit Giftklauen zu und lähmt die Giftklaue der Spinne |
| Wanze | Stinkwolke, in der kein Faden klebt |
| Heuschrecke | Mega-Sprung |
| Wespe | Sturzflug |
| Motte | wirft Schuppen ab, dann rutscht jeder Faden ab |

Alle Geräte müssen im selben WLAN sein. Das iPhone findet die Quest allein. Klappt das nicht, tippt man den Code ein, der in der Brille steht.

## Was davon ist echt?

Die Fähigkeiten sind echten Tieren nachempfunden. Das Spiel zeigt dazu kurze Fakten.

- **Motten** verlieren Flügelschuppen und rutschen so aus Netzen ([Studie](https://pmc.ncbi.nlm.nih.gov/articles/PMC7014792), [Artikel](https://www.aip.org/inside-science/spider-glue-turns-moths-defenses-against-them)).
- **Springspinnen** kleben vor dem Sprung einen Faden fest, der die Landung stabilisiert ([Studie](https://pmc.ncbi.nlm.nih.gov/articles/PMC3758018)).
- **Radnetzspinnen** fressen ihr altes Netz und machen daraus neue Seide ([Artikel](https://indianapublicmedia.org/amomentofscience/spiders-recycling/)).
- **Spinnen** verdauen ihre Beute außerhalb des Körpers ([Australian Museum](https://australian.museum/learn/animals/spiders/prey-capture-and-feeding/)).
- **Hundertfüßer** haben umgebaute Vorderbeine als Giftklauen und fast immer eine ungerade Zahl von Beinpaaren ([Museums Victoria](https://museumsvictoria.com.au/article/do-centipedes-really-have-100-legs/)).
- **Ameisen** holen mit Duftspuren Hilfe ([Studie](https://pmc.ncbi.nlm.nih.gov/articles/PMC2915909)).
- **Stinkwanzen** wehren sich mit Duftdrüsen ([University of Wisconsin-Milwaukee](https://uwm.edu/field-station/bug-of-the-week/a-couple-of-stinkbugs/)).
- **Feldheuschrecken** haben Ohren am Hinterleib ([NC State University](https://genent.cals.ncsu.edu/order-orthoptera/)).
- **Nur weibliche Wespen** haben einen Stachel ([Popular Science](https://www.popsci.com/science/flying-insects-that-sting/)).

Erfunden ist die Mischung: Keine echte Spinne baut ein Riesennetz und springt darin herum. Auch Donuts fressen Spinnen nicht, sie bewachen sie nur im Spiel.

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

Mit der Maus: linke Taste Start und Beben, rechte Taste Faden, F Klebnetz, E fressen, WASD laufen, Leertaste springen.

Die Simulator-Version lässt sich mit Godot 4.8 auf Macs mit Apple-Chip nicht bauen. Zum Testen braucht man ein echtes iPhone.

## Geräusche

Die Geräusche und die Musik in `toene/` wurden mit [ElevenLabs](https://elevenlabs.io) erzeugt (Sound Effects v3 und Music v2.5). Danach wurden sie am Mac geschnitten und in der Lautstärke angeglichen.

Fehlt eine Datei, berechnet das Spiel den Ton selbst. Das gilt zurzeit nur für den Laut der Heuschrecke (`laut_heuschrecke`). Die Beschreibungen, aus denen die Töne entstanden sind, stehen in `werkzeug/toene_erzeugen.py`. Das Skript kann fehlende Dateien auch neu erzeugen. Der Schlüssel kommt nur aus der Umgebungsvariable `ELEVENLABS_API_KEY`.

## Schrift

[Oxanium](https://github.com/sevmeyer/oxanium), SIL Open Font License, siehe [`schrift/LICENSE-Oxanium.txt`](schrift/LICENSE-Oxanium.txt).
