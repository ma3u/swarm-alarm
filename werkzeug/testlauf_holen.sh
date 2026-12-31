#!/bin/zsh
# Holt die Ergebnisse des Testmodus von der angeschlossenen Quest. Braucht eine Debug-Fassung der App.
# Aufruf:  werkzeug/testlauf_holen.sh [ZIEL]
adb exec-out run-as red.mabu.swarmalarm cat files/testlauf.jsonl > ${1:-bau/testlauf.jsonl} && wc -l ${1:-bau/testlauf.jsonl}
