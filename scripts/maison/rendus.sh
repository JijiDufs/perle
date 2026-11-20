#!/bin/sh
# La Maison de Rose de l'app iOS (ios/PearlInc/Art/House3D) rendue sur le Mac, sans simulateur, dans ses états :
# pièces endormies ou rallumées, étapes de rang. Images dans docs/maison/ (JPEG, 860 × 1864).
# Usage : sh scripts/maison/rendus.sh [dossier de sortie]
set -e
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
PKG="$ROOT/scripts/app-store-visuels/vitrine"
OUT=${1:-"$ROOT/docs/maison"}
RAW="$ROOT/build/maison"
swift build -c release --package-path "$PKG" --product maison3d >/dev/null
BIN=$(swift build -c release --package-path "$PKG" --show-bin-path)
rm -rf "$RAW" && mkdir -p "$RAW" "$OUT"
# <nom>=<étape>:<éléments restaurés>[:<angle ajouté>]
"$BIN/maison3d" "$RAW" 430 932 \
  1-tout-endormi=0:rien \
  2-trois-premieres-lettres=0:door,lantern,sign \
  3-a-moitie-restauree=1:door,lantern,sign,notebook \
  4-tout-restaure=2:tout \
  5-pearl-inc=3:tout \
  6-aile-du-musee=4:tout \
  7-haute-joaillerie=5:tout \
  8-tournee-du-doigt=2:tout:22
for f in "$RAW"/*.png; do
  sips -s format jpeg -s formatOptions 88 "$f" --out "$OUT/$(basename "${f%.png}").jpg" >/dev/null
done
ls "$OUT"
