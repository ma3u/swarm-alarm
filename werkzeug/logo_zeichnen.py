"""Zeichnet logo.svg für Spiel und Webseite: runde Buchstaben, die Spinne vom App-Symbol und eine Biene, die einen Donut klaut."""
from pathlib import Path

DUNKEL, RAND, STRICH = "#12341c", "#fffbe6", 50
# Jeder Buchstabe ist ein dicker, runder Strich: Breite und Weg, 180 hoch
HELL = ' stroke-opacity=".55"'
ABC = {
    "S": (116, "M108 40C92 4 12 2 12 50C12 98 108 80 108 130C108 180 20 182 4 140"),
    "W": (176, "M0 10L42 168L88 62L134 168L176 10"),
    "A": (144, "M0 172L20 54Q30 8 72 8Q114 8 124 54L144 172M14 122L130 122"),
    "R": (116, "M10 172L10 10L60 10Q112 10 112 58Q112 106 60 106L10 106M64 106L116 172"),
    "M": (172, "M0 172L14 12L86 112L158 12L172 172"),
    "L": (100, "M10 8L10 168L100 168"),
}
ZEILEN = [("SWARM", 78, 226, "g", [(-7, 8), (3, -4), (-3, 6), (4, -6), (-3, 6)]),
          ("ALARM", 98, 464, "r", [(-5, 0), (4, 6), (-3, -4), (4, 6), (-5, -2)])]

def weg(d, farbe, breit, mehr=""):
    return f'<path d="{d}" fill="none" stroke="{farbe}" stroke-width="{breit}" stroke-linecap="round" stroke-linejoin="round"{mehr}/>'

def kreis(x, y, r, farbe, mehr=""):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{farbe}"{mehr}/>'

buchstaben = []
for wort, x, y, farbe, huepfer in ZEILEN:
    for b, (dreh, hoch) in zip(wort, huepfer):
        breit, d = ABC[b]
        buchstaben.append((f'<g transform="translate({x} {y + hoch}) rotate({dreh} {breit / 2:g} 90)">', d, farbe))
        x += breit + STRICH + 7

def alle(malen):
    return "".join(g + malen(d, f) + "</g>" for g, d, f in buchstaben)

# Die Spinne: Körper hinter den Buchstaben, Pfoten davor
FELL, KANTE = "#e8824a", "#7c3320"
KOERPER = '<ellipse cx="640" cy="160" rx="150" ry="128" '
BEINE = ["M540 120L434 2L346 280", "M530 150L446 78L426 236", "M750 120L868 -4L1012 228", "M758 150L850 72L872 240"]
spinne_rand = lambda c, m: KOERPER + f'fill="{c}" stroke="{c}" stroke-width="{2 * m}"/>' + "".join(weg(d, c, 30 + 2 * m) for d in BEINE)
spinne = "".join(weg(d, KANTE, 38) + weg(d, FELL, 22) for d in BEINE)
spinne += KOERPER + f'fill="url(#k)" stroke="{KANTE}" stroke-width="10"/>'
spinne += weg("M628 34Q604 -2 572 10M640 32Q640 -14 676 -20M652 34Q680 4 708 16", KANTE, 12)
for x, y, r in ((556, 84, 13), (598, 62, 15), (682, 62, 15), (724, 84, 13)):
    spinne += kreis(x, y, r, "#2a1512") + kreis(x - 4, y - 5, r * 0.36, "#fff")
for x, s in ((582, 1), (698, -1)):                     # Sie schielt nach links zur Biene
    spinne += kreis(x, 146, 56, "#fff", f' stroke="{KANTE}" stroke-width="8"') + kreis(x - 18, 144, 34, "#2a1512") + kreis(x - 30, 130, 12, "#fff") + kreis(x - 8, 158, 6, "#fff")
pfoten = "".join(kreis(x, y, 23, "#fff0d0", f' stroke="{KANTE}" stroke-width="8"') for x, y in ((346, 286), (426, 238), (872, 242), (1012, 230), (504, 236), (784, 236)))

