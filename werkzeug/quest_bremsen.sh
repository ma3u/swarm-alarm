#!/bin/zsh
# Misst auf der angeschlossenen Quest, welcher Teil des Bildes wie viel Grafikzeit kostet. Braucht eine Debug-Fassung.
# Aufruf:  werkzeug/quest_bremsen.sh                                       alle Teile, etwa drei Minuten
#          werkzeug/quest_bremsen.sh --bremsen=kurz [--spinne=rinde]       nur die drei Blicke, eine Minute
app=red.mabu.swarmalarm
log=${TMPDIR:-/tmp}/quest_bremsen.txt
aufraeumen() {
  [ -n "$mit" ] && kill $mit
  adb shell "run-as $app rm -f files/optionen.txt; setprop debug.oculus.gpuLevel ''; setprop debug.oculus.cpuLevel ''; am force-stop $app; am broadcast -a com.oculus.vrpowermanager.automation_disable" > /dev/null
}
trap aufraeumen EXIT
adb shell am force-stop $app
adb shell "run-as $app sh -c 'mkdir -p files; echo \"--auto ${*:---bremsen}\" > files/optionen.txt'"
adb shell 'setprop debug.oculus.gpuLevel 4; setprop debug.oculus.cpuLevel 4'      # Fester Takt, sonst kann man die Zeiten nicht vergleichen
adb logcat -c
adb logcat -s godot VrApi > $log & mit=$!           # Mitschreiben, der Speicher der Brille läuft sonst über
adb shell 'input keyevent KEYCODE_WAKEUP; am broadcast -a com.oculus.vrpowermanager.prox_close' > /dev/null
adb shell am start -n $app/com.godot.game.GodotAppLauncher > /dev/null
for i in {1..150}; do
  sleep 2
  grep -q "TEIL fertig" $log && break
done
kill $mit; mit=
python3 "${0:a:h}/quest_bremsen.py" $log
