#!/usr/bin/env python3
"""Erzeugt Töne und Musik für Swarm Alarm mit ElevenLabs und legt sie in toene/ ab.

Der Schlüssel kommt nur aus der Umgebungsvariable ELEVENLABS_API_KEY und wird nie gespeichert:
  ELEVENLABS_API_KEY="op://Tresor/Eintrag/credential" op run -- python3 werkzeug/toene_erzeugen.py

Ohne weitere Angabe entsteht nur, was noch fehlt.  --liste zeigt alles, ohne etwas zu senden.
Das Spiel nimmt eine Datei aus toene/, wenn es sie gibt. Sonst berechnet es den Ton selbst.
"""
import json, os, sys, urllib.error, urllib.request
from pathlib import Path

ZIEL = Path(__file__).resolve().parent.parent / "toene"
# Name: (Sekunden, Schleife, Beschreibung)
TOENE = {
    "zack": (0.8, False, "Playful cartoon tag hit, quick whoosh and a soft rubbery bonk with a tiny squeaky toy, funny"),
    "biss": (0.7, False, "Single cute cartoon bite into a crisp fresh apple, light crunchy pop, cheerful"),
    "beben": (1.5, False, "Big soft trampoline bounce, deep friendly boing with wobbling rubber strings, cartoon, playful"),
    "klebnetz": (1.6, False, "Magic web unfolds, sparkling harp glissando with stretchy rubber band twangs, cheerful cartoon"),
    "gefangen": (0.8, False, "Cartoon character gets wrapped up in a soft blanket, quick spinning whirl ending in a funny surprised little squeak"),
    "frei": (0.7, False, "Happy cartoon slide whistle gliding upwards, quick and cheerful, children's game"),
    "gift": (0.8, False, "Playful cartoon pinch, castanet snap followed by a bubbly fizzy sparkle, funny"),
    "wolke": (1.4, False, "Soft cartoon cloud puff, airy poof with cheerful soap bubbles popping, funny and light"),
    "sprung": (0.6, False, "Giant grasshopper leap, springy boing with a wing flutter"),
    "schuppen": (0.9, False, "Fairy dust shaken from soft fluffy wings, gentle flutter with twinkling glitter chimes"),
    "ruf": (0.9, False, "Ant calls for reinforcements, tiny insect horn fanfare with chittering"),
    "laut_ameise": (1.0, False, "Tiny cute cartoon ant chatters happily, light quick wooden ticks and a cheerful little squeak, children's game"),
    "laut_hundertfuesser": (1.4, False, "Cute cartoon centipede tap dancing with many tiny feet, fast playful xylophone and woodblock patter, cheerful"),
    "laut_wanze": (1.2, False, "Chubby cute cartoon beetle hums a short happy tune on a tiny toy tuba, funny and friendly"),
    "laut_heuschrecke": (1.2, False, "Cheerful cartoon grasshopper chirping a short happy melody like a tiny fiddle, summer meadow, cute"),
    "laut_wespe": (1.0, False, "Cute cartoon bee buzzes a short cheerful tune like a tiny kazoo, playful, children's game"),
    "laut_motte": (1.3, False, "Cute fluffy cartoon moth, soft gentle wing flutter with sparkling little chimes and a sweet tiny coo"),
    "laut_sandlaeufer": (1.0, False, "Cute cartoon beetle zips around on tiny quick feet, light fast tapping and a cheerful little chirp, children's game"),
    "laut_walker": (1.2, False, "Chubby friendly cartoon beetle chirps a short squeaky happy song, like a tiny violin and a rubber duck, cute, children's game"),
    "laut_minotaurus": (1.1, False, "Small brave cartoon beetle snorts like a tiny friendly bull, short funny puff and a soft hoof tap, children's game"),
    "laut_eichelbohrer": (1.1, False, "Tiny cute cartoon weevil with a long nose toots a short happy tune through its snout like a toy trumpet, children's game"),
    "zirpen": (1.2, False, "Loud funny cartoon beetle screech, squeaky fiddle trill rising quickly, surprising but cheerful, children's game"),
    "bohren": (1.0, False, "Tiny toy hand drill whirring playfully into wood, funny rising whirr ending with a little pop, cartoon"),
    "blitz": (1.0, False, "Cartoon super fast sprint, quick spinning feet windup and a bright zooming whoosh, funny and cheerful"),
    "horn": (1.1, False, "Tiny brave knight charge, short toy trumpet fanfare with galloping woodblocks, playful cartoon"),
    "tanz": (1.8, False, "Short joyful dance flourish, maracas, tambourine and a sparkling marimba run, sunny and funny, cartoon game"),
    "laut_spinne": (2.0, False, "Big friendly cartoon spider says hello, warm goofy low chuckle with playful wooden clicks, cute, children's game"),
    "fressen": (1.8, False, "Cute cartoon character happily munches a crunchy cookie, nom nom nom, ends with a satisfied little hum"),
    "schuss": (0.6, False, "Cartoon party string shot, short playful fwip with a light pop"),
    "absprung": (0.8, False, "Cartoon trampoline jump, springy boing and a playful rising whoosh"),
    "rueckzug": (0.7, False, "Stretchy rubber band pulls back, quick funny rising zip with a soft bounce at the end, cartoon"),
    "landung": (0.7, False, "Bouncy cartoon landing, soft rubbery boing that wobbles out, funny and friendly"),
    "start": (1.6, False, "Round start, energetic synth riser with a final hit, arcade game"),
    "summen": (2.0, True, "Small cute bumblebee humming softly and contentedly, warm gentle buzz, steady seamless loop"),
    "krabbeln": (2.0, True, "Tiny cartoon feet pattering quickly, light soft woodblock and marimba taps, playful, steady seamless loop"),
    "faden": (2.0, True, "Magic thread spinning, soft airy shimmer with a gentle harp-like hum, friendly, steady seamless loop"),
}
MUSIK = {
    "gerettet": (6, "Short triumphant victory sting, heroic synth brass and drums, neon arcade style, instrumental"),
    "schwarm": (6, "Short cheeky happy victory jingle, kazoo, ukulele and bouncy marimba, laughing playful mood, major key, instrumental"),
    "musik_menue": (40, "Friendly magical forest, warm marimba and pizzicato strings, soft glockenspiel, light shaker, cozy playful melody, major key, 100 bpm, loopable, instrumental"),
    "musik_spiel": (60, "Happy bouncy cartoon chase music for a family party game, pizzicato strings, xylophone, ukulele, hand claps, playful tuba bass, cheerful whistling melody, major key, 145 bpm, loopable, instrumental, no vocals"),
}

