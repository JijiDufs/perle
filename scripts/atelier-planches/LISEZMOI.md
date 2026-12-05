# L'Atelier en photo : bijoux Kling

**Choix de Jules (2026-11-27)** : les créations de l'atelier sont inventées par Kling, dans le style des bijoux des
écrins, à partir des photos de bijoux et de perles déjà dans l'app. Demandes : inventif, toutes les sortes de perles, des
broches, **toujours des perles** dans le bijou. Les dessins par code de `CreationArt` restent en secours.

## Ce qui est là

- `kling/<nom>.webp` : les 20 images de Kling (1024 px, fond noir), telles que générées, et la planche des 6 bagues
  « Première lueur » (`bagues-premiere-lueur.webp`).
- `decoupe.sh` : découpe tout. Les 8 recettes du carnet → `ios/PearlInc/Art/CreationPhotos/creation-<recette>.png`
  (512 px, fond transparent, chargées par `CreationArt.photo`) ; les 12 bijoux en plus → `reserve/bijou-<nom>.png`,
  hors de l'app, pour de futures pages du carnet.
- `bijoux.md` : les consignes, bijou par bijou.
- `ref-style.png`, `ref-perles.png`, `ref-modeles.png` : planches de référence faites avec les photos de l'app.
- `essai-1-recopie.webp`, `essai-2-planche-libre.webp` : les deux planches de 9 du début (voir « Ce qui ne marche pas »).
  La bague « Première lueur », le collier « Rivage » et le « Soleil » viennent de la seconde.
- `collage.py`, `ref-collage.png`, `slots.json` : un collage (perles posées sur des modèles) préparé, jamais lancé.

Aperçus : `docs/atelier/kling-recettes.jpg` et `docs/atelier/kling-reserve.jpg`.

## Ce qui marche

**Un bijou par image**, Kling Image 3.0 Omni, **1K, 1:1 : 1 crédit** (2K : 2 crédits, 4K : 4). 1024 px suffisent pour
des photos de 512 px. À joindre (jusqu'à 10 images) : 3 ou 4 bijoux de l'app du même type, et les photos des perles
voulues (une image par perle, sur fond noir). Consigne : le début commun de `bijoux.md`, puis une phrase qui décrit
le bijou et dit quelles perles vont où.

Pour corriger un bijou : le redonner à Kling avec **une seule** retouche (« remplace chacun des cinq pompons par une
perle rosée en goutte »). C'est ce qui a donné les 5 perles du collier « Aube rosée ».

Sur kling.ai : pas plus de 3 images en file à la fois (au-delà, le bouton ne fait rien et la consigne reste dans la case).

## Ce qui ne marche pas

- Une planche de 9 bijoux différents (4 crédits) : Kling recopie les modèles ou mélange les cases (3 bons sur 8).
- Compter : « exactement cinq perles » n'est pas suivi sur un collier ou une branche. Le collier « Aube rosée » garde son
  rang de petites perles en plus des 5 gouttes ; la broche « Baroque » a deux perles rondes lavande, pas deux baroques.
- Les perles baroques (irrégulières) : Kling les arrondit.
- Le connecteur Kling de Claude Code : compte à 0 crédit. La génération se fait sur kling.ai dans Chrome.

## « Première lueur », une photo par sorte de perle

Cette recette accepte n'importe quelle perle. `ref-bagues.png` : la bague six fois, avec la photo de chaque perle de l'app
posée dessus (rosée, baroque, noire, dorée, géante, maudite), faite par code. Kling l'a finie en **une planche** (2K, 3:2,
2 crédits) : même mise en page, un petit chaton d'argent sous chaque perle. C'est la méthode « collage puis finition »,
la seule où Kling garde une planche case par case. Photos : `creation-premiere-lueur-<perle>.png`, la blanche étant
`creation-premiere-lueur.png` ; `CreationArt.photo` choisit d'après la perle utilisée.

## Reste à faire

- Montrer les vraies perles du joueur sur le bijou (forme, reflet) : aujourd'hui la photo montre des perles types.
