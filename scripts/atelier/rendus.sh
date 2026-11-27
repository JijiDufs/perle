#!/bin/sh
# L'établi de sertissage (ios/PearlInc/Art/Atelier3D) et les créations de l'atelier (CreationArt) de l'app iOS, rendus
# sur le Mac, sans simulateur. Images dans docs/atelier/ (JPEG).
# Usage : sh scripts/atelier/rendus.sh [dossier de sortie]
set -e
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
PKG="$ROOT/scripts/app-store-visuels/vitrine"
OUT=${1:-"$ROOT/docs/atelier"}
RAW="$ROOT/build/atelier"
swift build -c release --package-path "$PKG" --product atelier3d >/dev/null
BIN=$(swift build -c release --package-path "$PKG" --show-bin-path 2>/dev/null)
# Les photos des perles et des créations : à côté de l'exécutable, où l'app les cherche (Bundle.main).
cp "$ROOT"/ios/PearlInc/Art/PearlPhotos/*.png "$ROOT"/ios/PearlInc/Art/CreationPhotos/*.png "$BIN/"
rm -rf "$RAW" && mkdir -p "$RAW" "$OUT"
"$BIN/atelier3d" "$RAW"
for f in "$RAW"/*.png; do
  sips -s format jpeg -s formatOptions 88 "$f" --out "$OUT/$(basename "${f%.png}").jpg" >/dev/null
done
rm -rf "$RAW"
ls "$OUT"
