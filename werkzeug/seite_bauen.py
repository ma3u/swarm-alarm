#!/usr/bin/env python3
"""Baut die Webseite in docs/ auf Deutsch und Englisch (GitHub Pages).

    python3 werkzeug/seite_bauen.py

Gibt es die Test-Apps, hier nur die Adresse eintragen und neu bauen. Die QR-Codes zeigen auf
/iphone/, /quest/ und /android/ und leiten dann von selbst weiter. Sie bleiben also immer gültig.
"""
import hashlib
import html
import json
import math
import os
import shutil
from urllib.parse import quote

TESTFLIGHT = ""      # Sobald Apple freigegeben hat: hier TESTFLIGHT_BALD eintragen, dann leitet /iphone/ direkt weiter
TESTFLIGHT_BALD = "https://testflight.apple.com/join/sf1MA8Gd"      # Wird schon gezeigt, Apple hat aber noch nicht freigegeben
QUEST_APP = "https://www.meta.com/s/4UnWBYLRH"       # Einladung in Metas Kanal shared-link
ANDROID_APP = "https://github.com/ma3u/swarm-alarm/releases/download/android-test-1/SwarmAlarm-Android.apk"     # später vielleicht Google Play

DOMAIN = "swarm.mabu.red"      # CNAME auf ma3u.github.io, DNS bei iwantmyname
BASIS = f"https://{DOMAIN}/"
REPO = "https://github.com/ma3u/swarm-alarm"
DOCS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs")
YOUTUBE = "https://www.youtube.com/@mabumate"
INSTAGRAM = "https://www.instagram.com/swarmalarm/"      # leer heißt: kein Link im Fuß
# Symbole für den Fuß, alle in einem Feld von 24 mal 24
ZEICHEN = {
    "instagram": '<rect x="2" y="2" width="20" height="20" rx="5.6" fill="none" stroke="currentColor" stroke-width="2.1"/><circle cx="12" cy="12" r="4.6" fill="none" stroke="currentColor" stroke-width="2.1"/><circle cx="17.6" cy="6.4" r="1.35"/>',
    "youtube": '<path fill-rule="evenodd" d="M12 4c-3.2 0-6.2.1-8.2.4A3.2 3.2 0 0 0 1 7.2C.7 8.7.6 10.3.6 12s.1 3.300.4 4.800a3.200 3.200 0 0 0 2.800 2.800c2 .3 5 .4 8.200.4s6.200-.1 8.200-.4a3.200 3.200 0 0 0 2.800-2.800c.3-1.500.4-3.100.4-4.800s-.1-3.300-.4-4.800a3.200 3.200 0 0 0-2.800-2.800C18.200 4.100 15.200 4 12 4zM9.700 8.500v7l6.100-3.500z"/>',
    "github": '<path transform="scale(1.5)" d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27s1.36.09 2 .27c1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8z"/>',
}

TIERE = ["sandlaeufer", "walker", "minotaurus", "eichelbohrer", "ameise", "hundertfuesser", "wanze", "heuschrecke", "wespe", "motte"]
SPINNEN = ["baboon", "pfau", "rinde", "spei", "bola"]

# Welcher Spruch auf der Seite steht. Die Texte kommen aus docs/sprueche.md, die Aufnahmen aus sprueche/
SPRUCH = {"sandlaeufer": "erwischt2", "walker": "erwischt2", "minotaurus": "sieg", "eichelbohrer": "sieg", "ameise": "erwischt2",
    "hundertfuesser": "erwischt1", "wanze": "erwischt2", "heuschrecke": "erwischt1", "wespe": "sieg", "motte": "erwischt2",
    "baboon": "beklaut", "pfau": "fang1", "rinde": "entwischt", "spei": "beklaut", "bola": "entwischt"}
WANN = {"klau": "Schatz im Bau", "erwischt": "erwischt", "frei": "befreit", "fang": "Insekt gefangen", "beklaut": "Schatz verloren",
    "entwischt": "Insekt entwischt", "sieg": "Runde gewonnen", "niederlage": "Runde verloren"}

