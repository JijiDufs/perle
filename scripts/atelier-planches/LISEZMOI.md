# L'Atelier en photo : planches Kling

Même méthode que les bijoux, les perles et les trouvailles : une planche sur fond noir, générée par Kling d'après des
planches de référence, puis découpée (`scripts/decoupe-planche.py`).

**Choix de Jules (2026-11-27)** : les créations de l'atelier sont faites **directement par Kling**, à partir des modèles
de bijoux et des perles **déjà dans l'app**. Les dessins par code de `CreationArt` ne servent pas de modèle (Jules ne les
a pas aimés) ; ils restent en secours tant qu'une photo manque.

- `ref-modeles.png` : 9 bijoux de l'app (`ios/PearlInc/Art/JewelPhotos`), un par case, dans l'ordre des recettes :
  bague solitaire, boucles pendantes, gourmette d'argent, broche libellule, chaîne d'or, chaîne d'or rose, bague cocktail,
  médaille d'or, collier de perles.
- `ref-perles.png` : 9 perles de l'app (`ios/PearlInc/Art/PearlPhotos`) : blanche, rosée, baroque, noire, dorée (rondes),
  puis blanche, rosée, noire, dorée en goutte.
- `planche-N.png` : les planches de Kling, à déposer ici (les fichiers téléchargés, pas des copies réduites).

## Générer

Kling 3.0 Omni, 4K, 4 crédits la planche. Le compte Kling relié à Claude Code est à 0 crédit : c'est Jules qui génère sur
kling.ai. Dans l'ordre : la planche 2 a besoin de la planche 1.

**Fin commune à toutes les consignes**

