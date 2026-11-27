# L'Atelier en photo : planches Kling

Même méthode que les bijoux, les perles et les trouvailles : une planche sur fond noir, générée par Kling d'après une
planche modèle, puis découpée (`scripts/decoupe-planche.py`).

**Principe pour les créations** : Kling refait la **monture** (avec des perles blanches rondes, à la même place que le
modèle). À la découpe, ces perles sont retirées et l'app pose à leur place **les vraies photos des perles du joueur**
(forme, reflet, fêlure). Une création montre donc toujours les perles utilisées.

- `ref-1.png` : les 8 créations dessinées par l'app (`CreationArt`), perles blanches rondes, grille 3 × 3 (la 9e case est vide).
  Refait par `atelier3d <dossier> refs` (paquet `scripts/app-store-visuels/vitrine`) puis collé en grille.
- `planche-N.png` : les planches de Kling, à déposer ici (les fichiers téléchargés, pas des copies réduites).

## Générer

Kling 3.0 Omni, 4K, 4 crédits la planche. Le compte Kling relié à Claude Code est à 0 crédit : c'est Jules qui génère sur kling.ai.

**Fin commune aux trois consignes**

> Background: perfectly uniform pure black (#000000) everywhere, no floor, no table, no cast shadows, no reflections under the objects, no glow, no frames, no borders, no captions, no added text. Every object fully visible, well separated from the others, brightly and evenly lit so that its edges stay clearly visible against the black: no part of an object fades into the background.

**Planche 1 : les 8 montures** (image → image, `ref-1.png` jointe)

> 图片1 is a reference sheet: 8 illustrated pearl jewels in a 3x3 grid on a pure black background (the bottom-right cell is empty). Recreate this exact sheet as an ultra-realistic studio product photograph (high-end jewellery catalogue packshot, macro lens, softbox lighting): the same 8 jewels, each in the same cell, same position, same size, same orientation, same design, same metal colour, with exactly the same number of pearls at exactly the same places and the same sizes. Every pearl stays a plain, perfectly round, white pearl. Make the metalwork look like real fine jewellery: polished precious metal with crisp reflections, real chain links, finely modelled claws, leaves and rays. No illustration, no outlines, no cartoon shading.
> Row 1: a sterling-silver ring, one pearl held by four claws; a pair of sterling-silver hook earrings, one pearl hanging from each under a small cap; a sterling-silver chain bracelet with three pearls at the bottom and a ball clasp at the top.
> Row 2: a yellow-gold brooch shaped like a leafy twig carrying two pearls; a yellow-gold chain necklace with seven graduated pearls at the bottom and a gold ball clasp at the top; a rose-gold chain necklace with five pearl drops hanging from it.
> Row 3: a platinum cocktail ring, one pearl surrounded by a halo of small white diamonds; a yellow-gold sun pendant on a fine gold chain, one pearl at the centre of sixteen gold rays; the third cell stays empty, pure black.

**Planche 2 : le carnet de Rose et les fournitures** (texte → image)

> A sheet of 9 objects in a 3x3 grid on a pure black background, ultra-realistic studio product photograph (high-end catalogue packshot, softbox lighting). Each object is seen straight from above (flat lay), centred in its cell, the 9 objects about the same size.
> Row 1: an old jeweller's notebook, closed, portrait, worn dark-green leather cover with gilt corners and a gilt letter "R" inside a thin gilt oval; the same notebook open flat on a completely blank double page of aged cream paper, with a navy-blue ribbon bookmark; a single completely blank sheet of the same aged cream paper, portrait, perfectly flat, slightly yellowed edges.
> Row 2: a completely blank torn half sheet of the same paper, with a ragged torn edge; a small five-pointed star in polished yellow gold, slightly domed; a wooden spool wound with sterling-silver wire.
> Row 3: a wooden spool wound with yellow-gold wire; a wooden spool wound with rose-gold wire; a wooden spool wound with platinum wire (cool white metal).
> No handwriting, no printing, no text anywhere except the letter "R" on the cover.

**Planche 3 : les matières de l'établi** (texte → image)

> A sheet of 4 large square material swatches in a 2x2 grid, separated by thin pure black gaps. Each swatch is photographed straight from above with flat, even, shadowless lighting (texture reference: no perspective, no objects, no hot spots) and fills its square edge to edge, uniformly.
> Top left: varnished dark walnut wood, straight grain running horizontally. Top right: dark green desk leather with a fine natural grain. Bottom left: midnight-blue velvet. Bottom right: brushed warm brass, the brushing running horizontally.
> No logo, no text, no stitching, no seams.

## Après

Déposer les planches ici (`planche-1.png`, `planche-2.png`, `planche-3.png`), puis la session de l'Atelier découpe, retire
les perles blanches, repère leurs emplacements et branche les photos dans `CreationArt` (le dessin par code reste en secours).