T = {
    "de": {
        "pfad": "", "hoch": "", "andere": "en/", "andere_lang": "en", "andere_name": "English",
        "titel": "Swarm Alarm: Riesenspinne in der Quest gegen Insekten an iPhone und iPad",
        "beschreibung": "Ein Partyspiel für die Familie: Eine Person ist in der Meta Quest die Riesenspinne, alle anderen stehlen als Insekten an iPhone und iPad ihre Schätze. Wir suchen Tester.",
        "h1": "Eine Riesenspinne gegen einen Schwarm voller Diebe",
        "intro": "Eine Person setzt die Meta Quest auf und bewacht ihr Netz. Alle anderen krabbeln und fliegen an iPhone oder iPad los und stehlen ihr die Schätze.",
        "knopf": "Tester werden", "knopf2": "Video ansehen",
        "runde": "So läuft eine Runde",
        "schritte": [
            ("schatz_0", "Losknabbern", "Im Netz kleben fünf Schätze: Donut, Honigwabe, Apfel, Käse und Erdbeere. Ihr knabbert die Fäden durch. Die Spinne bekommt sofort Alarm."),
            ("schatz_3", "Heimtragen", "Mit dem Schatz auf dem Rücken seid ihr langsamer. Eine leuchtende Spur zeigt euch den Weg in euren Bau."),
            ("schatz_4", "Bloß nicht erwischen lassen", "Sticht die Spinne zu, schnellt der Schatz zurück ins Netz. Ihr schlüpft gleich darauf wieder in eurem Bau."),
        ],
        "ende": "Sind innerhalb von fünf Minuten alle Schätze gestohlen, gewinnt der Schwarm. Sonst gewinnt die Spinne. Jeder wählt sein Können, und das Spiel gleicht aus: Kleine bekommen Hilfe, und gegen viele Diebe wird die Spinne stärker.",
        "videos": "Seht euch eine Runde an",
        "video": ("2g-i7Ie4wrY", "video_de", "Vom Start bis zum Angriff", "1:18"),
        "reels_h": "Kurz und kribbelig",
        "reels": [("reel", "Worum geht es?", "0:32"), ("hornisse", "Bienen gegen Riesenhornisse", "0:25")],
        "reels_text": "Noch mehr kurze Videos zeigen wir auf Instagram. Schreibt uns dort, welches Tier als Nächstes drankommen soll.",
        "reels_knopf": "Swarm Alarm auf Instagram",
        "reels_info": "Die Szenen sind am Mac aufgenommen, Stimmen und Musik künstlich erzeugt (ElevenLabs). Den Bienenschwarm haben wir für das Video gezeichnet, er kommt im Spiel nicht vor.",
        "spruch": "Spruch hören",
        "sprueche_text": "Neu: Die Tiere haben jetzt freche Sprüche. Wer einen Schatz klaut, gibt an, und wer im Netz hängt, meckert. Tippt auf eine Sprechblase und hört rein. Im Spiel gibt es sie mit der nächsten Testversion.",
        "abspielen": "Video abspielen",
        "video_text": "Das Video zeigt eine Testrunde am Mac, alle Rollen spielt der Computer. Damals haben die Insekten die Schätze noch gefressen. Heute stehlen sie sie.",
        "datenschutz": "Erst wenn ihr auf das Video tippt, wird es von YouTube geladen. Dabei gehen Daten an YouTube.",
        "kommentar": "Schreibt uns unter dem Video, welches Insekt noch fehlt",
        "hoeren": "Geschichte hören", "stopp": "Stopp",
        "stimme": "Tippt auf „Geschichte hören“, dann erzählt eine begeisterte Kinderstimme, was das Tier Besonderes kann. Die Stimme ist künstlich, die Fakten sind echt.",
        "schwarm": "Sucht euch euer Tier aus",
        "schwarm_text": "Alle zehn sind 3D-Scans echter Tiere, und ihre Fähigkeiten sind der Natur nachempfunden.",
        "tiere": {
            "sandlaeufer": ("Feld-Sandlaufkäfer", "rennt so schnell, dass alles verschwimmt"),
            "walker": ("Walker", "zirpt so laut, dass die Spinne ihre Beute loslässt"),
            "minotaurus": ("Minotauruskäfer", "stürmt mit drei Hörnern los"),
            "eichelbohrer": ("Eichelbohrer", "bohrt Schätze dreimal so schnell frei"),
            "ameise": ("Streblognathus-Ameise", "ruft zwei Helfer zum Tragen"),
            "hundertfuesser": ("Rotkopf-Hundertfüßer", "lähmt die Klaue der Spinne"),
            "wanze": ("Gelbfleckige Stinkwanze", "macht eine Wolke, in der kein Faden klebt"),
            "heuschrecke": ("Wanderheuschrecke", "springt über alles hinweg"),
            "wespe": ("Japanische Riesenhornisse", "schießt im Sturzflug heran"),
            "motte": ("Wiener Nachtpfauenauge", "wirft Schuppen ab und rutscht aus dem Netz"),
        },
        "spinnen_h": "Und wer bewacht das Netz?",
        "spinnen_text": "Alle fünf sind aus dem Scan einer Königs-Vogelspinne entstanden. In echt sehen die anderen vier anders aus.",
        "spinnen": {
            "baboon": ("Königs-Vogelspinne", "lässt das Netz beben, und alle fallen betäubt herunter"),
            "pfau": ("Pfauenspinne", "tanzt, und alle bleiben verliebt stehen"),
            "rinde": ("Darwins Rindenspinne", "fängt bis zu drei Insekten auf einmal"),
            "spei": ("Speispinne", "spuckt doppelt so oft Kleber"),
            "bola": ("Bolaspinne", "hält ihre Beute am längsten fest"),
        },
        "tester": "Wir suchen Tester",
        "tester_text": "Wir sind eine Familie und bauen das Spiel gerade erst. Spielt mit und sagt uns, was Spaß macht, was ruckelt und was unfair ist.",
        "iphone": "iPhone und iPad", "quest": "Meta Quest", "android": "Android",
        "rolle_i": "für den Schwarm", "rolle_q": "für die Spinne", "rolle_a": "für den Schwarm",
        "bald_i": "Den Link zu TestFlight gibt es schon. Apple muss die Testversion noch freigeben, erst dann könnt ihr beitreten.",
        "bald_q": "Die Testversion für die Quest ist noch nicht freigeschaltet.",
        "da_i": "Die Testversion kommt über Apples App TestFlight.",
        "da_q": "Die Testversion kommt über Meta. Beitreten dürfen dort nur Erwachsene ab 18 mit einem Meta-Konto. Meta zeigt uns dabei eure E-Mail-Adresse und euren Namen im Konto. Diese Fassung ist ganz neu und auf der Brille noch nicht ausprobiert.",
        "bald_a": "Die Testversion für Android ist noch nicht freigeschaltet.",
        "da_a": "Die Testversion ladet ihr hier direkt herunter. Auf einem echten Android-Gerät haben wir sie noch nicht ausprobiert.",
        "stand": "Aktuellen Stand ansehen", "holen": "Testversion holen", "schon": "Zum TestFlight-Link",
        "qr_alt": "QR-Code: führt zur Testseite für",
        "qr_text": "Scannt den Code mit der Kamera. Sobald die Testversionen da sind, führt derselbe Code direkt dorthin.",
        "brauchen": "Das braucht ihr",
        "liste": ["eine Meta Quest. Ausprobiert haben wir bisher nur die Quest 2", "mindestens ein iPhone oder iPad mit iOS 16 oder ein Android-Handy mit Android 7 oder neuer, am besten vier Geräte", "ein WLAN, in dem alle Geräte sind", "Geduld: Das Spiel ist ein früher Prototyp und kann ruckeln oder abstürzen"],
        "melden": "So meldet ihr euch",
        "melden_text": "Schreibt uns auf GitHub, welche Geräte ihr habt und wie viele mitspielen. Dafür braucht ihr ein kostenloses GitHub-Konto. Ohne Konto geht es auch mit einem Kommentar unter dem Video oder auf Instagram.",
        "melden_knopf": "Auf GitHub melden",
        "melden_achtung": "Alles davon ist öffentlich. Schreibt also keine E-Mail-Adresse, Telefonnummer oder Nachnamen hinein. Kinder fragen vorher bitte ihre Eltern.",
        "issue_titel": "Wir wollen testen", "issue": "Unsere Quest:\nUnsere iPhones und iPads:\nSo viele spielen mit:\n\nBitte keine E-Mail-Adresse, Telefonnummer oder Nachnamen eintragen. Alles hier ist öffentlich.",
        "quellen": "Woher die Tiere kommen",
        "quellen_text": "Die Tiere beruhen auf 3D-Scans von Sketchfab. Wir haben sie verkleinert, neu bemalt und beweglich gemacht. Unter CC BY 4.0 stehen:",
        "quellen_cc0": "Riesenhornisse, Wanderheuschrecke, Stinkwanze und Hundertfüßer stammen von ffish.asia / floraZia.com (CC0), die Pflanzen von Poly Haven (CC0). Die Bilder auf dieser Seite sind mit dem Spiel gemacht.",
        "namen": ["Riesenspinne", "Feld-Sandlaufkäfer", "Walker", "Minotauruskäfer", "Eichelbohrer", "Streblognathus-Ameise", "Nachtpfauenauge", "Wespennest"],
        "code": "Das ganze Projekt auf GitHub",
    },
    "en": {
        "pfad": "en/", "hoch": "../", "andere": "../", "andere_lang": "de", "andere_name": "Deutsch",
        "titel": "Swarm Alarm: a giant spider on Quest against insects on iPhone and iPad",
        "beschreibung": "A party game for families: one person is the giant spider on a Meta Quest, everyone else steals its treasures as insects on their iPhones and iPads. We are looking for testers.",
        "h1": "One giant spider against a swarm of thieves",
        "intro": "One person puts on the Meta Quest and guards the web. Everyone else crawls and flies in on their iPhones or iPads to steal the treasures.",
        "knopf": "Become a tester", "knopf2": "Watch the video",
        "runde": "How a round works",
        "schritte": [
            ("schatz_0", "Nibble it free", "Five treasures are stuck in the web: a doughnut, a honeycomb, an apple, cheese and a strawberry. You chew through the threads, and the spider gets an alarm at once."),
            ("schatz_3", "Carry it home", "With a treasure on your back you are slower. A glowing trail shows you the way to your nest."),
            ("schatz_4", "Don't get caught", "If the spider stings you, the treasure snaps back into the web. You hatch again in your nest a moment later."),
        ],
        "ende": "If all the treasures are gone within five minutes, the swarm wins. If not, the spider wins. Everyone picks their skill and the game evens things out: beginners get help, and the spider gets stronger against many thieves.",
        "videos": "Watch a round",
        "video": ("W9GEEqtmm6g", "video_en", "From the start screen to the attack", "1:18"),
        "reels_h": "Short and creepy",
        "reels": [("reel", "What is it all about?", "0:31"), ("hornisse", "Bees vs. giant hornet", "0:24")],
        "reels_text": "You can find more short videos on Instagram. Tell us there which animal should come next.",
        "reels_knopf": "Swarm Alarm on Instagram",
        "reels_info": "The scenes were recorded on a Mac, and the voices and music are AI-generated (ElevenLabs). We drew the swarm of bees for the video, it is not in the game.",
        "spruch": "Hear the line",
        "sprueche_text": "New: the animals now have cheeky one-liners. Whoever steals a treasure shows off, and whoever gets stuck in the web grumbles. Tap a speech bubble to listen. They come to the game with the next test version.",
        "abspielen": "Play video",
        "video_text": "The video shows a test round on a Mac, with the computer playing every role. Back then the insects ate the treasures. Now they steal them.",
        "datenschutz": "The video only loads from YouTube when you tap it. YouTube then receives data about your visit.",
        "kommentar": "Tell us under the video which insect is still missing",
        "hoeren": "Hear my story", "stopp": "Stop",
        "stimme": "Tap “Hear my story” and an excited child’s voice tells you what makes the animal special. The voice is artificial, the facts are real.",
        "schwarm": "Pick your animal",
        "schwarm_text": "All ten are 3D scans of real animals, and their abilities are inspired by nature.",
        "tiere": {
            "sandlaeufer": ("Green Tiger Beetle", "runs so fast that everything blurs"),
            "walker": ("Pine Chafer", "screeches until the spider drops its catch"),
            "minotaurus": ("Minotaur Beetle", "charges with three horns"),
            "eichelbohrer": ("Acorn Weevil", "drills treasures free three times as fast"),
            "ameise": ("Streblognathus Ant", "calls two helpers to carry"),
            "hundertfuesser": ("Red-headed Centipede", "numbs the spider's claw"),
            "wanze": ("Yellow-spotted Stink Bug", "makes a cloud where no thread sticks"),
            "heuschrecke": ("Migratory Locust", "leaps over everything"),
            "wespe": ("Japanese Giant Hornet", "dives in at full speed"),
            "motte": ("Giant Peacock Moth", "sheds scales and slips out of the web"),
        },
        "spinnen_h": "And who guards the web?",
        "spinnen_text": "All five are made from one scan of a King Baboon Spider. The other four look different in real life.",
        "spinnen": {
            "baboon": ("King Baboon Spider", "quakes the web until everyone drops, stunned"),
            "pfau": ("Peacock Spider", "dances until everyone is in love"),
            "rinde": ("Darwin's Bark Spider", "catches up to three insects at once"),
            "spei": ("Spitting Spider", "spits glue twice as often"),
            "bola": ("Bolas Spider", "holds its prey the longest"),
        },
        "tester": "We are looking for testers",
        "tester_text": "We are a family, and we have only just started building this game. Play it and tell us what is fun, what stutters and what is unfair.",
        "iphone": "iPhone and iPad", "quest": "Meta Quest", "android": "Android",
        "rolle_i": "for the swarm", "rolle_q": "for the spider", "rolle_a": "for the swarm",
        "bald_i": "The TestFlight link is already here. Apple still has to approve the test version, and then you can join.",
        "bald_q": "The test version for Quest is not open yet.",
        "da_i": "The test version comes through Apple's TestFlight app.",
        "da_q": "The test version comes through Meta. Only adults aged 18 or over with a Meta account can join there. Meta shows us your e-mail address and account name. This build is brand new and has not been tried on a headset yet.",
        "bald_a": "The test version for Android is not open yet.",
        "da_a": "You download the test version right here. We have not tried it on a real Android device yet.",
        "stand": "See the current status", "holen": "Get the test version", "schon": "Open the TestFlight link",
        "qr_alt": "QR code: leads to the test page for",
        "qr_text": "Scan the code with your camera. As soon as the test versions are ready, the same code takes you straight there.",
        "brauchen": "What you need",
        "liste": ["a Meta Quest. So far we have only tried the Quest 2", "at least one iPhone or iPad with iOS 16 or an Android phone with Android 7 or later, ideally four devices", "one Wi-Fi network for all devices", "patience: this is an early prototype that may stutter or crash"],
        "melden": "How to sign up",
        "melden_text": "Tell us on GitHub which devices you have and how many of you will play. You need a free GitHub account for that. Without one, just leave a comment under the video or on Instagram.",
        "melden_knopf": "Sign up on GitHub",
        "melden_achtung": "All of these are public, so please leave out e-mail addresses, phone numbers and last names. Kids, please ask your parents first.",
        "issue_titel": "We want to test", "issue": "Our Quest:\nOur iPhones and iPads:\nNumber of players:\n\nPlease do not post e-mail addresses, phone numbers or last names. Everything here is public.",
        "quellen": "Where the animals come from",
        "quellen_text": "The animals are based on 3D scans from Sketchfab. We made them smaller, repainted them and made them move. These are licensed under CC BY 4.0:",
        "quellen_cc0": "The hornet, locust, stink bug and centipede are by ffish.asia / floraZia.com (CC0), the plants by Poly Haven (CC0). The pictures on this page were made with the game.",
        "namen": ["Giant spider", "Green Tiger Beetle", "Pine Chafer", "Minotaur Beetle", "Acorn Weevil", "Streblognathus Ant", "Giant Peacock Moth", "Wasp nest"],
        "code": "The whole project on GitHub",
    },
}