def senden(schluessel, pfad, inhalt):
    a = urllib.request.Request("https://api.elevenlabs.io" + pfad, json.dumps(inhalt).encode(),
                               {"xi-api-key": schluessel, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(a, timeout=300) as r:
            return r.read()
    except urllib.error.HTTPError as f:
        sys.exit(f"ElevenLabs antwortet {f.code}: {f.read().decode(errors='replace')[:300]}")

def main():
    if "--liste" in sys.argv:
        for n, (s, _, t) in TOENE.items(): print(f"{n:12} {s:>4} s  {t}")
        for n, (s, t) in MUSIK.items(): print(f"{n:12} {s:>4} s  {t}")
        return
    schluessel = os.environ.get("ELEVENLABS_API_KEY", "")
    if not schluessel or schluessel.startswith("op://"):
        sys.exit("ELEVENLABS_API_KEY fehlt. Aufruf siehe oben in dieser Datei.")
    ZIEL.mkdir(exist_ok=True)
    for name, (sek, schleife, text) in TOENE.items():
        datei = ZIEL / f"{name}.mp3"
        if not datei.exists():
            print("Ton  ", name, flush=True)
            datei.write_bytes(senden(schluessel, "/v1/sound-generation",
                {"text": text, "duration_seconds": sek, "loop": schleife, "prompt_influence": 0.5}))
    for name, (sek, text) in MUSIK.items():
        datei = ZIEL / f"{name}.mp3"
        if not datei.exists():
            print("Musik", name, flush=True)
            datei.write_bytes(senden(schluessel, "/v1/music", {"prompt": text, "music_length_ms": sek * 1000}))

if __name__ == "__main__":
    main()
