# Planche de collage pour Kling : les photos des perles de l'app posées sur des modèles de bijoux de l'app, une
# recette par case (3 × 3, fond noir). Kling suit mal « transforme chaque case » (planche 1 : il a recopié les modèles) ;
# il suit bien une seule consigne : « finis ce collage en vrai bijou, sans rien déplacer ».
# Les emplacements des perles (slots.json) servent ensuite à poser les perles du joueur à la place.
# usage : python3 -P -E scripts/atelier-planches/collage.py [planche-1.png de Kling, pour reprendre sa bague]
import json
import os
import sys
from PIL import Image

D = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(D, '..', '..', 'ios', 'PearlInc', 'Art')
SHEET, CELL, MODEL, PAD = 2040, 680, 600, 40
K = MODEL / 512  # un modèle (512 px) est posé en 600 px dans sa case

# Part de l'image d'une perle occupée par la perle elle-même (largeur) : ronde, goutte, baroque.
FILL = {'ronde': 0.87, 'goutte': 0.71, 'baroque': 0.84}


def pearl(name):
    return Image.open(f'{ART}/PearlPhotos/pearl-{name}.png').convert('RGBA')


# Par case : recette, modèle, décalage vertical du modèle dans la case, perles (photo, forme, centre x, y et largeur
# visible, dans le repère 512 du modèle ; pour une goutte, y est le haut de la pointe).
CELLS = [
    ('premiere-lueur', None, 0, []),  # la bague de la planche 1 de Kling, déjà réussie
    ('jumelles', 'perles-boucles-puces-e8eaee', 0, [('rose-ronde', 'ronde', 100, 255, 142), ('rose-ronde', 'ronde', 320, 255, 142)]),
    ('maree-basse', 'argent-bracelet-gourmette', 0, [('white-ronde', 'ronde', 164, 408, 84), ('white-ronde', 'ronde', 255, 424, 84),
                                                    ('white-ronde', 'ronde', 346, 408, 84)]),
    ('baroque', 'or-broche-libellule', 0, [('baroque-baroque', 'baroque', 255, 150, 136), ('baroque-baroque-lavande', 'baroque', 255, 246, 100)]),
    ('rivage', 'or-collier-chaine', -20, [('white-ronde', 'ronde', 140, 348, 44), ('white-ronde', 'ronde', 160, 400, 50),
                                          ('white-ronde', 'ronde', 197, 448, 56), ('white-ronde', 'ronde', 250, 468, 62),
                                          ('white-ronde', 'ronde', 303, 448, 56), ('white-ronde', 'ronde', 340, 400, 50),
                                          ('white-ronde', 'ronde', 365, 348, 44)]),
    ('aube-rosee', 'or-collier-chaine-e9b19a', -70, [('rose-goutte', 'goutte', 155, 400, 56), ('rose-goutte', 'goutte', 197, 455, 66),
                                                     ('rose-goutte', 'goutte', 250, 476, 78), ('rose-goutte', 'goutte', 303, 455, 66),
                                                     ('rose-goutte', 'goutte', 345, 400, 56)]),
    ('nuit-encre', 'argent-bague-chevaliere', 0, [('black-ronde', 'ronde', 250, 270, 178)]),
    ('soleil', 'or-pendentif-coquillage', 0, [('golden-ronde', 'ronde', 255, 392, 104)]),
    ('soleil-medaille', 'or-pendentif-medaille', 0, [('golden-ronde', 'ronde', 255, 338, 142)]),
]

sheet = Image.new('RGB', (SHEET, SHEET), (0, 0, 0))
slots = {}
for i, (recipe, model, dy, pearls) in enumerate(CELLS):
    ox, oy = (i % 3) * CELL, (i // 3) * CELL
    if model is None:
        if len(sys.argv) > 1:
            src = Image.open(sys.argv[1]).convert('RGB')
            c = src.width // 3
            ring = src.crop((0, 0, c, c)).resize((CELL, CELL), Image.LANCZOS)
            # Le fond de Kling n'est pas tout à fait noir sous la bague : on ne garde que ce qui est clair.
            mask = ring.convert('L').point(lambda v: 255 if v > 44 else 0)
            sheet.paste(ring, (ox, oy), mask)
        continue
    photo = Image.open(f'{ART}/JewelPhotos/jewel-{model}.png').convert('RGBA').resize((MODEL, MODEL), Image.LANCZOS)
    sheet.paste(photo, (ox + PAD, oy + PAD + dy), photo)
    slots[recipe] = []
    for name, shape, x, y, width in pearls:
        size = round(width / FILL[shape] * K)
        im = pearl(name).resize((size, size), Image.LANCZOS)
        cx, cy = ox + PAD + x * K, oy + PAD + dy + y * K
        # Une goutte pend par sa pointe (en haut de la photo) ; une perle ronde est posée par son centre.
        top = cy - size * 0.05 if shape == 'goutte' else cy - size / 2
        sheet.paste(im, (round(cx - size / 2), round(top)), im)
        # Centre et rayon de la perle, en fraction de la case (0…1).
        slots[recipe].append({'x': round((cx - ox) / CELL, 4), 'y': round((top + size / 2 - oy) / CELL, 4),
                              'r': round(width * K / 2 / CELL, 4), 'pearl': name})
sheet.save(f'{D}/ref-collage.png', optimize=True)
json.dump(slots, open(f'{D}/slots.json', 'w'), indent=1)
print('ref-collage.png', sheet.size)