SCANS = [
    ("king-baboon-tarantula-92c84c9dac9043ee81e87173e2ee0381", "King Baboon Tarantula", "Auckland Museum"),
    ("cicindela-campestris-b13a625c2e3b4b6aa26a27711a0cac39", "Cicindela campestris", "DiNArDa"),
    ("polyphylla-fullo-7b2b1df0b54648c98117f7b1a9609249", "Polyphylla fullo", "DiNArDa"),
    ("typhaeus-typhoeus-942948687b7b45a2a55b6591fa6270d0", "Typhaeus typhoeus", "DiNArDa"),
    ("acorn-weevil-curculio-1c488868adfe42fd85f1721c2f340749", "Acorn weevil (Curculio)", "Peter_TR"),
    ("streblognathus-peetersi-b92aacdc5e914d6aa15aadedb554513c", "Streblognathus peetersi", "DiNArDa"),
    ("ypm-ent404179-giant-peacock-moth-saturnia-pyri-6226952a6cf4405bae11fa4bd7d48cd6", "Giant peacock moth", "Yale Peabody Museum"),
    ("paper-wasp-nest-9ea5ff0781624bf6a8d8f3f0f8731ec7", "Paper Wasp Nest", "RISD Nature Lab"),
]

e = html.escape


with open(os.path.join(DOCS, "seite.css"), "rb") as f:      # Ändert sich die Gestaltung, holt der Browser sie neu
    STAND = hashlib.md5(f.read()).hexdigest()[:8]


