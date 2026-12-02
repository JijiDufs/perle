# Les lagons : game design

> Écrit le 2026-11-27 à partir de l'idée de Jules : **plusieurs lagons où l'on va en bateau, chacun avec sa série de perles (comme les séries de cartes Pokémon) et ses propres trouvailles**.
> **Validé par Jules le 2026-11-27** (les 7 choix du §11, repris dans `AGENTS.md` §6). Rien n'est codé. Restent ouverts : les noms des perles, des albums et des voleurs, les niveaux exacts (à vérifier par la simulation) et l'avis de Mathys.
> Sources : cahier des charges §5 (« Zones de pêche »), carte des marées (décision du 2026-10-06, pistes dans `src/features/map/finds.ts`), `docs/a-faire.md` n° 1 et n° 11.

## 1. L'idée en une phrase

Sous la Maison de Rose, sa barque est amarrée. Avec sa carte des marées, on part pêcher dans d'autres lagons : **même huître, même geste, mêmes chances**, mais d'autres perles, d'autres trouvailles, un autre décor et un autre voleur. Chaque lagon est une **série à compléter**.

## 2. Les règles d'équité (elles passent avant tout le reste)

1. **Une huître vaut une huître, partout.** Aucun lagon ne coûte plus d'huîtres, aucun ne s'achète, aucun trajet ne coûte quoi que ce soit. Les huîtres achetées en boutique servent où l'on veut.
2. **Les mêmes chances par rareté dans tous les lagons.** Seules les perles changent, pas la table (voir §3). Un joueur n'a jamais à se demander quel lagon « rapporte le plus ».
3. **Une série ne disparaît jamais.** Pas d'édition limitée, pas de lagon de saison qui ferme : on peut toujours revenir finir une série. (Le cahier prévoit une « zone d'événement » à perles limitées : on ne la fait pas tant qu'on n'a pas décidé comment la rendre juste.)
4. **Les probabilités de chaque lagon sont affichées avant d'y partir**, sur la carte, et dans Réglages → Probabilités.
5. **On ne peut pas retirer une huître en changeant de lagon** (voir §5, « l'huître posée »).

## 3. Une série = la même échelle, d'autres perles

Chaque lagon reprend **exactement la table de la Crique**, case par case :

| Case | Chance | La Crique (série 1, existe) |
|---|---|---|
| Huître vide | 9 % | — |
| Trouvaille | 5 % | voir §6 |
| ◆ | 38 % | Perle blanche |
| ◆ | 22 % | Perle rosée |
| ◆◆ | 12 % | Perle baroque |
| ◆◆◆ | 8 % | Perle noire |
| ★ | 4,5 % | Perle dorée |
| ★★ | 1,2 % | Perle géante |
| ★★ | 0,3 % | Perle maudite |

Donc **7 perles par série**. Ce que ça garde intact :
- la revente (le barème est par rareté), la simulation d'économie, la garantie ;
- le carnet des variantes : chaque nouvelle perle a ses formes, ses reflets et ses marques rares, donc sa propre chasse longue ;
- la règle « on garde la plus belle de chaque variante » et les favoris.

**Pourquoi pas des tables différentes par lagon** (le cahier disait « Le Récif : perles noires », « Les Abysses : dorées et géantes ») : un lagon où les ★ sortent plus souvent devient le seul où l'on pêche, et les autres meurent. Et il faudrait expliquer quatre tables avant chaque achat d'huîtres.

### Les quatre lagons

Les noms de lieux sont ceux de la carte des marées déjà décidée. Les perles sont des pistes (plusieurs viennent de `src/features/map/finds.ts`).

| | 1 · La Crique | 2 · Le Jardin d'algues | 3 · L'Épave des échos | 4 · La Faille d'azur |
|---|---|---|---|---|
| Ambiance | lagon turquoise (l'actuel) | forêt d'algues, lumière verte filtrée | cale rouillée, cuivre et vert-de-gris | grand fond, bleu nuit, lueurs |
| ◆ 38 % | blanche | bulle | de sel | d'encre |
| ◆ 22 % | rosée | pollen | vert-de-gris | plancton |
| ◆◆ 12 % | baroque | raisin de mer | boulon (baroque rouillée) | goutte de nuit |
| ◆◆◆ 8 % | noire | oursin | sonar | lanterne |
| ★ 4,5 % | dorée | méduse | du capitaine | comète |
| ★★ 1,2 % | géante | fougère | hublot | des abysses |
| ★★ 0,3 % | maudite | fleur de nacre | fantôme | (liée au mystère de la maudite, §7) |
| Voleur (même règle : 3 %, rattrapable) | poisson | pieuvre | crabe | requin-lanterne |
| Album de trouvailles | Le bric-à-brac du port | Herbier du jardin | Cale du navire | Cabinet de la faille |

Le voleur différent par lagon reprend l'idée n° 1 de `docs/a-faire.md` : mêmes chances, mêmes durées, autre animal.

## 4. Débloquer : une lettre de Rose, puis le bateau

- **Par le niveau, jamais par la collection.** Demander « les 7 perles de la Crique » bloquerait un joueur malchanceux sur la maudite (0,3 %).
- **Chaque lagon arrive par une lettre de Rose** (une page de son journal de bord), qui restaure un élément du bateau dans la Maison : la barque réparée, la carte des marées, la voile, le fanal. C'est la suite que la 7e lettre promet (« attends ma prochaine lettre »), et la webapp annonçait déjà « la suite au niveau 15 ».

| Lagon | Niveau proposé | Arrive vers (joueur régulier / léger) | Pourquoi |
|---|---|---|---|
| Le Jardin d'algues | 15 | J5–J6 / J9 | Le moment où la Crique est finie ou presque (7 perles : J5 régulier, J9 léger) |
| L'Épave des échos | 25 | J19 / J40 | Niveau du cahier ; laisse le temps au Jardin, à l'Atelier et aux variantes |
| La Faille d'azur | 40 | ≈ 2 mois / plus | Niveau du cahier ; le contenu de fond de jeu |

Ces jours sont **estimés** d'après la courbe de niveaux et les moyennes de la simulation (≈ 990 de réputation par jour pour un régulier, ≈ 570 pour un léger) : à vérifier dans `EconomySimulationTests` au moment du lot.

- **Règle Apple 2.1** : la carte ne montre que les lagons qui existent dans la version installée. Un lagon qui existe mais dont on n'a pas le niveau s'affiche verrouillé, avec son niveau. Aucun « à venir ».

## 5. Voyager

- **Depuis la Maison** : toucher la barque ouvre la carte des marées ; on choisit un lagon, la barque traverse (1,5 à 2 s, on peut passer ; coupé avec « Réduire les animations »), et l'onglet Pêche montre ce lagon.
- **Depuis la Pêche** : le nom du lagon en haut de l'écran ouvre la même carte. Pas de détour obligatoire par la Maison.
- **Gratuit et sans limite.** Pas de carburant, pas d'attente, pas de « marée du jour » qui change les chances.
- **L'huître posée** : chaque lagon garde sa propre huître posée, tirée une fois et sauvegardée. On la retrouve en revenant. Changer de lagon ne permet donc jamais de « retirer » une huître (invariant 5 du projet).
- **La garantie est commune** : un seul compteur (25 huîtres sans ★ ou mieux, tous lagons confondus) ; la perle garantie est celle du lagon où l'on ouvre la 26e. Un compteur par lagon punirait celui qui se promène.
- **Raisons de bouger sans toucher aux chances** : missions du jour « Pêcher N huîtres au Jardin d'algues » (seulement parmi les lagons débloqués), succès « Tour des lagons ».
- **iPhone Duo** : la carte des marées se déplie sur l'écran intérieur, sa pliure sur le pli de l'écran. La charnière continue de ne piloter que l'huître (onglet Pêche) et l'écrin.

## 6. Les trouvailles

- 5 % partout, comme aujourd'hui.
- **« Le bric-à-brac du port »** reste à la Crique (c'est le port). **« Clins d'œil »** et **« Trésors engloutis »** (pièce d'or, clé d'épave, bouteille, pierre brute) se trouvent **dans tous les lagons** : personne n'est obligé de rester à la Crique pour les finir.
- Chaque nouveau lagon a **son album de 8 objets**, dans le ton du lieu (pistes existantes : bouton de scaphandre, coquillage-radio, carte postale à l'envers, sablier de marée, boussole qui revient vers toi…). Toujours sans nom d'œuvre ni de marque.
- Dans un lagon, une trouvaille sur deux vient de son album, l'autre des albums communs (à régler).
- Les bouteilles à la mer peuvent porter des messages de Rose sur les lagons suivants : du récit, jamais une promesse de fonction.

## 7. La collection et les récompenses

- **Un volet par série** dans l'encyclopédie : « Série 2 · Le Jardin d'algues · 3 / 7 ». Chaque carte porte le symbole de sa série et son numéro (« 03 / 07 »), comme sur une carte à collectionner. Le présentoir se filtre par série.
- **Succès par série, en paliers** : 5 perles sur 7 (argent), 7 sur 7 (or, avec un titre). Le palier à 5 sur 7 évite que tout repose sur la perle à 0,3 %.
- **Série complète : la coquille du lagon** (un skin d'huître aux couleurs du lieu), offerte, **qu'on ne peut pas acheter**. C'est la récompense de prestige, et elle ne se tire pas au sort.
- **Le fil de Rose** : la perle la plus rare de la Faille d'azur est liée au mystère de la perle maudite. À écrire avec les lettres.
- La note de Mathys (« une perle à 0,1 % ») pourrait devenir une perle secrète hors série. Non tranché, hors de cette proposition.

## 8. Ce qui se vend, et ce qui ne se vend pas

- **Rien de nouveau au hasard.** Pas de « pass lagon », pas d'huîtres spéciales, pas de déblocage payant.
- Pistes honnêtes pour plus tard, sans tirage : apparences de la barque, coquilles aux couleurs d'un lagon (autres que celle de la série complète).
- Belgique : inchangé (les huîtres achetées restent des tirages payants).

## 9. Écarté pour le premier lot, et pourquoi

| Idée | Pourquoi pas maintenant |
|---|---|
| Un geste différent par lagon (algues qui retiennent le couvercle, courant, coquille rouillée) | Plus de fêlures dans un lagon = perles qui valent moins : injuste à chances égales. Et il faudrait régler chaque variante sur un vrai Duo. À rouvrir quand les lagons sont en place |
| Marée du jour qui double les trouvailles quelque part | Change les chances selon le jour : à afficher partout, et pousse à jouer « par obligation » |
| Trajet qui prend du temps ou coûte quelque chose | De la gêne qui ne vend rien d'honnête |
| Lagon de saison à perles limitées | Contraire à « une série ne disparaît jamais » |

## 10. Découpage en lots

1. **Lot « Carte et Jardin d'algues »** : la lettre du bateau, la carte des marées (2 destinations), le voyage, la série 2 (7 perles en photo), son album (8 trouvailles), la pieuvre, le décor et l'ambiance sonore du Jardin, le volet par série, les succès, les probabilités. C'est le gros lot : toute la mécanique.
2. **Lot « L'Épave des échos »**, puis **lot « La Faille d'azur »** : du contenu seulement (perles, trouvailles, décor, voleur, lettre), la mécanique existe déjà.

À prévoir par lagon : les photos des 7 perles dans chacune de leurs formes (≈ 25 photos, faites par planches comme celles de la Crique, les reflets par teinte en code), 8 photos de trouvailles, un décor dessiné par code, une ambiance sonore générée. Détail du premier lot : §12.

## 11. Les choix (1 à 7 validés par Jules le 2026-11-27 ; 8 ouvert)

| # | Question | Choix |
|---|---|---|
| 1 | Mêmes chances par rareté dans tous les lagons ? | **Oui** (§3) |
| 2 | Garantie commune ou par lagon ? | **Commune** (§5) |
| 3 | Voyage gratuit et sans limite ? | **Oui** (§5) |
| 4 | Déblocage par niveau, annoncé par une lettre de Rose ? Niveaux 15 / 25 / 40 ? | **Oui**, niveaux à vérifier par la simulation (§4) |
| 5 | 7 perles par série, dont une à 0,3 % dans chacune ? | **Oui** ; le succès à 5 sur 7 amortit la malchance (§7) |
| 6 | Où tombent les trois albums actuels ? | Port à la Crique, les deux autres partout (§6) |
| 7 | Coquille du lagon offerte à la série complète, jamais vendue ? | **Oui** (§7) |
| 8 | Noms des perles, des albums et des voleurs | À écrire ensemble ; le tableau du §3 est un point de départ |

## 12. Premier lot en détail : le Jardin d'algues (proposition du 2026-12-02, à valider)

Demande de Jules : « commencer à créer les différents lagons, avec une animation de bateau qui vogue puis le nouveau lagon (background), tout le game design, les nouvelles perles à faire dans Higgsfield comme on sait le faire ». Ce lot vient **juste après l'Atelier** (le code attend que l'Atelier soit fusionné : les deux touchent les mêmes fichiers). Les images, elles, peuvent se préparer avant.

### 12.1 Les 7 perles de la série 2 (2e version, 2026-12-02)

Retour de Jules sur la 1re version (écume, tilleul, jade… ) : « elles sont toutes vertes, c'est dommage », « perle qui pousse » ne se comprend pas, « sois plus inventif », « pense aussi à ce que les formes pourraient être ». D'où cette version : **un jardin sous la mer, donc des fleurs, des fruits et des bêtes, de toutes les couleurs**, et **des formes propres à chaque perle** au lieu de ronde / goutte / bouton.

Chaque perle garde la chance, la valeur de base, la taille et la mise en scène de la perle de la Crique qui occupe la même case : rien à rééquilibrer. Les formes changent la valeur (comme aujourd'hui), jamais la rareté.

| Case | Identifiant | Nom (FR / EN) | Ce que c'est | Couleur · lueur | Ses formes (du courant au rare) | Texte de la carte |
|---|---|---|---|---|---|---|
| ◆ 38 % (comme la blanche) | `bubble` | Perle bulle / Bubble pearl | Presque transparente : une bulle d'air prise dans la nacre | bleu d'eau très clair `#CFEFF7` · `#BFF3FF` | ronde · en goutte · **chapelet** (trois petites bulles soudées en ligne) | « Ne la serre pas trop fort. » |
| ◆ 22 % (rosée) | `pollen` | Perle pollen / Pollen pearl | Mate et veloutée, poudrée comme une étamine : la seule perle qui ne brille pas | jaune poudré `#F4D35E` · `#FFE98A` | ronde · **graine** (ovale pointue) · **étoilée** (cinq petites pointes) | « Elle fait éternuer les poissons. » |
| ◆◆ 12 % (baroque) | `seagrape` | Perle raisin de mer / Sea-grape pearl | Une grappe de petites perles soudées, comme l'algue du même nom | vert tendre `#9CCB7A` · `#D4F59A` | **grappe de trois** · **brin** (en ligne sur une tige) · **grande grappe** (six ou sept grains) | « On n'en mange qu'une. Enfin, pas deux fois. » |
| ◆◆◆ 8 % (noire) | `urchin` | Perle oursin / Urchin pearl | Sombre, couverte de petits picots de nacre | violet profond `#4A2A6B` · `#B48CFF` | **boule à picots** · **galette** (plate, une étoile gravée dessus) · **hérissée** (longs piquants) | « Ça pique un peu. Elle trouve ça drôle. » |
| ★ 4,5 % (dorée) | `jelly` | Perle méduse / Jellyfish pearl | Translucide, avec un cœur de lumière qui bat doucement | rose translucide `#F7B6D2` · cœur turquoise `#5EF2E0` | **cloche** · **ombrelle** (plus plate) · **à filaments** (de longs fils de nacre) | « Elle s'allume quand elle est contente. Elle est souvent contente. » |
| ★★ 1,2 % (géante) | `fern` | Perle fougère / Fern pearl | Une grande perle enroulée sur elle-même comme une jeune fougère, rayée | ambre et crème `#D99A4E` / `#F6E7C8` · `#FFC978` | **spirale serrée** · **crosse** (qui se déroule) | « Elle tourne sur elle-même depuis toujours. Elle n'a pas le tournis. » |
| ★★ 0,3 % (maudite) | `bloom` | Fleur de nacre / Nacre bloom | Une perle qui s'ouvre : des pétales de nacre autour d'un cœur d'or | nacre irisée `#F3EEFF` · cœur `#FFD76A`, reflets de toutes les couleurs | **en bouton** (pétales encore serrés) · **éclose** (rare : la fleur ouverte) | « Elle ne fleurit qu'une fois tous les cent ans. Tu tombes bien. » |

Sept couleurs franches (bleu d'eau, jaune, vert, violet, rose, ambre, nacre irisée) : aucune ne se confond avec une perle de la Crique.

**Ce que les formes changent pour le lot**
- Les formes de ce lagon sont nouvelles (`chapelet`, `graine`, `grappe`, `galette`, `cloche`, `spirale`, `éclose`…) : à ajouter à la liste des formes, avec leur nom et leur facteur de valeur, FR / EN. Le carnet des variantes les affiche déjà par perle.
- Une photo par perle et par forme, comme aujourd'hui (≈ 19 photos pour ce lagon) ; les reflets restent les 11 existants, teintés par code.
- Les marques rares (jumelle, étoilée, lunaire, en cœur) sont dessinées par-dessus des perles rondes : sur une grappe ou une fleur, elles n'ont pas de sens. À trancher avec le lot : pas de marque sur ces perles, ou une marque rare propre à chaque lagon (par exemple « à rosée » : une goutte posée dessus).
- La fêlure se dessine aussi par-dessus : à vérifier sur chaque forme.
- La règle de revente garde déjà la plus belle perle de chaque forme : rien à changer.

### 12.2 L'album « Herbier du jardin » (8 trouvailles)

| Rareté | Objet | Texte |
|---|---|---|
| ◆ | Bouton de scaphandre | « Trop petit pour une combinaison. Beaucoup trop lourd pour un jouet. » |
| ◆ | Galet-pollen | « Il laisse des étincelles vertes sur les doigts. » |
| ◆ | Peigne en arête | « Trois dents en moins. Le poisson, lui, s'en est bien sorti. » |
| ◆◆ | Bracelet Liane | « Une algue tressée qui ne sèche jamais. » |
| ◆◆ | Arrosoir miniature | « Pour arroser un jardin sous l'eau. Quelqu'un y a cru. » |
| ◆◆◆ | Épouvantail à poissons | « Il ne fait peur à personne. Les poissons lui racontent leur journée. » |
| ◆◆◆ | Graine lumineuse | « Plante-la. Ou pas. On ne sait pas ce qui en sort. » |
| ★ | Sécateur d'or | « Le jardinier du fond taille ses algues en topiaires. Il a perdu ça. » |

Mêmes poids par rareté que les albums actuels. Pas d'objet à effet dans cet album (les pièces d'or, clés et bouteilles restent dans « Trésors engloutis », qui tombe partout).

### 12.3 Le voleur : la pieuvre

Même règle que le poisson (3 % des perles, mêmes durées, rattrapée = la perle + 2 ✦). Elle sort d'entre les algues, enroule un bras autour de la perle et file en crachant un nuage d'encre vert. La toucher la fait lâcher prise.

### 12.4 Le décor (dessiné par code, comme la Crique)

- **Une forêt d'algues** : de grandes lames de kelp qui montent du bas de l'écran sur les côtés et ondulent lentement, plus sombres au premier plan, plus pâles au loin (trois plans, léger parallaxe avec l'inclinaison du téléphone).
- **Lumière** : des rais vert doré qui tombent de la surface et bougent, à la place des caustiques turquoise ; l'eau passe du vert bouteille (haut) au vert mousse (fond).
- **Fond** : galets moussus et sable vert-gris, quelques anémones ; l'huître est posée dans une clairière au milieu.
- **Vie** : petits poissons-feuilles qui se confondent avec le kelp, bulles lentes, pollen lumineux en suspension.
- **Son** : la nappe de la Crique un ton plus grave, un bruissement d'algues à la place du ressac, carillon plus rare.
- La coquille reste celle que le joueur a équipée ; la coquille par défaut prend une patine verte dans ce lagon.

### 12.5 Le bateau qui vogue (≈ 2 s, on peut passer en touchant)

1. **Départ** : sur la carte des marées, on touche le Jardin d'algues ; la carte se replie.
2. **En mer** : plan large, la barque de Rose (le modèle 3D de la Maison, avec une petite voile) traverse l'écran de gauche à droite sur une mer dessinée par code : elle tangue, laisse un sillage, deux mouettes passent. Le ciel et l'eau portent déjà la couleur du lagon d'arrivée à droite de l'écran : le nouveau décor arrive avec le bateau, pas de fondu entre deux images.
3. **Arrivée** : la barque s'arrête, la ligne d'eau monte et recouvre l'écran (on plonge), et on découvre le lagon avec son huître posée. Petit son de voile, puis l'ambiance du lagon.

- « Réduire les animations » : pas de traversée, le décor glisse simplement.
- La première fois (juste après la lettre de Rose), la traversée dure un peu plus (≈ 4 s) et ne se passe pas ; ensuite ≈ 2 s.
- iPhone Duo : même animation sur l'écran allumé, la barque ne s'arrête jamais sur le pli.
- Durées dans `appEconomy.ts` ou `tuning.ts`, pas en dur.

### 12.6 Les photos (faites le 2026-12-02, sur Higgsfield)

**Fait** : les 7 perles dans toutes leurs formes et les 8 trouvailles, soit **35 photos découpées** (512 px, fond transparent) dans `scripts/lagons-planches/jardin/decoupe/`. Aperçus : `docs/lagons/jardin-apercu-clair.jpg` et `jardin-apercu-sombre.jpg`, avec les perles de la Crique en première rangée pour comparer le style. Planches, consignes et découpe : `scripts/lagons-planches/LISEZMOI.md`.

| Perle | Identifiant | Formes (identifiant de la photo) |
|---|---|---|
| bulle | `bubble` | `ronde`, `goutte`, `chapelet` |
| pollen | `pollen` | `ronde`, `graine`, `etoilee` |
| raisin de mer | `seagrape` | `grappe`, `brin`, `grande-grappe` |
| oursin | `urchin` | `boule`, `galette`, `herissee` |
| méduse | `jelly` | `cloche`, `ombrelle`, `filaments` |
| fougère | `fern` | `spirale`, `crosse` |
| fleur de nacre | `bloom` | `bourgeon`, `eclose` |

Trouvailles : `bouton-scaphandre`, `galet-pollen`, `peigne-arete`, `bracelet-liane`, `arrosoir`, `epouvantail`, `graine-lumineuse`, `secateur-or`. Certaines formes ont une deuxième prise en réserve (suffixe `-2`).

- **Coût** : 19 crédits (1 pour la planche d'essai, 2 par planche définitive, 9 planches, aucune reprise) ; il en reste 51 sur le compte.
- **Style** : les perles sont peintes comme celles de la Crique (même gouache, mêmes reflets), grâce à six perles de l'app données en référence et à une consigne de style commune ; les trouvailles sont en photo de studio, comme les 25 existantes.
- **Pas encore dans l'app** : les photos attendent dans `scripts/lagons-planches/`, les perles n'étant pas au catalogue.
- **Reste** : la pieuvre voleuse ; les reflets (teinte en code) ; la fêlure et les marques sur ces formes.

### 12.7 Ce qu'il reste à décider avant de coder

- Les 7 perles, leurs noms et leurs formes (§12.1, 2e version), l'album (§12.2), la pieuvre : **à valider par Jules**, puis Mathys.
- Les marques rares sur les perles aux formes nouvelles (§12.1).
- La lettre de Rose qui donne la barque et la carte (texte à écrire avec le lot, FR / EN).
- Le niveau exact (15 proposé), à vérifier par la simulation.