# Die Biene fliegt mit dem Donut davon
def biene(c=None, m=0):
    if c:
        return kreis(196, 96, 50 + m, c) + kreis(150, 96, 36 + m, c) + kreis(232, 40, 30 + m, c) + kreis(188, 34, 28 + m, c) + kreis(190, 168, 34 + m, c)
    t = f'<ellipse cx="232" cy="42" rx="24" ry="38" fill="#e6f7ff" stroke="{DUNKEL}" stroke-width="7" transform="rotate(28 232 42)"/>'
    t += f'<ellipse cx="188" cy="36" rx="22" ry="36" fill="#ffffff" stroke="{DUNKEL}" stroke-width="7" transform="rotate(-8 188 36)"/>'
    t += f'<ellipse cx="200" cy="96" rx="58" ry="40" fill="#ffc21a" stroke="{DUNKEL}" stroke-width="8"/>'
    t += weg("M196 60Q208 96 196 132M226 64Q238 96 226 128", DUNKEL, 14)
    t += kreis(150, 92, 36, "#ffd95a", f' stroke="{DUNKEL}" stroke-width="8"') + kreis(140, 88, 12, "#2a1512") + kreis(136, 84, 4.5, "#fff")
    t += weg("M132 106Q142 118 156 108", DUNKEL, 6) + weg("M138 60Q128 38 108 40M156 58Q156 34 138 24", DUNKEL, 7)
    t += weg("M184 134L186 146M206 134L200 146", DUNKEL, 7)
    t += kreis(192, 170, 21, "none", f' stroke="{DUNKEL}" stroke-width="36"') + kreis(192, 170, 21, "none", ' stroke="#ff6fb0" stroke-width="22"')
    return t + weg("M174 158L178 152M206 154L212 160M208 184L202 189M180 188L175 182", "#fff7c2", 6)
flug = weg("M270 104Q318 98 320 146Q320 172 296 190", RAND, 9, ' stroke-dasharray="1 21"')

def verlauf(i, oben, mitte, unten):
    return f'<linearGradient id="{i}" gradientUnits="userSpaceOnUse" x1="0" y1="-20" x2="0" y2="200"><stop offset="0" stop-color="{oben}"/><stop offset=".5" stop-color="{mitte}"/><stop offset="1" stop-color="{unten}"/></linearGradient>'

svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="28 -44 1080 752" width="1080" height="752" role="img" aria-label="Swarm Alarm"><defs>'
svg += verlauf("g", "#fff27a", "#ffc91f", "#ff9a12") + verlauf("r", "#ff9a6a", "#ff4a3d", "#d81f45")
svg += '<radialGradient id="k" cx=".42" cy=".28" r=".85"><stop offset="0" stop-color="#ffb978"/><stop offset=".55" stop-color="#e8824a"/><stop offset="1" stop-color="#b9532f"/></radialGradient></defs>'
BALKEN = ("M150 326L990 326", "M160 552L940 556", "M170 436L950 436")        # Dahinter ist alles dunkel, damit man gut lesen kann
svg += "".join(weg(d, RAND, 150) for d in BALKEN) + spinne_rand(RAND, 20) + biene(RAND, 14) + alle(lambda d, f: weg(d, RAND, STRICH + 52))       # heller Aufkleber-Rand
svg += spinne_rand(DUNKEL, 10) + spinne
svg += "".join(weg(d, DUNKEL, 130) for d in BALKEN) + alle(lambda d, f: weg(d, DUNKEL, STRICH + 32))
svg += alle(lambda d, f: f'<g transform="translate(0 9)">{weg(d, DUNKEL, STRICH + 20)}</g>')
svg += alle(lambda d, f: weg(d, f"url(#{f})", STRICH) + f'<g transform="translate(-7 -9)">{weg(d, "#ffffff", 9, HELL)}</g>')
svg += pfoten + flug + biene() + "</svg>"
wurzel = Path(__file__).resolve().parent.parent
for ziel in ("logo.svg", "docs/bilder/logo.svg"):
    (wurzel / ziel).write_text(svg)