def netz():
    """Ein Spinnennetz als SVG: 18 Speichen und durchhängende Fangfäden."""
    n, weg = 18, ""
    winkel = [math.tau * (i + 0.18 * math.sin(i * 2.3)) / n for i in range(n)]
    for a in winkel:
        weg += f"M500 330L{500 + 900 * math.cos(a):.0f} {330 + 900 * math.sin(a):.0f}"
    for r in range(1, 17):
        weit = 18 + r * 26 + r * r * 1.6
        for i, a in enumerate(winkel):
            b = winkel[(i + 1) % n] + (math.tau if i == n - 1 else 0)
            m, k = (a + b) / 2, weit * 0.9
            weg += f"M{500 + weit * math.cos(a):.0f} {330 + weit * math.sin(a):.0f}Q{500 + k * math.cos(m):.0f} {330 + k * math.sin(m):.0f} {500 + weit * math.cos(b):.0f} {330 + weit * math.sin(b):.0f}"
    return f'<svg class="netz" viewBox="0 0 1000 660" preserveAspectRatio="xMidYMid slice" aria-hidden="true"><path d="{weg}"/></svg>'


def melden(t):
    return f"{REPO}/issues/new?title={quote(t['issue_titel'])}&amp;body={quote(t['issue'])}"


def kopf(sprache, titel, beschreibung, adresse, hoch, extra=""):
    return f"""<!DOCTYPE html>
<html lang="{sprache}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(titel)}</title>
<meta name="description" content="{e(beschreibung)}">
<link rel="canonical" href="{adresse}">
<meta property="og:title" content="{e(titel)}">
<meta property="og:description" content="{e(beschreibung)}">
<meta property="og:type" content="website">
<meta property="og:url" content="{adresse}">
<meta property="og:image" content="{BASIS}bilder/vorschau.jpg">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#12341c">
<link rel="icon" href="{hoch}bilder/icon.png" type="image/png">
<link rel="preload" href="{hoch}schrift/oxanium-latin-800-normal.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="{hoch}seite.css?{STAND}">
{extra}</head>
"""


