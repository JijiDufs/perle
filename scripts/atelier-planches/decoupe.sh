#!/bin/sh
# Découpe les bijoux de l'atelier générés par Kling (scripts/atelier-planches/kling/<nom>.webp, fond noir) :
# les 8 recettes du carnet → ios/PearlInc/Art/CreationPhotos/creation-<recette>.png (512 px, fond transparent) ;
# les bijoux en plus (broches, diadème…) → scripts/atelier-planches/reserve/bijou-<nom>.png, hors de l'app.
# Usage : sh scripts/atelier-planches/decoupe.sh
set -e
D=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$D/../.." && pwd)
APP="$ROOT/ios/PearlInc/Art/CreationPhotos"; RES="$D/reserve"; TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mkdir -p "$APP" "$RES"

# Avant la découpe : Kling a posé un reflet sous certains bijoux ; on ne garde que le haut de l'image.
python3 -P -E - "$D/kling" "$TMP" <<'PY'
import os, sys
from PIL import Image
src, tmp = sys.argv[1], sys.argv[2]
keep = {'nuit-encre': 0.848, 'diademe': 0.655}   # part de la hauteur gardée (le reste : reflet)
for f in sorted(os.listdir(src)):
    name = f[:-5]
    im = Image.open(f'{src}/{f}').convert('RGB')
    if name in keep:
        cut = round(im.height * keep[name])
        im.paste((0, 0, 0), (0, cut, im.width, im.height))
    im.save(f'{tmp}/{name}.png')
PY

# @t : bijou plein, ses vrais trous (anneau, chaîne) restent transparents ; @f : liseré sombre rogné.
cut() { python3 -P -E "$ROOT/scripts/decoupe-planche.py" "$TMP/$1.png" 1 1 "$2" "$3@tf" 2>/dev/null; }
for r in premiere-lueur jumelles maree-basse baroque rivage aube-rosee nuit-encre soleil; do cut "$r" "$APP" "creation-$r"; done
# La bague « Première lueur » accepte n'importe quelle perle : une photo par sorte (planche de 6, 3 × 2), la blanche étant
# la photo de base. Nom : creation-premiere-lueur-<identifiant de la perle>.
python3 -P -E "$ROOT/scripts/decoupe-planche.py" "$TMP/bagues-premiere-lueur.png" 2 3 "$APP" \
  creation-premiere-lueur-rose@tf,creation-premiere-lueur-baroque@tf,creation-premiere-lueur-black@tf,creation-premiere-lueur-golden@tf,creation-premiere-lueur-giant@tf,creation-premiere-lueur-cursed@tf 2>/dev/null
for b in corail hippocampe coquillage meduse pieuvre diademe toi-et-moi ancre peigne phare collier-pompons collier-laurier; do cut "$b" "$RES" "bijou-$b"; done

# Retouches des découpes : une perle noire a des zones aussi noires que le fond, que la découpe troue : on rebouche
# son disque (centre et rayon en px de l'image 512) ; et on efface le reste d'ombre sous deux bagues (zone x0, y0, x1, y1).
python3 -P -E - "$APP" "$RES" <<'PY'
import sys
from PIL import Image, ImageChops, ImageDraw
app, res = sys.argv[1], sys.argv[2]
def fix(path, disc=None, clear=None):
    im = Image.open(path); a = im.getchannel('A')
    if disc:
        x, y, r = disc
        full = Image.new('L', im.size, 0)
        ImageDraw.Draw(full).ellipse((x - r, y - r, x + r, y + r), fill=255)
        a = ImageChops.lighter(a, full)
    if clear: a.paste(0, clear)
    im.putalpha(a); im.save(path, optimize=True)
fix(f'{app}/creation-nuit-encre.png', disc=(240, 165, 106), clear=(90, 456, 400, 512))
fix(f'{app}/creation-premiere-lueur.png', clear=(196, 453, 270, 512))
fix(f'{app}/creation-premiere-lueur-black.png', disc=(231, 185, 128))
fix(f'{res}/bijou-coquillage.png', disc=(253, 290, 84))
fix(f'{res}/bijou-toi-et-moi.png', disc=(341, 165, 78))
PY
