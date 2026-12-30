#!/bin/zsh
# Erzeugt das Xcode-Projekt fürs iPhone in bau/ios.
#   TEAM_ID=ABCDE12345 ./werkzeug/iphone_projekt.sh
# Die Team-ID steht auf developer.apple.com unter "Membership".
set -e
cd "${0:a:h}/.."
: ${TEAM_ID:?Bitte TEAM_ID angeben}
rm -rf bau/ios; mkdir -p bau/ios
cp export_presets.cfg bau/presets.sicherung
trap 'mv bau/presets.sicherung export_presets.cfg' EXIT
sed -i '' "s/TEAMID0000/$TEAM_ID/" export_presets.cfg
godot --headless --path . --export-release iPhone bau/ios/SwarmAlarm.ipa