def video(t, hoch):
    nr, bild, name, dauer = t["video"]
    return f"""<figure class="video">
<a class="film" href="https://www.youtube.com/watch?v={nr}" data-video="{nr}" aria-label="{e(t['abspielen'])}: {e(name)}">
<img src="{hoch}bilder/{bild}.webp" width="1280" height="720" alt="" loading="lazy">
<span class="play" aria-hidden="true"></span></a>
<figcaption>{e(name)} <span>{dauer}</span></figcaption>
</figure>"""


def groesse(name):
    """Breite und Höhe einer WebP-Datei, damit beim Laden nichts springt."""
    d = open(os.path.join(DOCS, "bilder", name + ".webp"), "rb").read(30)
    if d[12:16] == b"VP8X":
        return 1 + int.from_bytes(d[24:27], "little"), 1 + int.from_bytes(d[27:30], "little")
    return int.from_bytes(d[26:28], "little") & 0x3FFF, int.from_bytes(d[28:30], "little") & 0x3FFF


def bild(name, hoch, alt=""):
    b, h = groesse(name)
    return f'<img src="{hoch}bilder/{name}.webp" width="{b}" height="{h}" alt="{e(alt)}" loading="lazy">'


def sprueche():
    """Liest docs/sprueche.md: für jedes Tier der ausgesuchte Spruch auf Deutsch und Englisch."""
    teile = open(os.path.join(DOCS, "sprueche.md"), encoding="utf-8").read().split("\n## ")[1:]
    fertig = {}
    for a, teil in zip(TIERE + SPINNEN, teile, strict=True):
        assert teil.startswith(T["de"]["tiere" if a in TIERE else "spinnen"][a][0]), a
        was, nr = SPRUCH[a].rstrip("12"), int(SPRUCH[a][-1]) if SPRUCH[a][-1].isdigit() else 1
        zeilen = [[f.strip() for f in z.strip("| ").split(" | ")] for z in teil.splitlines() if z.startswith("| " + WANN[was] + " |")]
        fertig[a] = {"de": zeilen[nr - 1][1], "en": zeilen[nr - 1][2]}
    return fertig


