#!/bin/zsh
# Nimmt die Vorschau-Videos auf. Aufruf: ./aufnehmen.sh ZIELORDNER [quest ameise ...]
set -e
cd "${0:a:h}/.."
ziel=$1; shift
mkdir -p $ziel
[ $# -eq 0 ] && set -- quest ameise heuschrecke wespe motte
for d in $@; do
  gr=1280x590; [ $d = quest ] && gr=1280x720
  godot --resolution $gr --fixed-fps 30 --write-movie $ziel/$d.avi --quit-after 360 -- --rolle=verteidiger --demo=$d > $ziel/$d.log 2>&1
  ffmpeg -v error -y -i $ziel/$d.avi -c:v libx264 -pix_fmt yuv420p -crf 32 -preset slow -vf "scale=960:-2" -c:a aac -movflags +faststart $ziel/$d.mp4
  ffmpeg -v error -y -i $ziel/$d.mp4 -vf "select='not(mod(n,40))',scale=640:-1,tile=3x3" -frames:v 1 $ziel/$d.jpg
  rm $ziel/$d.avi
done
