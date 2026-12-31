#!/bin/bash
# Baut die fertigen Fassungen für Quest und Android-Handys, signiert mit dem eigenen Schlüssel.
# Schlüssel und Passwort liegen nicht im Projekt. Das Passwort kommt aus 1Password und wird nirgends gespeichert.
# Aufruf:  werkzeug/android_bauen.sh quest    bau/SwarmAlarm-Quest-Store.apk   für den Meta Horizon Store
#          werkzeug/android_bauen.sh handy    bau/SwarmAlarm-Android.apk       zum direkten Herunterladen
#          werkzeug/android_bauen.sh play     bau/SwarmAlarm-Android.aab       für Google Play
# Ein zweiter Wert ändert das Ziel. Vor jedem Hochladen version/code in export_presets.cfg erhöhen.
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-}" in
	quest) ART="Quest"; ZIEL="bau/SwarmAlarm-Quest-Store.apk" ;;
	handy) ART="Android-Handy-Datei"; ZIEL="bau/SwarmAlarm-Android.apk" ;;
	play) ART="Android-Handy"; ZIEL="bau/SwarmAlarm-Android.aab" ;;
	*) echo "Bitte quest, handy oder play angeben"; exit 1 ;;
esac
ORT="$HOME/.config/swarm-alarm"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$ORT/swarm-alarm-release.jks"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=swarmalarm
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="op://Personal/$(cat "$ORT/eintrag.txt")/password"
op run -- godot --headless --path . --export-release "$ART" "${2:-$ZIEL}"
