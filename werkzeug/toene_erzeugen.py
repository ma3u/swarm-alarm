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
    "zack": (0.8, False, "Giant spider stinger stabs through an insect shell, fast swoosh with wet chitin crunch, horror game"),
    "biss": (0.7, False, "Big insect greedily bites and slurps rotten fruit, wet squelchy chewing, disgusting"),
    "beben": (1.5, False, "Giant spider stomps on its web, deep trembling boom with vibrating strings"),
    "klebnetz": (1.6, False, "Sticky spider web spreads across the ground, stretchy crackling and gooey tearing"),
    "gefangen": (0.8, False, "Insect gets wrapped in spider silk, fast winding whirl ending in a tight muffled squeak"),
    "frei": (0.7, False, "Insect rips out of a silk cocoon, tearing fabric and frantic wing buzz"),
    "gift": (0.8, False, "Centipede snaps its venom claws shut, sharp chitin snap and wet venom squirt"),
    "wolke": (1.4, False, "Stink bug releases a gas cloud, hissing spray with a low bubbling burp, funny"),
    "sprung": (0.6, False, "Giant grasshopper leap, springy boing with a wing flutter"),
    "schuppen": (0.9, False, "Giant moth sheds dusty wing scales and slips free, soft powdery flutter"),
    "ruf": (0.9, False, "Ant calls for reinforcements, tiny insect horn fanfare with chittering"),
    "laut_ameise": (1.0, False, "Macro recording of a giant ant clicking its mandibles, dry chittering, disgusting, very close"),
    "laut_hundertfuesser": (1.4, False, "Giant centipede rattling chitin plates with a raspy hiss, disgusting, very close"),
    "laut_wanze": (1.2, False, "Huge stink bug gurgling and squelching, wet slimy burp, disgusting, very close"),
    "laut_heuschrecke": (1.2, False, "Loud harsh grasshopper stridulation, continuous raspy scraping chirps, dry and aggressive, close-mic"),
    "laut_wespe": (1.0, False, "Giant wasp furious aggressive buzz burst with jaw snaps, very close"),
    "laut_motte": (1.3, False, "Giant moth heavy dusty wing flutter with a thin creepy squeal, very close"),
    "laut_spinne": (2.0, False, "Enormous spider hissing, fangs clicking and dripping venom, low creature growl, horror"),
    "fressen": (1.8, False, "Giant spider crunches an insect and slurps out its insides, chitin cracking, wet sucking, disgusting horror"),
    "schuss": (0.6, False, "Sticky spider web shot, short wet snap and airy whip"),
    "absprung": (0.8, False, "Huge spider leaps, web twangs and creaks, heavy whoosh"),
    "rueckzug": (0.7, False, "Elastic silk rope snaps a heavy creature back, fast rising zip"),
    "landung": (0.7, False, "Huge spider lands on a taut web, deep thud with many clicking legs"),
    "start": (1.6, False, "Round start, energetic synth riser with a final hit, arcade game"),
    "summen": (2.0, True, "Single angry wasp buzzing very close, steady seamless loop"),
    "krabbeln": (2.0, True, "Large insect legs skittering quickly on dry leaves, steady seamless loop"),
    "faden": (2.0, True, "Spider shooting silk threads continuously, airy hissing and taut string hum, steady loop"),
}
MUSIK = {
    "gerettet": (6, "Short triumphant victory sting, heroic synth brass and drums, neon arcade style, instrumental"),
    "schwarm": (6, "Short mischievous villain victory sting, buzzing synths and creepy marimba, instrumental"),
    "musik_menue": (40, "Creepy night forest, low drones, skittering percussion, plucked detuned strings, 85 bpm, dark and tense, loopable, instrumental"),
    "musik_spiel": (60, "Fast intense insect swarm battle music, driving electronic drums, distorted buzzing bass, frantic string stabs, horror action, 145 bpm, loopable, instrumental, no vocals"),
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
