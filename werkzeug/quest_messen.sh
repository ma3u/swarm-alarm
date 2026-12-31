#!/bin/zsh
# Misst auf der angeschlossenen Quest, wie flüssig das Spiel läuft. Braucht eine Debug-Fassung der App.
# Aufruf:  werkzeug/quest_messen.sh [SEKUNDEN] [Angaben, zum Beispiel --auto]
# Mit --auto spielt die Spinne selbst. Danach werden die Angaben wieder gelöscht.
app=red.mabu.swarmalarm
sek=${1:-30}; [ $# -gt 0 ] && shift
adb shell am force-stop $app
adb shell "run-as $app sh -c 'mkdir -p files; echo \"$*\" > files/optionen.txt'"
adb logcat -c
adb shell 'input keyevent KEYCODE_WAKEUP; am broadcast -a com.oculus.vrpowermanager.prox_close' > /dev/null    # Brille bleibt wach
adb shell am start -n $app/com.godot.game.GodotAppLauncher > /dev/null
sleep $sek
nr=$(adb shell pidof $app | tr -d '\r')
adb logcat -d --pid=$nr > ${TMPDIR:-/tmp}/quest_messen.txt
adb shell "run-as $app rm files/optionen.txt"
adb shell am broadcast -a com.oculus.vrpowermanager.automation_disable > /dev/null
grep -E 'VrApi +: FPS=' ${TMPDIR:-/tmp}/quest_messen.txt | sed -E 's/.*FPS=([0-9]+)\/([0-9]+).*Stale=([0-9]+),.*App=([0-9.]+)ms.*GPU%=([0-9.]+).*/\1 \3 \4 \5/' |
  awk '{f+=$1; s+=$2; g+=$3; p+=$4; n++} END {if (n) printf "%d Sekunden: %.1f Bilder pro Sekunde, %d verspätet, Grafik %.1f ms, Auslastung %d %%\n", n, f/n, s, g/n, 100*p/n; else print "Die Brille hat nichts gezeichnet. Liegt sie im Dunkeln?"}'
grep -oE 'HAENGER.*|START$|ENDE.*' ${TMPDIR:-/tmp}/quest_messen.txt
