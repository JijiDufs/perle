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
| ◆ 38 % | blanche | d'écume | de sel | d'encre |
| ◆ 22 % | rosée | tilleul | vert-de-gris | plancton |
| ◆◆ 12 % | baroque | feuille-de-lune | boulon (baroque rouillée) | goutte de nuit |
| ◆◆◆ 8 % | noire | de jade | sonar | lanterne |
| ★ 4,5 % | dorée | de miel | du capitaine | comète |
| ★★ 1,2 % | géante | nacre-labyrinthe | hublot | des abysses |
| ★★ 0,3 % | maudite | qui pousse | fantôme | (liée au mystère de la maudite, §7) |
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

À prévoir par lagon : 7 photos de perles et 8 de trouvailles (≈ 60 crédits Kling à 4 crédits l'image, sans les reprises), un décor dessiné par code, une ambiance sonore générée.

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