def reel(datei, name, dauer, hoch, sprache):
    return f"""<figure class="reel">
<video src="{hoch}video/{datei}_{sprache}.mp4" poster="{hoch}bilder/{datei}_{sprache}.jpg" width="720" height="1280" controls playsinline preload="none" aria-label="{e(name)}"></video>
<figcaption>{e(name)} <span>{dauer}</span></figcaption>
</figure>"""


def tiere(namen, t, texte, vorn, sprache):
    worte = sprueche()

    def blase(a):
        return (f'<button class="spruch" type="button" data-ton="{t["hoch"]}geschichten/spruch_{sprache}_{a}.mp3" '
                f'aria-label="{e(t["spruch"])}: {e(worte[a][sprache])}">{e(worte[a][sprache])}</button>')

    def knopf(a):
        return (f'<button class="hoeren" type="button" data-ton="{t["hoch"]}geschichten/{sprache}_{a}.mp3" '
                f'aria-label="{e(t["hoeren"])}: {e(texte[a][0])}">{e(t["hoeren"])}</button>')
    return "\n".join(f'<li>{bild(vorn + a, t["hoch"])}<h3>{e(texte[a][0])}</h3><p>{e(texte[a][1])}</p>{blase(a)}{knopf(a)}</li>' for a in namen)


# Gerät: Kürzel der Texte, Adresse der Testversion, Bild auf der Testseite
GERAETE = {"iphone": ("i", TESTFLIGHT, "tier_wespe"), "quest": ("q", QUEST_APP, "spinne_baboon"), "android": ("a", ANDROID_APP, "tier_ameise")}


def beute(t, was, hoch):
    k, da, _ = GERAETE[was]
    return f"""<div class="beute {was}">
<h3>{t[was]} <span>{t['rolle_' + k]}</span></h3>
<img class="qr" src="{hoch}bilder/qr-{was}.svg" width="410" height="410" alt="{e(t['qr_alt'])} {t[was]}">
<p>{e(t[('da_' if da else 'bald_') + k])}</p>
{f'<a href="{TESTFLIGHT_BALD}">{e(t["schon"])}</a>' if was == "iphone" and not da else f'<a href="{hoch}{was}/">{e(t["holen" if da else "stand"])}</a>'}
</div>"""


