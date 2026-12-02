# Lagons : planches des perles et des trouvailles (Higgsfield)

Game design : `docs/lagons.md` (le Jardin d'algues : §12). Ici : les planches générées, les consignes et la découpe.

- `jardin/perle-<id>.webp` : une planche par perle du Jardin d'algues, 4 objets (ses 2 ou 3 formes, plus une deuxième prise).
- `jardin/trouvailles-1.webp`, `trouvailles-2.webp` : les 8 objets de l'album « Herbier du jardin ».
- `jardin/decoupe/` : les 35 photos découpées (512 px, fond transparent), **pas encore dans l'app** : les perles de ce lagon ne sont pas au catalogue. Découpées depuis les PNG d'origine ; les `.webp` gardés ici redonnent la même chose à très peu près.
- `jardin/decoupe.sh` : refait la découpe (`sh scripts/lagons-planches/jardin/decoupe.sh [dossier]`).
- `decoupe.py` : la découpe elle-même, commune aux lagons.
- Aperçus : `docs/lagons/jardin-apercu-clair.jpg` et `-sombre.jpg` (1re rangée : les perles de la Crique, pour comparer le style).

## Générer (pour refaire ou ajouter une planche)

Higgsfield, modèle `gpt_image_2_6`, carré 1:1, **2K, qualité haute : 2 crédits la planche** (2026-12-02). Une image de référence jointe (rôle `image_references`). Le compte limite à 4 générations à la fois. Le modèle rend le plus souvent un fond transparent, parfois un fond noir plein : `decoupe.py` gère les deux.

**Référence** : six photos de l'app collées sur fond noir, 3 × 2 (perles : blanche ronde, rosée goutte, baroque, noire cerclée, dorée ronde, maudite ; trouvailles : canard, boussole, clé d'épave, chapeau, bouteille, champignon).

**Début, perles** (c'est lui qui tient le style des perles de la Crique ; sans lui, le rendu part en image de synthèse)

> The reference image shows six pearls from a game, all painted by the same artist in one precise style: hand-painted digital gouache with soft, slightly posterized brush shading, one large soft white highlight on the upper left and a small secondary highlight on the lower right, a gentle rim light, rich but soft colours, no outline. Paint NEW objects in exactly this same style, same lighting direction and same level of detail, as if they belonged to the same set. Not a 3D render, not a photograph, not glassy CGI.
>
> A sheet of 4 objects in a clean 2x2 grid, one object centered in each quadrant, all about the same size. They are four shapes of the same imaginary gem, the …

**Début, trouvailles**

> The reference image shows six objects from a game, all rendered in one precise style: ultra-realistic studio product photographs (high-end catalogue packshot, macro lens, softbox lighting), true materials and fine surface detail, isolated on black. Create NEW objects in exactly this same style, same lighting and same level of realism, as if they belonged to the same set. No illustration, no outlines, no cartoon shading.
>
> A sheet of 4 objects in a clean 2x2 grid, one object centered in each quadrant, all about the same size.

**Fin (commune)**

> Background: perfectly uniform pure black (#000000) everywhere, no floor, no table, no cast shadows, no reflections under the objects, no glow spilling on the background, no frames, no borders, no captions, no text. Every object fully visible, well separated from the others, with clearly visible edges against the black.

**Le milieu, par planche** (haut gauche, haut droite, bas gauche, bas droite)

| Planche | Objet | Les 4 cases |
|---|---|---|
| `perle-bubble` | BUBBLE PEARL: an almost transparent, very pale water-blue pearl, like an air bubble trapped in nacre, with a faint pearly iridescence on its rim | ROUND, a single sphere · DROP, a teardrop · CHAPLET, three bubbles fused in a short straight line, largest to smallest · CHAPLET again, in a gentle arc |
| `perle-pollen` | POLLEN PEARL: a matte, velvety, powdery pearl in warm powder-yellow, dusted with fine golden pollen like a mimosa pompom; the only pearl that does not shine. Never a lemon or any fruit: no dimpled peel, no stem, no leaf | ROUND, a fluffy powdery sphere · SEED, a slim pointed oval like a grain of rice · STAR, a small plump rounded five-pointed star · ROUND again, smaller |
| `perle-seagrape` | SEA-GRAPE PEARL: small glossy tender-green pearls fused together like the seaweed called sea grapes | CLUSTER OF THREE in a tight triangle · SPRIG, five small pearls in a row along a short curved green stem · LARGE CLUSTER, seven pearls · CLUSTER OF THREE again, one pearl larger |
| `perle-urchin` | URCHIN PEARL: a deep violet pearl decorated with pale lilac nacre studs, like a sea urchin; bright enough to stand out against black, lighter violet rim | STUDDED BALL, small studs in neat rows · DISC, a flat round disc like a sand dollar, a five-petal star engraved on top · SPIKY, longer thick blunt nacre spines · STUDDED BALL seen from above |
| `perle-jelly` | JELLYFISH PEARL: a translucent soft-pink pearl with a small softly glowing turquoise round core of light in its centre (a round glow, never a heart shape, no symbol) | BELL, a rounded dome with a wavy lower rim · UMBRELLA, flatter and wider · FILAMENT, a dome with five short thick tendrils of pink nacre · BELL seen from above |
| `perle-fern` | FERN PEARL: a large pearl coiled on itself like the fiddlehead of a young fern, striped in amber and cream nacre. A pearl, not a snail shell: no opening, no animal | TIGHT SPIRAL, front view · CROZIER, half unrolled, a short thick stalk ending in a curl · TIGHT SPIRAL, three-quarter view · CROZIER, the curl more open |
| `perle-bloom` | NACRE BLOOM: a pearl that opens like a flower, iridescent white mother-of-pearl with soft pink, blue and gold reflections; its centre is a tiny round golden bead (a small sphere, never a heart shape, no symbol) | BUD, petals tightly wrapped, slightly pointed · OPEN FLOWER, six rounded petals around the bead, front view · BUD starting to open · OPEN FLOWER, three-quarter view |
| `trouvailles-1` | — | a heavy round brass button from an antique deep-sea diving suit, domed, four holes, verdigris spots · a smooth grey-green river pebble dusted with glowing green-gold pollen sparkles · a small comb carved from a white fish bone, three teeth missing · a bracelet braided from fresh green seaweed strands, closed in a ring, lying flat |
| `trouvailles-2` | — | a miniature tin watering can, pale green enamel with a little rust · a tiny scarecrow of driftwood sticks tied in a cross, a seashell head, dried seaweed hair, a scrap of faded red cloth as a scarf · a large almond-shaped seed with a pale husk, cracked open, a soft green light glowing from inside · a small pair of ornate golden pruning shears, closed |

**Pièges vus** : « heart » (cœur de lumière, cœur d'or) est dessiné au pied de la lettre, écrire « round core » ou « bead » ; sans « never a lemon », le pollen devient un citron ; « 4 objects, 2x2 » est respecté, mais pas au pixel près (la découpe repère les objets, pas une grille).

## Ce qui reste à faire avec le lot des lagons

- Ajouter les perles et les formes au catalogue (`docs/lagons.md` §12.1 donne les identifiants), puis `sh jardin/decoupe.sh` vers `ios/PearlInc/Art/PearlPhotos` et `FindPhotos` (sans les « -2 »).
- Les reflets (11 existants) par teinte en code, comme pour la Crique ; la fêlure et les marques rares sur ces formes : à trancher (§12.1).
- La pieuvre voleuse n'est pas faite.