> Background: perfectly uniform pure black (#000000) everywhere, no floor, no table, no cast shadows, no reflections under the objects, no glow, no frames, no borders, no captions, no added text. Every object fully visible, well separated from the others, brightly and evenly lit so that its edges stay clearly visible against the black: no part of an object fades into the background.

**Planche 1 : les 8 créations** (image → image ; 图片1 = `ref-modeles.png`, 图片2 = `ref-perles.png`)

> 图片1 is a sheet of 9 jewels from our collection, in a 3x3 grid on black. 图片2 is a sheet of our pearls: white, pink, baroque (irregular, pearly lavender-grey), black and golden, round or drop-shaped. Create a new sheet in exactly the same style, rendering, lighting and level of detail as 图片1: the same 3x3 grid on a pure black background, and in each cell the jewel of the same cell of 图片1 turned into a new pearl jewel, set with pearls that look exactly like those of 图片2. Keep each jewel's position, size, orientation and metal colour. Every pearl is fully visible, never hidden behind metal, and the number of pearls is exact.
> Row 1: the white-metal ring, its diamond replaced by exactly one round white pearl held by the four claws; the white-metal drop earrings, the top stud of each becomes a small polished silver ball and each earring carries exactly one pink drop-shaped pearl; the silver curb-chain bracelet, now with exactly three round white pearls set side by side at the bottom, between the links.
> Row 2: the gold dragonfly brooch, its body now made of exactly two baroque pearls, one larger and one smaller, the wings stay gold; the yellow-gold chain necklace, now with exactly seven round white pearls strung at the bottom, the largest in the middle and smaller towards the sides; the rose-gold chain necklace, now with exactly five pink drop-shaped pearls hanging from the bottom of the chain like a fringe.
> Row 3: the white-metal cocktail ring, its centre stone replaced by exactly one round black pearl, the halo of small diamonds becoming round to follow it; the gold medal pendant turned into a radiant sun, exactly one round golden pearl set at its centre and surrounded by gold rays; the pearl necklace, keeping its gold ball clasp, the pearls of the upper two thirds replaced by a fine yellow-gold chain, and exactly seven round white graduated pearls kept at the bottom.

Les 8 recettes : bague « Première lueur », boucles « Jumelles », bracelet « Marée basse », broche « Baroque », collier
« Rivage », collier « Aube rosée », bague « Nuit d'encre », pendentif « Soleil ». La 9e case est une seconde idée pour « Rivage ».

**Planche 2 : la bague « Première lueur » avec chaque sorte de perle** (image → image ; 图片1 = `planche-1.png`, 图片2 = `ref-perles.png`)

Cette recette accepte n'importe quelle perle : il lui faut une photo par sorte.

> 图片1 is a sheet of pearl jewels. 图片2 is a sheet of pearls. Take only the ring of the top-left cell of 图片1 and make a new sheet: this same ring repeated 9 times in a 3x3 grid on a pure black background, same size, same angle, identical metalwork in every cell. Change only the pearl.
> Row 1: a round white pearl; a round pink pearl; a baroque pearl (irregular, pearly lavender-grey, like in 图片2).
> Row 2: a round black pearl; a round golden pearl; an extra-large round white pearl with a faint icy-blue sheen, noticeably bigger than the others.
> Row 3: a round very dark burgundy pearl, almost black, with a deep crimson sheen; a white drop-shaped pearl, point up; a pink drop-shaped pearl, point up.

**Planche 3 : le carnet de Rose et les fournitures** (texte → image)

> A sheet of 9 objects in a 3x3 grid on a pure black background, ultra-realistic studio product photograph (high-end catalogue packshot, softbox lighting). Each object is seen straight from above (flat lay), centred in its cell, the 9 objects about the same size.
> Row 1: an old jeweller's notebook, closed, portrait, worn dark-green leather cover with gilt corners and a gilt letter "R" inside a thin gilt oval; the same notebook open flat on a completely blank double page of aged cream paper, with a navy-blue ribbon bookmark; a single completely blank sheet of the same aged cream paper, portrait, perfectly flat, slightly yellowed edges.
> Row 2: a completely blank torn half sheet of the same paper, with a ragged torn edge; a small five-pointed star in polished yellow gold, slightly domed; a wooden spool wound with sterling-silver wire.
> Row 3: a wooden spool wound with yellow-gold wire; a wooden spool wound with rose-gold wire; a wooden spool wound with platinum wire (cool white metal).
> No handwriting, no printing, no text anywhere except the letter "R" on the cover.

**Planche 4 : les matières de l'établi** (texte → image)

> A sheet of 4 large square material swatches in a 2x2 grid, separated by thin pure black gaps. Each swatch is photographed straight from above with flat, even, shadowless lighting (texture reference: no perspective, no objects, no hot spots) and fills its square edge to edge, uniformly.
> Top left: varnished dark walnut wood, straight grain running horizontally. Top right: dark green desk leather with a fine natural grain. Bottom left: midnight-blue velvet. Bottom right: brushed warm brass, the brushing running horizontally.
> No logo, no text, no stitching, no seams.

**Planche 5, en réserve : 9 bijoux de perles pour de futures pages du carnet** (image → image ; 图片1 = `ref-modeles.png`, 图片2 = `ref-perles.png`)

À ne lancer que s'il reste des crédits après les reprises : ces bijoux ne servent pas dans ce lot (8 recettes).

> 图片1 shows the style, rendering and level of detail of our jewels. 图片2 shows our pearls. Create a new sheet in exactly the same style as 图片1: 9 new original pearl jewels, none of them copied from 图片1, in a 3x3 grid on a pure black background, each centred in its cell, all about the same size, set with pearls that look exactly like those of 图片2.
> Row 1: a yellow-gold tiara set with nine white pearls; a long rope necklace alternating white and pink pearls; a short black-pearl choker with a platinum clasp.
> Row 2: a yellow-gold "toi et moi" ring with one white pearl and one black pearl; a pair of yellow-gold hoop earrings each threaded with three golden pearls; a wide sterling-silver cuff bracelet set with one large baroque pearl.
> Row 3: a rose-gold heart pendant set with one pink pearl, on a fine chain; a yellow-gold stick pin topped with one extra-large white pearl; a platinum seahorse brooch whose body is studded with small white pearls.

## Après

Déposer les planches ici (`planche-1.png` …), puis la session de l'Atelier découpe (une photo par recette, 512 px, fond
transparent, dans `ios/PearlInc/Art/CreationPhotos/`) et les branche dans l'app.