def seite(sprache):
    t = T[sprache]
    h = t["hoch"]
    sprachen = f"""<link rel="alternate" hreflang="de" href="{BASIS}">
<link rel="alternate" hreflang="en" href="{BASIS}en/">
<link rel="alternate" hreflang="x-default" href="{BASIS}en/">
"""
    schritte = "\n".join(f"<li>{bild(b, h)}<div><h3>{e(n)}</h3><p>{e(x)}</p></div></li>" for b, n, x in t["schritte"])
    scans = "\n".join(f'<li>{e(n)}: <a href="https://sketchfab.com/3d-models/{s[0]}">{e(s[1])}</a>, {e(s[2])}</li>' for n, s in zip(t["namen"], SCANS))
    netze = "\n".join(f'<a href="{adresse}" rel="me" aria-label="{e(name)}" title="{e(name)}"><svg viewBox="0 0 24 24" aria-hidden="true">{ZEICHEN[was]}</svg></a>'
                      for was, name, adresse in [("instagram", "Instagram", INSTAGRAM), ("youtube", "YouTube", YOUTUBE), ("github", t["code"], REPO)] if adresse)
    return kopf(sprache, t["titel"], t["beschreibung"], BASIS + t["pfad"], h, sprachen) + f"""<body>
<header class="oben"><a class="marke" href="./"><img src="{h}bilder/logo.webp" width="176" height="132" alt="Swarm Alarm"></a><a class="sprache" href="{t['andere']}" lang="{t['andere_lang']}" hreflang="{t['andere_lang']}">{t['andere_name']}</a></header>
<main>
<section class="held">
<picture><source media="(max-width: 47rem)" srcset="{h}bilder/wald_hoch.webp"><img src="{h}bilder/wald_breit.webp" width="2000" height="1000" alt="" fetchpriority="high"></picture>
<div class="held-text">
<h1>{e(t['h1'])}</h1>
<p>{e(t['intro'])}</p>
<div class="knoepfe"><a class="knopf" href="#tester">{e(t['knopf'])}</a><a class="knopf still" href="#video">{e(t['knopf2'])}</a></div>
</div>
</section>

<section class="runde">
<h2>{e(t['runde'])}</h2>
<ol>
{schritte}
</ol>
<p class="ende">{e(t['ende'])}</p>
</section>

<section class="videos" id="video">
<h2>{e(t['videos'])}</h2>
<div class="leinwand">
{video(t, h)}
<div class="neben">
<p>{e(t['video_text'])}</p>
<p><a href="https://www.youtube.com/watch?v={t['video'][0]}">{e(t['kommentar'])}</a></p>
<p class="leise">{e(t['datenschutz'])}</p>
</div>
</div>
<div class="kurz">
<div class="kurz-text">
<h2>{e(t['reels_h'])}</h2>
<p>{e(t['reels_text'])}</p>
<p><a class="knopf" href="{INSTAGRAM}">{e(t['reels_knopf'])}</a></p>
<p class="leise">{e(t['reels_info'])}</p>
</div>
{"".join(reel(*x, h, sprache) for x in t['reels'])}
</div>
</section>

<section class="schwarm">
<h2>{e(t['schwarm'])}</h2>
<p class="vorweg">{e(t['schwarm_text'])}</p>
<p class="vorweg stimme">{e(t['stimme'])}</p>
<p class="vorweg stimme">{e(t['sprueche_text'])}</p>
<ul class="tiere">
{tiere(TIERE, t, t['tiere'], 'tier_', sprache)}
</ul>
<h2 class="zweite">{e(t['spinnen_h'])}</h2>
<p class="vorweg">{e(t['spinnen_text'])}</p>
<ul class="tiere spinnen">
{tiere(SPINNEN, t, t['spinnen'], 'spinne_', sprache)}
</ul>
</section>

<section class="tester" id="tester">
{netz()}
<div class="tester-text">
<h2>{e(t['tester'])}</h2>
<p>{e(t['tester_text'])}</p>
<p>{e(t['qr_text'])}</p>
</div>
<div class="fang">
{beute(t, 'iphone', h)}
{beute(t, 'android', h)}
{beute(t, 'quest', h)}
</div>
</section>

<section class="mitmachen">
<div>
<h2>{e(t['brauchen'])}</h2>
<ul>
{"".join(f"<li>{e(x)}</li>" for x in t['liste'])}
</ul>
</div>
<div>
<h2>{e(t['melden'])}</h2>
<p>{e(t['melden_text'])}</p>
<p><a class="knopf" href="{melden(t)}">{e(t['melden_knopf'])}</a></p>
<p>{e(t['melden_achtung'])}</p>
</div>
</section>
</main>
<footer>
<details><summary>{e(t['quellen'])}</summary>
<p>{e(t['quellen_text'].replace(' Unter CC BY 4.0 stehen:', '').replace(' These are licensed under CC BY 4.0:', ''))}
<a href="https://creativecommons.org/licenses/by/4.0/">{'Unter CC BY 4.0 stehen:' if sprache == 'de' else 'These are licensed under CC BY 4.0:'}</a></p>
<ul>
{scans}
</ul>
<p>{e(t['quellen_cc0'])}</p></details>
<p class="links">{netze}</p>
</footer>
<script>
for (const a of document.querySelectorAll('[data-video]')) a.addEventListener('click', (ev) => {{
  if (ev.metaKey || ev.ctrlKey) return;
  ev.preventDefault();
  const f = document.createElement('iframe');
  f.src = 'https://www.youtube-nocookie.com/embed/' + a.dataset.video + '?autoplay=1&rel=0&hl={sprache}';
  f.title = a.getAttribute('aria-label');
  f.allow = 'autoplay; encrypted-media; fullscreen; picture-in-picture';
  f.allowFullscreen = true;
  f.referrerPolicy = 'strict-origin-when-cross-origin';
  a.replaceWith(f);
  f.focus();
}});
const ton = new Audio();
const filme = document.querySelectorAll('video');
for (const v of filme) v.addEventListener('play', () => {{ still(); for (const w of filme) if (w !== v) w.pause(); }});
let dran = null;
function still() {{
  ton.pause();
  if (!dran) return;
  dran.classList.remove('laeuft');
  if (dran.matches('.hoeren')) dran.textContent = {json.dumps(t['hoeren'])};
  dran.style.removeProperty('--weit');
  dran = null;
}}
for (const k of document.querySelectorAll('[data-ton]')) k.addEventListener('click', () => {{
  const war = dran === k;
  still();
  if (war) return;
  dran = k;
  k.classList.add('laeuft');
  if (k.matches('.hoeren')) k.textContent = {json.dumps(t['stopp'])};
  for (const v of filme) v.pause();
  ton.src = k.dataset.ton;
  ton.play().catch(() => {{ if (dran === k) still(); }});
}});
ton.addEventListener('timeupdate', () => {{ if (dran && ton.duration) dran.style.setProperty('--weit', 100 * ton.currentTime / ton.duration + '%'); }});
ton.addEventListener('ended', still);
</script>
</body>
</html>
"""


