"""Wertet das Protokoll von quest_bremsen.sh aus: Grafikzeit pro Bild, wenn ein Teil fehlt."""
import re, sys
sek = lambda z: sum(float(a) * b for a, b in zip(z.split(":"), (3600, 60, 1)))
teile, jetzt = [], None
for zeile in open(sys.argv[1], errors="replace"):
    m = re.match(r"\S+ (\d+:\d+:[\d.]+)", zeile)
    if not m:
        continue
    t = sek(m[1])
    if n := re.search(r"godot\s*: TEIL (.*)", zeile):
        jetzt = [n[1].strip(), t, [], ""]
        teile.append(jetzt)
    elif jetzt and (n := re.search(r"godot\s*: MENGE (.*)", zeile)):
        jetzt[3] = n[1].strip()
    elif jetzt and "VrApi" in zeile and (n := re.search(r"FPS=(\d+)/.*?,(\d+)/(\d+)MHz.*?App=([\d.]+)ms", zeile)) and t - jetzt[1] > 1.5:
        jetzt[2].append((float(n[1]), float(n[4]), int(n[3])))
    elif "SCRIPT ERROR" in zeile:
        print(zeile.strip())
alles = {}
for name, _, w, menge in teile:
    if not w:
        continue
    fps, ms, takt = w[-1][0], sum(x[1] for x in w) / len(w), w[-1][2]
    blick = name.split("|")[0]
    alles.setdefault(blick, ms)
    print(f"{name:26} {ms:6.1f} ms  {ms - alles[blick]:+6.1f}  {fps:3.0f} Bilder/s  {takt} MHz  {menge}")
