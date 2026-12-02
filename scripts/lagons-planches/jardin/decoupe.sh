#!/bin/sh
# Découpe les planches du Jardin d'algues (Higgsfield, gpt_image_2_6, 2048 × 2048, 4 objets par planche) en photos de 512 px.
# Sortie : scripts/lagons-planches/jardin/decoupe/ par défaut (les perles de ce lagon ne sont pas encore dans le catalogue) ;
# le lot des lagons passera en argument ios/PearlInc/Art/PearlPhotos puis FindPhotos.
# Usage : sh scripts/lagons-planches/jardin/decoupe.sh [dossier de sortie]
# Le suffixe « -2 » est une deuxième prise de la même forme, gardée en réserve.
set -e
D=$(cd "$(dirname "$0")" && pwd); OUT=${1:-$D/decoupe}; mkdir -p "$OUT"
cut() { python3 -P -E "$D/../decoupe.py" "$D/$1.webp" "$OUT" "$2"; }
cut perle-bubble   pearl-bubble-ronde,pearl-bubble-goutte,pearl-bubble-chapelet,pearl-bubble-chapelet-2
cut perle-pollen   pearl-pollen-ronde,pearl-pollen-graine,pearl-pollen-etoilee,-
cut perle-seagrape pearl-seagrape-grappe,pearl-seagrape-brin,pearl-seagrape-grande-grappe,pearl-seagrape-grappe-2
cut perle-urchin   pearl-urchin-boule,pearl-urchin-galette,pearl-urchin-herissee,pearl-urchin-boule-2
cut perle-jelly    pearl-jelly-cloche,pearl-jelly-ombrelle,pearl-jelly-filaments,pearl-jelly-ombrelle-2
cut perle-fern     pearl-fern-spirale,pearl-fern-crosse,pearl-fern-spirale-2,pearl-fern-crosse-2
cut perle-bloom    pearl-bloom-bourgeon,pearl-bloom-eclose,pearl-bloom-bourgeon-2,pearl-bloom-eclose-2
cut trouvailles-1  find-bouton-scaphandre,find-galet-pollen,find-peigne-arete,find-bracelet-liane
cut trouvailles-2  find-arrosoir,find-epouvantail,find-graine-lumineuse,find-secateur-or
