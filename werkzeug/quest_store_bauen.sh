#!/bin/bash
# Baut die Quest-App für den Meta Horizon Store: fertige Fassung mit dem eigenen Schlüssel.
# Schlüssel und Passwort liegen nicht im Projekt. Das Passwort kommt aus 1Password und wird nirgends gespeichert.
# Aufruf:  werkzeug/quest_store_bauen.sh [Ziel.apk]      Vor jedem Hochladen version/code in export_presets.cfg erhöhen.
set -euo pipefail
cd "$(dirname "$0")/.."
ORT="$HOME/.config/swarm-alarm"
ZIEL="${1:-bau/SwarmAlarm-Quest-Store.apk}"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$ORT/swarm-alarm-release.jks"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=swarmalarm
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="op://Personal/$(cat "$ORT/eintrag.txt")/password"
op run -- godot --headless --path . --export-release Quest "$ZIEL"