def testseite(was):
    """Hierhin führen die QR-Codes. Gibt es die Test-App, leitet die Seite sofort weiter."""
    k, ziel, tier = GERAETE[was]
    name = T["de"][was]
    extra = f'<meta http-equiv="refresh" content="0; url={e(ziel)}">\n' if ziel else ""
    teile = ""
    for s in ("de", "en"):
        t = T[s]
        link = f'<a class="knopf" href="{e(ziel)}">{e(t["holen"])}</a>' if ziel else f'<a class="knopf" href="{melden(t)}">{e(t["melden_knopf"])}</a>'
        text = t["da_" + k] if ziel else t["bald_" + k] + " " + {"de": "Meldet euch schon jetzt, dann sagen wir euch dort Bescheid, sobald es losgeht.", "en": "Sign up now and we will tell you there as soon as it starts."}[s]
        if was == "iphone" and not ziel:
            link = f'<a class="knopf" href="{TESTFLIGHT_BALD}">{e(t["schon"])}</a></p>\n<p><a href="{melden(t)}">{e(t["melden_knopf"])}</a>'
        if was == "android" and ziel:      # Android fragt bei Apps, die nicht aus Google Play kommen, einmal nach
            hinweis = {"de": "Der Download startet von selbst. Öffnet danach die Datei. Wenn Android fragt, erlaubt eurem Browser einmal, Apps zu installieren. Das könnt ihr danach wieder ausschalten. Kinder fragen vorher bitte ihre Eltern.",
                "en": "The download starts by itself. Then open the file. If Android asks, allow your browser to install apps. You can switch that off again afterwards. Children, please ask your parents first."}[s]
        else:
            hinweis = "" if ziel else t['melden_achtung'].replace('Alles davon ist', 'Dort ist alles').replace('All of these are public', 'Everything there is public')
        zurueck = {"de": "Mehr über das Spiel", "en": "More about the game"}[s]
        teile += f"""<section lang="{s}">
<h1>{e(t['tester'])}</h1>
<p>{e(text)}</p>
<p>{link}</p>
<p>{e(hinweis)}</p>
<p><a href="../{t['pfad']}">{e(zurueck)}</a></p>
</section>
"""
    return kopf("de", f"Swarm Alarm: {name}", T["de"]["beschreibung"], f"{BASIS}{was}/", "../", extra) + f"""<body class="testseite">
<header class="oben"><a class="marke" href="../"><img src="../bilder/logo.webp" width="176" height="132" alt="Swarm Alarm"></a><span>{name}</span></header>
<main>
<img src="../bilder/{tier}.webp" alt="" width="520" height="{groesse(tier)[1]}">
{teile}</main>
</body>
</html>
"""


def schreiben(pfad, text):
    ziel = os.path.join(DOCS, pfad)
    os.makedirs(os.path.dirname(ziel), exist_ok=True)
    with open(ziel, "w", encoding="utf-8") as f:
        f.write(text)
    print(os.path.relpath(ziel))


if __name__ == "__main__":
    ziel = os.path.join(DOCS, "geschichten")       # GitHub Pages zeigt nur, was in docs/ liegt
    os.makedirs(ziel, exist_ok=True)
    for a in TIERE + SPINNEN:
        for s in ("de", "en"):
            shutil.copyfile(os.path.join(DOCS, "..", "geschichten", f"{s}_{a}.mp3"), os.path.join(ziel, f"{s}_{a}.mp3"))
            shutil.copyfile(os.path.join(DOCS, "..", "sprueche", f"{s}_{a}_{SPRUCH[a]}.mp3"), os.path.join(ziel, f"spruch_{s}_{a}.mp3"))
    schreiben("index.html", seite("de"))
    schreiben("en/index.html", seite("en"))
    schreiben("iphone/index.html", testseite("iphone"))
    schreiben("quest/index.html", testseite("quest"))
    schreiben("android/index.html", testseite("android"))
    schreiben(".nojekyll", "")
    schreiben("CNAME", DOMAIN + "\n")
