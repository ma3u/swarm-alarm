# <img src="logo.png" alt="Swarm Alarm" width="320">

[English version](README.en.md)

**Webseite mit Videos und Testaufruf:** [swarm.mabu.red](https://swarm.mabu.red/)

Ein Partyspiel für die ganze Familie: **Eine Person** trägt die Meta Quest und ist eine riesige Spinne. **Alle anderen** greifen mit iPhone oder iPad als eklige Insekten an. Das große Netz hängt zwischen den Bäumen eines sonnigen Waldes. Darin kleben die fünf Schätze der Spinne: Donut, Honigwabe, Apfel, Käse und Erdbeere. Die Insekten wollen sie stehlen.

1. **Losknabbern:** Ein Insekt krabbelt oder fliegt zu einem Schatz und knabbert die Fäden durch. Die Spinne bekommt sofort Alarm.
2. **Heimtragen:** Der Schatz liegt auf dem Rücken, und das Insekt wird langsamer. Eine leuchtende Spur zeigt den Weg zum eigenen Bau. Bei der Spinne zeigt ein roter Pfeil auf den Dieb.
3. **Erwischt:** Sticht oder fängt die Spinne den Dieb, schnellt der Schatz zurück ins Netz. Das Insekt schlüpft kurz danach wieder in seinem Bau.

Am Anfang warten die Insekten sechs Sekunden in ihren Nestern, damit sich die Spinne umsehen kann. Sind alle fünf Schätze in fünf Minuten gestohlen, gewinnen die Insekten. Schaffen sie es nicht, gewinnt die Spinne.

Insekten können die Spinne auch beißen. Hat sie kein Leben mehr, ist ihr fünf Sekunden schwindelig, und sie kann nichts fangen. Frisst sie einen Kokon, bekommt sie Leben zurück.

| Spinne in der Quest | Streblognathus-Ameise am iPhone |
|---|---|
| [Video](docs/video/quest.mp4) | [Video](docs/video/ameise.mp4) |

Weitere Videos: [Wiener Nachtpfauenauge](docs/video/motte.mp4), [Japanische Riesenhornisse](docs/video/wespe.mp4), [Wanderheuschrecke](docs/video/heuschrecke.mp4)

**Stand:** früher Prototyp. Getestet am Mac mit mehreren Spielen im selben Netzwerk, dazu eine erste kurze Runde auf einer echten Quest 2. Dort ruckelt es noch an einigen Stellen.

## Tester gesucht

Wir suchen Familien, die mitspielen und uns sagen, was besser werden muss. Schreibt uns dazu hier ein [Issue](https://github.com/ma3u/swarm-alarm/issues/new): Welche Quest und welches iPhone oder iPad habt ihr, und wie viele spielen mit? Issues sind öffentlich, also bitte keine E-Mail-Adressen oder Telefonnummern hineinschreiben.

## So wird gespielt

### Spinne (Quest)

| Taste | Wirkung |
|---|---|
| Rechter Arm | Mit der Giftklaue zustechen |
| Linker Zeigefinger | Faden feuern. Was daran klebt, wird herangezogen und eingerollt |
| Linke Hand zum Mund | Den Kokon fressen und Leben zurückbekommen |
| A | Großer Sprung dorthin, wo man hinschaut, auch nach vorne durch das Netz in den Wald |
| Nochmal A | Der Sicherheitsfaden reißt die Spinne zurück. Nach fünf Sekunden macht er das allein |
| X | Klebnetz: Alle Insekten werden langsam. Die Pfauenspinne tanzt stattdessen |
| Rechter Zeigefinger | Start, im Spiel Netzbeben, nach der Runde zurück zur Startseite |
| Linker Stick | Im Netz klettern: links, rechts, hoch und runter |
| Vor dem Start: X oder rechter Stick | Andere Spinne aussuchen |
| Vor dem Start: B | Deutsch oder Englisch |
| Vor dem Start: Y | Die Geschichte der Spinne hören |

Fünf Spinnen stehen zur Wahl:

| Spinne | Besonderheit im Spiel |
|---|---|
| Königs-Vogelspinne | Bebt ihr Netz, fallen die Insekten betäubt auf den Waldboden und verlieren ihre Beute |
| Pfauenspinne | Tanzt sie, bleiben alle Insekten am Netz drei Sekunden lang verliebt stehen. Sie springt auch oft und weit |
| Darwins Rindenspinne | schießt mehrere Fäden und fängt bis zu drei Insekten auf einmal |
| Speispinne | spuckt ihr Klebnetz doppelt so oft |
| Bolaspinne | Hält ihre Beute am längsten fest, sogar Motten |

### Insekten (iPhone und iPad)

Links lenken, rechts die Fähigkeit auslösen. Krabbler klettern auf dem Netz, Riesenhornisse und Nachtpfauenauge fliegen durch den Wald davor. Wer eingesponnen ist, tippt schnell, um sich zu befreien.

| Tier | Kommt aus | Fähigkeit |
|---|---|---|
| Feld-Sandlaufkäfer | Gras am Wegrand | Blitzlauf: rasend schnell, aber alles verschwimmt |
| Walker (selten) | Loch im rechten Stamm | zirpt so laut, dass die Spinne ihre Beute loslässt |
| Minotauruskäfer | Erdhaufen mit Gang | stürmt mit drei Hörnern los, die Giftklaue prallt ab |
| Eichelbohrer | Eicheln am Zweig | bohrt mit dem Rüssel und löst Schätze dreimal so schnell |
| Streblognathus-Ameise | Loch im morschen Stamm | ruft zwei Helfer und trägt Schätze dann viel schneller |
| Rotkopf-Hundertfüßer | Spalt unter loser Rinde | packt mit Giftklauen zu und lähmt die Giftklaue der Spinne |
| Gelbfleckige Stinkwanze | Blätter mit ihren Eiern | Stinkwolke, in der kein Faden klebt |
| Wanderheuschrecke | Grasbüschel | Mega-Sprung |
| Japanische Riesenhornisse | Papiernest am Ast | Sturzflug |
| Wiener Nachtpfauenauge | Kokon an der Rinde | wirft Schuppen ab, dann rutscht jeder Faden ab |

Der Knopf oben links stellt auf Englisch oder Deutsch um. Bei jedem Start richtet sich das Spiel nach der Sprache des Geräts.

Zu jedem Tier gibt es eine kurze Geschichte. „Geschichte hören“ spielt sie ab. Alle 15 Texte stehen in [`docs/geschichten.md`](docs/geschichten.md), auf Deutsch und Englisch.

Bei Erfolg und Niederlage reden die Figuren: Wer einen Schatz heimbringt, ein Insekt fängt, sich befreit oder die Runde gewinnt, gibt an, und der Gegner antwortet. Jedes der 15 Tiere hat eine eigene Stimme und eigene Sprüche, auf Deutsch und Englisch. Alle Texte stehen in [`docs/sprueche.md`](docs/sprueche.md).

Alle Geräte müssen im selben WLAN sein und dieselbe Version des Spiels haben. iPhone und iPad finden die Quest allein. Klappt das nicht, tippt man auf „Code eingeben“ und gibt den Code ein, der in der Brille steht.

## Was davon ist echt?

Die Fähigkeiten sind echten Tieren nachempfunden. Das Spiel zeigt dazu kurze Fakten.

- **Sandlaufkäfer** rennen so schnell, dass sie dabei nichts mehr sehen. Eine Art aus Amerika schafft etwa 54 Körperlängen in der Sekunde ([Cornell University](https://news.cornell.edu/node/278125)).
- **Der Walker** gilt in Deutschland als gefährdet ([Rote-Liste-Zentrum](https://www.rote-liste-zentrum.de/detail/pdf/55050)). Die Männchen haben große Fächer an den Fühlern, und bei Berührung zirpen die Käfer laut ([Wikipedia](https://de.wikipedia.org/wiki/Walker_(K%C3%A4fer))).
- **Minotauruskäfer** graben Gänge bis etwa anderthalb Meter Tiefe. Nur die Männchen haben Hörner und kämpfen damit ([UK Beetles](https://www.ukbeetles.co.uk/typhaeus-typhoeus)).
- **Eichelbohrer** bohren mit dem Rüssel Löcher in Eicheln und legen ihre Eier hinein ([Bayerische Landesanstalt für Wald und Forstwirtschaft](https://www.lwf.bayern.de)).
- **Darwins Rindenspinne** spinnt die zäheste bekannte Seide, ihre Haltefäden werden bis zu 25 Meter lang ([Studie](https://pmc.ncbi.nlm.nih.gov/articles/PMC2939878)).
- **Speispinnen** spucken ihren Kleber mit bis zu 28 Metern pro Sekunde im Zickzack ([Studie](https://pmc.ncbi.nlm.nih.gov/articles/PMC3011943)).
- **Bolaspinnen** werfen eine Klebekugel an einem Faden. Sie duften wie Mottenweibchen und locken so die Männchen an ([Wikipedia](https://en.wikipedia.org/wiki/Bolas_spider)).
- **Königs-Vogelspinnen** fauchen, indem sie ihre Beine aneinander reiben ([Wikipedia](https://en.wikipedia.org/wiki/King_baboon_spider)).
- **Pfauenspinnen** sind nur etwa fünf Millimeter groß. Die Männchen tanzen und zeigen ihren bunten Hinterleib ([Wikipedia](https://en.wikipedia.org/wiki/Maratus)).
- **Motten** verlieren Flügelschuppen und rutschen so aus Netzen ([Studie](https://pmc.ncbi.nlm.nih.gov/articles/PMC7014792), [Artikel](https://www.aip.org/inside-science/spider-glue-turns-moths-defenses-against-them)).
- **Springspinnen** kleben vor dem Sprung einen Faden fest, der die Landung stabilisiert ([Studie](https://pmc.ncbi.nlm.nih.gov/articles/PMC3758018)).
- **Radnetzspinnen** fressen ihr altes Netz und machen daraus neue Seide ([Artikel](https://indianapublicmedia.org/amomentofscience/spiders-recycling/)).
- **Spinnen** verdauen ihre Beute außerhalb des Körpers ([Australian Museum](https://australian.museum/learn/animals/spiders/prey-capture-and-feeding/)).
- **Hundertfüßer** haben umgebaute Vorderbeine als Giftklauen und fast immer eine ungerade Zahl von Beinpaaren ([Museums Victoria](https://museumsvictoria.com.au/article/do-centipedes-really-have-100-legs/)).
- **Streblognathus-Ameisen** haben keine Königin. Die Arbeiterinnen kämpfen darum, wer die Eier legt ([Brent u. a. 2006](https://ars.usda.gov/ARSUserFiles/42111/Brent%20et%20al%202006.pdf), [AntWiki](https://antwiki.org/wiki/Streblognathus_peetersi)).
- **Riesenhornissen** sind die größten Hornissen der Welt ([Animal Diversity Web](https://animaldiversity.org/accounts/Vespa_mandarinia/)). Japanische Honigbienen hüllen sie in eine Bienenkugel und erhitzen sie auf 47 Grad ([Nature](https://www.nature.com/articles/377334a0)).
- **Wanderheuschrecken** sind allein scheu und verwandeln sich im Gedränge zu Schwarmtieren ([Studie](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3791384/)).
- **Gelbfleckige Stinkwanzen** überwintern oft unter Rinde und reisen als blinde Passagiere um die Welt ([South Australia](https://pir.sa.gov.au/crops-and-plants/weeds-and-pests/plant-pests/high-risk-exotic-plant-pests-and-diseases/yellow_spotted_stink_bug)).
- **Rotkopf-Hundertfüßer** werden etwa 20 Zentimeter lang ([Wikipedia](https://en.wikipedia.org/wiki/Scolopendra_mutilans)). Die Mutter rollt sich um ihre Eier und bewacht sie ([Animalia](https://www.animalia.bio/chinese-red-headed-centipede)).
- **Viele andere Ameisen** holen mit Duftspuren Hilfe ([Studie](https://pmc.ncbi.nlm.nih.gov/articles/PMC2915909)).
- **Stinkwanzen** wehren sich mit Duftdrüsen ([University of Wisconsin-Milwaukee](https://uwm.edu/field-station/bug-of-the-week/a-couple-of-stinkbugs/)).
- **Feldheuschrecken** haben Ohren am Hinterleib ([NC State University](https://genent.cals.ncsu.edu/order-orthoptera/)).
- **Nur weibliche Wespen** haben einen Stachel ([Popular Science](https://www.popsci.com/science/flying-insects-that-sting/)).
- **Die Motte** ist ein Wiener Nachtpfauenauge, der größte Schmetterling Europas. Der Falter lebt etwa zwei Wochen und frisst in dieser Zeit nichts ([Stadt Wien](https://www.wien.gv.at/pdf/ma22/nachtpfauenauge.pdf)).

- **Rossameisen** nagen ihr Nest in morsches Holz, fressen es aber nicht ([Penn State](https://extension.psu.edu/carpenter-ants)).
- **Wespen** bauen ihr Nest aus zerkautem Holz und Speichel ([University of Maryland](https://extension.umd.edu/resource/yellowjackets)).
- **Hundertfüßer** verstecken sich gern unter loser Rinde ([University of Kentucky](https://entomology.ca.uky.edu/ef647)).
- **Stinkwanzen** legen ihre Eier in Gruppen unter Blätter ([University of Illinois](https://extension.illinois.edu/insects/brown-marmorated-stink-bug)).
- **Manche Motten** schlüpfen aus Seidenkokons, die an Ästen oder Stämmen hängen ([Brandywine Conservancy](https://brandywine.org/conservancy/blog/awaiting-emergence)).

Erfunden ist die Mischung: Käfer stehlen in echt keine Donuts, verlieben sich nicht in tanzende Spinnen, Riesenhornissen bauen ihr Nest meist in der Erde, und einen Hornstoß gegen Spinnen hat noch niemand gemessen. Heuschrecken bauen keine Nester, bei uns springen sie einfach aus dem Gras. Keine echte Spinne baut ein Riesennetz und springt darin herum. In echt fliegt das Nachtpfauenauge nur nachts und frisst nichts. Auch Donuts fressen Spinnen nicht, sie bewachen sie nur im Spiel.

## Fair für Kleine und Große

- **Viele gegen eine:** Je mehr Leute mitspielen, desto schwerer sind die Schätze beim Heimtragen und desto schneller lädt die Spinne ihre Fähigkeiten auf.
- **Dein Können:** Auf der Startseite wählt jeder „Neu hier“, „Geübt“ oder „Profi“. Auf der Quest geht das mit dem rechten Stick hoch und runter. Wer neu ist, knabbert viel schneller (zu viert etwa 2 Sekunden, ein Profi etwa 6), trägt schneller, muss weniger tippen, schlüpft schneller wieder und ist danach länger geschützt.
- **Hilfe für neue Spinnen:** Wer als Spinne „Neu hier“ ist, zielt leichter und hat am Anfang 10 statt 6 Sekunden Zeit. Die Diebe schleppen langsamer, und die Computer-Insekten knabbern gemütlich. Verliert die Spinne trotzdem schnell, wächst die Hilfe von Runde zu Runde. Wer zum ersten Mal spielt, beginnt als „Neu hier“.
- **Tipps für neue Spinnen:** Vor der ersten Runde übt man klettern, zustechen und Faden schießen. Die Insekten warten so lange. Danach zeigt das Spiel immer nur einen Tipp: was man jetzt am besten drückt (`skripte/ratgeber.gd`). Die Computer-Insekten kommen einzeln nacheinander. Ab „Geübt“ sind die Tipps weg.
- **Es passt sich an:** Nach jeder Runde stellt das Spiel das Können ein bisschen nach. Wer in einer Runde oft erwischt wird, bekommt sofort Hilfe.

Quest und iPhones brauchen dafür dieselbe Version des Spiels.

## Testmodus: Ist das Spiel fair?

Auf der Startseite in der Quest die linke Grifftaste eine Sekunde lang halten. Du spielst die Spinne, und die KI spielt nacheinander 2, 4 und 6 Mitspieler nach: kleine Kinder, Geübte und Profis. Nach jeder Runde sagt die Tafel, ob es fair war und was gestört hat. Mit dem rechten Stick sagst du, wie es sich für dich angefühlt hat. Echte iPhones können mitmachen, die KI füllt dann nur auf.

`werkzeug/testlauf_holen.sh` holt die Ergebnisse auf den Computer. Am Mac startet der Testmodus mit `--rolle=verteidiger --test`.

## Selbst verändern

Alle Zahlen, die das Spiel leichter oder schwerer machen, stehen in [`skripte/regeln.gd`](skripte/regeln.gd).
`werkzeug/ausgleich_messen.gd` spielt viele Runden im Schnelldurchlauf und zeigt, wer wie oft gewinnt.

## Bauen

Nötig ist [Godot 4.8](https://godotengine.org) mit den Export-Vorlagen.

```bash
# Am Mac ausprobieren: Spinne mit der Maus, in einem zweiten Fenster ein Insekt
godot --path . -- --rolle=verteidiger
godot --path . -- --rolle=insekt

# Xcode-Projekt fürs iPhone in bau/ios erzeugen
TEAM_ID=ABCDE12345 ./werkzeug/iphone_projekt.sh

# App für die Quest bauen (siehe unten)
godot --headless --path . --export-debug Quest bau/SwarmAlarm-Quest.apk

# Vorschau-Videos aufnehmen
./werkzeug/aufnehmen.sh docs/video
```

Mit der Maus: linke Taste Start und Beben, rechte Taste Faden, F Klebnetz, E fressen, WASD laufen, Leertaste springen. Vor dem Start: F oder Pfeiltasten für eine andere Spinne, L für die Sprache, G für die Geschichte.

Zum Testen gibt es `--sprache=de` oder `en` und `--spinne=baboon`, `pfau`, `rinde`, `spei` oder `bola`.

Für die Quest braucht man außerdem das Android SDK, ein JDK, die Android-Bauvorlage (Godot-Menü „Projekt“, „Android-Build-Vorlage installieren“) und das [OpenXR-Vendors-Plugin](https://github.com/GodotVR/godot_openxr_vendors) in Version 5.2.1. Es gehört in `addons/godotopenxrvendors` und liegt wegen seiner Größe nicht in diesem Repo.

Die Simulator-Version lässt sich mit Godot 4.8 auf Macs mit Apple-Chip nicht bauen. Zum Testen braucht man ein echtes iPhone.

## Geräusche

Die Geräusche und die Musik in `toene/` wurden mit [ElevenLabs](https://elevenlabs.io) erzeugt (Sound Effects v3 und Music v2.5). Danach wurden sie am Mac geschnitten und in der Lautstärke angeglichen. Helle, klingelnde Geräusche wurden tiefer und weicher gemacht. Einige Töne wie Alarm, „gepackt“ und „gestohlen“ berechnet das Spiel selbst.

Die Geschichten in `geschichten/` spricht eine künstliche Stimme von ElevenLabs (Modell v4, Stimme „Emmy - Children's Books“), etwas höher gestellt, damit sie wie ein Kind klingt.

Auch die Sprüche in `sprueche/` sprechen künstliche Stimmen von ElevenLabs (Modell v4), für jedes Tier eine andere. Nur die Pfauenspinne leiht sich die Stimme der Vogelspinne, etwas höher gestellt.

Fehlt eine Datei, berechnet das Spiel den Ton selbst. Die Beschreibungen, aus denen die Töne entstanden sind, stehen in `werkzeug/toene_erzeugen.py`. Das Skript kann fehlende Dateien auch neu erzeugen. Der Schlüssel kommt nur aus der Umgebungsvariable `ELEVENLABS_API_KEY`.

## Wald

Gras, Farne, Blumen, Blätter, Steine, Baumstumpf und Rinden sind Foto-Scans von [Poly Haven](https://polyhaven.com) (Lizenz CC0). `werkzeug/scans_umbauen.gd` macht daraus kleine Modelle, die auch die Quest 2 schaffen sollen.

## Tiere

Die Spinne und alle Insekten sind Foto-Scans echter Tiere. Wir haben die Scans verkleinert, die Oberfläche neu berechnet, Beine und Flügel beweglich gemacht und der Spinne Haare, Augen und Klauen gegeben. Die Motte hat Pelz und Augen bekommen, und das Loch von der Museumsnadel ist geschlossen. Beim Eichelbohrer haben wir den Rüssel etwas angehoben und den violetten Farbstich aus dem Foto in Braun geändert. Ameise und Minotauruskäfer hatten im Foto auch einen Farbstich und sind jetzt schwarz wie in echt. Bei der Hornisse klebten die Flügel am Hinterleib. Wir haben sie getrennt und die Streifen darunter ergänzt.

| Im Spiel | Scan | Von | Lizenz |
|---|---|---|---|
| Riesenspinne | [King Baboon Tarantula](https://sketchfab.com/3d-models/king-baboon-tarantula-92c84c9dac9043ee81e87173e2ee0381) | [Auckland Museum](https://sketchfab.com/aucklandmuseum) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Feld-Sandlaufkäfer | [Cicindela campestris](https://sketchfab.com/3d-models/cicindela-campestris-b13a625c2e3b4b6aa26a27711a0cac39) | [Digital Archive of Natural History (DiNArDa)](https://sketchfab.com/disc3d) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Walker | [Polyphylla fullo](https://sketchfab.com/3d-models/polyphylla-fullo-7b2b1df0b54648c98117f7b1a9609249) | [Digital Archive of Natural History (DiNArDa)](https://sketchfab.com/disc3d) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Minotauruskäfer | [Typhaeus typhoeus](https://sketchfab.com/3d-models/typhaeus-typhoeus-942948687b7b45a2a55b6591fa6270d0) | [Digital Archive of Natural History (DiNArDa)](https://sketchfab.com/disc3d) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Eichelbohrer | [Acorn weevil (Curculio)](https://sketchfab.com/3d-models/acorn-weevil-curculio-1c488868adfe42fd85f1721c2f340749) | [Peter_TR](https://sketchfab.com/Peter_TR) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Streblognathus-Ameise | [Streblognathus peetersi](https://sketchfab.com/3d-models/streblognathus-peetersi-b92aacdc5e914d6aa15aadedb554513c) | [Digital Archive of Natural History (DiNArDa)](https://sketchfab.com/disc3d) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Wiener Nachtpfauenauge | [YPM ENT.404179 Giant peacock moth, Saturnia pyri](https://sketchfab.com/3d-models/ypm-ent404179-giant-peacock-moth-saturnia-pyri-6226952a6cf4405bae11fa4bd7d48cd6) | [Yale Peabody Museum](https://sketchfab.com/yalepeabodymuseum) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Wespennest | [Paper Wasp Nest](https://sketchfab.com/3d-models/paper-wasp-nest-9ea5ff0781624bf6a8d8f3f0f8731ec7) | [RISD Nature Lab](https://sketchfab.com/RISDNaturelab) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Japanische Riesenhornisse | [Japanese Giant Hornet](https://sketchfab.com/3d-models/cc0-japanese-giant-hornet-f9c1f7e3f373491fbf01adf94ec8169e) | [ffish.asia / floraZia.com](https://sketchfab.com/ffishAsia-and-floraZia) | CC0 |
| Wanderheuschrecke | [Migratory Locust](https://sketchfab.com/3d-models/cc0-migratory-locust-l-migratoria-b63750b883b446358265beca24b566bf) | [ffish.asia / floraZia.com](https://sketchfab.com/ffishAsia-and-floraZia) | CC0 |
| Gelbfleckige Stinkwanze | [Yellow-spotted Stink Bug](https://sketchfab.com/3d-models/cc0-yellow-spotted-stink-bug-e-fullo-82c19914a91f4860a866624b7bb5a073) | [ffish.asia / floraZia.com](https://sketchfab.com/ffishAsia-and-floraZia) | CC0 |
| Rotkopf-Hundertfüßer | [Chinese Red-headed Centipede](https://sketchfab.com/3d-models/cc0-chinese-red-headed-centipede-8f8d1c0305d04637b7abaf4cb54d25a8) | [ffish.asia / floraZia.com](https://sketchfab.com/ffishAsia-and-floraZia) | CC0 |

Die eingewickelten Insekten im Netz sind dieselben Scans: Der Kopf ist echt, die Seide drumherum berechnet `werkzeug/kokons_bauen.gd`.

So entstehen die Modelle: `werkzeug/tiere_umbauen.gd` verkleinert den Scan (mit `form_verkleinern.c`) und malt Farbe und Poren neu auf (mit `haut_backen.c`). `werkzeug/tiere_gelenke.gd` findet Beine, Fühler und Flügel. `werkzeug/hornisse_fluegel.gd` trennt danach die Flügel der Hornisse vom Körper. `skripte/tier_scan.gd` bewegt sie.

Alle fünf Spinnen beruhen auf demselben Scan der Vogelspinne. Pfauen-, Rinden-, Spei- und Bolaspinne haben eigene Farben und Muster bekommen, die Pfauenspinne auch große Augen und einen bunten Fächer. In echt sehen sie anders aus.

Der Scan der Ameise zeigt eine andere Art als die Rossameise, von der das Nest im morschen Stamm stammt.

## Schrift

[Oxanium](https://github.com/sevmeyer/oxanium), SIL Open Font License, siehe [`schrift/LICENSE-Oxanium.txt`](schrift/LICENSE-Oxanium.txt).
