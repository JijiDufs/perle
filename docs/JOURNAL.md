# Journal des passes

Entrée la plus récente en haut. Format : date · qui · avec quel outil.

---
## 2026-12-07 (build 17, version 1.3, avec la connexion Google) · Jules · Claude Code · `main`

**Fait**
- **Connexion avec Google fusionnée dans `main`** (branche `claude/ios-google-login`, 3 commits, sans conflit). Sur l'arbre fusionné : `npm test` (182), `npm run build`, `swift test` (121, simulation d'économie comprise), build de l'app : passent.
- **Build 17, version 1.3, envoyé sur TestFlight** (`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer VERSION=1.3 scripts/testflight.sh`, commit `118c36f`). Il contient la Maison de Rose, l'Atelier, la Collection en présentoir, les favoris, la revente par variante, le Jardin d'algues (feuille des lagons, bulles, barque, pieuvre) et la connexion Google. Avertissements habituels sans gravité (dSYM des bibliothèques de Google). **Rien n'est envoyé en revue.**

- **Version 1.3 envoyée en revue** (2026-12-07, à la demande de Jules) : build 17 rattaché, notes de revue réécrites pour la 1.3 (connexion Google, Maison, Atelier, Jardin d'algues au niveau 15 avec les mêmes chances ; 3 987 / 4 000 caractères), soumission `359d9281…` en `WAITING_FOR_REVIEW`. **Publication manuelle** : une fois acceptée, c'est Jules qui la publie. Nouveautés FR / EN et captures déjà posées par la session des visuels (branche `claude/app-store-visuels-1-3`).

**Reste à faire**
- **Rien de la 1.3 n'a tourné sur un vrai iPhone** avant l'envoi (Mac seulement) : essayer le build 17 sur TestFlight pendant la revue ; en cas de défaut, retirer la version de la revue avant de la publier.
- Risque de revue : le Jardin d'algues s'ouvre au niveau 15, qu'un relecteur n'atteindra pas ; les notes l'expliquent, sans compte de démonstration.
- Fusionner la branche `claude/app-store-visuels-1-3` (images et journal) dans `main`.
- Textes du site dépassés (relevés en mettant à jour graphify) : confidentialité §3 (bibliothèque 3D retirée) et §4 (formulaire de Google retiré), FAQ « J'ai changé d'iPhone » (la partie est sauvegardée sur le compte depuis la 1.1).

---
## 2026-12-07 (App iOS : connexion avec Google) · Jules · Claude Code · branche `claude/ios-google-login`

**Fait**
- **« Continuer avec Google »** sur l'écran de connexion, sous Apple, même bouton blanc (logo G officiel, `Assets.xcassets/GoogleLogo`). La page de Google s'ouvre **dans l'app** (`WebAuthenticationSession` de SwiftUI), Supabase crée la session et revient par `app.pearlinc://login-callback`. Aucune dépendance en plus (`AuthViewModel.signInWithGoogle`).
- **Partie sans compte** : Réglages → Compte montre aussi le bouton Google, qui **lie** Google au compte invité (la partie reste la même), comme Apple. Compte Google déjà pris : message clair. Fermer la page Google n'affiche rien.
- Réglages : « Connecté avec Google ». Textes FR / EN. Politiques de confidentialité du site (FR / EN) et `PrivacyInfo.xcprivacy` (« Nom ») à jour.
- **Réglages faits** (avec Jules) : projet Google Cloud « Pearl Inc » (`pearl-inc-517014`), écran de connexion **en production**, client « Supabase (app iOS) » ; dans Supabase, l'ID client, le secret (collé par Jules), l'adresse `app.pearlinc://login-callback` ; la liaison manuelle était déjà active.
- **Connexion Google essayée de bout en bout sur le Mac** : le compte Google retrouve la partie du compte qui a le même e-mail (213 huîtres), la fenêtre « Deux parties sur ce compte » s'affiche bien, la coquille Première marée est reconnue ; Réglages → « Connecté avec Google ».
- **Plantage corrigé en ouvrant les Réglages sur le Mac** (déjà là avant ce lot, crash du 7 décembre à 13 h 45) : la feuille ne recevait pas `AuthViewModel` ; `FishingView` le passe maintenant, avec `GameModel`. La page Google passe par `ASWebAuthenticationSession` (petite classe `WebSignIn`) plutôt que par l'environnement SwiftUI.
- **App Store Connect** : « Nom » déclaré et publié dans la confidentialité de l'app (lié à l'utilisateur, fonctionnement de l'app, pas de suivi), le 7 décembre.
- `npm test`, `npm run build`, `swift test` : passent.

**Reste à faire**
- Pas essayé : lier Google à une partie sans compte (Réglages), et sur iPhone.
- Le nom bizarre (`ywyiidsldgfkguivuvox.supabase.co`) sur la page de Google : faire valider la marque par Google (gratuit) pour afficher « Pearl Inc. ».
- Valider la décision proposée (`AGENTS.md` §6, 2026-12-07, connexion Google).

---
## 2026-12-07 (build 16, version 1.3, sur TestFlight) · Jules · Claude Code · `main`

**Fait**
- **Le Jardin d'algues fusionné dans `main`** (branche `claude/ios-lagon-jardin`, commit `0c8d335`) et poussé sur GitHub.
- **Build 16, version 1.3, envoyé sur TestFlight** (`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer VERSION=1.3 scripts/testflight.sh`, commit `0c8d335`) : tout le build 15, plus le Jardin d'algues (niveau 15), la feuille des lagons et ses bulles, la barque et la lettre de Rose, la pieuvre voleuse. Il arrive seul aux groupes internes MJH et Amis une fois traité par Apple. Mêmes avertissements sans gravité (pas de dSYM pour les bibliothèques de Google). **Rien n'est envoyé en revue.**

**Reste à faire**
- **Essayer sur iPhone** (Jules), puis sur un Duo : le Jardin, les bulles et la pieuvre n'ont tourné que sur le Mac. Pour voir le Jardin tout de suite, il faut une partie au niveau 15.
- Valider la décision du 2026-12-07 (`AGENTS.md` §6) et relire les textes du Jardin avec Mathys (FR et EN).

---
## 2026-12-07 (App iOS : le Jardin d'algues, premier nouveau lagon) · Jules · Claude Code · branche `claude/ios-lagon-jardin`

**Fait**
- **Les lagons** (`src/core/lagoons.ts`, exporté par `npm run ios:export`, miroir `PearlCore/Lagoons.swift`, cas de parité) : chaque lagon pose sa série de 7 perles **sur les cases de la Crique** (mêmes chances, mêmes raretés, mêmes valeurs, même garantie), avec son album de trouvailles. Le bric-à-brac du port reste à la Crique ; ailleurs, la part des trouvailles (5 %) se répartit sur les albums du lagon, par rareté.
- **Le Jardin d'algues**, ouvert au **niveau 15** (simulation : 7 perles du Jardin à J5 pour un joueur régulier, J8 léger, J3 gros) : perles bulle, pollen, raisin de mer, oursin, méduse, fougère et fleur de nacre (photos, formes et reflets propres, **pas de marque rare**), album « Herbier du jardin » (8 trouvailles), succès « Main verte » (5 / 7) et « Pas une algue de travers » (7 / 7, titre « Jardinier des profondeurs »). Décor dessiné par code (lumière verte et or, forêt de kelp à trois plans, poussières dorées) et musique un ton plus bas, avec un bruissement (`APP_AUDIO.garden…`).
- **Changer de lagon** : le nom du lagon en haut de la Pêche ouvre la **feuille des lagons** (vignette du décor, série n / 7 avec silhouettes, probabilités dépliables, cadenas « Niveau 15 »). Choisir un lagon fait monter une **gerbe de bulles** qui couvre l'écran (1 s) et laisse le nouveau lagon derrière, sans fondu ; « Réduire les animations » : un mur d'eau qui glisse, sans bulles. Impossible pendant une ouverture, le suspense, la carte ou le poisson voleur ; sur le Duo, changer de lagon désarme la charnière.
- **Chaque lagon garde son huître posée** (invariant 5) ; la garantie compte les huîtres **ouvertes** partout (`openedSinceGolden`) : une huître qui attendait sans perle dorée est retirée à l'arrivée si la garantie est due.
- **La lettre de Rose « La barque et la carte des marées »** (niveau 15, FR / EN) restaure la barque et propose « Prendre la barque : le Jardin d'algues » : **la première traversée** se fait en barque (3,6 s, une seule fois par lagon), les suivantes en bulles. Parties d'avant déjà au-dessus du niveau 15 : le Jardin est là d'emblée, la lettre attend dans la Maison, sans fenêtre.
- **Collection par série** (sélecteur « La Crique / Le Jardin d'algues » dès qu'un 2e lagon est ouvert), albums de trouvailles du lagon, probabilités par lagon dans Réglages → Probabilités, « Ma progression » compte toutes les séries.
- **La pieuvre voleuse du Jardin** (accord de Jules) : même règle que le poisson (3 % des perles, même fuite, même bonus), photo générée par Higgsfield (GPT Image 2.6, 1,25 crédit, fond transparent, le poisson donné en modèle de style) dans `ios/PearlInc/Art/thief-octopus.png`. Chaque lagon nomme son voleur (`thief` dans `lagoons.ts`) ; textes au féminin en FR, en anglais, VoiceOver et probabilités. La mission « Rattraper le poisson voleur » compte aussi la pieuvre (son texte ne change pas).
- Joué sur le Mac (`mac-run.sh`) : feuille, bulles Crique ↔ Jardin, lettre puis traversée en barque, collection par série, en **français et en anglais**, et en **Duo simulé** (bouton du lagon à droite du pli). Vol de la pieuvre joué avec `-AlwaysFishThief`. Captures dans `docs/lagons/`. `npm test`, `npm run build`, `swift test` (simulation comprise) : passent.

**Reste à faire**
- **Décision à valider par Jules** (proposée dans `AGENTS.md` §6) : on change de lagon depuis la Pêche, en bulles ; la barque seulement la première fois.
- Pas encore essayé sur un iPhone ni sur un vrai Duo. Noms des perles, de l'album et textes à relire avec Mathys (FR et EN).

**Fragile**
- Une huître dorée qui attend dans un lagon reste dorée même après qu'une autre a remis la garantie à zéro (aucune perle n'est retirée au joueur) : la garantie affichée reste juste, mais on peut avoir deux dorées d'affilée.
- La barque n'est pas dessinée dans la Maison 3D (la pièce « La barque » rallume la boutique). Pas de nuit au Jardin, pas d'anémones, pas de symbole de série sur les cartes.
- Une bannière de succès qui arrive juste après la traversée cache un instant le nom du lagon.

---
## 2026-12-05 (build 15, version 1.3, sur TestFlight) · Jules · Claude Code · `main`

**Fait**
- **L'Atelier fusionné dans `main`** (branche `claude/ios-atelier-b9415b`, version simple en 2D), puis **le décor de la Maison qui tourne avec elle** (`jules/maison-decor`). Conflits du journal et d'`AGENTS.md` résolus en gardant toutes les entrées. Sur l'arbre fusionné : `npm test` (178), `npm run build`, `swift test` (115, simulation d'économie comprise), build de l'app : passent.
- **Build 15, version 1.3, envoyé sur TestFlight** (`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer VERSION=1.3 scripts/testflight.sh`, commit `dded056`, Xcode 27.2 définitif). Il contient la Maison de Rose, l'Atelier, la Collection en présentoir, les favoris, la revente par variante et la charnière corrigée hors de la Pêche. Il arrive seul aux groupes internes MJH et Amis une fois traité par Apple. Mêmes avertissements sans gravité que d'habitude (pas de dSYM pour les bibliothèques de Google). **Rien n'est envoyé en revue.**

**Reste à faire**
- **Essayer sur iPhone** (Jules), puis sur un Duo : rien de la 1.3 n'a encore tourné sur un vrai téléphone.
- Avant la revue : la 7e lettre de Rose (elle promet une suite), les nouveautés FR / EN (texte prêt, mis de côté par la session de la Maison), les montants de l'Atelier à valider avec Mathys, la version 1.3 à créer dans App Store Connect.

---
## 2026-12-05 (Maison : le décor tourne avec la Maison) · Jules · Claude Code · branche `jules/maison-decor`

**Fait**
- Retour de Jules : « La maison de rose, on peut la tourner mais le décor derrière reste fixe du coup c'est pas réaliste ». Le décor dessiné (`HouseBackdropArt`) reste maintenant fixe **dans le monde** : quand le doigt fait tourner la caméra autour de la Maison, le ciel, les étoiles, les nuages, les îlots, le phare, les voiliers, le soleil et son chemin sur l'eau glissent de `pan` (là où tombe à l'écran la direction du regard de départ, calculé par `House3DScene.backdrop`). Les rides du lagon glissent selon leur distance : autant que le lointain à l'horizon, plus du tout à la distance de la Maison, dans l'autre sens devant elle. Reflets, anneaux des pilotis et halos suivaient déjà la caméra. Ciel élargi à trois largeurs d'écran (étoiles et nuages en boucle) et 4 îlots de plus hors champ, qu'on découvre en tournant.
- « Réduire les animations » : rien de plus ne bouge tout seul ; le décor suit seulement le doigt, comme la Maison.

**À savoir**
- Le champ horizontal de la caméra est étroit (≈ 19° sur iPhone) : tourner de 32° fait défiler le lointain d'environ deux largeurs d'écran, le soleil sort du cadre. C'est ce que donnerait une vraie caméra ; à réduire si Jules trouve ça trop rapide.
- Vu sur le Mac (`mac-run.sh` de la branche de l'Atelier, fenêtre de la taille d'un iPhone) : la Maison tournée à fond à gauche puis à droite, îlots et étoiles suivent ; **pas essayé sur un iPhone ni sur le Duo**, ni avec « Réduire les animations » activé.

---
## 2026-12-05 (L'Atelier : version simple en 2D, essais sur le Mac) · Jules · Claude Code · branche `claude/ios-atelier-b9415b`

**Fait**
- **Retour de Jules sur la presse 3D** : les perles en 3D ne ressemblaient pas aux siennes, rien ne montrait la monture une fois posée. Décision : **une représentation simple pour sortir vite**, le stylisé plus tard (AGENTS.md §6, 2026-12-05).
- **Nouvel établi, en 2D** (`Features/AtelierView.swift`) : un plateau de velours, le bijou à faire en haut (sa photo, estompée), un creux par perle dessous. Les perles posées sont **leurs vraies photos** (comme dans la collection). Glisser la monture **allume le bijou**. « Fusionner » : les perles filent vers le bijou, un éclair, le bijou seul, puis la carte.
- Règles, montants, garde-fous, carnet, carte, collection et vitrine inchangés. La presse 3D (`Art/Atelier3D/`) n'est plus appelée par l'app ; elle reste dans le dépôt (et dans l'outil de rendu `atelier3d`) pour plus tard.
- **Le glisser se remet à zéro tout seul** s'il est interrompu (`@GestureState`) : pendant un essai, une perle était restée collée sous le doigt.
- **Essais sans simulateur** : `scripts/mac-run.sh [options]` lance l'app directement sur le Mac (≈ 60 Mo, contre une centaine de processus pour le simulateur du Duo, qui saturait le Mac de 8 Go). Le Mac de Jules est inscrit comme appareil de test de l'équipe. Les options de lancement passent par le réglage `DebugFlags` (lu en Debug seulement, `Platform/DebugFlags.swift`). Partie de test : `SEED_MAC=1 python3 scripts/app-store-visuels/seed.py white lagon 10 400 0`. Anglais : `defaults write <plist de l'app> AppleLanguages -array en`.

**Joué sur le Mac (fenêtre de la taille d'un iPhone)**
- Français, vue classique : lettre de l'établi → « Entrer dans l'atelier » → carnet → perles posées au toucher et au glisser → avertissement « Perle gardée » → monture glissée (le bijou s'allume) → note promise → « Fusionner » → carte → « Mettre en vitrine » → « Continuer ».
- **Mode Duo** (`-SimulatedHinge -SimulatedFold -SimulatedHingeStart 180`) : perles à gauche du pli, bijou à droite, rien sur le pli ; « Prêt » (liseré doré, compte à rebours, « Annuler ») ; charnière à 0° = fusion ; rouverte = la carte arrive à côté du pli. Perle et monture posées par leurs actions d'accessibilité (le chemin VoiceOver).
- Anglais : Maison, carnet, établi, note, boutons.
- Collection : volet « Créations » en présentoir et en liste, tri, sceau de la création en vitrine. Maison : la vitrine de la boutique montre la création choisie.
- Captures : `docs/atelier/atelier-2d-pret.jpg`, `atelier-2d-fusion.jpg`, `atelier-collection-creations.jpg`, `mac-carte-rivage.jpg`.

**Pas vérifié**
- La fenêtre du Mac a la taille d'un iPhone : sur l'écran intérieur du Duo, la mise en page n'a été vue que sur deux moitiés étroites (structure juste, proportions à voir sur un vrai Duo ou son simulateur).
- Pli horizontal (Duo en paysage), VoiceOver réel, « Réduire les animations », très grand texte, vibrations et sons.
- Refermer le Duo **sans** « Prêt » : couvert par le test `AtelierPress` du Core, pas rejoué à la main.
- Parcours 1.0 (tutoriel, huître, boutique, pub).

**Reste à faire**
- Remarque de Jules sur **la Maison** : quand on la tourne, le décor derrière reste fixe. Ce n'est pas ce lot (lot « Maison de Rose », `Art/House3D/`, `HouseBackdropArt`) : à reprendre dans sa session.
- Sur Mac, les panneaux (`.sheet`) ne reçoivent pas le jeu tout seuls : corrigé pour la lettre et l'atelier ; Missions, Réglages et Calendrier planteraient sans doute sur Mac (pas sur iPhone).
- Montants toujours à valider avec Mathys (voir l'entrée du 2026-12-02).

---
## 2026-12-04 (L'Atelier : essais sur le Mac, sans simulateur) · Jules · Claude Code · branche `claude/ios-atelier-b9415b`

**Fait**
- **L'app se lance directement sur le Mac** (« Mon Mac, conçu pour iPhone ») : `scripts/mac-run.sh [options]`. Environ 60 Mo de mémoire, contre une centaine de processus pour le simulateur du Duo. Le Mac de Jules est inscrit comme appareil de test de l'équipe (accord de Jules). Partie de test : `SEED_MAC=1 python3 scripts/app-store-visuels/seed.py white lagon 10 400 0`. Les options de lancement ne passent pas à une app iOS sur Mac : le script les écrit dans les réglages de l'app, lus en Debug par `ProcessInfo.hasFlag` (`Platform/DebugFlags.swift`).
- **Parcours de l'atelier joué de bout en bout en français, vue iPhone classique** : lettre de l'établi, « Entrer dans l'atelier », carnet, perles posées au toucher et au glisser, monture glissée, note promise, avertissement « Perle gardée », « Fusionner », carte, « Mettre en vitrine », « Continuer ». Trois créations serties. Captures : `docs/atelier/mac-*.jpg`.
- Corrigé grâce à l'essai : la presse mettait 4 s à apparaître (elle est maintenant montée dès l'entrée, sous le carnet, une seule pour toutes les pages) ; **la presse ne se refermait pas à l'écran** pendant la fusion (animation refaite, sans `TimelineView`) ; perles posées affichées avec un temps de retard ; nom de la recette coupé sur la carte ; bouton éteint illisible ; « Continuer » collé aux bords ; lettres et atelier qui plantaient sur Mac (le jeu est repassé à la main aux panneaux).

**Pas vérifié**
- La nouvelle animation de fermeture : images prises (`docs/atelier/mac-fusion-images.jpg`) mais pas encore regardées.
- Mode charnière du Duo (`-SimulatedHinge -SimulatedFold`), anglais, volet « Créations », vitrine dans la Maison, VoiceOver, « Réduire les animations », parcours 1.0. La fenêtre du Mac a la taille d'un iPhone : l'écran intérieur du Duo ne s'y voit pas en vraie grandeur.
- `npm test`, `swift test` non relancés depuis ces corrections (elles ne touchent que les écrans ; l'app compile).

---
## 2026-12-02 (lagons : le premier lot préparé) · Jules · Claude Code · `main`

**Fait**
- Demande de Jules : enchaîner sur les lagons après l'Atelier (bateau qui vogue, nouveau décor, game design, perles en photo par Higgsfield). `docs/ios-feuille-de-route.md` : les lagons passent juste après l'Atelier.
- **`docs/lagons.md` §12** : le Jardin d'algues en détail. 7 perles calées case par case sur celles de la Crique ; 1re version refusée par Jules (« toutes vertes », « sois plus inventif », penser aux formes), **2e version** : bulle, pollen, raisin de mer, oursin, méduse, fougère, fleur de nacre, chacune avec ses propres formes (chapelet, graine, grappe, galette, cloche, spirale, éclose…), album « Herbier du jardin » (8 trouvailles), la pieuvre voleuse, le décor (forêt de kelp, rais vert doré), l'animation du bateau (≈ 2 s), le plan de fabrication des photos.
- Higgsfield : 70 crédits sur le compte relié, 0,75 crédit l'image `gpt_image_2_6` (devis demandé, **rien n'est généré**). Estimation du lot : ≈ 11 images, moins de 10 crédits sans les reprises.
- Session de l'Atelier relancée le même jour avec le nouveau design demandé par Jules (glisser-déposer, « Fusionner », pliage du Duo).

- **Planche d'essai des 7 perles** générée sur Higgsfield (`gpt_image_2_6`, qualité moyenne, 1K, **1 crédit**, avec six perles de l'app en référence) : `docs/lagons/essai-jardin-perles-v1.png`. À corriger dans les vraies planches : « cœur » pris au pied de la lettre (un cœur dans la méduse et dans la fleur : écrire « centre »), le pollen ressemble à un citron, rendu un peu plus « 3D » que les perles peintes de la Crique.

- **Direction validée par Jules sur la planche d'essai**, puis **les 9 planches définitives** faites le soir même (Higgsfield, `gpt_image_2_6`, 2K qualité haute, 2 crédits la planche, aucune reprise) : les 7 perles dans toutes leurs formes et les 8 trouvailles de l'« Herbier du jardin ». **35 photos découpées** dans `scripts/lagons-planches/jardin/decoupe/`, aperçus dans `docs/lagons/`. Style tenu par six perles de l'app en référence et une consigne commune (gouache, mêmes reflets) ; trouvailles en photo de studio comme les 25 existantes.
- `scripts/lagons-planches/decoupe.py` : nouvelle découpe, qui garde la transparence rendue par le modèle (perles translucides), retire un fond noir plein depuis les bords quand il y en a un, et repère les objets eux-mêmes (le modèle ne respecte pas la grille au pixel près). Consignes et pièges : `scripts/lagons-planches/LISEZMOI.md`.
- Higgsfield : 19 crédits dépensés en tout, 51 restants.

**Reste à faire**
- La pieuvre voleuse (pas générée) ; les reflets par teinte, la fêlure et les marques rares sur les formes nouvelles.
- Mettre les photos dans l'app avec le lot (catalogue, formes, FR / EN) : elles ne sont dans aucun build.
- Le code du lot attend la fusion de l'Atelier (mêmes fichiers).

---
## 2026-12-02 (L'Atelier, temps 2 : le mini-jeu, les règles, les écrans) · Jules · Claude Code · branche `claude/ios-atelier-b9415b`

**Fait** (app iOS seulement ; la webapp ne change pas, sauf `appEconomy.ts`, `catalogEnglish.ts` et l'export)
- **Le mini-jeu demandé par Jules** : on choisit une page du carnet de Rose, on **glisse ses perles** sur le plateau du fond de la presse et **la monture** sur le plateau de devant, puis **« Fusionner »** (iPhone classique, Duo joué au pouce) ou **on referme l'iPhone Duo** (mode charnière). La presse se referme, une lueur de la couleur de la perle passe dans la fente, elle se rouvre sur le bijou, la carte monte avec sa gerbe d'étincelles.
- Sous le doigt : la perle grossit, prend une ombre et se tient au-dessus du doigt ; un anneau d'or appelle les emplacements libres ; près d'un emplacement elle s'y **aimante** (tic) ; posée, un pop doux et une note qui monte d'un cran par emplacement. Toucher une perle du plateau la pose au premier emplacement libre ; toucher une perle posée (ou la monture) la reprend.
- **Les étoiles ne dépendent que des perles** (`APP_ATELIER.stars`) : 1 + 4 × (0,7 × qualité + 0,3 × harmonie) ; qualité = lustre S / A / B / C → 1 / 0,8 / 0,6 / 0,4, fêlée × 0,5 ; harmonie = part des perles de même forme ou de même reflet (une seule perle : la qualité seule). La note promise s'affiche dès que les emplacements sont pleins, avant de fusionner. Même note au bouton et à la charnière : c'est l'écart voulu avec la webapp (`setting.ts`, étoiles = matériaux × geste), qui n'est donc pas porté.
- **Rien ne part par accident** : « Fusionner » rappelle ce qui sera consommé. Sur le Duo, « Prêt » arme la presse 20 s (compte à rebours, liseré doré, « Annuler ») ; refermer le téléphone sans avoir dit « Prêt », après le délai, ou après avoir changé une perle ne fait rien (`AtelierPress`, PearlCore, testé). Le Core sertit au moment de la fusion et sauvegarde tout de suite.
- **Perles** : le joueur les choisit, jamais de remplissage automatique. Un favori n'est jamais proposé. Une perle que la revente garde (la plus belle d'une forme, d'un reflet, d'un lustre…) porte un cadenas, passe après les autres, et demande « La sertir quand même ? ».
- **Règles dans PearlCore** (`Atelier.swift`, commit 453d33a) : recettes et métaux exportés de `atelier.ts`, prix et étoiles de l'app dans `APP_ATELIER` (`appEconomy.ts`), 16 cas de parité `crafts`, 12 tests. Sauvegarde : `craftedCards`, `showcaseCreation` (une partie d'avant se charge sans rien perdre, test).
- **Écrans** : `Features/AtelierView.swift` (carnet sur papier, comme les lettres ; établi) ; presse 3D `Workbench3DScene` + `Workbench3DView` (elle dit à la vue où tombent les emplacements à l'écran) ; carte d'une création (`PearlCardView.Content.creation` : cadre qui monte avec les étoiles, reflet holo à 4 étoiles et plus, « Fait main, à l'établi de Rose ») ; partage.
- **Entrée** : dans la Maison, « Entrer dans l'atelier » (panneau des lettres, et en s'approchant de l'établi), seulement une fois la lettre de l'établi lue (niveau 6). Avant : aucun bouton, rien d'« à venir ». L'atelier monte depuis le bas, par-dessus la Maison.
- **Lettres de Rose** : celles du carnet et de l'établi annoncent l'atelier (FR / EN).
- **Collection** : volet « Créations » (après la première), présentoir de velours vert ou liste, tri étoiles / récentes / valeur, carte agrandie, partage. Appui long ou bouton : « Mettre en vitrine ». **Vitrine de la Maison** : la création choisie y prend la place de la plus belle perle (sa perle sur un anneau du métal de la monture).
- **Succès** : « Fait main » (bronze), « Rivage » (argent), « Cinq étoiles » (or, titre « Maître sertisseur »). Pas de mission du jour : on ne peut pas sertir tous les jours.
- **Duo** : presse à plat, la charnière sur le pli (perles à gauche, monture à droite ; pli horizontal : perles en haut, monture en bas), plateau des perles et boutons de part et d'autre, rien sur le pli. Joué au pouce sur le Duo ouvert : tout l'atelier d'un seul côté du pli, avec « Fusionner ».
- **Accessibilité** : VoiceOver pose une perle ou la monture d'un toucher, reprend une perle posée, lit la note promise ; « Réduire les animations » : pas de presse qui se referme, le bijou puis la carte. Très grand texte plafonné sur l'établi (les blocs ont une hauteur fixe).
- 48 textes anglais ajoutés (`Localizable.xcstrings`) ; recettes, métaux, succès et lettres dans `catalogEnglish.ts`.
- Mesure d'usage : un événement de plus, `Atelier.crafted` (recette, étoiles, bouton ou charnière).
- AGENTS.md : décision du 2026-12-02 (§6), paramètres (§3). Feuille de route : lot 1.4 « fait, à relire ».

**Montants retenus (provisoires, à valider avec Mathys)**
- Montures : argent 20 ✦, or 50 ✦, or rose 60 ✦, platine 120 ✦ (le double de la webapp : la poussière est lente dans l'app).
- Ouverture : lettre de l'établi, niveau 6 ; pages aux niveaux 5, 5, 6, 7, 8, 9, 10, 12 (les trois premières d'un coup).
- Une création : 30 de réputation, + 15 à 5 étoiles ; aucune poussière ; elle ne se revend pas. L'atelier ne crée donc ni poussière ni huîtres : la simulation d'économie ne bouge pas.
- Valeur d'une création : valeur des perles × coefficient de la recette × (0,8 + 0,1 × étoiles) + valeur du métal (formule de la webapp).

**Vérifié**
- `npm test` (178 tests), `npm run build`, `swift test` dans `ios/PearlCore` (115 tests, simulation d'économie comprise) : verts.
- L'app se construit pour le simulateur (`xcodebuild`, Debug).

**PAS essayé : tout le parcours au simulateur**
- Le Mac (8 Go) était saturé (Chrome, un serveur Next.js, d'autres apps) : le simulateur iPhone Duo est resté sur le logo de démarrage pendant plus d'une heure, deux fois. **Aucun écran de l'atelier n'a été vu tourner** : ni le carnet, ni le glisser-déposer, ni « Fusionner », ni le « Prêt » du Duo, ni la carte, ni le volet Créations, ni la vitrine ; ni en français ni en anglais ; ni VoiceOver ni très grand texte. Pas de capture dans `docs/atelier/`.
- Il n'y a qu'un simulateur sur ce Mac (iPhone Duo, iOS 27.1 ; les autres modèles ne se créent pas sur ce runtime) : l'« iPhone classique » sera l'écran extérieur du Duo.
- Pour essayer : `python3 scripts/app-store-visuels/seed.py white lagon 10 400 0` (niveau 14), puis `xcrun simctl launch <Duo> app.pearlinc.PearlInc -NoSound -NoLogin -StartTab house` (ajouter `-SimulatedHinge -SimulatedFold` pour la charnière simulée), lire la lettre de l'établi, « Entrer dans l'atelier ».
- Le parcours 1.0 (tutoriel, huître, collection, boutique) n'a pas été rejoué non plus.

**Reste à faire**
- Sur un vrai iPhone et un vrai Duo : sensation du glisser, vibrations, sons, délai de 20 s.
- La photo d'une création montre une perle type de la bonne sorte, pas celle du joueur (forme, reflet, fêlure) ; « Aube rosée » et « Baroque » s'écartent un peu de leur recette (voir l'entrée du 2026-11-27).
- L'image story 1080×1920 d'une création : le partage envoie le texte, comme pour les perles de l'app.
- 12 bijoux Kling en réserve (`scripts/atelier-planches/reserve/`) pour de futures pages ; 3 crédits Kling restants.

**Fragile**
- `Workbench3DView` renvoie la position des emplacements par un rappel asynchrone : si la presse change de taille pendant un glisser, l'aimant vise l'ancienne position une image.
- Le garde-fou du Duo repose sur l'horloge du téléphone (`Clock.nowMs`) et sur `hingeChanged` : à essayer sur un vrai Duo (l'app passe-t-elle bien sur l'écran extérieur sans perdre l'écran de l'atelier ?).

---
## 2026-11-27 (lagons : proposition de game design) · Jules · Claude Code · `main`

**Fait**
- **`docs/lagons.md`** : proposition complète pour les lagons où l'on va en bateau (idée de Jules, `docs/a-faire.md` n° 11). En bref : la barque de Rose et sa carte des marées ; 4 lagons (Crique, Jardin d'algues, Épave des échos, Faille d'azur) ; chaque lagon = une série de 7 perles sur **la même table de chances** que la Crique, son album de 8 trouvailles, son décor, son voleur ; même huître partout, voyage gratuit, garantie commune, une huître posée par lagon (pas de retirage) ; déblocage par niveau (15 / 25 / 40, estimés) annoncé par une lettre de Rose ; volet par série, succès à 5 / 7 et 7 / 7, coquille du lagon offerte à la série complète.
- **Validé par Jules le jour même** (les 7 choix du §11) : décision ajoutée dans `AGENTS.md` §6, questions du lot tranchées dans `docs/ios-feuille-de-route.md` §4. Rien n'est codé.

**Reste à faire**
- Avis de Mathys ; noms des perles, des albums et des voleurs (§11, point 8).
- Les jours d'arrivée des lagons sont estimés à la main d'après la courbe de niveaux : à vérifier dans `EconomySimulationTests` au moment du lot.

---
## 2026-11-27 (L'Atelier, temps 1 bis : les créations en photo Kling) · Jules · Claude Code · branche `claude/ios-atelier-b9415b`

**Fait**
- Jules n'a pas aimé les créations dessinées par code : **les bijoux de l'atelier sont inventés par Kling**, dans le style des écrins, d'après les photos de bijoux et de perles de l'app. Générés sur kling.ai dans Chrome (le connecteur est à 0 crédit), compte de Jules.
- **20 bijoux** : les 8 recettes du carnet (`ios/PearlInc/Art/CreationPhotos/creation-<recette>.png`, 512 px, fond transparent) et 12 en réserve pour de futures pages (`scripts/atelier-planches/reserve/` : broches corail, hippocampe, coquillage à perle noire, méduse, pieuvre, phare ; diadème, bague toi et moi, pendentif ancre, peigne, deux colliers).
- `CreationArt.draw` prend la photo de la recette si elle existe (sinon le dessin par code ; `-CreationDrawn` le force). Sur l'établi, avant le sertissage, la photo est estompée comme un modèle à suivre ; après, le bijou.
- Méthode, consignes et ce qui ne marche pas : `scripts/atelier-planches/LISEZMOI.md` (un bijou par image en 1K = 1 crédit ; une planche de 9 = 4 crédits et 3 bons sur 8). `sh scripts/atelier-planches/decoupe.sh` refait les découpes.
- Images de `docs/atelier/` refaites avec les photos ; aperçus `kling-recettes.jpg` et `kling-reserve.jpg`.
- **« Première lueur » a une photo par sorte de perle** (blanche, rosée, baroque, noire, dorée, géante, maudite) : la bague six fois avec les vraies photos des perles posées dessus, finie par Kling en une seule planche (2 crédits, demande de Jules). `CreationArt.photo` prend `creation-premiere-lueur-<perle>.png` selon la perle utilisée. Aperçu : `docs/atelier/kling-bagues.jpg`. **27 crédits dépensés sur 30, il en reste 3** (compteur de kling.ai relu après la planche).

**Reste à faire**
- La photo montre une perle type de la bonne sorte, pas celle du joueur (forme, reflet, fêlure).
- Écarts avec les recettes : « Aube rosée » a un rang de petites perles en plus de ses 5 gouttes ; « Baroque » a deux perles rondes lavande, pas deux baroques.
- L'effet « modèle estompé » sur l'établi est à soigner (la transparence fait un grain).
- Le temps 2 (règles, écrans) n'est pas commencé ; les 4 choix d'équilibrage attendent toujours Jules.

---
## 2026-11-27 (L'Atelier, temps 1 : l'établi et les créations) · Jules · Claude Code · branche `claude/ios-atelier-b9415b`

**Fait** (dessin seulement : aucune règle, aucun écran, rien de branché dans l'app ; la webapp ne change pas)
- Lot iOS « L'Atelier », **temps 1 : l'établi de sertissage et les 8 créations, à montrer à Jules avant la suite**.
- **L'établi est en 3D (RealityKit), comme l'écrin et la Maison** (`ios/PearlInc/Art/Atelier3D/Workbench3DScene.swift`) : une presse de joaillier en noyer et laiton, deux plateaux de velours bleu nuit autour d'une charnière, sur un sous-main de cuir vert (la couleur de l'atelier de Rose), avec ses outils dans les coins (coupelle de perles, bobine de fil d'or, loupe, brucelles). Les perles attendent sur le plateau du fond, la monture sur celui de devant ; le plateau du fond se rabat (`closure` 0…1) et chaque perle tombe à sa place : elles sont rangées **en miroir** des emplacements de la monture. Une lueur de la couleur de la perle filtre entre les plateaux quand ils se rejoignent ; refermée, on lit « Maison Rose, perles fines » doré sur le dessous. Sur le pli du Duo : vue de dessus, charnière sur le pli, perles à gauche, monture à droite, bijou serti à droite (rien sur le pli).
- Pourquoi la 3D pour l'établi : c'est un objet qu'on referme, avec de vraies ombres et une vraie lueur, et c'est la même technique que l'écrin (une seule scène, trois points de vue).
- **Les créations sont en 2D par code** (`ios/PearlInc/Art/CreationArt.swift`) : la monture est dessinée (métal poli, chaîne, griffes, feuilles, rayons) et **les perles sont les vraies photos des perles utilisées** (`PearlArt` : forme, reflet, marque, fêlure). Une création se dessine donc à toute taille (vignette du présentoir, carte, partage, vitrine) sans rendu 3D. 8 dessins : bague à griffes, boucles à crochet, bracelet, broche en rameau, collier en chute (Rivage), collier à pampilles (Aube rosée), bague à entourage de diamants (Nuit d'encre), pendentif soleil.
- Sur l'établi, avant le sertissage, les perles sont de vraies perles 3D à leur forme (ronde, bouton, goutte, cerclée, baroque) ; après, le bijou posé est le dessin avec les photos.
- Petits ajouts : `Canvas2D.drawOnScreen` (dessiner une perle en points d'écran depuis un repère agrandi) ; `JewelArt.metalGradient`, `House3DScene.texture` et `straightAlpha` ne sont plus privés (réutilisés).
- Rendu sur le Mac, sans simulateur : `sh scripts/atelier/rendus.sh` (outil `atelier3d` du paquet `scripts/app-store-visuels/vitrine`) → **14 images dans `docs/atelier/`** : l'établi ouvert, à moitié, presque et tout à fait refermé, serti, avec une bague, avec des boucles, sur le pli du Duo (avant, après) ; la planche des 8 créations et 4 en grand. Les perles des images sont des exemples.
- L'app se construit pour le simulateur. `npm test`, `npm run build`, `swift test` non relancés : ni `src/` ni `ios/PearlCore` n'ont changé.

**Reste à faire (temps 2, après l'avis de Jules)**
- Tout le lot : règles (`atelier.ts`, `setting.ts` → PearlCore), export, parité, écrans (carnet, choix des perles, sertissage au pincement / à un doigt / à la charnière / VoiceOver, carte, partage), volet « Créations », vitrine, lettres de Rose, succès, sauvegarde, FR / EN, simulation d'économie.
- La carte d'une création devra garder les traits des perles utilisées (la webapp ne garde que leur couleur).
- Questions d'équilibrage posées à Jules : prix des montures, niveau d'ouverture, ce que rapporte une création, perles gardées par la règle de revente.

**Fragile**
- Vu seulement en images rendues sur le Mac : rien n'a tourné dans l'app ni au simulateur, aucun geste. La lumière et la nacre des perles 3D sont réglées à l'œil sur ces rendus.
- Le reflet des perles 3D de l'établi est discret (teinte seulement) ; le reflet exact se voit sur le bijou fini (photo).
- L'outil `atelier3d` plantait avec deux fenêtres : il garde une seule fenêtre qu'il redimensionne.

---
## 2026-11-27 (Collection : présentoir, liste en option, pages) · Jules · Claude Code · branche `jules/charniere-onglets`

**Fait** (app iOS seulement ; ni les règles de `ios/PearlCore` ni la webapp ne changent)
- **Présentoir par défaut** pour « Mes perles » et « Mes bijoux » : un plateau de joaillier à compartiments, velours bleu nuit pour les perles, bordeaux pour les bijoux, filet d'or. Chaque perle est posée avec sa photo (forme, reflet, fêlure), son lustre en haut à gauche, sa valeur dessous, un cœur doré si elle est en favori ; chaque bijou avec une étincelle s'il a l'éclat parfait. Toucher une case ouvre la carte agrandie ; l'appui long garde le même menu que la liste (favori, revente, « on la garde »).
- **Liste en option** : sélecteur présentoir / liste à côté du titre, choix gardé sur le téléphone (`collection.layout`), le même pour les perles et les bijoux.
- **Pages** dans les deux affichages : 20 cases par page au présentoir (4 colonnes × 5 rangées sur iPhone), 10 lignes par page en liste ; flèches et « Page 3 / 12 » sous les cartes, ou glisser à l'horizontale. Changer de tri, de filtre ou d'affichage revient à la page 1. Au présentoir, la dernière page est complétée par des cases vides : les flèches ne bougent pas sous le doigt.
- Seule la page affichée est dessinée (20 vignettes au plus, plus 237 d'un coup) ; `canSell` n'est donc appelé que pour ces cartes.
- iPhone Duo ouvert : nombre pair de colonnes, gouttière plus large au milieu (sur le pli), numéro de page à gauche du pli et flèches à droite.
- VoiceOver : chaque case a son libellé (nom, lustre, valeur, favori ; pour un bijou : nom, rareté, éclat parfait, valeur), les flèches « Page précédente / suivante », le changement de page est annoncé, et le défilement à trois doigts tourne la page. Très grand texte : compartiments deux fois plus larges (2 colonnes). « Réduire les animations » : la page change sans glisser.
- Textes FR / EN ajoutés (`Localizable.xcstrings`). Tout est dans `Features/CollectionShowcase.swift` (dimensions et taille des pages : constantes de `Showcase`) ; `CollectionView.swift` ne fait que le brancher. `PearlThumb` sait dessiner une perle fêlée.
- Partie de test : `GROSSE_COLLECTION=200 VITRINE_BIJOUX=3 python3 scripts/app-store-visuels/seed.py golden lagon 10 1240 3 rubis:aurore` (237 perles, 45 bijoux).
- Captures dans `docs/collection/` (iPhone 18 Pro simulé, FR et EN, et pli simulé `-SimulatedFold`).
- `npm test` (177), `swift test` (103), build de l'app : passent.

**Validé par Jules** (2026-11-27, sur les captures du simulateur : « Oui, on garde »)
- La forme du présentoir (plateau à compartiments, deux velours) et ce qu'on lit sur une case (lustre, valeur, cœur).
- La taille des pages : 20 au présentoir (12 pages pour 237 perles), 10 en liste (24 pages).

**Reste à faire / pas essayé**
- Un vrai iPhone et un vrai Duo (ni le Duo du simulateur : le toucher n'y marche pas). VoiceOver, très grand texte et « Réduire les animations » sont codés mais **pas essayés**. Les Trouvailles gardent leurs albums (pas de pages).
- Sur le Duo ouvert, le reste de l'écran Collection n'évite toujours pas le pli (titre, tri « Récentes », lignes de la liste) : c'était déjà le cas.
- Pas de saut direct à une page (première, dernière) : à ajouter si 12 pages semblent longues.

**Fragile**
- Le glissement de page est un geste UIKit (`HorizontalSwipe`), pas un `ScrollView` horizontal ni un `DragGesture` : au simulateur, le défilement horizontal natif ne répondait pas au doigt dans cet écran, et un `DragGesture` semblait bloquer le défilement vertical. Le geste abandonne si le doigt part à la verticale (l'écran défile) ou ne bouge pas dans les 0,2 s (sinon l'appui long n'ouvrait plus son menu). Essayé au simulateur : glissement lent et vif, défilement vertical depuis le plateau, toucher, appui long. À ressentir sur un vrai téléphone.
- Le simulateur était très lent (Mac à court de mémoire) : des gestes simulés se perdaient, d'où des essais répétés.

---
## 2026-11-27 (charnière et onglets, revente par variante) · Jules · Claude Code · branche `jules/charniere-onglets`

**Fait**
- **Maison de Rose fusionnée dans `main`** (tests et build relancés avant la fusion) et poussée.
- **iPhone Duo : la charnière n'agit plus sur l'huître depuis la Maison, la Collection ou la Boutique.** Avant, refermer puis rouvrir le téléphone sur un de ces onglets ouvrait l'huître cachée (ou passait à la suivante). Une garde dans `GameModel.hingeChanged` : hors Pêche et Écrins, la charnière ne pilote rien. L'app se construit ; **pas essayé au simulateur ni sur un Duo**.
- **Revente : on garde la plus belle perle de chaque variante** (demande de Jules, AGENTS.md §6). Par sorte, la carte la plus chère pour chaque lustre, forme, reflet et marque possédés ne se revend jamais, ni par « Revendre les doublons » ni à l'appui long (« Ta plus belle avec cette forme, ce reflet ou ce lustre : on la garde. »). Une seule règle pour les deux : `PlayerState.keptSerials`. Texte du comptoir mis à jour, FR / EN. Simulation : régulier 134 ✦ par jour (143 avant), bénitier J23 (J21 avant).
- **Favoris** (demande de Jules) : appui long sur une perle → « Mettre en favori » / « Retirer des favoris », cœur doré sur la ligne ; un favori n'est jamais revendu (`PearlCard.favorite`, champ facultatif : les anciennes sauvegardes se chargent). Perles seulement, pas les bijoux.
- `npm test` (177), `swift test` (103), build de l'app : passent.

**Reste à faire**
- Essayer sur iPhone : le comptoir (nombre de doublons proposé), l'appui long sur une perle gardée, la mise en favori. Rien de tout cela n'a été vu à l'écran.
- La charnière hors Pêche : à essayer avec la charnière simulée.
- Les bijoux gardent leur règle (le plus beau par rareté, éclats parfaits) et n'ont pas de favoris : à étendre si Jules le veut.

---
## 2026-11-20 (Maison de Rose, temps 2 : l'onglet et les lettres) · Jules · Claude Code · branche `claude/ios-maison-de-rose-6d27d9`

**Fait**
- Jules a validé la maison (« je la trouve canon ») et demandé de **pouvoir l'agrandir au toucher**, chaque pièce devant plus tard ouvrir ses mini-jeux.
- **Règles portées** (`PearlCore/House.swift`, miroir de `src/core/house.ts`) : lettres arrivées selon le niveau, une fois le tutoriel fini ; lire une lettre la marque lue, restaure son élément et rapporte sa récompense une seule fois (`readChapter`) ; étape de la maison = rang (`houseStage`). Nouveau champ de sauvegarde `chaptersRead`.
- **Données exportées** (`npm run ios:export`) : `chapters` (lettres de la webapp **sans les annonces** `teaser`, et les deux lettres qui parlaient de l'atelier réécrites : `APP_HOUSE.letterParagraphs`, carnet et établi), `economy.house.letterRewardDust`. Parité : lettres arrivées et étape pour 18 niveaux (`parity.json`, `house`).
- **Récompense d'une lettre (proposition)** : **10 ✦** (la webapp en donne 20) + **20 de réputation** (comme la webapp, `chapterRewardReputation`). Les 7 lettres = 70 ✦ en tout (un tiers d'écrin), une seule fois.
- **Textes anglais** des 7 lettres dans `catalogEnglish.ts` (`chapters`) ; un test vérifie qu'aucune lettre (FR ou EN) ne parle de l'atelier.
- **Onglet Maison** (4e, entre Écrins et Collection), absent pendant le tutoriel, **pastille = lettres à lire**. Écran `Features/HouseView.swift` : la maison 3D en haut, les lettres de Rose en bas (à lire d'abord), « Prochaine lettre au niveau N » (pas après la 7e). **Toucher une pièce s'en approche** (caméra qui glisse, `House3DScene.update(focus:)`), avec son nom, son état et ses lettres ; « La Maison » pour revenir ; glisser le doigt fait tourner la maison (± 32°). La lettre s'ouvre sur papier (`LetterView`) ; la première lecture restaure l'élément et affiche la récompense, puis en refermant on s'approche de la pièce rallumée. La plus belle perle de la collection est dans la vitrine (sa couleur).
- **Fête de niveau** : « Une lettre de Rose t'attend à la Maison » (ou « N lettres ») et, sans écrin à ouvrir, un bouton « Lire à la Maison ».
- **Parties d'avant la Maison** : rien à migrer, les lettres de leur niveau sont là tout de suite (pastille), sans aucune fenêtre (test `unePartie12SeChargeSansRienPerdreAvecSesLettres`). Une partie 1.0 voit le rappel dans sa fête rétroactive.
- Une lettre n'arrive qu'avec la carte qui la fait gagner : la pastille suit le niveau de l'anneau (sinon elle trahirait la rareté pendant le suspense).
- VoiceOver : la maison dessinée est cachée, chaque pièce s'ouvre par une action (« S'approcher : la boutique »…), les lettres sont des boutons. Dynamic Type : le panneau des lettres défile. « Réduire les animations » : décor fixe, la caméra saute à la pièce. Duo ouvert : maison à gauche du pli, lettres à droite ; en paysage, maison au-dessus du pli.
- Noms des pièces sans le mot « atelier » (« L'établi »), ni le nom d'étape de la webapp « L'atelier de fortune » (« La maison du perlier »).
- Rendus Mac refaits (cadrage légèrement changé) + 3 vues zoomées dans `docs/maison/` (boutique, établi endormi, bureau).
- Tests : `swift test` (101), `npm test` (177), `npm run build` verts ; l'app se construit (Xcode 27.2).

**Reste à faire**
- Avis de Jules et Mathys : montants (10 ✦ + 20 de réputation), textes réécrits du carnet et de l'établi, la 7e lettre qui finit sur « attends ma prochaine lettre » (pas de suite dans l'app pour l'instant).
- Mini-jeux des pièces (idée de Jules) : chaque pièce zoomée est l'endroit naturel où les ouvrir (l'établi → l'Atelier, le bureau → l'expertise…), **seulement quand ils existent** (règle Apple 2.1 : pas de bouton mort).
- Vraie photo de la carte en vitrine (aujourd'hui une perle de sa couleur).
- Traduction anglaise des lettres à faire relire par un anglophone (feuille de route §4).
- Version, build, « Nouveautés », graphify : à l'envoi.

**Fragile**
- **Simulateur** (iPhone 18 Pro, iOS 27.3, partie 1.0 au niveau 7) : essayé en français et en anglais : onglet et pastille, liste des lettres (le panneau s'arrête au-dessus des onglets et défile, aussi en très grand texte), lecture de deux lettres (texte, signature, « + 10 ✦ · + 20 de réputation », porte et lanterne rallumées, pastille 5 → 3), zoom sur la boutique (avec sa devanture) et sur le bureau, retour « La Maison », rappel dans la fête rétroactive « Tu es niveau 7 ». Duo **simulé** (`-SimulatedHinge -SimulatedFold`, pli vertical sur un iPhone 18 Pro) : maison à gauche du pli, lettres à droite, zoom sur une pièce. **Pas essayé** : un vrai Duo ni le Duo du simulateur (le toucher n'y marche pas), le pli horizontal (paysage), « Réduire les animations », VoiceOver, la rotation au doigt, une montée de niveau en jeu (seulement la fête rétroactive). Le Mac manquait de mémoire : l'app mettait près d'une minute à s'ouvrir.
- Corrigé en essayant : le panneau des lettres passait sous les onglets (`fixedSize` → `ViewThatFits`) ; la fête comptait aussi les lettres déjà lues ; le titre d'une pièce était écrasé à côté du bouton retour dans la colonne du Duo (le retour passe au-dessus) ; le zoom sur la boutique coupait la lanterne.
- Deux scènes RealityKit vivent en même temps (Écrins et Maison) quand on a visité les deux onglets : mémoire à surveiller sur un vieil iPhone.

---
## 2026-11-20 (Maison de Rose, temps 1 : la maison) · Jules · Claude Code · branche `claude/ios-maison-de-rose-6d27d9`

**Fait**
- Lot iOS « La Maison de Rose », **temps 1 seulement : la maison elle-même, à montrer à Jules avant la suite** (onglet, lettres, règles : pas commencés).
- **La maison est en 3D (RealityKit), comme l'huître et l'écrin**, construite par code dans `ios/PearlInc/Art/House3D/` : `House3DScene` (caméra, outils), `House3DExterior` (ponton, pilotis, murs, toit, enseigne, porte, lanterne, jardinières, guirlande, fanion, tour), `House3DRooms` (boutique, atelier de Rose, bureau, grenier, salon, musée et leurs meubles), `House3DTextures` (bois, tuiles, papiers peints, enseigne, tableaux, dessinés avec `Canvas2D`). Le décor autour (ciel du soir, lagon, reflets, halos, fumée) est en 2D par code (`HouseBackdropArt`), avec la même caméra que la scène. `House3DView` assemble le tout pour l'app (pas encore branchée à un écran).
- Pourquoi la 3D : une pièce qui se rallume est une vraie lampe qui s'allume et déborde sur le ponton, le rendu est celui du reste de la nouvelle DA, et on peut faire tourner la maison du doigt (`yaw`).
- Tout se pilote par `HouseLook` (éléments restaurés, étape 0 à 5, couleur de la perle en vitrine) : pièce endormie (pénombre, draps, toiles d'araignée) ou rallumée, porte clouée ou repeinte, lanterne, enseigne passée / « Maison Rose » / « Pearl Inc. », étage, façade repeinte, salon, aile du musée, tour.
- Point de vue : de trois quarts **depuis la gauche**, pour voir la porte, la lanterne et le ponton (les trois premières lettres se passent dehors). Les meubles sont rangés vers la droite de chaque pièce, la cloison cachant le fond à gauche.
- `PearlCore/House.swift` : seulement l'énumération `HouseFeature` pour l'instant (le portage de `house.ts` est au temps 2).
- Rendu sur le Mac, sans simulateur : `sh scripts/maison/rendus.sh` (outil `maison3d` du paquet `scripts/app-store-visuels/vitrine`) → **8 images dans `docs/maison/`** (tout endormi, trois premières lettres, à moitié restaurée, tout restauré, Pearl Inc., aile du musée, haute joaillerie, vue tournée).
- `swift test` (96 tests) vert ; l'app se construit pour le simulateur avec Xcode 27.2 (`BUILD SUCCEEDED`). Rien n'a changé dans `src/` (`npm test` et `npm run build` non relancés).

**Reste à faire**
- **Avis de Jules sur la maison**, puis temps 2 : portage de `house.ts`, onglet, lettres FR / EN adaptées (sans annoncer l'Atelier), récompenses en économie lente, parité, Duo, VoiceOver.
- La plus belle pièce en vitrine n'est qu'une perle de couleur : y mettre la photo de la vraie carte au temps 2.

**Fragile**
- **Jamais vu sur iPhone ni au simulateur** : seulement rendu sur le Mac. Fluidité à vérifier (≈ 400 petits volumes, jusqu'à 9 lampes à l'étape 5 ; si un iPhone ancien peine, fusionner les volumes ou réduire les lampes).
- L'ambiance (fin de journée, lagon turquoise) est un choix : une variante de nuit ou de plein jour reste possible, tout est en réglages.
- `scripts/app-store-visuels/vitrine/Package.swift` : les autres outils excluent `Art/House3D`.

---
## 2026-11-20 (idée : lagons en séries) · Jules · Claude Code · `main`

**Fait**
- Idée de Jules notée pour plus tard : **plusieurs lagons, chacun avec sa propre série de perles (comme les séries Pokémon) et ses propres trouvailles**. Dans `docs/a-faire.md` (n° 11) et dans la question « lagons » de `docs/ios-feuille-de-route.md` §4. Rien de décidé, rien codé.

**Reste à faire**
- Au moment du lot des lagons : trancher les questions listées dans `docs/a-faire.md` n° 11 (même huître partout, séries qui restent pêchables, garantie, collection par série), puis passer la décision dans `AGENTS.md` §6.

---
## 2026-11-19 (écrin suivant bloqué) · Jules · Claude Code · branche `jules/ecrin-suivant`

**Fait**
- Retour d'un joueur : après un écrin, impossible d'ouvrir le suivant sans relancer l'app. **Cause trouvée en lisant le code (pas reproduite)** : la carte du bijou ne passe à la suite que par le toucher bref de `CardTilt`, qui retenait le début de l'appui (`pressedAt`) jusqu'à `onEnded`. Un geste annulé par le système (SwiftUI n'appelle pas `onEnded`) laissait cet appui en place : chaque toucher suivant semblait trop long, et la carte restait là jusqu'au relancement. À la Pêche, un `onTapGesture` de secours autour de la carte masquait le défaut.
- `CardTilt` : chaque nouvel appui repart de zéro (repéré par `startLocation`), même si le précédent n'a pas fini. Profite aussi à la carte de la Pêche.
- Carte du bijou : toucher la consigne sous la carte passe aussi à l'écrin suivant, comme à la Pêche.
- Retour : **après une pub, l'huître se couche comme sur un Duo, sur un iPhone sans charnière.** La vue couchée ne vient que d'un état de charnière reçu d'iOS (`hingeDevice`). Soupçon (pas reproduit) : un état `.unknown` (angle 0) envoyé quand la vue change de hiérarchie, pris pour un Duo fermé. `HingeSource` ignore désormais les états `.unknown`. En attendant la mise à jour : Réglages → « Jouer avec la charnière » désactivé remet la vue normale.
- Retour : **un bijou d'écrin absent de la collection.** Pas de cause trouvée : la carte est enregistrée et sauvegardée avant le suspense (`recordEcrin`), avant qu'elle s'affiche. Seul un remplacement de la partie peut l'effacer (partie du compte reprise après un conflit, qui ne compte que les huîtres ouvertes puis l'heure ; changement de compte). Questions posées au testeur.
- Retour : **boutique, il faut toucher deux fois « Équiper », et certaines coquilles ne s'équipent pas** (avec toutes les coquilles, le bénitier restait impossible). Cause : l'aperçu 3D de chaque vignette (≈ 200 × 375 pt pour 124 pt de haut) est rogné à l'image mais pas au toucher, et recouvrait les boutons voisins et ceux du dessous. `.allowsHitTesting(false)` dessus, comme à la Pêche et aux Écrins.
- **Version 1.2.1 créée dans App Store Connect** (build 12, commit `93a10f1`, notes FR / EN « Corrections », sortie automatique après validation) mais **pas envoyée en revue** : Apple refuse un build fait avec Xcode bêta (`BUILD_XCODE_NOT_ALLOWED_FOR_APP_STORE_SUBMISSION`), et le Mac n'a que Xcode-beta 27.3 (`27C5035i`). Le build 12 reste valable pour TestFlight. Un brouillon de revue vide (`READY_FOR_REVIEW`) attend dans App Store Connect.
- **Fenêtre « Mise à jour disponible »** (AGENTS.md §6, 2026-11-20) : version en ligne lue au lancement (`Platform/AppUpdate.swift`, service de recherche d'Apple vérifié : il renvoie bien « 1.2 »), comparée par `isNewerVersion` (PearlCore, testée), fenêtre au moment calme dans `RootView`, textes FR / EN. Build OK, pas essayé au simulateur. **Pas dans le build 12** : elle partira avec le prochain build, et ne s'affichera qu'à partir de la version suivante (celle qui l'a ne peut annoncer que les versions d'après). Apple met parfois quelques heures à annoncer une nouvelle version.
- **Build 13** (commit `df222ef`, avec la fenêtre de mise à jour) **mis dans la 1.2.1 à la place du 12**, envoi en revue **refusé à nouveau** pour la même raison (SDK et Xcode bêta). Le build 11 (1.2) avait été fait avec un SDK définitif (`24A94232`), les builds 12 et 13 avec la bêta (`24C5049b`). **Pour envoyer la 1.2.1 : installer un Xcode définitif (ou RC), puis `VERSION=1.2.1 scripts/testflight.sh` (build 14), le mettre dans la 1.2.1 et envoyer en revue.** Notes FR / EN déjà en place.
- **Xcode 27.2 définitif installé** (`/Applications/Xcode.app`, `27B52`, SDK iOS 27.2) : **build 14** (commit `54a48ea`, même code que le 13) construit avec lui (`DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`), mis dans la 1.2.1, **version 1.2.1 envoyée en revue** (`WAITING_FOR_REVIEW`, 2026-11-20), sortie automatique après validation. Pour les prochains envois en revue, construire avec ce Xcode, pas avec Xcode-beta (que `xcode-select` ne désigne pas : passer `DEVELOPER_DIR`).

**Reste à faire**
- **Essayer sur iPhone** (TestFlight) : ouvrir 3 écrins d'affilée, en touchant la carte puis la consigne. Build vérifié pour le simulateur, pas lancé (simulateur instable depuis le 17).

---
## 2026-11-17 (pearl-inc.app refait) · Jules · Claude Code · branche `jules/site-refonte`

**Fait**
- **Nouvelle page d'accueil** (`site/index.html`, FR ; `site/en/index.html` régénéré) : une seule plongée dans le lagon. **Le prototype three.js (5 huîtres sur un Duo en 3D) est retiré** ; tout repose sur les objets 3D de l'app.
  1. **Ouverture** : titre géant, l'huître 3D de l'app posée sur le sable ; elle s'ouvre au fil du défilement (quatre temps du geste, jauge d'angle avec la zone fragile, halo, gerbe d'étincelles, carte de la perle dorée qui s'incline sous le pointeur).
  2. **À toi d'ouvrir** : la même huître, ouverte au pouce (ou à la souris, ou à la flèche du clavier) avec **les règles du jeu** recopiées de `src/tuning.ts` et `src/core/opening.ts` (résistance, pop, zone fragile à 380 °/s, lustre S à C, ouverture automatique à 115°) ; perle fêlée si on va trop vite, « Rejouer ».
  3. **Tirages** : un rang de 100 perles (ce que donnent cent huîtres en moyenne, arrondi ; la maudite à part, 1 sur 333), les neuf issues avec les probabilités du jeu, la garantie, deux frises de variantes.
  4. **Trouvailles** qui flottent, **poisson voleur** qui traverse et qu'on peut toucher (« Rattrapée au vol ! + 2 ✦ »).
  5. **Écrins** : l'écrin 3D de l'app (bleu nuit, diadème de légende) s'ouvre au défilement ; s'arrêter 0,9 s sur l'angle d'éclat (fixé à 82°, tolérance 6°) déclenche l'éclat parfait.
  6. **iPhone Duo** : l'écran intérieur se déplie, angle de charnière affiché ; tableau charnière / pouce.
  7. **Progression** (rangs, captures, missions, succès, coquilles, sauvegarde), puis **retour à la surface** : badge App Store et, sur ordinateur, QR code vers la fiche.
- **L'eau** : un calque WebGL fixe (`#water`) par-dessus les fonds des sections et sous le contenu : caustiques, rayons, poussières en suspension (dorées dans le salon des écrins), sol de sable en perspective sous l'huître. L'ambiance glisse d'une section à l'autre. Sans WebGL : les fonds CSS seuls. « Réduire les animations » : eau figée, pas de parallaxe ni d'étincelles.
- **`huitre3d`** (`scripts/app-store-visuels/vitrine`) : les scènes 3D de l'app (Oyster3DScene, Ecrin3DScene ; RealityKit) rendues **sur le Mac, sans simulateur** (fenêtre hors écran, fond noir puis blanc pour la transparence). Le paquet d'outils passe à macOS 15 minimum (`generateCylinder`). Le simulateur iOS 27.3 ne démarrait plus.
- Images dans `site/img/` (WebP, 3,4 Mo ; seules l'huître de l'ouverture et quelques photos se chargent d'emblée, le reste à la demande) : `scripts/site/rendus-3d.sh` (huître 21 images, perle fêlée 18, écrin 21), `scripts/site/images.sh` (photos de l'app, captures de `build/captures-app-store/`), `scripts/site/qr.swift` (QR code, relu par Vision avant d'être écrit).
- Pages d'aide et légales (`legal.css` + police des 10 pages) aux couleurs du lagon.
- Mesure inchangée : Vercel Analytics, événement « App Store » (`bouton` : menu, haut-de-page, essai, bas-de-page), bannière cookies et pixel X (`consent.js`), bannière Safari.

**Reste à faire**
- ~~Mettre en ligne~~ : **fait le 2026-11-18**, la 1.2 étant en vente sur l'App Store (fusion de la PR 2 dans `main`).
- **Essayer sur un vrai iPhone** (Safari iOS : geste du pouce dans « À toi d'ouvrir », fluidité de l'eau, barre d'adresse qui change la hauteur) et avec « Réduire les animations ». Vu seulement dans le navigateur de l'ordinateur, en largeurs 1024 et 375.
- `og.jpg` (aperçu des liens) est l'ancien : à refaire dans la nouvelle DA si besoin (`scripts/make-og.sh`).
- Les autres outils du paquet `vitrine` (`art`, `scenes`, `vitrine`) n'ont pas été recompilés depuis le passage à macOS 15.

**Fragile**
- Les chiffres de la page (probabilités, rang de 100 perles, 41 succès, 1 écrin toutes les 12 huîtres, rangs) et **les réglages du geste** (`TUN` et `GLINT` dans le script de la page) sont recopiés à la main : à reprendre si `src/tuning.ts` ou l'équilibrage changent.
- `huitre3d` compile des copies de `Oyster3DView.swift` et `Ecrin3DView.swift` (générées par le script) : si une scène change de forme, `rendus-3d.sh` peut casser à l'étape 1.
- Calques : une section ne doit pas créer de pile (ni `z-index` ni `transform` sur elle), sinon l'eau passe devant son contenu.

---
## 2026-11-17 (parcours Duo essayé au simulateur) · Jules · Claude Code · branche `jules/essai-assets-bijoux`

**Fait**
- **Parcours « charnière ou pouce » essayé à l'écran**, sur l'iPhone 17 simulé avec la charnière simulée (`-SimulatedHinge -SimulatedFold -SimulatedHingeStart 180` : ce dernier, nouveau, lance l'app « téléphone déjà ouvert »), partie d'après-tutoriel. Vu : les deux boutons au lancement ouvert ; « Jouer avec la charnière » → consigne « Referme le téléphone, puis ouvre-le », armement, ouverture et carte « Referme le téléphone pour l'huître suivante » ; « Rester ouvert, jouer au pouce » → huître classique, carte « Touche la carte », refermer la charnière ne fait plus rien ; le premier geste au pouce vaut choix ; la relance d'après-tutoriel et son « Non merci » ; la ligne « Jouer avec la charnière » dans les Réglages.
- **Défauts trouvés par l'essai, corrigés** :
  - Sur l'écran intérieur, l'huître restait dessinée à plat même en mode pouce (rien ne bougeait sous le doigt) : en mode pouce, l'huître et l'écrin reprennent la vue de l'iPhone classique (`GameModel.poseFoldX / poseFoldY`) ; et sur le pli, une huître ouverte au pouce passe en vue classique le temps de cette huître (`openingByThumb`).
  - Hors tutoriel, choisir le pouce affichait aussitôt la relance « Essayer la charnière » : elle ne sert plus qu'à qui a choisi le pouce pendant le tutoriel.
  - Boutons du choix tronqués à côté du pli (« Rester o… ») : leur texte passe à la ligne.
  - Le pictogramme « referme le téléphone » dépassait derrière le panneau de choix : masqué tant que le panneau est là.
  - L'interrupteur « Vibrations » avait perdu sa couleur dorée (le nouveau réglage s'était glissé avant son `.tint`).
- **Perles qui traversaient le couvercle fermé** (retour de Jules, build 10, comme les trouvailles le 2026-11-16) : dans l'huître 3D au pouce, la perle (agrandie × 1,3, posée 1,2 rayon au-dessus du fond, inclinée vers la caméra) est plus haute que la coquille fermée dès la perle dorée. Elle est maintenant **réduite pour tenir sous le couvercle tant qu'il est bas**, posée au fond, et reprend sa taille à mesure qu'il se lève (`Oyster3DScene.pearlRest`, calcul d'après le dessous du couvercle au-dessus du haut de la perle, marge 0,012) ; au-delà de 90°, toujours pleine taille. Une perle blanche est à pleine taille dès ≈ 5°, une géante vers 60°. Vu au simulateur (iPhone 17, perle géante, huître et bénitier, couvercle figé à 0, 10, 25, 30, 45, 60°) : rien ne dépasse, la perle apparaît sous le couvercle. **Pas dans le build 10.**
- **Écrin du Duo agrandi** (demande de Jules) : vu de dessus, il prend presque tout l'écran extérieur, et garde la même taille ouvert (plateau sur la moitié droite, couvercle à plat sur la gauche, sa charnière sur le pli) : `EcrinView.duoWidth`. La vue 3D du Duo est resserrée autour de l'écrin (`Ecrin3DView.viewSpan(_:)` : 1,8 sur le pli, 1,2 fermé, 3,2 au pouce comme avant), sinon elle aurait fait ≈ 5 000 px de côté. Vu au Duo simulé, fermé et ouvert.
- **Étincelles de l'écrin à côté du bijou sur le Duo ouvert**, trouvé en vérifiant : elles suivaient `ARView.project`, qui ne suit pas tout de suite le changement de taille de la vue entre l'écran extérieur et le pli. Les points sont maintenant projetés à la main avec la caméra et le côté voulus (`Ecrin3DScene.anchors(side:origin:)`). Vu au Duo simulé ouvert ; **pas revu au pouce sur iPhone classique**, qui passe par le même calcul.
- **Captures iPhone Duo faites et placées sur la 1.2** (emplacement « iPhone Duo », `IPHONE_DUO_PROFILE`, 5 par langue, 2853 × 2007 ; `docs/app-store/visuels/{fr,en}/duo/`, gabarit `scripts/app-store-visuels/duo.html`, `render-duo.sh`) : l'huître qui s'ouvre sur le pli, la carte et « Referme-le : huître suivante », l'écrin fermé (écran extérieur) puis ouvert sur le pli, la carte du diadème de rubis Aurore, la collection. Vraies captures du Duo simulé iOS 27.3, en français puis en anglais (`-AppleLanguages "(en)"`), partie vitrine (`seed.py golden lagon 10 1240 3 rubis:aurore`). Le simulateur marche quand Jules le démarre par le panneau de simulateur de Claude (panneau attaché ; `--display=3` intérieur, `--display=1` extérieur) ; Jules plie le téléphone dans le panneau pendant une rafale de captures. Outils de test (Debug) ajoutés : `-NoLogin` (le jeu sans connexion, partie locale) et `-StartTab ecrins | collection | shop`. Les 10 captures iPhone de la 1.2 n'ont pas bougé.
- `npm test` (176), `npm run build`, `swift test` (95) passent.
- **Build 11 (version 1.2) envoyé sur TestFlight** (`VERSION=1.2 scripts/testflight.sh`, commit `e05b1ba` : perles sous le couvercle, écrin du Duo agrandi) : traité par Apple (valide), **rattaché à la version 1.2 à la place du build 10**. Il arrive seul aux groupes internes MJH et Amis. Mêmes avertissements sans gravité qu'au build 10 (pas de dSYM pour les bibliothèques de Google).
- **Build 10 (version 1.2) envoyé sur TestFlight** (`VERSION=1.2 scripts/testflight.sh`, commit `5b39e7d`) : traité par Apple à 10 h 42, en test chez les groupes internes MJH et Amis. Avertissements sans gravité à l'envoi : pas de dSYM pour les bibliothèques de Google (pubs).
- **Fiche 1.2 revue** (`docs/app-store/fiche.md` §1 bis) : trouvailles en photo dans les nouveautés, choix « charnière ou pouce » sur le Duo, « les chances et les prix ne changent pas » ; notes de revue réécrites (le « new look only » était faux) avec le choix du Duo et la demande d'avis (rien n'est donné en échange, règle 5.6.4). Pas encore collé dans App Store Connect.
- **Version 1.2 créée dans App Store Connect** (API, publication manuelle, copyright « 2026 Mathys Hosin ») : elle a repris de la 1.1 la description, les mots-clés, le texte promotionnel, les nouveautés **de la 1.1** et les 10 captures par langue. Puis, par l'API : texte promotionnel et nouveautés 1.2 FR / EN collés, notes de revue mises à jour (paragraphes « iPhone Duo » et 1.2 ; les notes de Jules gardées, « New in 1.1 » devenu « Since 1.1 », 3 697 / 4 000), **build 10 rattaché**. Puis **captures remplacées** par l'API : les 10 de la 1.1 retirées de la 1.2 (la 1.1 en ligne garde les siennes), les 10 nouveaux visuels envoyés par langue dans l'ordre 01 → 10 (copies 1206 × 2622 des 1320 × 2868, emplacement « iPhone avec Dynamic Island » comme la 1.1), tous traités par Apple. Rien de soumis.
- **Bannières d'en-tête et de résultats de recherche refaites dans la nouvelle DA** (`docs/app-store/visuels/{fr,en}/bannieres/`, `scripts/app-store-visuels/render-bannieres.sh` réécrit) : le lagon de l'app dessiné en paysage (`vitrine`, cible `art`, mode `banniere`), l'huître 3D ouverte sur une perle dorée **détourée d'après deux captures** du simulateur, fond noir puis fond blanc (nouveau réglage de test `LagoonStyle` = `noir` | `blanc` dans `LagoonArt`), lumière dorée, étincelles et perles en photo autour. En-tête 3840 × 1646 sans texte (la même en FR et EN) ; recherche 3840 × 2560 avec « Conçu pour iPhone Duo · Ouvre l'huître. Trouve la perle rare. · 7 perles · 25 trouvailles » (EN : « Designed for iPhone Duo · Open the oyster. Find the rare pearl. · 7 pearls · 25 finds »). Tout l'essentiel dans les zones sûres d'Apple. **Envoyées sur la version 1.2** (bibliothèque de ressources d'App Store Connect, par l'API) : en-tête ajouté (il n'y en avait pas), l'ancienne bannière de recherche (le Duo en 2D) retirée de la 1.2 ; la 1.1 en ligne garde la sienne.

**Reste à faire**
- **Pas essayé** : la bulle du tutoriel qui pose la question sur la toute première huître (il faut une partie neuve, donc un nouveau compte invité) ; l'interrupteur des Réglages au toucher (le simulateur ne bascule aucun interrupteur, « Sons » compris : on l'a vu affiché, il appelle la même fonction que les boutons) ; l'écrin en mode pouce ; le paysage ; un vrai iPhone Duo.
- Demande d'avis App Store : pas vue à l'écran (30 huîtres et 3 jours ; `Reviews.noteDay` compte bien les jours, 2 au simulateur).
- **Version 1.2 envoyée en revue par Jules** (build 11, « En attente de revue » dans App Store Connect, 2026-11-17). Reste : suivre la réponse d'Apple, puis publier la 1.2 (la 1.1 reste en ligne d'ici là).

**Fragile**
- Le simulateur iPhone Duo **iOS 27.1** (`CC943AE1…`) n'allume que son écran extérieur ; celui en **iOS 27.3** (`DE0C0488…`) affiche aussi l'écran intérieur et fait tourner l'app, à condition d'être démarré par le panneau de simulateur de Claude ; `identityservicesd` y plante en boucle (sans effet sur le jeu). Ne jamais éteindre un écran avec `simctl io … screenConfig power off` : l'accueil du simulateur plante. Un seul simulateur allumé à la fois (`xcrun simctl shutdown all` avant d'en démarrer un). L'outil de toucher de Claude n'agit pas sur le Duo : pour essayer le parcours, prendre un iPhone classique simulé avec la charnière simulée. Sa moitié d'écran « à côté du pli » (201 pt) est plus étroite que celle d'un vrai Duo : les panneaux y paraissent serrés.
- Le curseur de charnière simulée recouvre le premier bouton du panneau de choix (outil de test seulement).
- Commité et poussé le 2026-11-17 sur `jules/essai-assets-bijoux` (pas fusionné dans `main`). Les quatre vidéos `docs/lancement/*.mp4` (231 Mo) restent hors du dépôt.

---
## 2026-11-16 (trouvaille dans la valve, visuels en cours) · Jules · Claude Code · branche `jules/essai-assets-bijoux`

**Fait**
- **Trouvaille dans la valve de l'huître 3D** (`Oyster3DView` reçoit `findId`, `FishingView` le lui passe) : la photo de la trouvaille est posée sur un carré tourné vers la caméra, comme la perle (carré d'une demi-valve, posé plus haut qu'une perle, ombre sur le voile) ; cachée comme la perle sur le pli du Duo avant la révélation. L'app compile pour le simulateur. **Pas vue à l'écran** : le simulateur ne démarre pas (voir Fragile).
- Découpe des trouvailles : liseré noir du bord rogné (`@f` dans `scripts/decoupe-planche.py`), les 25 photos refaites.
- Vu dans l'app le 2026-11-10 (iPhone 18 Pro, avant la valve) : carte de révélation, volet Trouvailles de la collection et carte agrandie affichent les photos.
- **Visuels App Store, nouvelle série commencée** (`scripts/app-store-visuels/index.html`, `render.sh`, cible `art`) : les trois premiers écrans se suivent (lagon du jeu rendu sur trois écrans de large, « Ouvre l'huître » → « Trouve la perle rare » → « Complète ta collection », fil de perles de la plus commune à la maudite avec leurs chances) ; écrans 4 à 10 sur une teinte continue, avec un objet à cheval sur chaque bord ; les trouvailles flottantes sont les photos (la cible `art` rend les 25). Ordre : ouvre, perle rare, collection, geste, perle maudite, écrins, bijoux, trouvailles, coquilles, progression.

- **Vue au simulateur (iPhone 17)** : la trouvaille dans la valve, agrandie (carré de 0,6 valve). Défaut trouvé et corrigé : huître fermée, l'objet traversait le couvercle ; il grandit maintenant avec l'ouverture (pleine taille à 55°). Ouverture au pouce jusqu'à la carte : pas de défaut.
- **iPhone Duo : charnière ou pouce** (AGENTS.md §6, 2026-11-16) : `GameModel` (`hingeDevice`, `hingePlay`, `chooseDuoPlay`, `showsDuoChoice`, `showsDuoTip`), `Features/DuoPlayChoice.swift`, bulle du tutoriel, réglage « Jouer avec la charnière ». `hasHinge` veut maintenant dire « la charnière joue » (Duo et réglage allumé) : les vues n'ont pas changé.
- **Demande d'avis App Store** (§6, 2026-11-16) : `APP_REVIEW`, `ReviewPrompt.shouldAsk` (3 tests), `Platform/Reviews.swift`, appel dans `nextOyster()`, ligne « Noter Pearl Inc. » dans les Réglages (identifiant de l'app 6822782842). 8 textes ajoutés à `Localizable.xcstrings` avec leur anglais. `npm run ios:export` relancé.
- `npm test` (176) et `swift test` (95) passent.

- **Visuels App Store refaits, 10 en français et 10 en anglais** (2026-11-17, `docs/app-store/visuels/{fr,en}`, 1320 × 2868, JPEG RVB ; aperçus bord à bord dans `apercu-fr.jpg` et `apercu-en.jpg`). Ordre : ouvre, perle rare, collection, geste, perle maudite, écrins, bijoux, trouvailles, coquilles, progression. Les trois premiers se suivent (lagon continu, fil de perles avec leurs chances) ; les suivants sont reliés par une teinte continue et un objet à cheval. En-têtes réécrits (« Trop vite ? Elle se fêle. », « Et parfois… un canard. » / « Sometimes… a duck. »). L'écran 8 montre l'huître ouverte sur un canard.
- **Captures de l'app** (iPhone 17 au simulateur, sans panneau) dans `build/captures-app-store/` (hors du dépôt, mais durable) : `hero-golden-34` (huître à 70°, `-StoreShot`), `raw_golden_open`, `raw_cursed_card`, `raw_collection` (6 / 7, case « ? »), `raw_progress`, `raw_ecrin_glint` (variante Aurore, trouvée en montant par paliers de 10°), `raw_jewel_card`, `raw_find_valve`, `raw_benitier_glow`, `raw_or_glow`, et leurs versions `_en` (`-AppleLanguages "(en)"`). Pour refaire les visuels : `sh scripts/app-store-visuels/render.sh build/captures-app-store`.

**Reste à faire**
- Visuels : la carte de la perle maudite affiche un **lustre C** (au simulateur, le geste simulé est toujours jugé irrégulier) ; à reprendre sur un vrai iPhone si on veut une meilleure note. Pas encore téléversés dans App Store Connect.
- Parcours Duo : essayé le 2026-11-17 (entrée ci-dessus). Demande d'avis : toujours pas vue à l'écran.

**Fragile**
- Simulateur : fenêtres « identityservicesd a quitté de manière imprévue » au démarrage. Ce n'est pas l'app (service d'Apple de l'environnement iOS 27.3 bêta, sans effet sur le jeu). Le simulateur tombait pour de bon quand le Mac (8 Go) avait son swap presque plein (Chrome, Teams, Word, Outlook, Acrobat ouverts) et que le panneau de simulateur de Claude était attaché : fermer ces applis, piloter sans panneau (`xcrun simctl boot / install / launch`, `xcrun simctl io <udid> screenshot`).
- **Construire pour le simulateur avec la signature normale** (ne pas passer `CODE_SIGNING_ALLOWED=NO`) : sans signature, l'app n'a pas accès au trousseau, la session Supabase n'est pas gardée et l'écran de connexion revient à chaque lancement (chaque « Jouer sans compte » crée alors un compte invité de plus).
- Réglage de test `OysterTestAngle` (couvercle figé) : le retirer après usage (`xcrun simctl spawn <udid> defaults delete app.pearlinc.PearlInc OysterTestAngle`), sinon l'huître paraît déjà ouverte, tutoriel compris.

---
## 2026-11-10 (trouvailles en photo) · Jules · Claude Code · branche `jules/essai-assets-bijoux`

**Demande de Jules** : les 25 trouvailles dans la nouvelle DA (photo), comme les perles et les bijoux, toutes à la même taille à l'œil.

**Fait**
- **25 trouvailles en photo** (`ios/PearlInc/Art/FindPhotos/find-<id>.png`, 512 px, fond transparent, 3,9 Mo en tout) : 3 planches Kling 3.0 Omni générées par Jules sur kling.ai (12 crédits ; le compte relié à Claude Code était à 0 crédit) d'après les planches des dessins actuels (`scripts/trouvailles-planches/ref-N.png`). Kling a rendu des planches 3:4 sans grille : la case de chaque objet est repérée à la main (`cases-N.json`).
- `scripts/trouvailles-planches/decoupe.sh` refait tout depuis les planches : retouches (accent du ticket « MANÉGE » → « MANÈGE », bouton noir effacé sous le champignon, sangle de l'aileron éclaircie, bout du manche de la fourchette arrondi, verre teinté posé dans les lunettes que Kling avait faites sans verre, rubans de la bouteille raccourcis), découpe, écriture dans `FindPhotos`. Une seule tong gardée sur les deux ; dentier de la planche 3, nain de la planche 1 ; une tête de requin en trop ignorée. `LISEZMOI.md` : consignes Kling et mode d'emploi ; `apercu.png` : les 25 à la taille de la carte.
- `scripts/decoupe-planche.py` : `@p` (objet plein : ses parties sombres restent opaques), `@t` (plein sauf ses vrais trous : anneau, anse, clé), `@e` (taille équilibrée : un objet compact, ballon ou pièce, occupe 72 % du carré au lieu de 88 %, pour ne pas paraître plus gros qu'un objet allongé).
- `FindArt.draw` : prend `find-<id>.png` s'il est dans le bundle, sinon le dessin par code ; `-FindDrawn` force le dessin. Visuels App Store : `FindPhotos` exclu de la cible `art` et copié par `render.sh`.
- Vérifié : l'app compile pour le simulateur et son bundle contient les 25 photos ; les 25 rendues par `FindArt` (code de l'app, sur Mac) à la taille de la carte ; `npm test` et `npm run build` passent. Essayé puis retiré : les trouvailles modélisées en 3D par code (SceneKit), trop « jouet ».

**Reste à faire**
- **Pas vu dans l'app** : au simulateur, l'app s'arrête à l'écran de connexion (« Jouer sans compte » crée un compte invité sur Supabase, pas fait par Claude). À regarder : carte de révélation, collection, huître 2D ; la partie de démonstration posée cache un cadenas (`seed.py find:cadenas`).
- Huître 3D : une trouvaille n'apparaît pas dans la valve (`Oyster3DView` ne reçoit que la perle), seulement sur la carte.
- Visuel App Store 08 à refaire avec les photos (`render.sh`).
- Les planches sont les copies 1507 × 2000 passées par la conversation : avec les originaux 4K de Kling, les photos seraient plus nettes sur la carte agrandie (cases et retouches à remettre à l'échelle).

**Fragile**
- Écarts avec les textes : la bouteille a son message attaché dehors (la carte dit « dedans ») ; la fourchette a trois dents et un manche court ; le jeton reste sur « 9 » (le compte à rebours du dessin ne tourne plus) ; l'anneau n'a plus son inscription qui apparaît et s'efface.
- Clins d'œil : en photo, le cube, le champignon et le ballon ressemblent davantage aux objets réels qu'en dessin. Toujours aucun nom d'œuvre ni de marque, mais à regarder avant l'envoi en revue.
- Pas d'ombre de contact sous les photos. `@t` prend pour un trou toute zone fermée de noir pur d'au moins 9 px.

---
## 2026-11-07 (fiche 1.2) · Jules · Claude Code · branche `jules/essai-assets-bijoux`

**Décidé** : la nouvelle DA (photos + 3D) part dans la 1.2 (AGENTS.md §6). À montrer à Mathys avant l'envoi en revue.

**Fait**
- Boutique : les aperçus des coquilles sont en 3D (`Oyster3DView` fermée, même cadrage qu'à la Pêche) ; `-Oyster2D` remet le dessin. Vu au simulateur : les 4 coquilles en 3D.
- `docs/app-store/fiche.md` §1 bis : texte promotionnel, nouveautés 1.2 FR / EN, paragraphe des notes de revue. Pas encore dans App Store Connect (la version 1.2 n'y est pas créée).
- Visuels : la cible `art` de `vitrine/` recompile sur Mac (dossiers 3D et photos exclus, `UIImage` → `NSImage`) ; `render.sh` copie les photos à côté de l'exécutable : perles et bijoux des visuels sortent en photo.

- **Captures de la fiche refaites dans la nouvelle DA**, FR et EN (iPhone 18 Pro au simulateur, partie vitrine de `seed.py`), dont le héros du visuel 1 (capture 3D, que `render.sh` prend à la place du dessin de `art` si `hero-golden-34.png` est dans le dossier des captures). Deux options de lancement pour ça : `-NoSound` (pas d'audio : au simulateur, `AVAudioEngine` plantait au lancement quand le Mac était chargé) et `-StoreShot` (cache barre du haut, onglets et objectif, pour les plans sans interface). Les 20 visuels sont dans `docs/app-store/visuels/{fr,en}` ; captures brutes gardées hors du dépôt.

**Reste à faire**
- Montrer les visuels et la boutique à Mathys ; créer la version 1.2 dans App Store Connect, y coller §1 bis et téléverser les visuels (pas fait : attend le feu vert).
- Fusion du travail 3D du Duo (session « Assets et optimisation iPhone Duo », pas commité) : la ligne Duo des nouveautés en dépend.

**Fragile**
- `vitrine/Package.swift`, `FishingView.swift` et les fichiers 3D sont aussi modifiés par la session Duo : commiter ensemble.
- Au simulateur chargé, le pouce simulé trop rapide fêle la perle (vitesse gonflée) : glisser en 7 s, ou figer l'angle avec `OysterTestAngle`.

---
## 2026-11-07 · Jules · Claude Code · branche `jules/essai-assets-bijoux`

**Fait**
- **Clé d'API App Store Connect** (équipe, rôle Admin, nom « Jul », Key ID `2BH29LC72C`), créée depuis le compte de Mathys. Le fichier `.p8` est dans `~/.appstoreconnect/private_keys/` sur le Mac de Jules, hors du dépôt ; il ne se retélécharge pas.
- `scripts/asc.mjs` : jeton signé (ES256, crypto de Node, sans dépendance) et `asc(path, init)` pour appeler l'API ; en ligne de commande, affiche la réponse.
- `scripts/testflight.sh` : numéro de build = le plus haut déjà envoyé + 1 (lu par l'API, le projet Xcode n'est pas modifié), archive Release, export signé par la clé (signature automatique, certificat de distribution géré par Apple), envoi. Les groupes MJH et Amis sont internes et reçoivent tous les builds : rien à affecter. `--local` s'arrête au `.ipa` dans `build/testflight/`. `VERSION=1.2` choisit une autre version que celle du projet ; le script s'arrête avant de compiler si la version est déjà validée par Apple (la 1.1 l'est : premier envoi refusé, « train 1.1 fermé »).

**Fragile**
- Le script envoie ce qu'il y a sur le disque, branche et modifications non commitées comprises (il prévient). Envoyer depuis `main` sauf essai voulu.
- Le numéro de build du projet (`CURRENT_PROJECT_VERSION`) reste à 8 : c'est l'API qui fait foi.

---
## 2026-11-06 (essai assets bijoux) · Jules · Claude Code · branche `jules/essai-assets-bijoux`

**Essai, pas une décision** : des photos générées à la place du dessin par code vont contre le §6 (« tout en code », « pas d'assets graphiques »). À montrer à Mathys avant toute fusion.

**Fait**
- **15 bijoux au saphir en photo** (`ios/PearlInc/Art/JewelPhotos/jewel-saphir-<type>-<style>.png`, 512 px, fond transparent) : planche de référence n° 11 de Jules refaite dans Kling (modèle Nano Banana Pro, 35 crédits : trop cher, Kling 3.0 Omni à 4 crédits pour la suite), découpée en grille et détourée par la luminosité (fond noir pur → transparent ; Vision perdait les brins de chaîne trop fins).
- `JewelArt.draw` affiche la photo `jewel-<rareté>-<type>-<style>` si elle existe et si le bijou est dans le métal par défaut de sa rareté (or blanc pour le saphir), sinon le dessin habituel. `-JewelDrawn` force le dessin. `Canvas2D.drawImage` ajouté.
- **14 bijoux à l’émeraude en or jaune** : la planche saphir donnée comme modèle à Kling 3.0 Omni (4 crédits, consigne « change seulement la pierre et le métal ») ; même mise en page, découpe propre. L’étoile de mer est restée en or blanc : écartée (dessinée). Les chaînes des pendentifs sont restées argentées. Découpe : `scripts/decoupe-planche.py` (luminosité + ouverture morphologique contre les points clairs isolés du fond).
- **14 bijoux au rubis en or rose et 15 au diamant en platine**, même méthode (2 × 4 crédits). Étoile de mer au rubis restée en or blanc : écartée. Rubis un peu framboise, diamants un peu laiteux (moins de feu que les saphirs) ; fermoir du tennis et bélière du pendentif cœur au rubis restés argentés. Pas vu en jeu : la partie de test n’a ni rubis ni diamant dans son métal par défaut (même chemin de code que saphir et émeraude). Nouvelles options du script : `@l` / `@r` rognent le bord gauche / droit d’une case.
- **33 bijoux en or** (11 modèles × or jaune, or rose, or blanc), une planche Kling 3.0 (4 crédits). Une photo par métal : le nom prend la couleur du métal en suffixe (`jewel-or-…-e9b19a`), sans suffixe pour le métal par défaut de la rareté. La planche gardait ses cadres : le script accepte maintenant une liste de cases en JSON, calcule le noir du fond sur le bord de chaque case et prend la taille du nettoyage des poussières en argument. Vu en jeu : pendentif coquillage en or jaune.
- **22 bijoux en argent** sans nouvelle image : les modèles de l’argent sont ceux de l’or, la photo en or blanc sert pour l’argent 925 et celle en or jaune pour le vermeil (copies, 0 crédit). **18 bijoux à perles** (6 modèles × or jaune, or blanc, or rose), une planche Kling 3.0 (4 crédits) ; nouvelle option `@c` du script : efface les coins d’une case (restes des coins arrondis des cadres). Vus en jeu : broche libellule en argent, collier de perles.
- **Le reste des bijoux** (7 planches Kling 3.0, 28 crédits, plus 16 crédits perdus : 4 planches lancées avec la planche saphir comme modèle ont recopié la planche au lieu de suivre la consigne) :
  - **métaux secondaires** : saphir en or jaune, diamant en or rose, émeraude en or blanc, rubis en or jaune et en or blanc ; une copie de la photo par défaut sert pour les métaux presque pareils (platine ≈ or blanc) ;
  - **fantaisie** en laiton et en argenté (strass), **diadèmes** (rubis, diamant, légende ; générés sans modèle, `text_to_image`), étoile de mer à l'émeraude, bague du toc « qui verdit » ;
  - **tailles de pierre du diamant** : bague solitaire émeraude / princesse / ovale / cœur, collier solitaire rond / poire / cœur. `JewelArt` cherche d'abord `…-<taille>`, puis la photo sans taille. Méthode qui marche pour une mise en page nouvelle : composer une planche de référence avec des photos déjà découpées (PIL), puis demander à Kling de la retoucher ;
  - **variantes Aurore / Nuit / Givre** sans image : la photo du bijou de base, teintée par filtres (`variantFilters` : saturation, couleur, luminosité ; `Canvas2D.drawImage` prend des filtres). Vu en jeu : puces au diamant en Nuit, pendentif cœur en strass.
- **Fin des bijoux** (6 planches Kling 3.0, 24 crédits) :
  - **toutes les tailles de pierre** de la bague et du collier solitaires, dans le métal par défaut : diamant (8 tailles), saphir, émeraude, rubis, fantaisie (celles de leur rareté). Méthode : Kling suit mal « change la taille » case par case (3 sur 9) ; j'ai donc collé la bonne pierre d'une photo sur l'autre (PIL, `scratchpad/transplant.py`), fait nettoyer la planche par Kling, puis recoloré les diamants obtenus en saphir, émeraude et rubis (une seule consigne par planche : ça, Kling le suit) ;
  - étoile de mer au rubis en or rose, bagues du toc « bonbon » et « fête foraine » ;
  - fleur et étoile au saphir en or jaune : les broches à l'émeraude, vert décalé vers le bleu par code (0 crédit, Kling les avait laissées vertes) ; tailles de la fantaisie argentée : copies des photos du diamant en platine.
- **Perles en photo** (`ios/PearlInc/Art/PearlPhotos/pearl-<perle>-<forme>.png`, 25 photos) : chaque perle dans chacune de ses formes (`SHAPE_WEIGHTS`). Blanche : une planche Kling 3.0 (cerclée et baroque refaites, la 1re version faisait des anneaux empilés et de la gelée) ; rosée et géante : la blanche teintée ou copiée (0 crédit) ; baroque : teintée lavande ; dorée et noire : recolorées par Kling (« change seulement la couleur ») ; maudite : la noire passée dans un dégradé bordeaux → cramoisi par code (la version de Kling sortait en néon de dessin animé). Les perles sombres ont l'intérieur rebouché (la découpe par luminosité les rendait transparentes au centre).
- **Toutes les variantes des perles** (145 photos, 26 Mo) : une photo par perle × forme × reflet (`pearl-<perle>-<forme>-<reflet>`, 113 combinaisons de `SHAPE_WEIGHTS` × `OVERTONE_WEIGHTS`, cœur compris), plus la photo de chaque forme sans reflet pour l'encyclopédie. **Marque en cœur** : une photo par perle et par reflet (forme « coeur »), plus de dessin. 5 planches Kling 3.0 (20 crédits) : cœurs (5 sur 7 réussis ; noire et baroque faites par code depuis le cœur blanc), arc-en-ciel, bleuté, aubergine, cuivré (cases réussies gardées : surtout les perles noires). Le reste par code (`scratchpad/soft.py`, `strong.py`) : reflet par défaut = copie, crème / rose / lavande = teinte, argenté = désaturé, arc-en-ciel = bandes de couleur dans les tons moyens, noire bleutée / cuivrée = dégradé sur la luminosité, maudite aubergine = teinte décalée.
- `PearlArt.paint` cherche `pearl-<perle>-<forme>-<reflet>` (pas de teinte ajoutée), sinon la photo de la forme teintée par le reflet. Marques lunaire / étoilée / jumelle et fêlure restent dessinées par-dessus. Encyclopédie (perle sans traits) : forme ronde, baroque pour la baroque, presque ronde pour la maudite. `-PearlDrawn` force le dessin. Vu en jeu : encyclopédie, liste (cœurs, baroque arc-en-ciel), carte agrandie (baroque reflet lavande, noire ronde vert paon étoilée).
- **Écrin en 3D** (`ios/PearlInc/Art/Ecrin3D/Ecrin3DView.swift`, iPhone classique, même principe que l'huître 3D) : étui RealityKit construit par code, base et couvercle en cuir (grain calculé, la couleur tirée pour chaque écrin), filets d'or sur la tranche, fermoir, dorures du dessus (double filet, fleurons, cartouche « Pearl Inc. »), plateau de velours, satin capitonné et écusson « Pearl Inc. / Perles fines » sous le couvercle. Le bijou (photo ou dessin) est rendu en image et couché sur le plateau, assombri tant que l'écrin est fermé. Même angle que le dessin 2D (couvercle = 0,64 × le geste) ; lueur, étincelles, fuite de lumière et gerbe d'étoiles restent dessinées par-dessus, aux points du modèle 3D. Caméra un peu plus loin que le 2D (moins de déformation quand le couvercle monte). `-Ecrin2D` remet le dessin ; le Duo garde l'écrin vu de dessus en 2D. Vu au simulateur : fermé, entrouvert (pendentif cœur saphir), ouvert (créoles rubis), éclat parfait avec variante Aurore (diadème), carte. 0 crédit.
- **Écrin 3D, retours de Jules** : (1) les diamants et les diadèmes paraissaient sombres : l'image du bijou sortait en alpha prémultiplié et RealityKit la reprémultipliait, ce qui noircissait tous les pixels semi-transparents (scintillements, chaînes fines, pavages ; 25 % des pixels d'un diadème contre 7 % pour des créoles). L'image est remise en alpha droit avant de devenir une texture (`straightAlpha`), et le voile « écrin fermé » de la scène 2D ne s'ajoute plus par-dessus la 3D (qui a déjà son ombre). (2) Taille par type sur le plateau (`EcrinArt.drawJewel`) : puces × 0,5, pendants × 0,68, bagues × 0,62, broches × 0,72, pendentifs × 0,85 ; créoles, colliers, bracelets et diadèmes inchangés. (3) Couvercle collé à la base, comme une charnière : pivot au ras de l'arête arrière, coins moins arrondis, une charnière en cuir (cylindre) le long du dos. Vu au simulateur : diadème en diamant, puces en diamant. 0 crédit.
- **Huître 3D, retours de Jules** (`Oyster3DView.swift`) : (1) **contour en arc de cercle** depuis la charnière, celui du dessin 2D (`ShellArt.outline` : cos^0,55, bosses de la graine), rien derrière la charnière (un dos y passait sous la valve du bas une fois le couvercle levé) ; creux de la valve du bas nul à la charnière, le plus profond à la perle ; caméra reculée (8,6) et visée sur la charnière pour garder la place du 2D. En changeant le sens de parcours du contour, les faces s'étaient retournées (huître éclairée par-dessous, très noire) : corrigé. (2) **Rendu choisi par Jules parmi quatre** (claire = l'ancien, sombre, lagon, rousse vernie) : **sombre** (brun foncé mat, bandes aux écarts du 2D, volants serrés), avec une 7e couche au sommet (« le haut est trop grand ») ; la **rousse vernie** est gardée dans `OysterStyle` pour un futur skin (`OysterStyle 2` dans les réglages de l'app, pas encore branchée sur un skin). (3) **Chaque huître a sa coquille** : la graine (numéro de série, comme en 2D) donne les bosses du contour, le décalage des volants, la teinte (plus ou moins rousse, plus ou moins claire) et le rang des couches grises ; les valves sont reconstruites à chaque huître. (4) **Nacre blanchie** (saturation 0,35, +8 % de clair, vernis gardé) : l'image générée était trop rose. (5) La coque extérieure de la valve du bas perçait la nacre près de la charnière : enfoncée de 0,05. Vu au simulateur : fermée (deux huîtres, teintes différentes), ouverte avec perle, huître vide, carte. 0 crédit.
- **Huître 3D : la perle de la carte dans la valve.** La bille unie teintée est remplacée par la perle telle que la carte la montre (photo de la forme et du reflet, marques, jumelle, fêlure), dessinée par `PearlArt` dans une image et posée sur un carré tourné vers la caméra (sans éclairage, comme le bijou dans l'écrin ; `Ecrin3DScene.straightAlpha` partagé). Retour de Jules : « je préfère voir ce qu'on va avoir directement dans l'huître ». `oyster3d-pearl.jpg` ne sert plus (laissé dans le projet). Vu au simulateur : baroque reflet lavande dans la valve, puis la même sur la carte. 0 crédit.
- **Huître 3D, suite des retours** : la perle dans la valve est **× 1,3** son rayon de jeu (Jules : « ça fait un peu vide » ; × 1,45 était un peu trop) ; **voile nacré** translucide autour de la perle, posé sur la nacre et suivant le creux (ivoire au centre, rosé au bord, dentelle claire ; forme tirée de la graine), avec **l'ombre de la perle dessinée dessus** : la perle elle-même est dessinée sans son ombre (`PearlArt.draw(…, shadow: false)`) pour qu'elles ne se chevauchent pas. **Nouvelle fêlure** (`PearlArt`, carte comprise) : trait brisé qui zigzague (crans tirés de la graine), ombre diffuse et liseré clair, à la place du trait noir ; vue sur une carte de la collection. Les perles paraissent sombres dans la valve parce que les **photos** sont sombres en leur milieu (perle blanche : ≈ 150 / 255 au centre, 230 sur le reflet) et la nacre autour est à 240 ; la 3D ne les assombrit pas (mesuré). Vu au simulateur : perle noire goutte reflet bleuté avec le voile et l'ombre, puis sa carte ; perle blanche fêlée. 0 crédit. Puis, **dans la valve seulement, la perle est éclaircie d'un cinquième** (second passage en `plusLighter` à 0,2 dans `pearlTexture`) : la carte ne change pas (choix de Jules). Vu au simulateur : perle sombre presque ronde, éclaircie, × 1,3.
- **Poisson voleur en photo** (`ios/PearlInc/Art/thief-fish.png`, 1024 px, fond transparent) : une image Kling 3.0 Omni (2 crédits) sur fond noir, détourée par la luminosité avec bouchage des trous (pupille, rayures bleu nuit) et une seule tache gardée (`scratchpad/fish/decoupe.py`, à verser dans `scripts/` si on recommence). `ThiefFishArt.drawFish` pose la photo (nez vers +x, bouche au bord droit) avec un léger tangage au rythme de la queue ; trajectoire, retournement, ombre, bulles, plouf et perle dans la bouche (× 0,75 de son rayon) inchangés ; l'ancien dessin par code est supprimé. Vu au simulateur avec `-AlwaysFishThief` : il file vers la gauche avec la perle baroque dans la bouche. Le poisson est orange à rayures bleu nuit cerclées de blanc, comme l'ancien dessin.
- **Skins en 3D** (`OysterStyle.forSkin`, un rendu par skin du catalogue) : **huître d'or** (or martelé, un peu métallique, nacre champagne), **Première marée** (sable et écume, nacre bleutée), **bénitier** (vrai bénitier, demande de Jules : 4 ou 5 grands plis arrondis qui rayonnent depuis la charnière et festonnent le bord, six rangs d'écailles concentriques dressées sur les crêtes, coquille épaisse de craie et de porcelaine, intérieur blanc, manteau bleu-vert rayé et tacheté d'« yeux » clairs à la place du voile, avec l'ombre de la perle ; éventail moins large qu'en 2D, il débordait de l'écran), et la **rousse vernie** gardée par Jules, pas encore au catalogue (`defaults write app.pearlinc.PearlInc OysterSkin rousse` pour la voir ; ce réglage montre n'importe quel skin sans le posséder). La forme (`ValveShape`) prend les plis (`ribs`, `ribPhase`, `ribRelief`), l'ouverture de l'éventail et le bombé ; la texture projetée couvre 1,8 unité en largeur (le bénitier est large). Le bénitier passe en 3D comme l'huître (`shows3D`). L'aperçu des skins dans la boutique reste le dessin 2D. Vu au simulateur : les quatre fermés, le bénitier ouvert avec une perle. 0 crédit.
- **Retours de Jules sur les skins** : (1) la fêlure dépassait d'une perle bouton (plus plate que son rayon) : marques et fêlure sont maintenant découpées par la photo (`clipToLayer`). (2) Le « quadrillage » sur le manteau du bénitier ouvert : RealityKit trame les surfaces semi-transparentes ; le manteau est rendu opaque et le voile posé 0,012 au-dessus de la nacre (il scintillait avec elle). (3) **Quatre bénitiers et quatre ors à trancher** (`defaults write app.pearlinc.PearlInc OysterVariant 1…4`, avec `OysterSkin benitier` ou `or`) : bénitiers craie (actuel) / Maxima (5 plis profonds, couches rousses, manteau bleu électrique) / corail (4 plis, coquille rosée à couches vert algue, manteau vert à liseré orangé) / porcelaine (5 plis très profonds et lisses, deux rangs d'écailles, vernie, manteau violet) ; ors martelé (actuel) / poli (plus métallique et lisse) / or et émail (une couche sur deux en émail bleu-vert) / or rose antique. Les variantes sont des jeux de réglages d'`OysterStyle` (`clamVariants`, `goldVariants`) ; le gagnant restera seul. Planches dans la conversation. 0 crédit.
- **Tranché par Jules** : l'or reste l'or martelé (les quatre ors retirés) ; le bénitier est refait **d'après deux photos de vraies valves** envoyées par Jules (Tridacna, vue de dessus) : un éventail compact et tout en rondeur (cardioïde douce, épaules rondes, rien derrière la charnière : un dos rond essayé entre-temps passait sous la valve du bas, Jules l'a écarté), cinq plis arrondis, et des **volants concentriques empilés** (neuf rangs à grosse lèvre, légèrement ondulés) parallèles au bord, beige mat taché de brun. Les lames dressées sur les crêtes, essayées d'après les photos de Wikimedia Commons, sont abandonnées. Vu au simulateur : fermé et entrouvert (manteau bleu, perle). 0 crédit. Deux retours de Jules ensuite : (1) couché à 180°, le couvercle était coupé net par le bord de la vue 3D (« la coquille passe à travers le fond ») : la vue fait maintenant 3 L × 5,6 L au lieu de 4,4 L, avec le champ de la caméra élargi d'autant (37,6°) et la visée remontée, pour une image identique et de la place derrière la charnière ; (2) la perle était coupée par le manteau du bénitier, qui bombe au milieu d'un pli : le carré incliné de la perle est posé sur la hauteur réelle de la surface à son emplacement (creux + pli + voile). Vu au simulateur : perle baroque entière sur le manteau, couvercle couché entier derrière la carte. Jules voyait encore la coquille « traverser le fond bleu » vers 100° et le couvercle « en morceaux » à 180° : selon la graine, le bord frisé du manteau s'arrêtait avant la charnière et un coin de porcelaine blanche apparaissait entre les deux ; le manteau dépasse maintenant la charnière et les côtés (le maillage le coupe). Nouveau réglage de test `OysterTestAngle` (`defaults write app.pearlinc.PearlInc OysterTestAngle 120`) : couvercle figé à cet angle, pour regarder la 3D posément (au simulateur, la carte arrive avant que la 3D rattrape). Vu figé à 97°, 120° et 180°. La pointe blanche qui restait à la charnière sous le couvercle levé (la pile des volants convergeait au sommet en une colonne) : Jules voulait en fait garder cette pointe ; ce qu'il montrait, c'est le V sombre que les creux des plis dessinaient en convergeant vers la charnière, sous le couvercle levé : sur le bénitier, les plis s'effacent avant la charnière (`ribRelief` en rho^2,4 au lieu de rho^1,3), la base du couvercle est lisse. Vu figé à 97°. Et ce que Jules montrait depuis le début : une bande de porcelaine blanche en arc le long de la charnière, entre le manteau et le couvercle, trouée au milieu par la pointe de la charnière. L'ovale du manteau était centré sur la perle et ne couvrait pas les coins près de la charnière ; il est maintenant centré plus en arrière (z = −0,3) et plus grand (0,72 de rayon) : il couvre toute la porcelaine jusqu'à la charnière et aux côtés, et ne laisse de marge de porcelaine que devant. Vu figé à 97° et 45°. **Annulé** : Jules trouve ça pire ; le manteau revient à l'ovale centré sur la perle (0,72 × 0,64). Compris avec quatre captures de l'ouverture : les deux valves ne se rejoignaient pas à la charnière. Le dessous du couvercle était bombé (dôme 0,1 − épaisseur 0,035), donc 0,065 au-dessus de la charnière, et on voyait entre les deux valves pendant toute l'ouverture (« l'arrière n'est pas relié », « passe à travers le fond bleu »). Le bénitier a maintenant une face intérieure plate qui part du niveau de la charnière : la valve est épaisse au sommet et fine au bord, comme une vraie, et les deux valves se touchent le long de la charnière. Vu figé à 80° et 130°.

**Reste à faire**
- Perles : pas vues sur la carte de révélation ni avec une fêlure. Géante = photos de la blanche (seule la taille change, comme le dessin). Inégal : les bleutés de Kling sur la perle noire sont très saturés, les arc-en-ciel par code moins fins que ceux de Kling ; la maudite aubergine cerclée vient d'une case inventée par Kling (plus violette que les deux autres).
- Restent dessinés : bague cœur et colliers ovale / cœur de la fantaisie en laiton (Kling les a laissés argentés). Une taille dans un métal secondaire prend la photo du solitaire de ce métal (pierre ovale ou ronde).
- Pas vus en jeu : diadèmes, légende, la plupart des tailles (vues : bague émeraude taille poire, bague bonbon du toc ; même chemin de code pour les autres). Bague marquise au diamant (et ses recolorations) : un vide autour de la pierre ; colliers ovale et coussin : la pierre touche à peine la chaîne.
- Huître 3D : pas vue sur iPhone ; le rendu « rousse vernie » n'est pas branché sur un skin ; la perle dans la valve est une image plate tournée vers la caméra (pas d'ombre portée ni de reflet du lagon dessus) ; `oyster3d-pearl.jpg` à retirer du projet Xcode ; la rousse vernie n'est pas au catalogue (`APP_SKINS`, prix et produit à décider) ; l'aperçu des skins en boutique reste en 2D ; le poisson en photo ne bat pas de la queue (il tangue seulement).
- Écrin 3D : pas vu sur iPhone (au simulateur, le rendu 3D traîne de plusieurs secondes, l'huître 3D aussi) ; la vague de lumière des écrins rares (tier ≥ 4) n'est pas refaite en 3D ; le satin éclairé tire vers le blanc.
- Ensuite (ordre de Jules) : les retours sur l'huître (demi-cercle, plus sombre, nacre moins vive, texture différente à chaque huître, poisson voleur et skins dans la nouvelle DA).

**Fragile**
- Photos et dessins se côtoient dans la collection : le contraste se voit tant que tout n'est pas refait.

---


## 2026-11-06 (essai huître 3D) · Jules · Claude Code · branche `jules/essai-huitre-3d`

**Essai, pas une décision** : la 3D et les images générées vont contre le §6 (« tout en code », « 3D hors V1 »). Branche à montrer à Mathys avant toute fusion. Aperçu : `docs/essai-huitre-3d.jpg` (fermée, entrouverte, ouverte).

**Fait**
- **L'huître en vrai volume au pouce** (`Art/Oyster3D/Oyster3DView.swift`, RealityKit, `ARView` sans AR sur fond transparent) : deux valves construites par code (contour en goutte, 13 volants, creux de la nacre, dôme à gradins du couvercle), le couvercle tourne sur sa charnière avec le même angle que le dessin 2D (aucune règle dans la vue). Lumière principale avec ombre, lumière d'appoint, lueur de la couleur de la perle dans l'entrebâillement. Perle : sphère en nacre grise teintée de sa couleur.
- **Nacre** : texture tirée d'une image générée (Higgsfield, `gpt_image_2_6` à partir de la référence de Jules), `oyster3d-nacre.jpg` ; la perle prend la même nacre en gris (`oyster3d-pearl.jpg`).
- **Coquille sculptée, sans image** (retour de Jules sur la 1re version : « on dirait du papier peint », les volants étaient peints sur une forme lisse). Le couvercle est fait de 6 lamelles empilées autour d'un sommet près de la charnière, chacune avec son bord ondulé et roulé en relief (`Lamellae`) ; le bord de la valve du bas en a 3. La couleur est calculée (`ShellTexture`) : pied sombre sous la couche du dessus, brun strié, bord clair, une couche sur deux plus grise.
- `FishingView` : lagon dessous, coquille 3D, puis reflets du lagon, halo de la révélation et poisson voleur devant. Le dessin 2D reste pour le Duo, l'écran extérieur et le bénitier ; `-Oyster2D` au lancement le remet partout.
- Les modèles 3D de Higgsfield n'ont pas servi : SAM 3D a échoué 4 fois (crédits rendus), `image_to_3d` coûte 20 à 30 crédits par valve.

**Pas fait / fragile**
- Vérifié au simulateur (iPhone 17 Pro) : fermée, entrouverte, ouverte, carte ; perles rosée et noire de la bonne couleur. **Une perle dorée est apparue noire** avec un reflet `sheen` sur le matériau, retiré depuis ; pas revérifié sur une dorée.
- Pas en 3D : formes des perles (goutte, baroque, jumelle, marques), fêlure, trouvailles (rien dans la valve), skins (huître d'or), tremblement des rares, bénitier, poses du Duo.
- Pas essayé sur un vrai iPhone (performances, batterie, chauffe). Les textures mettent ≈ 1 s à charger au lancement (l'huître n'apparaît pas tout de suite).

---

## 2026-11-06 (retours iPhone Duo) · Jules · Claude Code · branche `jules/duo-retours`

Premier retour d'un joueur sur un vrai iPhone Duo : « on ne peut jouer que dans un sens », « les sons et effets donnent l'impression de casser le téléphone », « on peut se spoiler la perle », « on navigue téléphone ouvert et on ne pense pas à le fermer ». Décision ajoutée en `AGENTS.md` §6.

**Fait**
- **Spoiler** (`OysterArt`) : sur le pli de l'écran intérieur, aucun couvercle ne cache la perle ; elle apparaissait dès qu'on entrouvrait le téléphone (40 % d'opacité à 60°) avec son halo plein dès 25°. Elle n'apparaît plus qu'à la révélation ; avant, seulement une lueur faible de sa couleur (comme l'entrebâillement au pouce). Plus de tremblement des perles rares sur le Duo (l'écran du téléphone semblait trembler, et ça trahissait la rareté).
- **Sons et vibrations à la charnière** (`GameModel.popFeedback`) : plus de crans de résistance (le téléphone a déjà sa propre résistance) ; le pop et la fêlure deviennent un « bloup » et deux notes douces (`APP_AUDIO.hingePop`, `hingeCrack` dans `src/tuning.ts`, exportés) avec une vibration « soft » au lieu du claquement rigide et de la triple alerte. Écrin compris. Au pouce, rien ne change.
- **Refermer le téléphone** : la règle ne change pas (choix de Jules) ; un petit téléphone animé qui se referme (`FoldHint`) s'affiche au-dessus de « Referme le téléphone, puis ouvre-le », à la Pêche et aux Écrins, tant que la charnière n'est pas armée.
- **Paysage sur l'écran intérieur** : `Info.plist` déclare portrait + paysage ; `Platform/Orientation.swift` (`OrientationDelegate`) ne permet le paysage que lorsqu'un pli est là (écran intérieur), portrait partout ailleurs (iPhone classique, écran extérieur). `HingeSource` lit aussi le pli horizontal (`foldY` dans `GameModel`). Huître : nouvelle pose `.foldAcross(y:)`, charnière sur le pli, couvercle à plat en haut, perle en bas. Écrin : la mise en page du pli vertical, tournée d'un quart de tour.

**Pas vérifié**
- Rien n'a été essayé sur un Duo ni au simulateur (choix de Jules : le simulateur du Duo sature le Mac). Seulement `npm test`, `npm run build`, `swift test` et la compilation de l'app.
- Paysage : on suppose que le portrait de l'écran intérieur = pli vertical (ce que lisait déjà `HingeSource`). Les fenêtres (carte, fête de niveau, panneaux) prennent toute la largeur en paysage et passent sur le pli ; le message sous l'huître peut toucher le bas de la valve. À regarder avec des testeurs équipés.
- Les deux nouveaux sons n'ont pas été écoutés.

---

## 2026-10-28 (lancement) · Jules · Claude Code · branche `jules/app-1.1-testflight`

La 1.1 est sur l'App Store. Communication de lancement : posts et vidéo.

**Fait**
- `docs/lancement/posts.md` : tweets FR / EN, post LinkedIn (FR + EN dessous, lien App Store en commentaire), idée de second post « rêve de gosse ». Lien App Store : `https://apps.apple.com/app/pearl-inc/id6822782842`.
- `docs/lancement/pearl-inc-lancement-{fr,en}.mp4` (et une version carrée 1080 × 1080, `-carre-`, même montage, `?format=carre`) : 35 s, 1080 × 1920, **60 i/s**, H.264 + AAC (X et LinkedIn). Accroche perle dorée (lente), trois cartes, perle maudite, huître sur iPhone Duo, écrin au pouce (éclat parfait, variante Aurore), **écrin sur iPhone Duo**, collection, fin App Store.
- Deuxième version, après le retour de Jules (« saccadé ») : les prises du simulateur tournaient à ≈ 20 i/s pour l'écrin et avaient des trous de 0,3 à 0,5 s au pop. Les ouvertures sont maintenant **dessinées image par image par le code de l'app** (`vitrine/`, cible `scenes`, avec `OpeningEngine` et `GlintEngine` : l'éclat parfait et la variante sont déclenchés par le vrai moteur), l'interface de l'app est **détourée des prises** (`frames ui` : les pixels immobiles d'une image à l'autre), et seules les cartes viennent des prises.
- `scripts/video-lancement/` : `make.sh` (tout enchaîne), `index.html` (montage), `render.mjs` (Chrome sans fenêtre), `frames.swift` (vidéo ↔ images, détourage, AVFoundation, pas de ffmpeg), `music.swift` (musique et sons générés par code, sans licence).
- iPhone Duo : le Duo 3D de pearl-inc.app, écrans intérieur et extérieur dessinés par l'app (poses `.fold` et `.cover`), l'angle de l'huître ou de l'écrin = l'angle du téléphone. Demandes de Jules : l'écran extérieur garde la coquille (ou l'écrin) **fermée et immobile pendant toute l'ouverture** (c'est le téléphone qui soulève le couvercle, jamais d'écran noir), l'intérieur s'allume en s'ouvrant ; l'écrin est agrandi sur les écrans du Duo (plus grand que dans l'app, qui lui garde de la place pour l'en-tête et les messages).
- **Dans l'app (lu dans le code, pas vérifié sur un vrai Duo)** : sur l'écran extérieur, la pose `.cover` dessine le couvercle qui se replie avec l'angle de la charnière (`OysterArt`, `lift = cos θ` ; `EcrinView`, `angle` quand il n'y a pas de pli), tant qu'iOS garde l'app sur cet écran. Un seul écran est allumé à la fois ; à décider : figer le couvercle fermé sur l'écran extérieur.

**Fragile / à savoir**
- Le simulateur du Duo + Device Hub saturent le Mac (8 Go) : le Duo a redémarré au dépliage. Choix de Jules : maquette 3D du site. Sur le Duo de la vidéo, pas de barre du haut ni d'onglets (seulement le dessin du jeu).
- Version anglaise : l'interface et les cartes de l'app sont en français (prises filmées en français). À refilmer en anglais pour une version 100 % anglaise.
- La musique n'a pas été écoutée par Claude (générée et mesurée seulement) : à écouter avant de poster.
- Les fenêtres des prises (interface, cartes) sont relevées à la main dans `make.sh` et `index.html` : à refaire si on refilme.
- Disque du Mac presque plein pendant le travail : le rendu écrit des JPEG et efface les images après l'encodage.

---

## 2026-10-28 (1.1, boutique) · Jules · Claude Code · branche `jules/app-1.1-testflight`

Demande de Jules avant la soumission : le ⓘ des probabilités aussi pour les huîtres, et les coquilles en premier dans la boutique. Décision ajoutée en `AGENTS.md` §6.

**Fait**
- `ShopView` : ordre coquilles → huîtres → écrins → poussière d'or ; probabilités des huîtres repliées derrière « Chaque huître est un tirage : voir les probabilités » (ⓘ, chevron), juste au-dessus des achats d'huîtres. Le bouton ⓘ est partagé avec les écrins (`OddsDisclosure`). Texte FR / EN (`Localizable.xcstrings`). Vérifié au simulateur (repli, dépli, ordre).
- **Build 8**. Le build 7 (correctif de la barre du haut) a été envoyé à App Store Connect avant ce changement : choisir le **8** pour la version 1.1.
- Capture pour la revue des achats d'écrins refaite avec la nouvelle boutique.

**À faire**
- App Store Connect (session expirée, Jules doit se reconnecter) : capture de revue sur les 2 achats d'écrins, build 8 sur la version 1.1, achats rattachés, phrase des probabilités dans les notes de revue (le ⓘ des huîtres), puis « Ajouter pour vérification » avec l'accord de Jules.

---

## 2026-10-28 (1.1, fiche App Store) · Jules · Claude Code · branche `jules/app-1.1-testflight`

Textes et visuels de la fiche App Store refaits pour la 1.1 (écrins), **mis en ligne dans App Store Connect**, et bug de la barre du haut corrigé, avant l'envoi à Apple.

**Fait**
- `docs/app-store/fiche.md` : fiche 1.1 FR / EN : sous-titre proposé « Huîtres, perles et bijoux » / « Oysters, pearls and jewels » (celui de la 1.0 reste noté), texte promotionnel (écrins), **nouveautés de la version**, mots-clés (écrin, joaillerie, diadème…), description complète (écrins, éclat parfait, variantes, garantie ★ au 21ᵉ écrin, niveaux et rangs, 41 succès, collection, sauvegarde sur le compte, tirages payants signalés). Achats : les 2 écrins ajoutés (FR / EN). Notes de revue : écrins, probabilités des bijoux, poisson voleur à 3 % de toutes les perles (le texte de la 1.0 disait 10 % des ◆). Chiffres vérifiés dans `catalog.json` ; longueurs comptées.
- **10 visuels** FR et EN (1320 × 2868), à la place des 8 de la 1.0 : huître, geste, perle maudite, **écrin sur l'éclat parfait (variante Aurore)**, **bijoux (diadème de rubis Aurore + bijoux dessinés)**, raretés, collection, trouvailles, coquilles, **progression (niveau 14, rangs, titre)**. Toutes les captures refaites au simulateur sur l'app 1.1 (barre du haut avec l'anneau de niveau, onglet Écrins).
- `scripts/app-store-visuels/` : `seed.py` écrit la partie vitrine sous toutes les clés de partie (une par compte depuis la 1.1) et la fait passer par `vitrine/` (paquet Swift sur PearlCore : succès, niveau, bijoux tirés par le vrai moteur, écrin posé avec son angle d'éclat et sa variante, aucune fenêtre au lancement). Le dessin haute définition (`art.swift`) devient la cible `art` du même paquet (lien vers `ios/PearlInc/Art`) : `JewelArt` a besoin de PearlCore. `render.sh` : 10 visuels.

- **App Store Connect** (version 1.1, par Chrome) : texte promotionnel, description, nouveautés et mots-clés en français et en anglais ; les 8 visuels de la 1.0 retirés (ils restent dans la bibliothèque de ressources) et les 10 nouveaux chargés, dans l'ordre, pour les deux langues (emplacement « iPhone avec Dynamic Island », 1206 × 2622 : copies réduites des 1320 × 2868). Apple refuse « ★ » dans la description (remplacé par « d'au moins une étoile ») et compte double les lettres accentuées des mots-clés (« gemme » retiré). Sous-titre « Trouve la perle rare » et notes de revue, déjà réglés par Jules, laissés tels quels.
- **Barre du haut** (`ResourceBar`) : la pastille des huîtres (minuteur compris) et celle de la poussière d'or gardent leur largeur sur une ligne ; espacements un peu réduits ; au-delà de 10 000 ✦, montant abrégé (« 12K », « 12 k »). Vérifié au simulateur : 9 999 ✦ et 12 345 ✦ avec le minuteur, en anglais et en français. Avant : « 1,34 / 5 » sur deux lignes en anglais.
- **Build 7** (correctif de la barre).

**À faire**
- Jules : archiver et envoyer le **build 7** (Xcode → Product → Archive), le choisir sur la page de la version 1.1 à la place du build 6, puis « Ajouter pour vérification ».
- Achats `app.pearlinc.ecrin.1` / `.5` : encore « Finaliser avant soumission » ; il leur manque **la capture pour la revue** (la Boutique avec les écrins, prise dans TestFlight pour voir les prix), puis les rattacher à la version 1.1.

**Fragile**
- Les captures des coquilles servent aux deux langues (pas de texte, seulement « 1 240 » dans la barre).
- Simulateur : l'audio s'y bloque parfois (« coreaudio… deadlocked ») et l'app se ferme au changement d'onglet ; c'est le simulateur (le plantage est dans `AVAudioEngine`), un redémarrage du simulateur règle le problème. À garder à l'œil sur iPhone réel.

---

## 2026-10-27 (1.1 pour TestFlight) · Jules · Claude Code · branche `jules/app-1.1-testflight`

Retours de Jules sur le build de test : « 90 huîtres en 5 min », probabilités des écrins trop envahissantes, un écrin toutes les 12 huîtres, la carte qui suit le gyroscope. `npm test` (176), `npm run build`, `swift test` (92, simulation comprise) : verts.

**Fait**
- **L'équilibrage n'avait jamais été fusionné** : `jules/app-1.0.1` (lots 1.1 à 1.4) n'avait ni `claude/ios-1-1-equilibrage-7f4d0a` ni `claude/ios-1-1-sauvegarde-045c95`, d'où les 90 huîtres. Fusionnés ici, avec `jules/app-1.0-build5` (`?app=1`, nacre du Duo). Simulation : 1re séance ≤ 33 huîtres (227 avant), régulier 44 huîtres et 143 ✦ par jour.
- Conflits : barème de l'équilibrage + écrins de la 1.4 ; `Localizable.xcstrings` fusionné texte par texte ; la carte « Première marée » est de nouveau montrée dans la boutique (avec la phrase des inscrits) ; au lancement : musique, sauvegarde du compte, coquille des inscrits, consentement s'il est connu, puis calendrier.
- **Écrins : un toutes les 12 huîtres ouvertes** (`APP_ECRINS.oysterEvery`, `PlayerState.reveal`) au lieu d'un tous les 3 niveaux ; toujours un par rang, 200 ✦, boutique. Badge « + 1 écrin » sur la carte ; onglet Écrins vide : « le prochain dans N huîtres ». Une partie d'avant les écrins (la 1.0 publiée) reçoit ceux de ses huîtres déjà ouvertes (`oystersOpened / 12`) en plus de ceux de ses rangs, une fois.
- **Boutique** : les probabilités des écrins se déplient (ⓘ « Chaque écrin est un tirage : voir les probabilités », chevron) au-dessus des achats. Celles des huîtres restent affichées.
- **Cartes au gyroscope** : `Platform/DeviceTilt.swift` (CoreMotion, pas d'autorisation) ; `CardTilt` suit les mouvements du téléphone sans doigt (60 % de l'inclinaison du doigt, reflet compris), le repos suit la façon dont on tient le téléphone (carte immobile = à plat), capteurs coupés sans carte à l'écran, rien avec « Réduire les animations ». Toutes les cartes (révélation, collection, écrins).
- Version **1.1 (build 6)**.

**À faire**
- Jules, iPhone réel : le sens et la force du gyroscope (`fullTilt` 0,35 g, `motionShare` 0,6 ; si la carte penche à l'envers, inverser les signes dans `DeviceTilt.update`), le rythme d'un écrin / 12 huîtres, la boutique.
- Toutes les tâches App Store Connect des lots fusionnés restent dues avant l'envoi : achats `app.pearlinc.ecrin.1` / `.5`, confidentialité (TelemetryDeck, contenu de jeu), identifiant TelemetryDeck (vide : rien n'est envoyé), politique du site.
- Fusionner `jules/app-1.1-testflight` dans `jules/app-1.0.1` une fois le build validé.

**Fragile**
- Un joueur régulier reçoit ≈ 3 écrins par jour (44 huîtres) : bien plus que l'ancien rythme (≈ 1 par semaine après la 1re), et l'écrin acheté (0,99 $) vaut alors à peu près 12 huîtres de jeu. À surveiller avec la bêta.
- Le gyroscope n'a pas été essayé (pas de simulateur, à la demande de Jules).

---

## 2026-10-27 (1.1, coquille des inscrits) · Jules · Claude Code · branche `claude/ios-1-1-sauvegarde-045c95`

Les inscrits d'avant la sortie récupèrent la coquille « Première marée » dans l'app, grâce à leur compte (audit P0-8).

**Fait**
- **Supabase** (projet `ywyiidsldgfkguivuvox`, eu-west-1) : migration `20261027174257_early_signup_gift.sql` appliquée. `early_access_signups` (déjà là, vide) : e-mails en minuscules (contrainte), aucun droit pour `anon` / `authenticated`, RLS sans règle : illisible par les clients. Fonction `is_early_signup()` (`security definer`, appelable seulement connecté) : dit seulement si `auth.email()` (adresse vérifiée du compte) figure dans la liste. Vérifiée en SQL en se faisant passer pour un joueur, dans une transaction annulée : inscrit (même en majuscules) → oui, autre e-mail → non, invité → non ; l'adresse de test n'est pas restée. `get_advisors` : rien d'imprévu (fonction `security definer` et table sans règle voulues).
- **App** : `Backend.isEarlySignup()` ; `GameModel.checkSignupGift()` au lancement, au retour dans l'app et à chaque changement de compte, tant que la coquille n'est pas à lui : coquille donnée une fois, sauvegardée (et donc envoyée au compte), fenêtre « Merci d'avoir été là dès le début » (« L'équiper » / OK) au moment calme (pas pendant le tutoriel ni une ouverture). Boutique : la carte de la coquille dit « Inscrit avant la sortie ? Connecte-toi avec l'e-mail de ton inscription (code par e-mail). » ; la phrase de l'écran « Ton adresse e-mail » reste. FR / EN.
- Politique de confidentialité FR / EN : l'e-mail d'inscription (seul) est gardé dans une liste sur nos serveurs pour donner la coquille ; l'app ne peut pas la lire.
- `swift test` (74), `npm test` (172), `npm run build`, build de l'app : verts.

**À faire**
- **E-mails des inscrits importés le 2026-10-27 : 13** (liste donnée par Jules, en minuscules, sans doublon ; les formulaires Tally comptaient 16 réponses). Aucun e-mail dans le dépôt. Pour de nouveaux inscrits avant la sortie : `insert into public.early_access_signups (email) values (lower('…')) on conflict do nothing`.
- Jules, iPhone réel : se connecter par code avec l'adresse d'inscription → fenêtre et coquille ; avec Apple « Masquer mon e-mail » → rien (adresse relais, attendu).
- Fusion avec la branche d'équilibrage : elle cache la carte de la coquille dans la boutique tant qu'on ne l'a pas ; il faut la remontrer (avec la phrase ci-dessus) en fusionnant.

**Fragile**
- Pas vérifié au simulateur avec un vrai compte e-mail (pas de boîte de réception pour le code) : seul le refus (compte invité) a été vu dans l'app ; le oui est vérifié côté serveur.
- Apple sans « Masquer mon e-mail » donne la coquille si l'adresse Apple est celle de l'inscription ; avec, non.
- Le trigger `handle_user_upsert` (2026-10-12) donne aussi la coquille `huitre_pionniere` dans `user_skins` aux inscrits : l'app ne lit pas cette table (sans effet).

## 2026-10-27 (1.1, sauvegarde en ligne) · Jules · Claude Code · branche `claude/ios-1-1-sauvegarde-045c95`

La partie se sauvegarde automatiquement sur le compte du joueur (audit P1-5, en partie P1-21). Part dans la 1.1 avec le lot d'équilibrage (autre branche). Décision en `AGENTS.md` §6.

**Fait**
- **Supabase** : projet « Pearl Inc. » `ywyiidsldgfkguivuvox`, région **eu-west-1 (Irlande, UE)** = celui de `Backend.url`. La table `game_saves` existait déjà (migration du 2026-10-12, appliquée sans passer par le dépôt) : une ligne par compte (`user_id` → `profiles` → `auth.users`, `ON DELETE CASCADE`), état JSON, `revision`, `updated_at` ; RLS « chacun ne lit, ne crée et ne modifie que sa ligne » ; écriture par `save_game(p_state, p_expected_revision)`, qui refuse (`save_conflict`) si un autre iPhone a écrit entre-temps. Les trois migrations du 2026-10-12 sont recopiées dans `supabase/migrations/` telles qu'appliquées. Nouvelle migration `20261027125353_game_saves_ios.sql` (format `pearlinc.player.v1` par défaut, droits au plus juste : rien pour `anon`, `authenticated` réduit à lecture, création, modification), **appliquée le 2026-10-27** à la demande de Jules et vérifiée (droits, valeur par défaut, `schema_migrations`). `get_advisors` (sécurité) : rien de bloquant pour `game_saves` (les avertissements « anonymous » sont voulus : la partie sans compte se sauvegarde aussi).
- **P0-11** : le fournisseur Apple est **activé** dans Supabase (`/auth/v1/settings` : `apple`, `email`, `anonymous_users`). Pas testable au simulateur (pas d'identifiant Apple).
- **PearlCore** : `CloudSave.swift`, `cloudSaveDecision` (règle de conflit, pure) + `CloudSaveTests` (6 cas).
- **App** : `Storage` range la partie **par compte** (`pearlinc.player.v1.<id>`), la partie de la 1.0 (`pearlinc.player.v1`) est reprise par le premier compte connecté ; état de synchronisation (`.sync` : date de sauvegarde, révision du compte) ; une sauvegarde identique n'est pas réécrite (le jeu sauvegarde chaque minute). `Platform/CloudSave.swift` : envoi regroupé (5 s au plus), hors du fil principal, une dernière fois au passage en arrière-plan (tâche de fond iOS) ; lecture du compte au lancement, au retour dans l'app et à la connexion ; hors ligne ou refus, on relit et on renvoie la fois suivante ; partie du compte illisible (version plus récente) → on n'y touche pas. `GameModel.useAccount` (changer de compte = changer de partie), `start` (remplacer la partie à l'écran), `eraseLocalGame` efface aussi la copie locale du compte supprimé. Fenêtre « Deux parties sur ce compte » (garder celle-ci / reprendre l'autre). Réglages : texte clair sur la sauvegarde (compte ou invité), bouton **« Continuer avec Apple » pour lier une partie sans compte** (`linkIdentityWithIdToken`, même identifiant, même partie) ; le type de compte se lit dans les identités (une partie invitée liée à Apple s'affiche « Connecté avec Apple »). Écran de connexion et confirmations (déconnexion, suppression) réécrits. FR / EN.
- **Confidentialité** : `PrivacyInfo.xcprivacy` + « Contenu de jeu » (lié au compte, fonctionnement de l'app, pas de pistage). Politique du site FR et EN : la partie est conservée sur nos serveurs (Supabase, Irlande), liée au compte (même sans compte), supprimée avec lui ; date du 27 octobre.
- **Tests** : `swift test` (74), `npm test` (172), `npm run build` verts. **Simulateur** (iPhone 17 Pro, seul allumé) : partie 1.0 présente (40 huîtres) + « Jouer sans compte » → reprise par le compte invité et envoyée (révision 1) ; calendrier récupéré → envoi regroupé (révision 2, + 10 ✦) ; **app effacée puis réinstallée → la partie revient du compte** (40 huîtres, 165 ✦), sans fenêtre de conflit ; conflit provoqué (révision locale dépassée) → fenêtre « Deux parties sur ce compte », « Reprendre l'autre » → partie échangée et envoyée ; Réglages d'une partie invitée (texte, bouton Apple) ; **suppression du compte → compte et ligne `game_saves` effacés** (vérifié en SQL), copie locale effacée, retour à la connexion. Le simulateur gardait dans ses préférences globales une « partie 1.0 » de test d'une session précédente, qui ressuscitait à chaque installation : écartée le temps du test, puis remise.

**À faire**
- Supabase : « Allow manual linking » activé par Jules le 2026-10-27 (nécessaire pour lier une partie invitée à Apple).
- Jules, **App Store Connect → Confidentialité de l'app** : ajouter **« Contenu de jeu » (Gameplay Content)**, collecté, **lié à l'identité**, finalité **fonctionnement de l'app**, pas de pistage. (Identifiant utilisateur et adresse e-mail sont déjà déclarés.) Mettre en ligne la politique du site (Vercel) avant l'envoi de la 1.1.
- Jules, iPhone réel : Se connecter avec Apple (P0-11), lier une partie invitée à Apple, deux iPhone sur le même compte, **mode avion puis retour du réseau** (non vérifiable au simulateur : pas de coupure réseau par appareil ; le chemin est le même que l'échec d'un envoi, relu et renvoyé au retour dans l'app ou à la sauvegarde suivante).
- Plus tard : lier une partie invitée à un **e-mail** (`update(user:)` envoie un lien de confirmation, pas un code : il faudrait un modèle d'e-mail « changement d'adresse » avec code, ou un lien universel) ; afficher et reprendre une partie mise de côté après avoir fermé la fenêtre.

**Fragile**
- **Mur de connexion** : cette branche le garde (choix de Jules) ; la décision du 2026-10-21 (5) le retire. Si le lot d'équilibrage joue sans compte, la partie vit sous la clé sans compte (`pearlinc.player.v1`) et le premier compte connecté la reprend : rien n'est perdu, mais rien ne part sur un serveur tant qu'aucun compte (même invité) n'existe.
- À égalité d'huîtres, « la plus récente » compare l'heure du téléphone à celle du serveur, et une partie juste relancée compte comme récente (le jeu sauvegarde au lancement). La perdante est mise de côté sur le téléphone ; si on ferme la fenêtre, elle ne se reprend plus (elle reste dans `UserDefaults`).
- Se déconnecter d'une partie invitée la rend introuvable (le texte le dit).
- Le trigger `sync_profile_from_save` calcule `profiles.level` avec la courbe de la webapp, pas le départ accéléré de l'app : sans effet dans l'app (statistique serveur seulement).
- `Localizable.xcstrings` complété à la main (anciens textes remplacés à leur place).
## 2026-10-27 (écrins en achats intégrés) · Jules · Claude Code · branche `claude/ios-1-4-ecrins-20174f`

Demande de Jules : vendre les écrins comme les huîtres, pour la version 1.1. Décision en `AGENTS.md` §6.

**Fait**
- `APP_CONSUMABLES` (`appEconomy.ts`) : champ `ecrins` ; **Écrin de velours** (`app.pearlinc.ecrin.1`, 1 écrin) et **Coffret de 5 écrins** (`app.pearlinc.ecrin.5`, 5 écrins). Textes anglais (`catalogEnglish.ts`). `ios/PearlInc.storekit` : les deux produits (0,99 $ et 3,99 $). Test : un écrin acheté n'est jamais moins cher que 200 ✦ achetés au meilleur pack.
- PearlCore : `AppConsumable.ecrins`, `grant` ajoute les écrins à ouvrir ; test : un écrin acheté passe par le même tirage et déclenche la garantie ★.
- App : section **Écrins** de la boutique (les deux achats, l'écrin à 200 ✦, et les probabilités des bijoux affichées en clair juste en dessous) ; un achat livré pendant qu'on est sur l'onglet Écrins pose l'écrin tout de suite ; textes des probabilités et du pied de boutique mis à jour (FR / EN).
- `npm test`, `npm run build`, `swift test` verts ; build Xcode OK.

**À créer dans App Store Connect (Pearl Inc. → Achats intégrés → +, « Consommable »)**

| Nom de référence | Identifiant du produit | Prix | Nom affiché FR / EN | Description FR / EN |
|---|---|---|---|---|
| Écrin de velours | `app.pearlinc.ecrin.1` | 0,99 $ (palier 1) | Écrin de velours / Velvet jewel case | Un écrin à ouvrir : un bijou tiré au hasard, probabilités affichées dans le jeu. / One jewel case to open: a random jewel, odds shown in the game. |
| Coffret de 5 écrins | `app.pearlinc.ecrin.5` | 3,99 $ | Coffret de 5 écrins / Set of 5 jewel cases | Cinq écrins à ouvrir : cinq bijoux tirés au hasard, probabilités affichées dans le jeu. / Five jewel cases to open: five random jewels, odds shown in the game. |

Pour chacun : disponibilité **sans la Belgique ni la Chine** (comme les autres achats), capture de revue (la boutique, section Écrins, en 1320 × 2868), puis l'ajouter à la version avant d'envoyer. Notes de revue : « Jewel cases are consumables like oyster refills: each one opens to a random jewel; the full odds are shown in the shop next to the purchase buttons, on the Jewel cases screen and in Settings → Odds. »

**Non vérifié**
- L'achat lui-même au simulateur : le fichier StoreKit n'est pris en compte qu'en lançant l'app depuis Xcode, que je ne peux pas piloter (menus refusés). À essayer dans Xcode (schéma PearlInc, destination iPhone 17e, onglet Boutique → Écrin de velours) ou en TestFlight sandbox.
- La section Écrins de la boutique à l'écran (seul le build a été vérifié).

**Fragile**
- Ordre des prix : 1 écrin 0,99 $ = 200 ✦ achetés au plus petit pack (1,99 $ les 400 ✦) ; au meilleur pack (8,99 $ les 3 000 ✦) 200 ✦ valent 0,60 $. Si les packs de poussière changent de prix, relancer le test d'économie.

## 2026-10-21 (lot 1.4) · Jules · Claude Code · branche `claude/ios-1-4-ecrins-20174f`

Lot 1.4 de l'app iOS, « Écrins et bijoux » (`docs/ios-feuille-de-route.md`). Décision en `AGENTS.md` §6.

**Fait**
- **TypeScript** : tables de `jewels.ts` exportées ; les noms des bijoux deviennent des modèles (`JEWEL_NAMES`), sans changer un seul nom (vérifié sur 5 000 tirages avant / après). `APP_ECRINS` (`appEconomy.ts` : 1 écrin tous les 3 niveaux, + 1 par rang, 200 ✦ au comptoir) ; 9 succès d'écrins ; textes anglais des bijoux (`catalogEnglish.ts`, test). Export : catalogue des bijoux, `economy.ecrins`, réglages de l'éclat ; cas de référence : 300 écrins tirés d'avance (bijou, angle d'éclat, variante, garantie ★), valeurs des cartes, tri, rang de rareté, 5 ouvertures d'écrin (`GlintEngine`). Tests d'économie : prix = 10 huîtres de poussière, 1 à 3 jours de revente, revente d'un bijou ≪ prix, aucun produit ne donne d'écrin ; ≥ 3 écrins la 1re semaine puis 0,4 à 1,5 par semaine.
- **PearlCore** : `Jewels.swift` (tirage, garantie, nom et texte dans la langue du catalogue, couleurs de la variante), `Glint.swift` (moteur de l'écrin). `PlayerState` : `ecrins`, `currentEcrin` (tiré à la pose, sauvegardé), `jewelDraw`, `jewelCards`, `ecrinCatchUp` ; `ensureEcrin`, `recordEcrin` (×1,5 / ×2, réputation, statistiques `perfectGlints` / `variants`, succès), `buyEcrin`, revente des bijoux (seule ou avec les doublons de perles). Niveaux : `levelReward.ecrins`, `LevelUp.ecrins`. Sauvegardes : 1.0 → écrins dans la fête rétroactive ; 1.1 à 1.3 → écrins des niveaux franchis, une fois ; `PlayerStats` se décode sans les nouveaux champs. `EcrinTests` (parité, sources, tirage d'avance, revente, succès, sauvegardes 1.0 et 1.3).
- **App** : onglet **Écrins** (apparaît avec le premier écrin, pastille) ; `SalonArt`, `EcrinArt`, `JewelArt` (portés de `salon.ts`, `ecrin3d.ts`, `jewel.ts` par `Canvas2D`, qui gagne `transform` et moins de disques pour les petits dégradés) ; `EcrinView` : geste au pouce (fin automatique après la zone d'éclat), bulle et jauge d'éclat pour le premier écrin, gerbe d'étoiles, variante qui transforme le bijou, suspense et carte, état vide (niveau du prochain écrin, achat 200 ✦), probabilités. **Charnière** : branchée au niveau des onglets (`RootView`), elle ouvre l'huître ou l'écrin selon l'onglet ; changer d'onglet désarme. Carte de bijou dans `PearlCardView` (cadre par rareté ou de la variante, métal · taille, mention éclat / variante, partage). Collection : volet **Bijoux**, achat d'écrin au comptoir, revente des doublons de bijoux. Fête de niveau : « + N écrins » et « Ouvrir mes écrins » ; fenêtre « Des écrins t'attendent ! » ; Réglages → Probabilités avec les écrins. VoiceOver « Ouvrir l'écrin ». FR / EN (56 textes, pluriels).
- **Simulateur** (un seul à la fois) : iPhone 17 Pro avec une partie 1.1 (232 huîtres, niveau 12) : fête du niveau 13, succès, puis « 6 écrins t'attendent » ; éclat parfait au pouce, carte « Nouveau ! » ; ouverture rapide sans éclat ; volet Bijoux. iPhone 17e, partie neuve en anglais : tutoriel → « Level 4! + 1 jewel case » → « Open my jewel cases » → premier écrin guidé, fiche des probabilités. Duo simulé (`-SimulatedHinge -SimulatedFold`, 17e) : écrin à droite du pli, **éclat parfait à la charnière** (téléphone tenu vers 109°), carte à droite du pli, refermer → état vide. Corrigé en route : en-tête écrasé et jauge qui débordait sur la moitié d'écran, métal tronqué sur la carte, bouton d'achat tronqué. Sauvegardes d'origine des deux simulateurs remises.

- **Duo, écrin vu de dessus comme l'huître** (demande de Jules ; remplace une première version de profil) : `EcrinArt` prend une caméra de dessus (même modèle 3D). Écran intérieur : charnière de l'écrin sur le pli, plateau et bijou à droite (bijou tourné pour rester à l'endroit), couvercle ouvert à plat à gauche avec son satin, le tout dans la pénombre jusqu'à ce qu'on ouvre le téléphone (même règle que l'huître). Écran extérieur : écrin fermé, vu de dessus, charnière à gauche. iPhone classique : trois quarts, inchangé. Le nom sur le couvercle et l'écusson « PEARL INC. · Perles fines » tournent d'un quart de tour pour se lire à l'endroit. Vérifié au Duo simulé (17e, partie de test écrite juste après le tutoriel, 3 écrins) : fermé (tout dans l'ombre), à moitié ouvert (64°, satin et pendentif visibles), grand ouvert (révélation, carte à droite du pli), écran extérieur (écrin fermé, nom à l'endroit). Les données de l'app sur le 17e avaient été remises à zéro avant ce test : il n'y avait pas de partie d'origine à remettre.

**À faire**
- Jules : iPhone réel (geste de l'éclat au pouce : trouver l'angle et tenir 0,9 s est-il agréable ? VoiceOver), TestFlight Duo (l'angle d'éclat à la vraie charnière, tolérance 6°), numéro de version 1.4, texte « Nouveautés », notes de revue (nouveau tirage : probabilités affichées, écrin jamais vendu contre de l'argent).
- Valider avec Mathys : prix (200 ✦), rythme, succès.
- Après la fusion : `graphify update .` dans le dossier principal.

**Fragile**
- VoiceOver donne l'éclat parfait à chaque fois (comme l'huître ouverte par VoiceOver a un lustre régulier) : un joueur voyant pourrait s'en servir.
- « Écrin complet » et « Venu des Abysses » demandent la légende (0,5 %, ≈ 7 % des écrins de garantie) : objectif de long terme.
- Au simulateur, les touchers sur la barre d'onglets ne passent qu'avec un appui de ≈ 0,45 s, et les captures arrivent souvent avec une action de retard.
- Sur la moitié d'écran du 17e, le compteur de poussière à 4 chiffres passe sur deux lignes dans la barre du haut (vu en passant, pas touché : hors du lot).
- La fenêtre d'une partie 1.1 à 1.3 peut suivre deux autres fenêtres (niveau, succès) au premier lancement : trois fenêtres d'affilée, une seule fois.
## 2026-10-27 (lot 1.1, équilibrage) · Jules · Claude Code · branche `claude/ios-1-1-equilibrage-7f4d0a`

Lot « Confiance et équilibrage » de la 1.1 (`docs/audit-app-ios.md`, P0 et P1-7, P1-12), avec les choix de Jules du 2026-10-27 (boutique et connexion gardées, poisson sur toutes les perles, quelques huîtres aux niveaux). Décision en `AGENTS.md` §6 (ligne du 2026-10-21 complétée).

**Fait**
- **Simulation de l'économie** (`ios/PearlCore/Tests/PearlCoreTests/EconomySimulationTests.swift`, reprise de l'annexe A de l'audit) : 3 joueurs types × 40 parties × 30 jours, vrai moteur, graine fixe (≈ 1 min en Debug). Elle échoue si la 1re séance dépasse 40 huîtres, si les 7 perles arrivent avant J5 (médiane, régulier) ou après J21 (léger), si le bénitier arrive avant J19 (régulier). Les chiffres s'affichent avec `swift test --filter lEconomieResteLente`.

  | Régulier (3 séances, 3 pubs) | Avant | Après |
  |---|---|---|
  | 1re séance (max) | 227 huîtres | 33 |
  | Huîtres par jour | 54 | 44 |
  | Poussière par jour | ≈ 200 ✦ | 143 ✦ |
  | 7 perles (médiane) | J2 | J5 |
  | Bénitier (médiane) | J7 | J21 |

  Léger : 1re séance 24, 7 perles J9, bénitier J31. Gros : 33, J3, J14. La perle maudite (0,3 %) fixe le rythme de la collection : probabilités inchangées (décision de la session pilote).
- **Récompenses** (`appEconomy.ts`) : niveau 5 ✦ ; 5 huîtres tous les 5 niveaux (`rewardOystersEvery`) ; rang + 5 huîtres + 20 ✦ ; succès 5 / 10 / 25 ✦ sans huîtres (album : plus d'huîtres) ; revente 0 / 1 / 2 / 4 / 10 / 25 ✦ ; bénitier 3 000 ✦. Les parties existantes gardent ce qu'elles ont reçu ; la recharge n'est plus gelée longtemps (les huîtres au-delà du maximum sont maintenant ≤ 10 d'un coup).
- **Poisson voleur** : 3 % des perles, toutes raretés et marques (avant : 10 % des ◆ sans marque) ; raté = perdue ; app fermée pendant la fuite = perle rendue **sans** bonus (`returnStolenPearl`, audit P2-2) ; fuite × 2 avec VoiceOver ou « Réduire les animations » (`assistedFleeFactor`) ; annonce VoiceOver quand il prend la perle.
- **Garantie visible** : `openedSinceGolden` (Core, sauvegardé) compte les huîtres ouvertes depuis la dernière dorée ; `guaranteeIn` ne trahit jamais l'huître posée (test). Partie d'avant : déduit de `drawState`.
- **Probabilités complètes** (`OddsList`) : perles, trouvailles par rareté, garantie avec « Encore N », 4 marques rares, poisson ; dépliées au-dessus des achats d'huîtres dans la boutique, et « Voir les probabilités » sur l'écran de marée basse. « Première marée » n'est plus montrée tant qu'on ne peut pas l'obtenir.
- **Consentement Google à la première pub** : au lancement seulement s'il a déjà été donné ; sinon à l'ouverture de la boutique ou de la marée basse (jamais pendant le tutoriel).
- **Fenêtres** : le calendrier entre dans la file (une fenêtre à la fois : calendrier, puis fête de niveau, rattrapage, bannières) ; au plus grand texte, le contenu de la fête de niveau et de « Les succès arrivent ! » défile, le bouton reste visible (`FitOrScroll`).
- **Pêche** : sous l'huître, la mission la plus proche (`DailyMissions.nearest`) et « Perle dorée garantie · encore N » ; bulle du stock corrigée (« Elles reviennent seules, une toutes les 20 min »).
- **Mesure d'usage** : TelemetryDeck (`TelemetryDeck/SwiftSDK` 2.14.2, nouvelle dépendance), tout dans `Platform/Analytics.swift` : huître (sorte, rareté, lustre, fêlure, pouce ou charnière), poisson, marée basse, pub, achat, mission, calendrier, niveau ; séance envoyée par TelemetryDeck. Identifiant dans Info.plist (`TelemetryDeckAppID`, **vide : rien n'est envoyé**). `PrivacyInfo.xcprivacy` : « interactions avec le produit » et « identifiant de l'appareil » (haché), analyse, non liés, pas de pistage.
- FR / EN (`Localizable.xcstrings`), tests TS et Swift mis à jour ; partie 1.3 sans `openedSinceGolden` chargée sans perte (test).
- **Simulateur** (iPhone 17e, seul allumé ; le 17 Pro servait aux autres sessions) : partie neuve, pas de formulaire de Google pendant le tutoriel, **10 huîtres à la fin du tutoriel** (31 avant), « Niveau 3 » + 10 ✦ ; bulle corrigée ; boutique (probabilités dépliées, produits présents) ; poisson raté au plus grand texte (perle perdue) ; « Niveau 4 » au plus grand texte (bouton visible) ; `save-1.0.json` : « Tu es niveau 7 » (+ 10 huîtres + 50 ✦, contenu qui défile) puis « Les succès arrivent ! » (8 succès, + 50 ✦, bouton visible), une à la fois ; Duo simulé (`-SimulatedHinge -SimulatedFold`) : fenêtre et ligne d'objectif à droite du pli. App retirée et simulateur éteint ensuite. **Pas vu** : le formulaire de consentement à l'ouverture de la boutique (il ne s'est pas affiché au simulateur), l'annonce VoiceOver, la première séance complète jouée jusqu'à 33 huîtres (comptée par la simulation).
- P0-11 : les réglages publics d'authentification de Supabase disent **Apple activé** (ainsi que l'e-mail et l'anonyme).

**À faire (Jules)**
- **TelemetryDeck** : créer le compte (serveurs UE) et l'app, coller son identifiant dans `ios/PearlInc-Info.plist` (`TelemetryDeckAppID`).
- **App Store Connect, confidentialité de l'app** : ajouter « Données d'utilisation → Interactions avec le produit » et « Identifiants → Identifiant de l'appareil », pour « Analyse », **non liées** à l'identité, **pas de pistage** ; mettre à jour la politique de confidentialité (site, FR / EN) : mesure d'usage TelemetryDeck.
- **AdMob** : régler le message RGPD sur les finalités réellement utilisées (pubs non personnalisées).
- **Supabase / Apple** : tester « Se connecter avec Apple » sur un vrai iPhone avant l'envoi.
- Écran de connexion : la phrase « Inscrit avant la sortie ? … coquille Première marée » est toujours là (`LoginView.swift`, laissé à la session sauvegarde) : à retirer tant que Première marée n'est pas livrable.
- Valider avec Mathys : montants, taux du poisson (**risqué sur une perle rare ou achetée**), bénitier à 3 000 ✦.

**Fragile**
- « 7 perles à J5 » est pile au seuil du test : un réglage qui donne un peu plus d'huîtres le fera échouer (c'est voulu).
- La simulation suppose que le joueur ne dépense pas sa poussière en huîtres et n'achète rien.
- Le poisson peut voler une perle maudite ou une perle d'une huître achetée : c'est le choix de Jules, à surveiller avec la mesure d'usage (`Fish.ended`, rareté).
- Au plus grand texte, la barre du haut et la carte restent illisibles (P1-13, autre lot).
- `Localizable.xcstrings` édité par script (même format qu'Xcode) : l'ouvrir dans Xcode peut réordonner le fichier.

## 2026-10-27 (site, sortie de l'app) · Jules · Claude Code · branche `claude/site-lancement-dacb0f`

L'app est en ligne sur l'App Store depuis le 27 octobre (identifiant Apple `6822782842`, trouvé par l'API publique de recherche d'Apple). La page pearl-inc.app passe de l'inscription au téléchargement. **Rien n'est déployé ni envoyé.** Décision en `AGENTS.md` §6.

**Fait**
- **Page** (`site/index.html`, puis `npm run site:en`) : badge officiel d'Apple « Télécharger dans l'App Store » / « Download on the App Store » (en haut, en fin d'essai, en bas), bouton « Télécharger » du menu, bannière de Safari (`apple-itunes-app`), textes « Disponible sur l'App Store · Gratuit » ; section du bas « Ta première huître t'attend » avec une phrase pour les inscrits (Première marée). Aperçu de lien (description, FR / EN) mis à jour ; l'image `og.jpg` ne change pas. Le script Tally est retiré de la page ; un clic sur l'App Store envoie un événement Vercel (`App Store`, bouton, campagne).
- **Prototype**, d'après l'app (`Hinge.swift`, `GameModel`, `RevealCardView`, `FishingView`) : armement (carte touchée iPhone ouvert → « Referme l'iPhone, puis ouvre-le », l'huître reste sombre jusqu'à ce que l'iPhone repasse sous 8°), refermer sous 8° = huître suivante, la carte se touche, « Nouvelle ! », gerbe d'étincelles et rayons dès ◆◆◆, pulsations sonores du suspense (350 ms), vibrations sur Android, textes de l'app (« Zone fragile : doucement »), poisson voleur (arrive en 0,75 s, fuit en 2,8 s ; touché : « Rattrapée au vol ! + 2 ✦ » ; raté : la perle est perdue et ne rejoint pas la collection), probabilités de l'app (huître vide 9 %, blanche 38 %, trouvailles 5 % affichées), « Rejouer l'essai ».
- **Mail de sortie** FR / EN (objet, texte brut, HTML) : `docs/mail-sortie.md`.
- Vérifié au navigateur intégré (serveur `site` de `.claude/launch.json`) : FR et EN, téléphone (375 px, pas de défilement horizontal) et ordinateur ; partie complète, désarmement, poisson volé et rattrapé, fin d'essai, rejouer. `npm test` (172), `npm run build` : verts.

**À faire**
- Jules : déployer quand tout est prêt (rien n'a été mis en ligne) ; retirer la phrase « Première marée » de la page si la 1.1 n'est pas en ligne au moment du déploiement.
- **Politique de confidentialité** (autre session) : la page charge maintenant le badge depuis `toolbox.marketingtools.apple.com` (Apple reçoit l'adresse IP, pas de cookie). Ou bien héberger les deux SVG officiels dans `site/` (à télécharger depuis Apple Marketing Tools).
- Mail : importer les e-mails des inscrits dans `early_access_signups`, 1.1 en ligne, reconnecter Resend dans Claude (permissions manquantes), puis envoyer (voir la liste en tête de `docs/mail-sortie.md`).
- Les événements personnalisés de Vercel Analytics demandent peut-être une offre payante : sinon, l'événement `App Store` est ignoré sans erreur.

**Fragile**
- Le moteur embarqué dans la page (`window.PerleArt`, minifié le 2026-10-08) ne connaît ni `hingeClosedAngle` ni les trouvailles : 8° et les probabilités de l'app sont écrits dans le prototype, à tenir à jour à la main.
- Le poisson apparaît dans environ 19 essais sur 20 (s'il sort une perle ◆ entre la 3e et la 5e huître) ; dans l'app, il est bien plus rare.
- Le badge d'Apple est chargé depuis Apple : si leur adresse change, le badge disparaît (le lien reste dans le menu).

## 2026-10-22 · Jules · Claude Code · branche `jules/app-1.0-build5` (partie de `v1.0-build4`)

Refus App Store de la 1.0 (build 4), règle **5.1.2(i)** : l'app ouvre des pages de pearl-inc.app qui proposent un cookie publicitaire (pixel X) sans demande ATT.
`npm test`, `npm run build`, build de l'app : verts.

**Cause réelle** (capture d'Apple, iPad) : le formulaire de consentement de Google (UMP, AdMob) au lancement, qui parle de « publicité personnalisée » sans demande ATT.

**Fait**
- **Build 4 renvoyé en vérification le 22 octobre** (réponse à Apple dans App Store Connect, notes de revue mises à jour), site déployé. Le message RGPD de Pearl Inc. est **dépublié** dans AdMob (état « Brouillon ») (Confidentialité et messages → Réglementations européennes) ; sans message publié, UMP n'affiche plus rien et les pubs se chargent (« pubs limitées » attendues dans l'EEE, moins payées). Les pages d'aide et légales n'ouvrent plus la bannière cookies d'elles-mêmes (seulement par le lien « Cookies »).
- L'app ouvre les pages du site avec `?app=1` (`SiteLinks`) ; `site/consent.js` n'affiche alors ni bannière ni lien « Cookies » et ne charge jamais le pixel, pour toute la visite (`sessionStorage`), même en naviguant vers l'accueil.
- Politiques de confidentialité FR / EN : « les pages ouvertes depuis l'app n'affichent pas la bannière et ne chargent jamais le pixel ».
- **Build 5** (1.0), sans le travail de la 1.1.

**Reste à faire**
- Après l'accord d'Apple : la version est en **publication manuelle**, il faut cliquer « Publier » dans App Store Connect.
- Vérifier sur iPhone (France) : aucune fenêtre au lancement, « Regarder une pub » marche (pubs limitées).
- Renvoyer le build 4 avec la réponse à Apple. Le build 5 (`?app=1`) ne sert que si Apple refuse encore : il sera la base de la 1.0.1.
- Retirer le formulaire UMP du code (build suivant) et la ligne « Confidentialité des pubs » : sans message publié, ils ne servent plus.
- Fusionner cette branche dans `jules/app-1.0.1` (la 1.1 en a besoin aussi).

**Fragile**
- Une page du site ouverte depuis l'app dans un autre onglet perd le drapeau (`sessionStorage` est par onglet) : sans conséquence pour la revue.

---

## 2026-10-21 (lot 1.3) · Jules · Claude Code · branche `claude/ios-1-3-succes-e31e8f`

Lot 1.3 de l'app iOS, « Succès, titres, missions enrichies » (`docs/ios-feuille-de-route.md`). Décision en `AGENTS.md` §6.

**Fait**
- **TypeScript** : `APP_ACHIEVEMENTS` et `APP_ACHIEVEMENT_REWARDS` (`appEconomy.ts`) : 32 succès décrits par des données (`measure`, `target`, `goal`), dont 26 repris de la webapp (un test vérifie mêmes objectifs, paliers, titres et secrets que `achievements.ts`) et 6 propres à l'app (missions 10 / 60, niveaux 5 / 10 / 20, poisson rattrapé) ; missions `find` et `fish` ajoutées à `APP_MISSIONS` ; `achievementBannerMs` (`tuning.ts`) ; textes anglais (`catalogEnglish.ts`, test). Cas de référence `achievementStates` dans `parity.json` : l'avancement calculé par la webapp sur 6 parties (0 à 400 huîtres, une avec toutes les trouvailles).
- **PearlCore** : `Achievements.swift` (statistiques `PlayerStats`, avancement, déblocage après chaque action avec récompenses, titres, statistiques rétroactives). `PlayerState` : `stats`, `achievements`, `unseenAchievements`, `achievementCatchUp`, `title` ; déblocage après une huître, une revente, une mission, le calendrier et le poisson rattrapé (`catchThief`, distinct de la perle rendue à la relance). Série sans fêlure comme la webapp (une huître vide ou une trouvaille ne la casse pas). Sauvegarde sans `stats` (1.0 à 1.2) → succès remplis au chargement, comptés dans `achievementCatchUp` (pas de bannière). `AchievementsTests` (parité, statistiques, rattrapage 1.0 et 1.2, titres, nouvelles missions) ; tests existants ajustés pour les récompenses de succès.
- **App** : `AchievementBanner` (bannière au moment calme : après la fête de niveau, la fenêtre de rattrapage et la bulle du stock, hors panneaux ; 4,5 s ou toucher ; annonce VoiceOver), `AchievementCatchUpView` (« Les succès arrivent ! », une fenêtre ; ouvrir le Duo la referme), `AchievementList` (volet « Succès » de « Ma progression » : titre porté au menu, médailles par palier, avancement, récompenses, secrets cachés) ; titre porté sous le rang dans « Ma progression » et dans l'étiquette VoiceOver de l'anneau ; ligne « Succès bronze / argent / or » au barème ; sur la moitié d'écran du Duo, sélecteur des volets en icônes. Missions « Pêcher une trouvaille », « Rattraper le poisson voleur ». FR / EN (26 textes).
- **Relecture des lots 1.1 à 1.3** (session pilote) : sur le Duo, ouvrir le téléphone refermait d'un coup la fête de niveau **et** la fenêtre des succès, qu'on ne voyait donc jamais → une seule fenêtre à la fois, la suivante au moment calme ; l'anneau ne montrait pas la réputation gagnée en rattrapant le poisson (succès) → mis à jour. Le reste du code relu (Core niveaux, succès, collection ; écrans) : rien à retirer.
- **Simulateur** (un seul allumé à la fois : le Mac manque de mémoire) : iPhone 17 Pro avec une partie 1.2 (232 huîtres) : fête « Niveau 13 » (réputation des succès), puis « 16 succès, + 93 huîtres, + 205 ✦ », lustre S → pas de bannière sur la carte, bannière « Virtuose · Argent » à l'huître suivante, volet Succès, titre porté. iPhone 17e avec `save-1.0.json` en anglais : « You're level 7! » puis « Achievements are here! 8 … + 28 oysters · + 50 ✦ », « My progress » en anglais. Duo simulé (`-SimulatedHinge -SimulatedFold`, sur le 17e) : fenêtre de rattrapage et bannière à droite du pli (récompenses insécables : « + 5 huîtres » ne se coupe plus), ouvrir le téléphone referme la fenêtre et ouvre l'huître ; « Ma progression » sur la moitié d'écran : sélecteur en icônes (« Progression » était tronqué), médaille et coche au-dessus du texte (aussi au très grand texte). Partie neuve (17e, français) : « Première perle » et « Geste parfait » gagnés pendant le tutoriel sans rien afficher, puis « Niveau 4 ! », la bulle du stock, et seulement ensuite les deux bannières. Les sauvegardes d'origine des simulateurs ont été remises.

**À faire**
- Jules : iPhone réel (mise à jour d'une partie 1.2 : une fenêtre de rattrapage, puis des bannières ; VoiceOver sur la bannière et le volet ; choix du titre), TestFlight Duo, numéro de version 1.3, texte « Nouveautés », envoi.
- Valider avec Mathys : liste, textes, titres et montants des succès (provisoires).
- Après la fusion : `graphify update .` dans le dossier principal.

**Fragile**
- Une partie d'avant la 1.3 ne retrouve pas ses huîtres vides, reventes ni missions passées (pas d'historique) : « Patience », « Alchimiste » et les succès de missions repartent de 0.
- Le rattrapage peut donner beaucoup d'un coup à un gros joueur (partie de test 1.2 : 93 huîtres) ; tous les succès réunis ≈ 230 huîtres et 440 ✦ sur des mois.
- La bannière qui ne s'est pas affichée jusqu'au bout (huître ouverte tout de suite) revient au moment calme suivant.
- `Localizable.xcstrings` est complété à la main (Xcode en ligne de commande n'ajoute pas les nouveaux textes) : l'ouvrir dans Xcode peut réordonner le fichier.
- Les missions « trouvaille » et « poisson » dépendent du hasard (≈ 4 chances sur 5 en 30 huîtres pour la trouvaille).

## 2026-10-20 (lot 1.2) · Jules · Claude Code · branche `claude/ios-1-2-collection-0dfa32`

Lot 1.2 de l'app iOS, « Collection enrichie » (`docs/ios-feuille-de-route.md`). Décision en `AGENTS.md` §6.

**Fait**
- **PearlCore** : `Collection.swift` (miroir de `collection.ts`) : `rarityRank`, `sortCards` (rareté / récentes / valeur, mêmes départages), formes et reflets possibles d'une perle, marques, trouvées par le joueur (`foundTraits`), trouvailles d'un album. Cas de référence `collectionCards`, `cardSorts`, `rarityRanks` dans `parity.json` (exportés par `tests/ios-export.test.ts`) ; `CollectionTests` (carnet, albums).
- **App** (`CollectionView.swift`) : encyclopédie qui filtre (case dorée, VoiceOver « sélectionnée »), défilement jusqu'aux cartes ; tri en contrôle segmenté (`@AppStorage`) ; barre « Perle rosée seulement · 12 sur 50 · Tout afficher » ; carnet des variantes en cases 2 colonnes (pastille de couleur des reflets, ✓) ; liste complète des perles (avant : les 40 dernières), paresseuse ; carte agrandie avec Partager (le message de partage passe sur `PearlCardView.Content`, partagé avec la révélation) et Fermer, à droite du pli sur le Duo, taille limitée par la hauteur ; volet Trouvailles : 3 albums en 4 colonnes (2 au très grand texte), « ??? » + rareté pour les objets cachés. Au très grand texte, le nom des perles passe au-dessus du nombre (il était tronqué en 1.0). FR / EN (18 textes, pluriel « albums complets »).
- **Simulateur** : iPhone 17 Pro avec une partie 1.1 (50 perles, 6 trouvailles) : filtre, carnet, tri, carte agrandie, partage, albums ; iPhone 17e : collection vide (en anglais), même partie en anglais au très grand texte ; Duo simulé (`-SimulatedHinge -SimulatedFold`, partie du 17 Pro) : l'espace entre les deux colonnes tombe sur le pli, filtre et carnet, carte agrandie à droite du pli avec Partager et Fermer l'un sous l'autre (ils dépassaient de la moitié d'écran). Charnière simulée à 85° : nacre et perle visibles ; à 0° l'intérieur est noir, c'est voulu (pénombre de `OysterArt`, l'écran intérieur ne s'allume pas fermé en vrai). Dessin de la coquille et charnière inchangés depuis `v1.0-build4`.

**À faire**
- Jules : iPhone réel (VoiceOver sur les cases et le carnet, partage depuis la collection), TestFlight Duo, numéro de version 1.2, texte « Nouveautés », envoi.
- Après la fusion dans `jules/app-1.0.1` : `graphify update .` dans le dossier principal (le graphe y vit, pas dans le worktree du lot ; code seulement, sans LLM).

**Fragile**
- Toucher une perle fait défiler jusqu'aux cartes : si ça déroute, garder le filtre sans défilement.
- La liste des perles est complète : à surveiller sur une très grosse collection (liste paresseuse, mais tri recalculé à chaque affichage).
- Au simulateur, une capture prise juste après un toucher montre l'écran d'avant l'animation : attendre une seconde avant de juger.
- Sur le Duo, le formulaire de consentement de Google ne répond pas aux touchers de l'outil de simulateur : copier les clés `IABTCF_*` / `UMP_*` d'un autre simulateur où il a été refusé.
- Les trois simulateurs ont servi avec la partie de test du 17 Pro ; la partie d'origine du 17e est perdue (pas de sauvegarde après le redémarrage), celle du Duo est remise.

## 2026-10-20 (lot 1.1) · Jules · Claude Code · branche `claude/ios-1-1-niveaux-bdacb1`

Lot 1.1 de l'app iOS, « Niveaux et réputation » (`docs/ios-feuille-de-route.md`). Décision en `AGENTS.md` §6.

**Fait**
- **TypeScript** : `xpToNext` / `levelFromXp` acceptent un départ accéléré (`FastStart`, `levels.ts`) ; `APP_LEVELS` dans `appEconomy.ts` (courbe ×0,5 au niveau 1 qui rejoint la webapp au niveau 10, 5 huîtres + 5 ✦ par niveau, + 10 huîtres + 20 ✦ par rang, réputation des missions et du calendrier) ; rangs anglais dans `catalogEnglish.ts`. Exportés (`ranks`, `economy.levels`, réglages de réputation) ; cas de référence : `xpToNextLevels`, `levelProgress`, `reputations`. Tests d'économie : 10 premiers niveaux plus rapides puis courbe de la webapp, niveau 50 en 4 à 6 mois, récompenses surtout en huîtres.
- **PearlCore** : `Levels.swift` (rangs, courbe, récompenses, réputation d'une huître ou trouvaille, `gainReputation` avec `rewardedLevel` et `levelUp` à fêter, réputation rétroactive). `PlayerState` : `reputation`, `rewardedLevel`, `levelUp` ; gains à l'ouverture (perle, vide, trouvaille ; découverte), aux missions et au calendrier. Sauvegarde 1.0 sans réputation → rétroactive au décodage, une seule fête marquée `retroactive`. Tests : `LevelsTests` (dont `save-1.0.json`, une vraie sauvegarde du code 1.0), parité niveaux et réputation.
- **App** : `LevelRing` (anneau dans la barre du haut, « +N » à l'arrivée de la carte), `LevelUpView` (fête : niveau, nouveau rang, récompenses, prochain rang ; « Tu es niveau N » pour la 1.0), `ProgressPanel` (« Ma progression » : niveau, barre, 4 statistiques en 2 colonnes, chemin des rangs, barème). Panneaux posés à droite du pli sur le Duo (`besideFold`), version compacte. FR / EN (29 textes).
- La bulle « Tes huîtres sont en haut… » se cache pendant la fête de niveau (comme à marée basse) et ne commence à s'effacer qu'une fois la fête refermée.
- **Simulateur** : iPhone 17 Pro avec une vraie partie 1.0 (231 huîtres → niveau 12, + 75 huîtres + 95 ✦, une fenêtre) et avec `save-1.0.json` (niveau 6) ; iPhone 17e : partie 1.0 (13 huîtres → niveau 3), partie neuve (aucune fête pendant le tutoriel, « Niveau 3 ! » en refermant la 4e carte), anglais ; Duo simulé (`-SimulatedHinge`, `-SimulatedFold`) : fête et fiche à droite du pli, ouvrir le téléphone referme la fête et ouvre l'huître, « +N » quand la carte arrive.

**À faire**
- Jules : iPhone réel (premier lancement après mise à jour, une montée de niveau, VoiceOver sur l'anneau et la fête), TestFlight Duo, numéro de version 1.1, texte « Nouveautés », envoi.
- Valider avec Mathys : courbe, récompenses, réputation rétroactive (montants provisoires).

**Fragile**
- La réputation rétroactive ne compte pas les missions et calendriers passés (pas d'historique dans la 1.0).
- Au simulateur, `simctl spawn defaults write` n'atteint pas la sauvegarde de l'app : écrire dans `Library/Preferences/app.pearlinc.PearlInc.plist` du conteneur (app arrêtée), puis relancer `cfprefsd`.

## 2026-10-20 (feuille de route) · Jules · Claude Code · branche `jules/app-1.0.1`

**Fait**
- Tag `v1.0-build4` sur le commit envoyé à Apple (`d9aefc1`) : en cas de refus, on corrige à partir de là.
- `docs/ios-feuille-de-route.md` : les mises à jour de l'app iOS lot par lot (1.0.1 lancement, 1.1 niveaux, 1.2 collection, 1.3 succès et missions, 1.4 écrins, 1.5 expertise, 1.6 Maison, 1.7 atelier, 1.8+ lagons), la définition de « fini » d'un lot (parité, sauvegarde, FR / EN, Duo, tests) et les questions à trancher. Décision ajoutée en §6.

**À faire**
- Trancher les questions du lot 1.1 (§4 de la feuille de route), puis lancer sa session.
## 2026-10-27 · Jules · Claude Code · branche `jules/app-1.0-build5`

**Fait** : app iOS, iPhone Duo (écran intérieur) : la nacre de l'huître n'est plus jamais assombrie. Avant, toucher la carte téléphone ouvert laissait la nouvelle huître (angle 0, charnière désarmée) avec un fond noir. Maintenant seule la perle (ou la trouvaille) apparaît en fondu avec l'ouverture (`OysterArt.draw`, pose `.fold`). Le pouce et l'écran extérieur ne changent pas. Build de l'app : vert.

**Reste à faire** : vérifier sur un vrai Duo (ou `-SimulatedHinge` / `-SimulatedFold`). Les écrins n'existent pas dans l'app iOS, rien à corriger de ce côté.

---

## 2026-10-22 · Jules · Claude Code · branche `jules/app-1.0-build5` (partie de `v1.0-build4`)

Refus App Store de la 1.0 (build 4), règle **5.1.2(i)** : l'app ouvre des pages de pearl-inc.app qui proposent un cookie publicitaire (pixel X) sans demande ATT.
`npm test`, `npm run build`, build de l'app : verts.

**Cause réelle** (capture d'Apple, iPad) : le formulaire de consentement de Google (UMP, AdMob) au lancement, qui parle de « publicité personnalisée » sans demande ATT.

**Fait**
- **Build 4 renvoyé en vérification le 22 octobre** (réponse à Apple dans App Store Connect, notes de revue mises à jour), site déployé. Le message RGPD de Pearl Inc. est **dépublié** dans AdMob (état « Brouillon ») (Confidentialité et messages → Réglementations européennes) ; sans message publié, UMP n'affiche plus rien et les pubs se chargent (« pubs limitées » attendues dans l'EEE, moins payées). Les pages d'aide et légales n'ouvrent plus la bannière cookies d'elles-mêmes (seulement par le lien « Cookies »).
- L'app ouvre les pages du site avec `?app=1` (`SiteLinks`) ; `site/consent.js` n'affiche alors ni bannière ni lien « Cookies » et ne charge jamais le pixel, pour toute la visite (`sessionStorage`), même en naviguant vers l'accueil.
- Politiques de confidentialité FR / EN : « les pages ouvertes depuis l'app n'affichent pas la bannière et ne chargent jamais le pixel ».
- **Build 5** (1.0), sans le travail de la 1.1.

**Reste à faire**
- Après l'accord d'Apple : la version est en **publication manuelle**, il faut cliquer « Publier » dans App Store Connect.
- Vérifier sur iPhone (France) : aucune fenêtre au lancement, « Regarder une pub » marche (pubs limitées).
- Renvoyer le build 4 avec la réponse à Apple. Le build 5 (`?app=1`) ne sert que si Apple refuse encore : il sera la base de la 1.0.1.
- Retirer le formulaire UMP du code (build suivant) et la ligne « Confidentialité des pubs » : sans message publié, ils ne servent plus.
- Fusionner cette branche dans `jules/app-1.0.1` (la 1.1 en a besoin aussi).

**Fragile**
- Une page du site ouverte depuis l'app dans un autre onglet perd le drapeau (`sessionStorage` est par onglet) : sans conséquence pour la revue.

---

## 2026-10-20 (envoi) · Jules · Claude Code · branche `jules/ios-app`

Vérification avant l'envoi en revue. `npm test`, `npm run build`, `swift test` : verts.

**Fait**
- **Build 4** (avec la revue ci-dessous) archivé après un build propre et envoyé ; il remplace le build 2 dans la version 1.0 (la version était restée sur le 2, sans la musique, pas sur le 3).
- Notes de revue dans App Store Connect : ajout du paragraphe « Thief fish » (`fiche.md` §4), qui manquait.
- Vérifié dans App Store Connect : confidentialité (données AdMob déclarées, non liées, pas de pistage), 7 achats « Prêts pour la vérification » (identifiants = `appEconomy.ts`), 174 pays sans la Belgique, classification 9+, commerçant DSA, publication manuelle.

- Chine continentale retirée de la disponibilité (pas de numéro d'agrément de jeu) : **173 pays**, sans la Belgique ni la Chine.
- **Envoyé en vérification** le 20 octobre à 13 h 57 : version 1.0 (build 4) + 7 achats intégrés. Publication manuelle après l'accord d'Apple.

**À faire**
- Attendre l'e-mail d'Apple (jusqu'à 48 h) ; en cas de rejet, lire le motif dans « Vérification de l'app ».
- Une fois l'app publiée : l'associer à sa fiche dans AdMob (vraies pubs), cliquer « Publier » à la main.

## 2026-10-20 (revue) · Jules · Claude Code · branche `jules/ios-app`

Revue complète de l'app au simulateur, iPhone classique (17 Pro, 17e) et iPhone Duo (charnière et pli simulés `-SimulatedHinge -SimulatedFold` ; le simulateur iPhone Duo iOS 27.1 a figé le service des simulateurs, à refaire sur un vrai Duo). Fusion de la passe précédente dans `main`.

**Vu et bon** : connexion, consentement Google, tutoriel complet (bulles, main fantôme), arrivée des onglets et compteurs, collection, comptoir, missions, réglages, probabilités (ligne du poisson), boutique, pub de test AdMob jusqu'à la récompense (+ 3 huîtres), achat d'une huître en poussière, poisson voleur (fuite et capture), charnière : ouvrir = huître, refermer = suivante.

**Corrigé**
- Écrans qui défilent (collection, boutique) : le texte passait sous l'heure et la Dynamic Island → voile d'eau profonde sous la barre d'état (`statusBarFade`, `Glass.swift`).
- Bulle « Tes huîtres sont en haut… » visible derrière le panneau « La marée remonte… » → masquée à marée basse.
- Badge « Nouvelle ! » qui mordait sur la bulle du tutoriel (petit écran) → place réservée au-dessus de la carte.
- Écran blanc au lancement → écran de lancement couleur lagon (`LaunchBackground`).
- Le calendrier pouvait s'ouvrir tout seul le jour de la toute première séance si l'app était relancée → le jour est mémorisé.
- **Duo, écran intérieur** : la carte (300 pt) était coupée par la moitié d'écran → elle prend la largeur disponible ; « Referme le téléphone… » sur plusieurs lignes ; panneau « La marée remonte… » posé sur le pli (interdit, `duo-gadget.md` §5) → à droite du pli, version compacte (boutons sur plusieurs lignes, `buttonLabelWraps`, libellé « Pub · + 3 huîtres »).

**À faire**
- Sur un vrai iPhone Duo (inscrits TestFlight) : l'écran intérieur, la moitié fait ≈ 233 pt (201 au simulateur).

**Fragile**
- Au simulateur, les touchers très brefs (outil d'automatisation) ne changent pas d'onglet : un vrai doigt, si. Ne pas le prendre pour un bug.
- Un build incrémental corrompu a fait planter la collection (`swift_retain`) ; un build propre non. En cas de plantage inexpliqué : supprimer DerivedData.

## 2026-10-20 (suite) · Jules · Claude Code · branche `jules/ios-app`

Visuels paysage de la page produit App Store (« Informations de la page produit » : en-tête et résultats de recherche), qui mettent en avant l'iPhone Duo (demande de Jules).

**Fait**
- `docs/app-store/visuels/{fr,en}/bannieres/` : en-tête `entete-5244x2950.png` et `entete-3840x1646.png` ; résultats de recherche `recherche-5244x2950.png`, `recherche-3840x2560.png`, `recherche-1920x1280.png`. Une seule ressource par emplacement : en choisir une de chaque.
- Le Duo est celui de la page pearl-inc.app (3D, `site/index.html`), à moitié ouvert à 118° sur une perle dorée ; perles par `art.swift`. Textes : « Conçu pour iPhone Duo · Ouvre ton iPhone. Ouvre l'huître. » (EN : « Designed for iPhone Duo · Open your iPhone. Open the oyster. »).
- Générateur : `sh scripts/app-store-visuels/render-bannieres.sh` (≈ 8 min), mise en page `banniere.html` (une seule, en vh / vw, pour les trois proportions).

**À faire**
- Charger dans App Store Connect (FR et EN), vérifier l'« Aperçu » : on ne connaît pas les zones que l'App Store recouvre (titre, bouton Obtenir) ; le texte est centré verticalement à gauche pour rester loin des bords.

**Fragile**
- `render-bannieres.sh` patche une copie du site par remplacements exacts (`roll()`, `yaw`, `?h=`, `glassPill`) : il s'arrête avec une erreur si ces lignes changent dans `site/index.html`.
- « iPhone Duo » est une marque d'Apple : utilisée seulement comme « Conçu pour… », comme le prévoit `docs/duo-gadget.md` §5.

## 2026-10-20 · Jules · Claude Code · branche `jules/ios-app`

Dernières touches de la 1.0 avant l'envoi en vérification (demande de Jules) : le poisson voleur, la carte qu'on fait jouer dans la lumière, et une vérification d'AdMob. **Build 4.**

**Fait**
- **Poisson voleur** (décision §6) : `APP_FISH_THIEF` dans `src/core/appEconomy.ts` (exporté, `Economy.fishThief`) ; Core : `PlayerState.reveal(…, thiefRng:)` décide du vol avec son propre générateur (les cas de référence des huîtres restent ceux de la webapp : un tirage partagé les décalait), `stolenCard` sauvegardé, `resolveTheft(caught:)` ; 7 tests Swift (`FishThiefTests`) et 1 test d'économie. App : étapes `.theft` / `.stolen` dans `GameModel` (le poisson arrive en 0,75 s, s'enfuit en 2,8 s ; toucher = `catchFish()`), dessin `Art/ThiefFishArt.swift` (poisson orange à rayures, perle dans la bouche, sillage de bulles, plouf), bulle « Un poisson ! Touche-le vite… », panneau `StolenView` s'il file, son `fishChime` (`APP_AUDIO`), ligne dans les probabilités (boutique, réglages, collection), action VoiceOver « Attraper le poisson ». Outil de test Debug : `-AlwaysFishThief`.
- **Carte qu'on fait jouer** (`Features/CardTilt.swift`) : rester appuyé et bouger le doigt incline la carte sous le doigt (reflet qui suit, holo des rares piloté par le doigt), elle reste au milieu et revient à plat avec un rebond ; toucher bref = huître suivante. Aussi sur la carte agrandie de la collection.
- **Arrivée de la carte** : gerbe d'étincelles de la couleur de la perle (`RevealBurst`, rayons dès ◆◆◆), badge « Nouvelle ! » (première de sa sorte), badge « Rattrapée au vol ! + 2 ✦ ».
- **AdMob vérifié** : App ID et bloc d'annonces du même éditeur (`pub-1299710250358184`) ; la build Release ne contient que le vrai bloc (pas celui de test) ; `app-ads.txt` en ligne (pearl-inc.app → www, 200) et identique à `site/app-ads.txt` ; 50 SKAdNetwork ; pas d'ATT (pubs non personnalisées). **Corrigé** : au lancement, le calendrier s'ouvrait avant le formulaire de consentement de Google, qui passait alors par-dessus (le retour au premier plan l'ouvrait sans attendre) ; il attend maintenant le consentement (`RewardedAds.consentAnswered`).
- Textes FR / EN dans `Localizable.xcstrings` ; notes de revue (`docs/app-store/fiche.md`) : le poisson voleur.
- Vérifié au simulateur (iPhone 17 Pro) : vol puis fuite (panneau), vol puis poisson touché (carte « Rattrapée », + 2 ✦), carte inclinée au doigt ; `npm test`, `npm run build`, `swift test`, builds Debug et Release.

**À faire**
- Archiver et envoyer le **build 4**, le choisir à la place du 3 dans la version 1.0, puis envoyer en vérification.
- App Store Connect, « Confidentialité de l'app » : vérifier que les données collectées par AdMob sont déclarées (identifiant de l'appareil, données publicitaires, interactions, diagnostics, position approximative ; « publicité tierce », non liées, pas de pistage).
- AdMob : tant que l'app n'est pas publiée et associée à sa fiche dans AdMob, les vraies pubs peuvent manquer (« Pub en préparation… », bouton grisé, pas de blocage).
- Essayer sur un vrai iPhone : la fenêtre pour toucher le poisson (2,8 s, tolérance 0,2 × la taille de l'huître), l'inclinaison de la carte (16°), le son du poisson.

**Fragile**
- Le vol ne doit jamais consommer le générateur des huîtres (`rng`) : sinon le test `memesPremieresHuitresQueLeWeb` casse.
- Le texte « Un poisson a filé avec ta … » suppose un nom de perle féminin (toutes les perles ◆ le sont).

## 2026-10-19 (suite 14) · Jules · Claude Code · branche `jules/ios-app`

App Store Connect rempli (dans le Chrome de Jules), **soumission prête mais pas envoyée** (choix de Jules).

**Fait**
- Supabase : fournisseur **Apple activé**, Client IDs = `app.pearlinc.PearlInc`, sans secret (inutile en natif). Vérifié : `apple: true`.
- **Build 2** archivé (20 h 01) et envoyé, attaché à la version 1.0. Il est antérieur à la musique et aux sons (suite 13) : **il ne les contient pas**.
- 7 achats intégrés : capture de revue (`docs/app-store/achats/`, 1320 × 2868 : Apple refuse les tailles qui ne sont pas celles d'un écran) et nom / description en anglais. Disponibilité qui manquait sur `dust.400` et `skin.or` : 174 pays, sans la Belgique.
- Version 1.0 : description FR à jour (Duo, rendez-vous du jour), notes de revue en anglais, contact de revue (Mathys), publication **manuelle** ; fiche **English (U.S.)** complète (sous-titre « Find the rare pearl », texte, mots-clés, URLs, politique `/en/privacy/`) ; 8 visuels FR et 8 EN en 1206 × 2622 (le seul format demandé, iPhone 6,3″).
- Brouillon de soumission : app 1.0 (2) + 7 achats. Il reste à cliquer « Envoyer pour vérification ».

**À savoir**
- Pour sortir avec la musique : build 3 (incrémenter `CURRENT_PROJECT_VERSION`), l'envoyer, le choisir à la place du 2 dans la version, puis envoyer.
- Prix réels dans App Store Connect (≠ `ios/PearlInc.storekit`, qui ne sert qu'aux tests Xcode) : poussière 1,99 / 3,99 / 8,99 $, huître d'or 8,99 $.
- Partage familial des skins non activé (irréversible une fois activé ; le fichier StoreKit le met à « oui »).
- Chrome remplit tout seul certains formulaires (Supabase, coordonnées) avec des identifiants enregistrés : relire avant d'enregistrer.

## 2026-10-19 (suite 13) · Jules · Claude Code · branche `jules/ios-app`

Musique d'ambiance et effets sonores dans l'app iOS (demande de Jules), **générés par code** comme la webapp (choix de Jules), sans aucun fichier audio.

**Fait**
- `src/tuning.ts` : `APP_AUDIO` (volumes, durées, fréquences, accords de la musique), exporté dans `catalog.json` (`audio`) ; `PearlCore/AudioTuning.swift` le lit (+ 2 tests). Les effets reprennent les sons de la webapp (`src/platform/audio.ts`) : mêmes fréquences, mêmes durées.
- `Platform/SoundSynth.swift` : bruit filtré (tic, pop, fêlure, couvercle), carillons, battement du suspense. `Platform/AmbientMusic.swift` : musique du lagon fabriquée en continu (nappe Do maj7 → La m7 → Fa maj7 → Sol 6, ressac, notes de carillon au hasard), oscillateurs à rotation (pas de `sin()` par échantillon). `Platform/Audio.swift` : session **ambient** (muet en mode silencieux, se mêle à la musique du joueur ; notre musique se tait si le joueur écoute déjà quelque chose), réverbération légère, relance après interruption ou changement d'écouteurs.
- Moments (`GameModel`, aux mêmes endroits que l'haptique) : tic de résistance (monte d'un ton à chaque tic), pop, fêlure (pas sur une huître vide), couvercle, battements du suspense gradués, carillon de révélation par rareté (maudite qui grince, vide qui descend, trouvaille qui sautille) ; poussière d'or (revente, mission), récompenses (calendrier, pub), achats, coquille équipée, changement d'onglet. La musique baisse pendant le suspense et se coupe pendant une pub. Le rythme des battements (`pulseEveryMs`, 350 ms) sert aussi à l'haptique (c'était un nombre écrit dans `GameModel`).
- Réglages : interrupteurs **Musique** et **Sons** (FR / EN), mémorisés (`pearlinc.settings.music`, `pearlinc.settings.sounds`), activés par défaut.
- Vérifié : rendu hors ligne des niveaux (musique ≈ moitié du carillon, rien ne sature) ; au simulateur iPhone 17 Pro, ouverture jusqu'à la carte sans erreur, Réglages ; processeur : ≈ +1 % pour la musique en Release (≈ +15 % en Debug, non optimisé) ; `npm test`, `npm run build`, `swift test`, build Xcode.

**À faire**
- **Écouter** sur un vrai iPhone (je n'entends pas le simulateur) : équilibre musique / effets, volume du ressac, battement du suspense. Tout se règle dans `APP_AUDIO` puis `npm run ios:export`.
- Webapp : pas de musique (inchangée).

**Fragile**
- Le rendu de la musique tourne sur le fil audio : ne rien y allouer ni appeler du fil principal (`AmbientMusic.render`).
- Une vraie pub AdMob peut changer la session audio : `setAdShowing(false)` la remet en « ambient » au retour.

---

## 2026-10-19 (suite 12) · Jules · Claude Code · branche `jules/ios-app`

Visuels de la fiche App Store, en français et en anglais.

**Fait**
- `docs/app-store/visuels/{fr,en}/` : 8 visuels 1320 × 2868 (iPhone 6,9 pouces, JPEG) : ouvre l'huître (héros), le geste, la perle maudite, les 7 perles et leurs probabilités, la collection, les trouvailles, les coquilles, chaque jour. Titres courts et gros pour être lisibles en vignette ; téléphones avec les vraies captures de l'app.
- `scripts/app-store-visuels/` : `seed.py` écrit une partie « vitrine » dans le simulateur (37 perles, 6 trouvailles, 1 240 ✦, et l'huître posée contient la perle voulue : maudite, dorée, une trouvaille…) ; `art.swift` dessine perles, objets et la scène du héros en haute définition avec le code de `ios/PearlInc/Art` ; `index.html` compose les visuels (textes FR / EN) ; `render.sh` fait le tout avec Chrome sans fenêtre.
- `docs/app-store/fiche.md` §6 : ordre et contenu des visuels.

**À faire**
- Fiche : l'en-tête (« l'app n'est qu'en français ») et le §5 (calendrier « pas dans la 1.0 ») sont dépassés ; à relire, et rédiger la fiche anglaise.
- Vidéo d'aperçu (le geste en mouvement) : pas faite.

**Fragile**
- Les captures brutes (`raw_*.png`) ne sont pas dans le dépôt (trop lourdes) : pour refaire les visuels, les reprendre au simulateur (iPhone 17 Pro, `xcrun simctl status_bar booted override --time 9:41`), voir l'en-tête de `render.sh`.
- Les probabilités du visuel 4 et « 3 chances sur 1 000 » sont écrites dans `index.html` : à changer si le catalogue change.
- Vu au simulateur : une ouverture lâchée au-delà de 115° est restée grande ouverte sans carte jusqu'au toucher suivant (une fois, avec un geste simulé ; pas reproduit ensuite).

---

## 2026-10-19 (suite 12) · Jules · Claude Code · branche `jules/ios-app`

Préparation de la soumission App Store.

**Fait**
- Pages de l'app remises dans `site/` (depuis `docs/pages-app/`, supprimé) : `/support/`, `/conditions/`, `/en/support/`, `/en/terms/`, et la **confidentialité complète** FR / EN (app + site) à la place de la version courte, avec la section du pixel X et X dans la liste des destinataires. Bannière de cookies (`consent.js`) et lien « Cookies » sur chaque page ; liens Aide et Conditions ajoutés au pied des mentions légales ; accueil anglais = `/en`.
- **Médiateur de la consommation retiré des conditions** (FR / EN) en attendant l'adhésion de Mathys (choix de Jules).
- `docs/app-store/fiche.md` : fiche anglaise complète, achats intégrés en deux langues, notes de revue à jour (app bilingue, tutoriel, charnière du Duo, notifications), iPhone Duo dans la description.
- Build iOS passé à 2.
- Vérifié en ligne : connexions anonymes Supabase activées ; `/support/` et `/conditions/` étaient en 404 sur pearl-inc.app.

**À faire (Jules, avant d'envoyer)**
- Supabase : activer le fournisseur **Apple** (aujourd'hui `apple: false` : « Se connecter avec Apple » échoue).
- Fusionner dans `main` et vérifier que les 4 pages répondent sur pearl-inc.app.
- Captures des achats intégrés **plein écran** (≥ 640 × 920) ; prix de l'huître d'or à confirmer (8,99 $ dans TestFlight, 9,99 dans `PearlInc.storekit`).
- Mathys : adhérer à un médiateur, puis remettre la phrase dans les conditions.

**Fragile**
- Suppression du compte : le jeton « Se connecter avec Apple » n'est pas révoqué (règle 5.1.1 v).

## 2026-10-19 (suite 11) · Jules · Claude Code · branche `jules/ios-app`

Retours de Jules sur l'écran extérieur du Duo et la bulle du stock.

**Fait**
- `Art/OysterArt.swift` (pose `cover`) : huître ≈ 10 % plus grande (L = min(0,99 × largeur, 0,68 × hauteur visible)) et plus basse (charnière à 53 % de la hauteur au lieu de 42 %) : elle ne passe plus sous la barre du haut.
- Bulle « Tes huîtres sont en haut… » (1re huître après le tutoriel) : elle s'efface toute seule au bout de `coachTipMs` (7 s, nouveau réglage dans `src/tuning.ts`, exporté) ; avant, elle restait jusqu'à ce qu'on ouvre l'huître.
- Vérifié au simulateur iPhone Duo (écran extérieur) ; `npm test`, `npm run build`, `swift test`.

- Corrigé : le calendrier se rouvrait à chaque lancement et à chaque retour tant que la case n'était pas prise. Il ne s'ouvre plus tout seul qu'une fois par jour (`pearlinc.calendar.offeredDay`) ; il reste dans les missions du jour.

- Calendrier sur l'écran extérieur du Duo : la fenêtre s'ouvrait à mi-hauteur et coupait « Récupérer » ; elle prend maintenant la hauteur de son contenu (`.height`, plafonnée par iOS), et le contenu se centre sous la barre d'état verticale du Duo au lieu d'être décalé à gauche. Debug : `-ShowCalendar` l'ouvre à chaque lancement. Vérifié sur le Duo ; pas revu sur iPhone classique (le simulateur ne prenait plus les touchers).

**Fragile**
- La bulle du stock réapparaît 7 s à chaque lancement tant que la 1re huître après le tutoriel n'est pas ouverte.

## 2026-10-19 (suite 10) · Jules · Claude Code · branche `jules/ios-app`

App iOS : huître fermée plus grande, et calendrier de connexion sur 7 jours.

**Fait**
- `Art/OysterArt.swift` (pose « pouce ») : l'huître fermée prend ≈ 85 % de la largeur (L = min(0,7 × largeur, 0,48 × hauteur visible)), centrée un peu sous le milieu. Vérifié sur iPhone 17 Pro, fermée et à mi-ouverture. Le Duo ne change pas.
- `src/core/appEconomy.ts` : `APP_CALENDAR` (7 cases, voir §6) et `calendarJokerDays` (7), exportés.
- `PearlCore/Daily.swift` : `LoginState` (série, joker, case suivante), miroir de `src/core/daily.ts` ; `PlayerState.claimDaily(day:)`, jamais pendant le tutoriel ; ancienne sauvegarde = calendrier vierge. Cas de référence `logins` (série, joker, changement d'année) produits par le TypeScript + `DailyTests`.
- `Features/CalendarView.swift` : « Rendez-vous du jour », 7 cases, série prévue, état du joker, « Récupérer » (la fenêtre se ferme toute seule). Ouverte tout seule au lancement (après le formulaire de consentement des pubs) et au retour dans l'app ; aussi depuis les missions du jour ; pastille dorée sur le bouton des missions quand une case attend. FR + EN (pluriels).
- Vérifié : `npm test`, `npm run build`, `swift test` (41), build Xcode ; au simulateur, ouverture automatique, récupération (+ 3 huîtres), case cochée.

**À faire**
- Non vérifié à l'écran : le passage au jour suivant et le joker (couverts par les tests).
- Reste de la 1.0 (`duo-gadget.md` §4) : image story pour le partage, Game Center, iCloud, skin Première marée, mesure d'usage.

**Fragile**
- `calendarJokerDays` (7) double la valeur écrite dans `src/core/daily.ts` (`jokerAvailable`) : changer les deux ensemble.
- Le jour de la toute première séance, le calendrier ne s'ouvre pas tout seul ; il reste accessible depuis les missions.

## 2026-10-19 (suite 9) · Jules · Claude Code · branche `jules/ios-app`

App iOS : sur l'iPhone Duo, l'huître est posée **dans le même sens que le prototype de pearl-inc.app** (demande de Jules).

**Fait**
- `Art/OysterArt.swift` : la scène prend une pose (`Pose`). **Au pouce** (iPhone classique) : rien ne change, vue de dessus, charnière en haut. **Écran extérieur du Duo** (`cover`) : couchée, charnière au bord gauche, coquille vers la droite, à 42 % de la hauteur (comme `drawCover` du prototype) ; le couvercle se replie vers la gauche en s'ouvrant. **Écran intérieur** (`fold`) : charnière de l'huître sur le pli, couvercle ouvert à plat sur la moitié gauche (nacre visible), fond, chair et perle sur la moitié droite (comme `drawInner`) ; c'est le téléphone qui soulève le couvercle, seule la lumière suit l'angle.
- `Input/HingeSource.swift` : lit le pli avec `reservedRegions(kind: .division, options: .includeInactive)` (iOS 27.1), à chaque mise en page et à chaque mesure de la charnière ; `GameModel.foldX`.
- Écran intérieur : carte, bulles et message se centrent sur la moitié droite (`besideFold`), rien sur le pli.
- Debug : `-SimulatedFold` simule un pli au milieu de l'écran.
- Vérifié au simulateur iPhone Duo : écran extérieur (couchée, charnière à gauche) et pli simulé ; comparé au prototype en ligne (écrans extérieur et intérieur).

**À faire**
- Vérifier sur un vrai Duo ou dans Device Hub : que la zone « division » est bien donnée sur l'écran intérieur (sinon l'app garde la pose de l'écran extérieur), sa position, et le passage d'un écran à l'autre pendant l'ouverture.
- Main fantôme : absente sur le Duo (elle montre le geste du pouce).

**Fragile**
- Le pli est converti dans les coordonnées de la fenêtre ; on suppose que la Pêche occupe toute la fenêtre (vrai aujourd'hui, onglets en surimpression).

## 2026-10-19 (suite 8) · Jules · Claude Code · branche `jules/ios-app`

App iOS : les premières minutes (cahier §15, `docs/duo-gadget.md` §4) et la notification « tes huîtres sont revenues ».

**Fait**
- `PearlCore/Tutorial.swift` : les 4 premières huîtres écrites à l'avance (rosée, blanche, vide, baroque), **exportées du TypeScript** (`tutorialPearls` dans `catalog.json`, depuis `src/core/tutorial.ts`). Offertes (le stock n'y touche pas), la 1re ne peut pas se fêler, elles comptent pour la garantie comme dans la webapp. Cas de référence `tutorialOysters` (parité avec le web) + `TutorialTests`.
- Écran : bulles d'accompagnement reprises de `coach.ts` (`Features/Coach.swift`), variantes iPhone Duo (« Ouvre doucement le téléphone… »), bulle au-dessus de la carte après chaque révélation ; **main fantôme** qui montre le geste sur la 1re huître (immobile avec « Réduire les animations », absente sur le Duo).
- Pendant le tutoriel, rien que l'huître : onglets, compteurs et missions masqués ; ils arrivent avec la 1re huître libre, accompagnés d'une bulle qui explique le stock (10 max, 1 toutes les 20 min, valeurs lues dans les réglages).
- `Platform/Notifications.swift` : une seule notification locale, « La marée est haute », programmée en quittant l'app pour l'heure où le stock sera plein, retirée en revenant. Proposée sur l'écran « La marée remonte… » (« Me prévenir quand elles reviennent ») et dans Réglages → « Huîtres revenues ». Jamais pendant le tutoriel. `fullStockIn` dans `Stock.swift` (testé).
- Textes FR + EN dans `Localizable.xcstrings`.
- Vérifié : `npm test` (163), `npm run build`, `swift test` (35), build Xcode ; parcours complet des 4 huîtres + arrivée des onglets dans le simulateur iPhone Duo (FR), bulle du stock en anglais.

**À faire**
- Non vérifié à l'écran : la notification elle-même (il faut vider le stock) et la main fantôme sur un iPhone sans charnière (le simulateur utilisé était le Duo).
- Reste de la liste 1.0 (`duo-gadget.md` §4) : image story pour le partage (aujourd'hui un texte), calendrier de connexion, Game Center, sauvegarde iCloud, skin Première marée des inscrits (comment le débloquer), mesure d'usage (outil à choisir).

**Fragile**
- Une sauvegarde d'avant cette version reprend le tutoriel là où elle en est (`oystersOpened` < 4) : bulles et huîtres offertes jusqu'à la 4e, avec l'huître déjà posée (invariant 5).
- Les missions avancent pendant le tutoriel (invisibles) : le joueur peut avoir une récompense qui l'attend dès la fin.

---

## 2026-10-19 (suite 7) · Jules · Claude Code · branche `jules/ios-app`

Tests qui échouaient par intermittence quand la machine est chargée (juste après un build Xcode).

**Cause confirmée** : le délai par défaut de Vitest (5 s), pas le hasard (graines fixes). Reproduit avec 160 processus `yes` + les simulateurs iOS ouverts : `Test timed out in 5000ms` sur `ecrin.test.ts` « respecte les probabilités (sans garantie) » et `variety.test.ts` « chaque rareté donne des bijoux nommés… » ; les autres tests lourds (≈ 50 à 200 ms d'habitude) montaient à 3 à 26 s. Lors d'un passage plus chargé, même un test de 22 ms (« offre le premier écrin… ») a dépassé 5 s : le processus est mis en attente, ce ne sont pas les calculs qui sont lents.

**Fait**
- `vitest.config.ts` (nouveau, seul réglage) : `testTimeout: 60_000` pour tous les tests. Un délai par test aurait laissé passer les tests légers privés de processeur. Aucune règle, probabilité ni réglage du jeu ne change ; nombre de tirages inchangé.
- Vérifié : `npm test` et `npm run build` passent ; sous la même charge, les 163 tests passent (jusqu'à 6,8 s pour un seul test).

**À faire**
- Rien.

**Fragile**
- Un vrai blocage dans un test met maintenant 60 s à être signalé au lieu de 5 s.
- `vitest.config.ts` est pris par Vitest seulement : la build Vite n'a toujours pas de fichier de configuration.

---

## 2026-10-19 (suite 6) · Jules · Claude Code · branche `jules/ios-app`

La page anglaise du site a sa propre adresse : **pearl-inc.app/en** (mesure de la campagne par langue).

**Fait**
- `site/en/index.html`, généré depuis `site/index.html` par `npm run site:en` (test `tests/site-english.test.ts`, qui échoue si elle n'est plus à jour) : seul l'en-tête change (langue, titre, description, adresse canonique, aperçu de lien X / LinkedIn en anglais).
- `site/index.html` : `/en` est toujours en anglais ; sur `/`, la langue choisie ou celle de l'iPhone, et l'adresse devient `/en` si la page s'affiche en anglais. Les boutons FR / EN changent l'adresse sans recharger, en gardant `utm_…`. Liens `hreflang`. La traduction se fait tout de suite (plus d'éclair de français en attendant three.js).
- Pages anglaises (confidentialité, mentions, merci) : le lien vers l'accueil pointe sur `/en` au lieu de `/?lang=en`.

**À faire**
- Après le déploiement : ouvrir `https://pearl-inc.app/en`, vérifier l'aperçu avec le Card Validator de X / Post Inspector de LinkedIn, et que Vercel Analytics compte bien `/en` à part.
- Annonces anglaises : pointer sur `https://pearl-inc.app/en?utm_source=…&utm_campaign=…`.

**Fragile**
- Ne jamais éditer `site/en/index.html` à la main : modifier `site/index.html`, puis `npm run site:en`.
- Un changement de langue par les boutons change l'adresse mais n'est sans doute pas compté comme une nouvelle visite : la mesure par langue repose sur la page d'arrivée.

---

## 2026-10-19 (suite 5) · Jules · Claude Code · branche `jules/ios-app`

Événement X « Inscription » sur pearl-inc.app.

**Fait**
- Pages de fin du formulaire `site/merci/` et `site/en/thanks/` (texte de remerciement de Tally, `noindex`). Leur `<body data-x-event="tw-rh65t-rhkic">` fait envoyer l'événement par `site/consent.js`, après « Accepter » seulement, une fois par visite.
- Confidentialité FR / EN : X apprend aussi qu'on s'est inscrit (jamais l'e-mail). Décision §6 complétée.

**À faire**
- Dans Tally, formulaires FR et EN : rediriger à la fin vers `https://pearl-inc.app/merci/` et `https://pearl-inc.app/en/thanks/` (réglage peut-être réservé à Tally Pro), puis publier.
- Après le déploiement : une inscription de test avec l'extension X Pixel Helper, et vérifier que l'événement apparaît dans l'Events Manager.

**Fragile**
- Sans la redirection Tally, l'événement ne part jamais. Seules les inscriptions de visiteurs qui ont accepté les cookies sont comptées.

---

## 2026-10-19 (suite 3) · Jules · Claude Code · branche `jules/ios-app`

La charnière de l'iPhone Duo dans l'app iOS.

**Fait**
- `PearlCore/Hinge.swift` : `HingeTracker` (armée après une fermeture, `closed` / `sample(angle)`), 6 tests ; réglage `hingeClosedAngle` (8°) dans `src/tuning.ts`, exporté.
- `PearlInc/Input/HingeSource.swift` : lecture par `UIHingeInteraction` (état de départ compris), modificateur `.hingeInput` sur la Pêche ; `GameModel.hingeChanged` : ouvrir le téléphone ouvre l'huître, le refermer passe à la suivante ; le pouce reste possible tant que la charnière ne pilote pas.
- Messages : « Ouvre le téléphone doucement », « Referme le téléphone, puis ouvre-le », « Referme le téléphone pour l’huître suivante » (FR/EN).
- Debug : `-SimulatedHinge` (argument de lancement) affiche un curseur 0–180° par-dessus la carte ; journal `app.pearlinc / charniere` des angles reçus.
- Vérifié : dans le simulateur Duo, l'app reçoit la vraie charnière (0°, fermé) et s'affiche sur l'écran extérieur ; parcours complet au curseur simulé sur iPhone 17 Pro.

**À faire**
- Régler sur de vrais Duo (inscrits équipés, TestFlight externe) : fréquence des angles, vitesse max sans fêlure à la charnière (peut-être un réglage à part), angle de bascule écran extérieur → intérieur, haptique pendant la résistance (aujourd'hui calée sur des points de pouce).
- Captures App Store spéciales Duo (obligatoires en avril 2027 pour le SDK 27.1).

**Fragile**
- Mac de Jules à 8 Go : un seul simulateur à la fois (deux Duo + Xcode ont saturé la mémoire et fait quitter l'app).
- DeviceHub n'affichait pas le Duo : on n'a pas pu bouger la vraie charnière du simulateur.

---

## 2026-10-19 (suite 4) · Jules · Claude Code · branche `jules/ios-app`

Pixel de conversion X sur le site pearl-inc.app (campagne X).

**Fait**
- `site/consent.js`, inclus avant `</head>` sur les 5 pages : bannière FR / EN (suit la langue de la page d'accueil), « Refuser » et « Accepter » au même niveau. Le code de base X (`twq('config','rh65t')`) ne se charge qu'après « Accepter ». Choix gardé 6 mois ; lien « Cookies » dans chaque pied de page pour le changer (retirer son accord recharge la page sans le pixel).
- Confidentialité FR / EN : section « Les cookies publicitaires (X) », fin de la mention « pas de cookie publicitaire ». Décision §6.

**À faire**
- Déployer sur Vercel, puis vérifier avec l'extension X Pixel Helper que `rh65t` se déclenche après « Accepter », et rien avant.
- API de conversion côté serveur (`X_PIXEL_TOKEN`) : pas faite. Il faudrait un webhook Tally → fonction Vercel ; choisir d'abord l'événement (`tw-rh65t-…`) dans l'Events Manager.

**Fragile**
- Seuls les visiteurs qui acceptent sont comptés : les chiffres X seront en dessous de la réalité.

---

## 2026-10-19 (suite 3) · Jules · Claude Code · branche `jules/ios-app`

La charnière de l'iPhone Duo dans l'app iOS (docs/duo-gadget.md §7).

**Fait**
- `PearlCore/Hinge.swift` : `HingeTracker` transforme l'angle du téléphone en `OpeningSample` (invariant n° 2). Il ne pilote l'huître qu'une fois « armé » (téléphone refermé depuis l'arrivée de l'huître) : un téléphone déjà ouvert n'ouvre rien d'un coup. Refermer = huître suivante sur la carte, coquille qui se referme pendant la résistance. Nouveau réglage `hingeClosedAngle` (8°) dans `src/tuning.ts`, exporté. 6 tests (`HingeTests`).
- `Input/HingeSource.swift` : `UIHingeInteraction` (iOS 27.1+, donne aussi l'état de départ), rien sur un iPhone sans charnière. En Debug, l'argument de lancement `-SimulatedHinge` affiche un curseur 0–180° sur la Pêche.
- Pêche et carte : messages « Referme le téléphone, puis ouvre-le », « Ouvre le téléphone doucement », « Referme le téléphone pour l'huître suivante » (FR + EN). Le pouce reste possible tant que la charnière n'a pas pris la main.
- Corrigé dans `GameModel` : tics de résistance espacés comme au pouce (angle ramené à la course équivalente) ; le pop ne verrouille plus le pouce quand c'est la charnière qui ouvre ; refermer le téléphone pendant l'ouverture laisse la main à la charnière (rouvrir reprend l'huître au lieu de la bloquer).
- `npm test`, `npm run build`, `swift test` (30 tests) et build Xcode 27.1 passent.

**À faire**
- Essayer dans le simulateur « iPhone Duo » (iOS 27.1) et avec `-SimulatedHinge` : non vérifié à l'écran (l'écran de connexion demande un compte ou une partie anonyme Supabase).
- Points ouverts de duo-gadget §7 : fréquence des mesures (≥ 30/s pour la zone fragile), passage écran extérieur → intérieur, plage réelle des angles, `hingeClosedAngle` à régler.

**Fragile**
- La règle « armer en refermant » est une proposition : à valider avec Mathys et sur un vrai Duo.

---

## 2026-10-19 (suite 2) · Jules · Claude Code · branche `jules/ios-app`

L'app iOS en anglais pour le premier build.

**Fait**
- Contenu du jeu : `src/core/catalogEnglish.ts` (8 perles, 3 albums, 25 trouvailles, messages en bouteille, formes, reflets, marques, coquilles, produits), exporté dans `catalog.json` ; `Catalog.localized("en")` dans PearlCore (textes seulement) ; tests TS (complétude) et Swift (traduction, règles inchangées).
- Interface : `ios/PearlInc/Localizable.xcstrings` (161 chaînes, pluriels « one/other » en français et en anglais) et `InfoPlist.xcstrings`. Textes composés réécrits (`Platform/AppLanguage.swift` : langue, n° de série, nom fêlé, traits, missions, compte à rebours) ; texte des missions sorti du Core ; pourcentages et tailles au format de la région de l'iPhone.
- Langue : suit l'iPhone ; anglais pour les autres langues (`developmentRegion = en` ; le français est écrit en clair dans le catalogue, sinon un iPhone français retombait sur l'anglais). Ligne « Langue » dans les Réglages (ouvre les réglages iOS de l'app). Liens confidentialité / conditions / aide / mentions vers `/en/…` en anglais.
- Vérifié dans le simulateur : français, anglais, et allemand (→ anglais) ; connexion, Pêche, carte, missions, collection, boutique, réglages.
- Build avec **Xcode 27.1** (RC, SDK iOS 27.1) désormais dans Applications ; simulateur iOS 27.0 supprimé (place disque).

**À faire**
- Relecture de l'anglais par un anglophone (trouvailles humoristiques surtout).
- Fiche App Store en anglais (localisation « English » dans App Store Connect) + captures anglaises ; noms et descriptions anglais des 7 achats intégrés.
- E-mail du code de connexion (modèle Supabase) : encore en français seulement.
- Pages `/en/terms/` et `/en/support/` : à mettre en ligne avec les pages françaises (médiateur).

**Fragile**
- Ajouter un texte d'interface : l'écrire en français dans le code, puis ajouter son anglais dans `Localizable.xcstrings` (Xcode le signale). Les textes construits en `String` doivent passer par `String(localized:)`.
- Ajouter un élément au catalogue (perle, trouvaille, skin, produit) : ajouter aussi son anglais dans `catalogEnglish.ts` (le test le rappelle), puis `npm run ios:export`.

---

## 2026-10-19 (suite) · Jules · Claude Code · branche `jules/ios-app`

Mesure d'audience du site avec Vercel Web Analytics.

**Fait**
- Script de Vercel ajouté à toutes les pages de `site/` (et de `docs/pages-app/`, pour quand elles seront mises en ligne).
- Confidentialité (site FR/EN et pages de l'app) : section « La mesure d'audience » (sans cookie, IP non conservée, chiffres globaux) à la place de « pas d'outil de mesure d'audience ».
- Xcode : Jules a un **Xcode 27.1** (build 27A9275, SDK iOS 27.1 avec `DeviceHinge`) dans Téléchargements ; le premier archivage a échoué faute d'équipe de signature (à choisir dans Signing & Capabilities). Pas d'iPhone Duo physique : la charnière se réglera au simulateur, puis avec des inscrits équipés d'un Duo (TestFlight externe).

**À faire**
- Vérifier dans le tableau de bord Vercel (Analytics) que les visites arrivent ; le plan Hobby ne permet pas les évènements personnalisés (clic « S'inscrire »).

---

## 2026-10-19 · Jules · Claude Code (Chrome) · branche `jules/ios-app`

Fiche App Store Connect remplie dans Chrome (app 6822782842, compte de Mathys).

**Fait**
- Informations sur l'app : sous-catégorie « Parties rapides » (au lieu de « Cartes »), secondaire « Divertissement », droits sur le contenu « oui » (pubs). Classification 9+, statut de commerçant, gratuit, sans Mac ni Vision Pro : déjà en place.
- Confidentialité publiée : e-mail **lié** à l'identité (corrigé), « Interaction avec le produit » ajoutée ; 9 types, aucun suivi.
- Achats intégrés : nom affiché et description FR pour les 7 ; prix vérifiés (0,99 / 2,99 / 1,99 / 4,99 / 9,99 / 2,99 / 9,99 €). Le prix de la Bourse (1,99 €) a été confirmé par Jules.
- Version 1.0 : texte promotionnel, description, mots-clés, URL, copyright, notes de revue (anglais), « Connexion requise » décochée, publication manuelle. Enregistrée.
- Disponibilité : **Belgique retirée** (174 pays).

**À faire**
- Jules : coordonnées de contact pour la revue (page de la version).
- Captures : la section n'apparaît pas encore sur la page de la version (sans doute après l'envoi d'un build). Les 5 JPEG sont dans `docs/app-store/captures/`.
- Captures de la Boutique pour la revue de chaque achat intégré (depuis TestFlight).
- Envoyer un build (Xcode → Archive), puis TestFlight ; pages légales complètes en ligne (médiateur) avant de soumettre.

---

## 2026-10-14 (suite) · Jules · Claude Code · branche `jules/ios-app`

Préparation de la fiche App Store Connect.

**Fait**
- Écran de connexion : « Ta collection te suit, sur tous tes iPhone » (promesse non tenue sans sauvegarde en ligne) remplacé par « Ouvre des huîtres, trouve la perle rare ».
- App en **version 1.0** (build 1).
- Pas à pas App Store Connect donné à Jules (compte au nom de Mathys, accords, identifiant, fiche, achats intégrés aux identifiants de `PearlInc.storekit`, TestFlight, captures 6,9 pouces).

**À faire**
- ~~Connexion anonyme~~ activée par Jules ; **captures App Store** faites : `docs/app-store/captures/` (5 JPEG 1320 × 2868, iPhone 17 Pro Max, barre d'état 9:41) : pêche, ouverture, révélation (perle rosée), collection, missions. Pas de capture de la Boutique : hors de Xcode les prix StoreKit sont « Indisponible » (à refaire depuis TestFlight).
- **Fiche App Store** rédigée : `docs/app-store/fiche.md` (nom, sous-titre, texte promotionnel, mots-clés, description, achats intégrés, notes pour la revue), d'après ce que contient vraiment l'app (pas de Duo, Game Center, iCloud, notifications ni anglais dans la 1.0).
- **AdMob vérifié de bout en bout** dans le simulateur : pub de test Google affichée, récompense comptée (« Encore 2 aujourd'hui »).
- Mathys : choisir un **médiateur de la consommation**. Ensuite seulement, mettre en ligne **ensemble** confidentialité, aide et conditions (`docs/pages-app/` → `site/`) : les pages d'aide renvoient vers `/conditions/`, qui ne doit pas sortir avec un champ « À compléter ».

**Fragile**
- Tant que ces pages ne sont pas en ligne, `/confidentialite/` reste la version courte (site seulement) : à remplacer avant toute soumission ou test TestFlight externe (Apple demande l'URL).

---

## 2026-10-14 · Jules · Claude Code · branche `jules/ios-app`

App iOS : la pub récompensée passe par **AdMob**, avec les identifiants de test de Google.

**Fait**
- Paquets Swift `GoogleMobileAds` (13.11) et `GoogleUserMessagingPlatform` (3.1) ajoutés au projet.
- `ios/PearlInc-Info.plist` (fusionné avec l'Info.plist généré) : `GADApplicationIdentifier` (App ID **de test**) et la liste `SKAdNetworkItems` de Google (50, relevée le 2026-10-14).
- `Platform/RewardedAds.swift` : consentement RGPD (UMP) à l'arrivée dans le jeu, démarrage d'AdMob, préchargement d'une pub récompensée (rechargée après chaque pub, après 1 h, ou 60 s après un échec), récompense seulement si la pub est regardée jusqu'au bout. En Debug, sans pub prête, la pub simulée prend le relais ; en Release, le bouton affiche « Pub en préparation… ».
- Réglages : « Confidentialité des pubs » (formulaire de Google) quand la loi l'exige.
- Builds Debug et Release OK ; l'app démarre dans le simulateur avec le SDK (Info.plist vérifié).

**À faire**
- ~~Compte AdMob~~ fait par Jules : App ID `…~7375419878` dans `PearlInc-Info.plist`, bloc « 3 huîtres » `…/7814403570` en Release (Debug garde le bloc de test). `site/app-ads.txt` prêt.
- Mettre `app-ads.txt` en ligne (déploiement de `site/`), publier le message RGPD dans AdMob, relier l'app à sa fiche App Store dans AdMob après la sortie.
- ~~Politique de confidentialité~~ fait : `docs/pages-app/confidentialite/` et `en/privacy/` (AdMob, formulaire de Google, préchargement au lancement, pas d'ATT, Google responsable indépendant) ; étiquette App Privacy détaillée dans `docs/app-store-juridique.md` §2. Pistage tranché par Jules : **pubs non personnalisées seulement** (réglage du SDK), étiquette « Pistage : Non », pas d'ATT.
- Décider si l'on demande le suivi (ATT) : meilleures recettes, mais déclaration de pistage.

**Fragile**
- Pas encore vu une vraie pub de test à l'écran : dans le simulateur, « Jouer sans compte » échoue (« La connexion n'a pas abouti », appel `/auth/v1/signup` de Supabase), sans rapport avec AdMob. À vérifier (connexion anonyme activée dans Supabase ?).
- Ne jamais cliquer sur ses propres vraies pubs (suspension du compte AdMob) : déclarer son iPhone comme appareil de test.

---

## 2026-10-13 (suite 9) · Jules · Claude Code · branche `jules/ios-app`

Site : pages légales réduites à ce que fait vraiment pearl-inc.app aujourd'hui (prototype + inscription), en attendant l'app.

**Fait**
- Confidentialité du site (`/confidentialite/`, `/en/privacy/`) réécrite en version courte : prototype sans collecte, inscription Tally (données, finalités, effacement 6 mois après la sortie, consentement), hébergement, droits et CNIL.
- Les pages propres à l'app (confidentialité complète, conditions d'utilisation, aide) sortent du site et sont gardées dans `docs/pages-app/` (même arborescence) : à remettre dans `site/` à la soumission App Store, avec les infos de l'éditeur. Liens du pied de page de l'accueil : Confidentialité · Mentions légales.
- Éditeur : MJHstudio n'existe pas encore ; ce sera la micro-entreprise de Mathys (EI), avec un nom commercial éventuel. Champs jaunes adaptés.

- Éditeur rempli partout (site et `docs/pages-app/`) : **Mathys Hosin EI**, sans nom commercial, 212 rue de Solférino, 59800 Lille (code postal du répertoire SIRENE), SIREN 994 477 008, RNE (activité 70.22Z, section M), TVA non applicable (art. 293 B du CGI). Seul le médiateur reste à compléter, dans les conditions de l'app.

**À faire**
- Activité de la micro de Mathys (70.22Z, conseil) : ajouter l'édition de jeux (58.21Z) avant de vendre des achats intégrés.
- Avant la soumission : remettre `docs/pages-app/` dans `site/`, éditeur = Mathys EI (et médiateur) ; l'app pointe déjà vers `/support/`, `/conditions/`, `/confidentialite/`.

**Fragile**
- Tant que `docs/pages-app/` n'est pas remis en ligne, les liens Aide et Conditions des Réglages de l'app mènent à une page introuvable (sans conséquence avant la sortie).

---

## 2026-10-13 (suite 8) · Jules · Claude Code · branche `jules/ios-app`

App iOS : suppression du compte et écran Réglages (exigences d'Apple).

**Fait**
- Supabase : fonction `public.delete_account()` (migration `supabase/migrations/20261013200000_delete_account.sql`, appliquée au projet) : supprime **seulement le compte de l'appelant** ; profils, sauvegardes, skins et droits partent en cascade. Exécutable par les joueurs connectés, pas par les visiteurs anonymes. Testé côté serveur (refus sans connexion, rien d'effacé pour un compte inexistant). L'avertissement de Supabase sur cette fonction est voulu.
- App : écran **Réglages** (roue dentée dans la barre du haut de la Pêche) : compte (type, e-mail, identifiant à copier pour le support), se déconnecter (avertissement sans compte), **supprimer mon compte** (confirmation, puis partie remise à zéro et skins achetés relus auprès d'Apple), vibrations (réglage respecté par `Haptics`), probabilités, restaurer les achats, aide, écrire au support (identifiant dans l'objet), confidentialité, conditions, mentions légales, version.
- Pages du site et guide juridique mis à jour (suppression dans l'app).

**À faire**
- **Connexion avec Apple** : à la suppression, révoquer aussi le jeton Apple (API REST d'Apple, clé côté serveur : fonction Supabase Edge), une fois le fournisseur Apple configuré.
- Tester la suppression de bout en bout avec un vrai compte de test (TestFlight).

**Fragile**
- Si une nouvelle table liée aux joueurs est ajoutée, elle doit référencer `profiles` (ou `auth.users`) avec `ON DELETE CASCADE`, sinon la suppression échouera ou laissera des données.

---

## 2026-10-13 (suite 7) · Jules · Claude Code · branche `jules/ios-app`

Juridique pour l'App Store : pages publiques, manifeste de confidentialité, guide des questionnaires d'Apple.

**Fait**
- Pages du site, FR et EN, au style de l'accueil (`site/legal.css`) : confidentialité (`/confidentialite/`, `/en/privacy/`), conditions d'utilisation (`/conditions/`, `/en/terms/`), aide et contact avec FAQ (`/support/`, `/en/support/`), mentions légales (`/mentions-legales/`, `/en/legal-notice/`). Liens en bas de l'accueil. Éditeur : entreprise individuelle (MJHstudio), contact laplateformemjh@gmail.com. Supabase vérifié : région eu-west-1 (Irlande).
- App iOS : manifeste `PrivacyInfo.xcprivacy` (e-mail et identifiant liés, pas de pistage, `UserDefaults` raison CA92.1), `ITSAppUsesNonExemptEncryption = NO`, liens conditions et confidentialité sur l'écran de connexion.
- `docs/app-store-juridique.md` : URL à saisir, étiquette « App Privacy », chiffrement, âge, statut de commerçant (DSA), règles Apple encore manquantes, points à faire valider.

**À faire**
- Remplir les champs jaunes « À compléter » (nom, adresse, téléphone, SIREN, TVA, médiateur), **puis seulement** mettre ces pages en ligne (fusion dans `main`).
- Adhérer à un médiateur de la consommation ; faire relire par un juriste (§6 du guide).
- Dans l'app : suppression du compte, écran Réglages, pub réelle ou retirée, sauvegarde en ligne ou phrase de connexion à changer.

**Fragile**
- Politique, manifeste et étiquette App Store doivent changer ensemble à chaque nouvelle donnée (sauvegarde en ligne, régie publicitaire, mesure d'audience).

---

## 2026-10-13 (suite 6) · Jules · Claude Code · branche `jules/ios-app`

Formulaires Tally : vérifiés, déjà à jour.

**Fait**
- Les deux formulaires (FR J9N7AJ, EN Me9oLY) promettent déjà le **skin d'huître exclusif**, dans l'éditeur comme dans la version publiée ; plus aucune « perle de bienvenue ». Aucun changement en attente de publication. Notification par e-mail à chaque inscription : activée sur les deux.
- `docs/tally-formulaire.md` aligné sur les textes réellement publiés (FR et EN).

**À faire**
- Inscription test FR et EN une fois, puis la supprimer dans Tally.

---

## 2026-10-13 (suite 5) · Jules · Claude Code · branche `jules/ios-app`

Icône de l'app partout (app iOS, site, fichier à télécharger) ; le prototype du site montre mieux qu'on ouvre l'iPhone.

**Fait**
- `scripts/make-app-icon.sh` (+ `scripts/app-icon.swift`) : l'icône du site (la perle dans le lagon) redessinée fidèlement et exportée en une fois : icône de l'app iOS 1024 px carrée et opaque (`ios/PearlInc/Assets.xcassets/AppIcon.appiconset`, réglage `ASSETCATALOG_COMPILER_APPICON_NAME`), `docs/icone/` (carrée, et arrondie sur fond transparent, pour les réseaux), `site/favicon.svg` (le SVG de la page), `favicon-32/64.png`, `favicon.ico`, `apple-touch-icon.png`, liens dans le `<head>`.
- Prototype (`site/index.html`) : tant que personne n'y a touché, l'iPhone s'entrouvre seul (26°) toutes les ~4 s puis se referme (rien n'est révélé ni compté dans l'essai) ; l'aide devient une pastille de verre placée sous l'iPhone, avec une flèche ← qui pousse dans le sens du geste. L'arc d'angle et le message d'état restent cachés pendant ces entrouvertures. « Réduire les animations » : ni entrouverture, ni flèche animée. Vérifié dans Safari (simulateur iPhone 17 Pro).

**À faire**
- Mettre le site en ligne (rien n'est publié tant que ce n'est pas déployé sur Vercel).

---

## 2026-10-13 (suite 4) · Jules · Claude Code · branche `jules/ios-app`

La doc suit la nouvelle promesse de la page : les inscrits recevront le **skin Première marée** (plus de « perle de bienvenue »).

**Fait**
- Branche mise à jour depuis `main` (texte du site modifié par Jules sur GitHub le 2026-10-12 : « un skin d'huître exclusif »).
- `docs/duo-gadget.md` : périmètre (§4), §6 réécrit (« Le skin des inscrits : Première marée », deux pistes pour le donner : par le compte Supabase avec la même adresse que sur Tally, ou par un lien dans l'e-mail de lancement), mesure de traction, calendrier, ordre des coupes, accord entre associés.
- Écran de connexion de l'app : « Utilise la même adresse pour récupérer ta coquille Première marée ».

**À faire**
- Les formulaires Tally publiés (FR et EN) promettent encore une « perle de bienvenue » : textes d'introduction, de remerciement et de confidentialité à changer, puis `docs/tally-formulaire.md` (un avertissement y est posé).
- Choisir la piste pour donner le skin (compte ou lien) et la date limite.

---

## 2026-10-13 (suite 3) · Jules · Claude Code · branche `jules/ios-app`

App iOS : les trouvailles en relief, comme dans la webapp.

**Fait**
- `Art/Canvas2D.swift` : un petit équivalent du Canvas 2D du navigateur au-dessus de `GraphicsContext` (chemins transformés à la construction, dégradés et traits dans le repère courant, `evenodd`, pointillés, découpe, texte). Les dégradés radiaux à deux centres (le reflet décentré qui donne le volume) sont reconstruits fidèlement par disques emboîtés.
- `Art/FindArt.swift` : les 25 objets de `src/art/finds.ts` portés presque ligne à ligne (mêmes noms, même ordre), avec leurs animations (téléphone qui clignote, boussole qui hésite, jeton qui décompte, diode, éclats). Comparé côte à côte avec le rendu de la webapp : identique, à la police près (SF au lieu de Figtree / Young Serif).
- Branchés dans l'huître ouverte (à la place de la perle, dans leur lumière qui vacille), sur la carte (animée) et dans la liste « Trouvailles » de la collection. `PearlLook(find:)` (la boule lumineuse provisoire) supprimé.

**Fragile**
- Pour un nouvel objet dans `src/art/finds.ts`, il faut le porter aussi dans `FindArt.swift` (pas d'export automatique du dessin).
- Le volume des objets passe par ≈ 40 disques par dégradé radial : à surveiller si plusieurs trouvailles s'affichent en même temps (collection).

---

## 2026-10-13 (suite 2) · Jules · Claude Code · branche `jules/ios-app`

App iOS : direction artistique du prototype de pearl-inc.app, ouverture corrigée, bénitier redessiné, pub récompensée, achats intégrés.

**Fait**
- **Ouverture corrigée** : le Core tire l'huître suivante dès la révélation, et l'écran dessinait déjà sa perle pendant le suspense (la perle « changeait au dernier moment »). `GameModel.current` garde l'huître ouverte jusqu'à la carte refermée. Le couvercle finit de s'ouvrir en douceur, la perle palpite et son halo envahit l'écran pendant le suspense, éclair blanc pour les ★ (comme la webapp). Réglages `revealLidSettleMs` / `revealFlashMs` dans `src/tuning.ts`.
- **Lagon du prototype** (`Art/LagoonArt.swift`, port de `src/art/lagoon.ts`) : eau, récif, sable et rides, galets, étoiles de mer, rayons, caustiques, algues, poissons, bulles, ombre de l'huître, vignette. Sert à la Pêche (l'horizon suit l'huître), à la connexion, à la collection, à la boutique et aux aperçus des coquilles.
- **Verre clair du prototype** (`Glass.swift`), **cartes** aux couleurs de chaque perle avec vitrine, stats, reflet holographique (`PearlCardView`, `Art/CardStyle.swift`), **collection** en cases comme le prototype (toucher = plus belle carte), probabilités affichées (collection et boutique).
- **Bénitier redessiné** (`Art/ClamArt.swift`) : vu de dessus comme l'huître, 5 ou 6 gros plis avec écailles, bord festonné, porcelaine et manteau bleu-vert irisé tacheté ; il s'ouvre exactement comme l'huître. `docs/skins.png` régénérée (`sh scripts/make-skin-sheet.sh`).
- **Économie** : la poussière d'or n'achète plus de perles (TS + Swift + tests). **Pub récompensée** : 3 huîtres, 3 fois par jour (`Economy.rewardedAdOysters/PerDay`, `PlayerState.claimAdReward`), pub simulée de 5 s (`Platform/RewardedAds.swift`, `Features/SimulatedAdView.swift`).
- **Achats intégrés StoreKit 2** (`Platform/Store.swift`) : packs d'huîtres et de poussière, skins (achat ou poussière), « Restaurer les achats », prix venant de StoreKit. `ios/PearlInc.storekit` (prix de test) et schéma Xcode partagé qui l'utilise au lancement depuis Xcode.

**À faire**
- Lancer depuis Xcode pour tester les achats (le simulateur lancé hors Xcode affiche « Indisponible »). Vérifier dans le schéma (Run → Options → StoreKit Configuration) que `PearlInc.storekit` est bien choisi.
- App Store Connect : créer les 7 produits (mêmes identifiants), accord « Paid Apps » et coordonnées bancaires.
- Choisir la régie publicitaire (AdMob proposé) et remplacer la pub simulée ; consentement RGPD.

**Fragile**
- Les caustiques sont dessinées à partir d'une planche de motifs : le décalage doit rester ramené à un motif (sinon, avec le temps compté depuis 2001, plus rien ne s'affiche sur iPhone).
- Fluidité à vérifier sur un vrai iPhone : lagon complet redessiné à chaque image, plus le verre.
- Achats consommables : livrés puis `finish()` ; un plantage entre les deux pourrait livrer deux fois (rare).

---

## 2026-10-13 (suite) · Jules · Claude Code · branche `jules/ios-app`

L'app iOS (MVP « gadget ») prend la direction de l'écran de connexion : lagon lumineux et verre (glassmorphism).

**Fait**
- `Features/Glass.swift` : le verre commun à tout le jeu. `glass(_:)` / `glassPanel()` (flou du lagon + liseré clair en dégradé, liseré or possible), `lagoonTitle()`, `PearlButtonStyle` (nacre) et `GlassButtonStyle` (verre), avec une taille `compact` et un état désactivé estompé. Les styles quittent `LoginView.swift` (inchangés à l'écran).
- `LagoonBackground(dim:)` : voile d'eau profonde pour les écrans pleins de texte.
- Pêche : le lagon animé (rayons de lumière) remplace le dégradé ; pastilles du haut et message sous l'huître en verre.
- Carte de révélation et « La marée remonte… » : panneaux de verre (liseré or pour la carte), boutons nacre / verre.
- Collection et Boutique : fond lagon assombri, comptoir, cases de l'encyclopédie, listes et coquilles en panneaux de verre (coquille équipée : liseré or).
- Missions : feuille en verre au-dessus du lagon.

**À faire**
- Essayer sur iPhone : lisibilité du blanc sur le haut clair du lagon, fluidité (rayons animés + flou derrière les panneaux).
- Sur iOS 26, envisager le vrai « Liquid Glass » (`glassEffect`) derrière `#available`, en gardant ce verre pour iOS 18.

---

## 2026-10-13 · Jules · Claude Code · branche `jules/ios-app`

Connexion des joueurs dans l'app iOS (Supabase), écrite par Jules ; le domaine pearl-inc.app est branché sur Vercel.

**Fait**
- Domaine **pearl-inc.app** relié au projet Vercel de la page d'inscription (fait par Jules).
- Écran de connexion (`Features/LoginView.swift`) sur fond de lagon animé (`Art/LagoonBackground.swift`) : **Sign in with Apple**, **code à 6 chiffres par e-mail**, ou **jouer sans compte** (joueur anonyme Supabase, à lier plus tard). Messages d'erreur en français.
- `Platform/AuthViewModel.swift` (session, nonce Apple, OTP e-mail, anonyme, déconnexion) et `Platform/SupabaseClient.swift` (URL du projet + clé « publishable », faite pour être embarquée : la sécurité repose sur les règles RLS).
- `PearlIncApp.swift` : écran de connexion tant qu'il n'y a pas de session, puis le jeu (onglets inchangés). L'écran provisoire « Connecté » de Jules n'est pas repris, le jeu existe déjà.
- Projet Xcode : paquet `supabase-swift` (2.x, versions figées dans `Package.resolved`), capacité Sign in with Apple (`ios/PearlInc.entitlements`).

**À faire**
- Dans Supabase : activer les fournisseurs Apple (Services ID + clé), e-mail en mode code (modèle d'e-mail avec `{{ .Token }}`) et connexion anonyme ; vérifier que le projet est hébergé dans l'UE.
- Dans le portail Apple Developer : cocher Sign in with Apple sur l'App ID `app.pearlinc.PearlInc`.
- Bouton « Se déconnecter » / « Lier mon compte » quelque part dans le jeu (rien pour l'instant).
- Synchroniser la progression (aujourd'hui toujours locale, malgré « Ta collection te suit ») et relier l'e-mail aux inscrits Tally (huître pionnière).

**Fragile**
- **Build non vérifié** dans cette passe (compilation interrompue) : à lancer dans Xcode. Points à surveiller avec Swift 6 : la fermeture passée à `Task` dans `AuthViewModel.run`.
- Premier lancement **sans réseau** : même « Jouer sans compte » demande Supabase, on reste bloqué sur l'écran de connexion.

---

## 2026-10-08 (suite 10) · Jules · Claude Code · branche `jules/ios-app`

Formulaires d'inscription Tally créés, publiés et branchés sur la page pearl-inc.app.

**Fait**
- Tally FR https://tally.so/r/J9N7AJ et EN https://tally.so/r/Me9oLY : e-mail (obligatoire), téléphone (iPhone Duo / autre iPhone / Android, facultatif), consentement (obligatoire), résumé de confidentialité (contact laplateformemjh@gmail.com), champs cachés `utm_source`, `utm_campaign`, `lang`, `bouton`, page de remerciement. Couleurs et police du site, icône du site en logo.
- `site/index.html` : `TALLY_URLS` renseigné ; chaque visiteur va vers le formulaire de sa langue (FR / EN).
- `docs/tally-formulaire.md` à jour (liens, 3 options de téléphone, contact).

**À faire**
- Dans Tally (Settings) : activer la notification par e-mail à chaque inscription.
- Vérifier que Tally héberge bien les données dans l'UE (texte de confidentialité).
- Envoyer une inscription test de chaque langue une fois le site en ligne, puis la supprimer.

---

## 2026-10-08 (suite 9) · Jules · Claude Code · branche `jules/ios-app`

Ouverture du bénitier en 3D ; forme stable de chaque huître pendant la révélation.

**Fait**
- Retour de Jules : le bénitier ouvert était bizarre (valve retournée en « ailes », puis valve écrasée à plat). La valve du haut est maintenant **modélisée en 3D** (`ClamArt.drawLidMesh`) : un dôme à gros plis, maillé (48 × 14 facettes), éclairé du haut à gauche, dessiné du plus loin au plus proche. Elle bascule en arrière en restant attachée le long du bord de la coquille, jusqu'à 72° : on voit son relief, puis le manteau et la perle. Fermée, c'est toujours le dessin 2D que Jules aime (fondu vers la 3D sur les premiers degrés).
- Variété du bénitier : largeur, nombre (2,5 ou 3,5) et profondeur des ondulations tirés des phases, comme les bosses et la dentelure de l'huître.
- Correction : la forme de l'huître changeait au moment de la révélation (la graine suivait le numéro de série, qui avance à l'ouverture). `GameModel.shapeSeed` ne change plus qu'à l'huître suivante.
- `docs/skins.png` : ajout de « Chaque huître est unique » (4 tirages de l'huître et du bénitier) et des étapes de l'ouverture du bénitier (0° à 180°).

**Fragile**
- Le maillage 3D du bénitier (≈ 670 facettes triées à chaque image) : à surveiller sur iPhone avec le reste du dessin.

---

## 2026-10-08 (suite 8) · Jules · Claude Code · branche `jules/ios-app`

Les huîtres de l'app iOS reprennent la direction artistique de la webapp ; bénitier refait d'après une photo.

**Fait**
- Retour de Jules : les huîtres iOS ne ressemblaient pas à celles du jeu web. Le dessin de la webapp est porté en Swift, à l'identique : `Art/ShellArt.swift` (contour, bandes de croissance en relief avec ombre portée, stries, taches, algues, balanes, reflet ; nacre irisée ; chair, depuis `src/art/shell.ts`), `Art/PearlArt.swift` (perle selon ses traits : forme, reflet, marques, fêlure ; halo, depuis `src/art/pearl.ts`), `Art/OysterArt.swift` (scène composée comme `oysterScreen.ts` : pénombre, halo, couvercle qui s'assombrit en se redressant, lumière qui filtre).
- Skins = variantes du même dessin (`ShellPalette`) : huître du lagon (couleurs exactes de la webapp), Première marée (sable, écume, liseré argent), huître d'or (bandes dorées, nacre champagne, éclats). **Bénitier** (`Art/ClamArt.swift`), d'après la photo de Jules : deux valves crème aux larges plis écailleux, jointure en zigzag aux lèvres blanches, manteau sombre irisé (bleu-vert, taches) entre les valves ; la valve du haut se soulève comme le couvercle de l'huître (le geste ne change pas), la perle se pose sur le manteau.
- Les couleurs des skins vivent avec le dessin (`Art/SkinLook.swift`) ; le catalogue (`appEconomy.ts`) ne garde que l'identifiant et la silhouette (`oyster` / `clam`).
- `docs/skins.png` régénérée.

**À faire**
- Porter aussi le lagon de la webapp (`art/lagoon.ts` : rayons, sable, caustiques, algues) : le fond iOS est encore un simple dégradé.
- Vérifier la fluidité sur iPhone : la webapp garde l'extérieur de la coquille en cache (image), l'app le redessine à chaque image.

---

## 2026-10-08 (suite 7) · Jules · Claude Code · branche `jules/ios-app`

Économie de l'app iOS codée : stock, poussière d'or, comptoir, missions du jour, skins.

**Fait**
- `src/core/appEconomy.ts` (nouveau catalogue, app iOS seulement) : barème de revente (◆ 1 … ★★ 40 ✦), prix des perles manquantes (◆ à ◆◆◆ seulement), huître à 20 ✦, missions du jour, 4 skins (huître du lagon, bénitier, première marée, huître d'or) avec leurs couleurs, produits de la boutique. Exporté vers `catalog.json`. `tests/app-economy.test.ts` vérifie l'équilibre (≈ 2,5 ✦ par huître, bénitier en 2 à 5 semaines, ★ non achetables, huître d'or en achat seulement).
- `ios/PearlCore` : `Stock` (miroir de `stock.ts`), `Missions` (3 par jour, graine = la date), `Economy`, et `Player` : stock consommé à l'ouverture, revente (jamais le dernier exemplaire ; « tout revendre » garde le plus bel exemplaire et les perles marquées), achats en poussière (huître, perle manquante, skin), skins possédés et équipé, missions et bonus, pièce d'or engloutie = 5 ✦. Les anciennes sauvegardes se chargent avec des valeurs de départ. **20 tests Swift.**
- App : barre du haut (huîtres + minuteur, poussière qui rebondit, missions avec pastille), écran « La marée remonte… » avec une huître à 20 ✦, fiche des missions, comptoir dans la collection (revente en lot ou à l'appui long, achat des perles manquantes), onglet **Boutique** (skins avec aperçu, équiper / acheter en poussière ; achats Apple désactivés), bouton Partager sur la carte (texte ; compte pour la mission).
- Dessin des skins (`Art/OysterArt.swift`, `Art/SkinLook.swift`) : silhouette et matière par skin, lumière de la perle intacte. Bénitier : grands plis en éventail, bord ondulé, manteau bleu-vert tacheté qui dépasse. Huître d'or : or martelé, reflet, éclats qui scintillent.
- `scripts/make-skin-sheet.sh` → `docs/skins.png` : planche des 4 skins, fermés et ouverts, dessinée sur le Mac avec le code de l'app.

**À faire**
- StoreKit 2 (skins, recharges, poussière), calendrier de connexion, tutoriel, image story, Core Haptics, Game Center, iCloud.
- Lancer l'app dans le simulateur (plateforme iOS à installer dans Xcode).

**Fragile**
- Le changement de jour des missions suit l'heure du téléphone (comme la webapp).
- La mission « Partager » compte le toucher du bouton, pas le partage effectif (iOS ne dit pas si le partage a abouti).

---

## 2026-10-08 (suite 6) · Jules · Claude Code · branche `jules/ios-app`

Équilibre de la poussière d'or et missions du jour (app iOS), sans code.

**Fait**
- `docs/duo-gadget.md` §6 quater : barème de revente de l'app (◆ 1, ◆◆ 2, ◆◆◆ 5, ★ 15, ★★ 40 ✦), missions du jour (3 par jour, 5 ✦ chacune, + 10 ✦ les trois), calcul par profil de joueur (≈ 65 à 200 ✦ par jour), bénitier à 2 000 ✦ ou 2,99 €, packs de poussière revus (400 / 1 200 / 3 000 ✦), prix en poussière (huître 20 ✦, pièces ◆ à ◆◆◆). Le bénitier n'est plus offert par le calendrier.
- AGENTS.md §6 : décision.

**À faire**
- Coder ce barème dans un catalogue (exporté vers l'app, pas dans les écrans), puis le stock, le comptoir, les missions et la boutique.

---

## 2026-10-08 (suite 5) · Jules · Claude Code · branche `jules/ios-app`

Création de l'app iOS, et périmètre de la 1.0 App Store.

**Fait**
- `ios/PearlCore` (Swift Package, logique pure) : générateur à graine, réglages, catalogue, tirage avec garantie et trouvailles, traits des perles, moteur d'ouverture et lustre, conversion pouce → angle, état du joueur, valeur des cartes. **8 tests Swift passent** et donnent exactement les mêmes résultats que le TypeScript (400 huîtres, ouvertures, fêlures, lustre, valeurs).
- `tests/ios-export.test.ts` + `npm run ios:export` : exporte `catalog.json` (catalogues et réglages) et `parity.json` (cas de référence) ; le test échoue si l'export est périmé. `SHAPE_WEIGHTS` et `OVERTONE_WEIGHTS` sont maintenant exportés par `core/pearlTraits.ts` (aucun changement de comportement).
- `ios/PearlInc.xcodeproj` + `ios/PearlInc` (SwiftUI, iOS 18+) : Pêche (lagon, huître dessinée par code, couvercle qui se soulève, lumière de la couleur de la perle, tremblement des rares, fêlure), geste du pouce avec résistance, « pop », ouverture automatique en fin de course, haptique, suspense selon la rareté, carte de révélation (perle, trouvaille ou huître vide), collection (encyclopédie en 2 colonnes, trouvailles, dernières perles), sauvegarde, action VoiceOver « Ouvrir l'huître ». Onglets du système (Duo). **La build passe** pour le simulateur.
- `docs/duo-gadget.md` : périmètre choisi par Jules (trouvailles, poussière d'or et revente, skins bénitier et huître d'or, boutique : recharges, poussière, skins), ajouts proposés (calendrier, Game Center, iCloud, notification, réglages), points d'attention de la boutique (probabilités avant achat, Belgique, pièces ★, consommables), architecture réelle.
- AGENTS.md : dossier `ios/`, commandes, deux décisions (§6).

**À faire**
- Installer la plateforme iOS dans Xcode (Settings → Components) pour lancer l'app dans le simulateur, et choisir l'identifiant définitif de l'app (`app.pearlinc.PearlInc` provisoire, il ne pourra plus changer une fois sur l'App Store).
- Prochaines passes : stock d'huîtres, poussière d'or et comptoir, skins, boutique StoreKit 2, tutoriel, partage, Core Haptics, décor plus riche, anglais, puis la charnière avec Xcode / iOS 27.1.

**Fragile**
- Le projet Xcode a été écrit à la main (format Xcode 16+ à dossiers synchronisés) : tout fichier ajouté dans `ios/PearlInc/` est pris automatiquement, sans toucher au projet.
- Après tout changement de catalogue ou de réglage dans `src/` : `npm run ios:export`, sinon `npm test` échoue.

---

## 2026-10-08 (suite 4) · Jules · Claude Code · branche `jules/duo-gadget`

Lecture des règles d'Apple pour l'iPhone Duo.

**Fait**
- `docs/duo-gadget.md` §5 : règles de « Designing for iPhone Duo » et « Preparing your app for iPhone Duo » (deux écrans, poses, zones réservées dont le pli, barres sur le côté, jeux qui remplissent l'écran dans chaque pose) et ce qu'elles changent pour Pearl Inc. (le pli = la charnière de l'huître, onglets du système, rien ne se perd entre les écrans).
- §7 : **l'API de la charnière existe** (`DeviceHinge` en SwiftUI, angle continu + état, `.onHingeChange`, iOS 27.1 bêta). Absente du SDK iOS 26.2 de Xcode 26.3, installé sur le Mac.

**À faire**
- Installer la version d'Xcode qui fournit iOS 27.1 ; mesurer la fréquence de l'angle et le passage d'un écran à l'autre (simulateur du Duo, Device Hub).

---

## 2026-10-08 (suite 3) · Jules · Claude Code · branche `jules/duo-gadget`

Image d'aperçu des liens et skins d'huître.

**Fait**
- `site/og.jpg` (1200×630) : lagon, huître ouverte, perle dorée qui brille, « Pearl Inc. », « iPhone Duo », « pearl-inc.app ». Pas de phrase traduite, pour servir aux posts FR et EN. Dessinée avec le code de la page, par `sh scripts/make-og.sh` (Chrome sans fenêtre, `scripts/og-image.js`).
- `site/index.html` : balises Open Graph et Twitter (titre, description, image), adresse canonique `https://pearl-inc.app/`.
- `docs/duo-gadget.md` : poussière d'or et **skins d'huître** dans le périmètre (§6 bis) : cosmétique pur, signal de lumière intact, visible sur l'écran extérieur du Duo et dans les partages ; 3 skins gagnables ou achetables, « Première marée » pour les inscrits, **huître d'or à 9,99 € en achat seulement**. Règles Apple des achats intégrés, indicateurs et calendrier mis à jour. **Proposition, à valider entre associés.**

**À faire**
- Après l'achat du domaine : vérifier l'aperçu avec les outils de LinkedIn (Post Inspector) et de X. Si le domaine change, changer les adresses absolues dans `site/index.html`.

**Fragile**
- `make-og.sh` lit le code de dessin dans le `<script>` qui suit three.js : si la page change de structure, adapter la commande `awk`.

---

## 2026-10-08 (suite 2) · Jules · Claude Code · branche `jules/duo-gadget`

Page d'inscription prête pour la mise en ligne.

**Fait**
- `site/index.html` : la page « Pearl Inc. pour iPhone Duo » (fournie par Jules) entre dans le dépôt. Branchement Tally : un lien par langue (`TALLY_URLS`), et la page transmet au formulaire `utm_source`, `utm_campaign`, `lang` et le bouton cliqué (`fin-essai`, `haut-de-page`, `bas-de-page`, `menu`). Vérifié dans le navigateur (provenance, changement de langue, aucune erreur).
- `docs/tally-formulaire.md` : contenu du formulaire FR / EN, champs cachés, texte de confidentialité (RGPD), réglages, relevés, liens de campagne.
- `.claude/launch.json` : serveur `site` (port 4280) pour prévisualiser la page.
- AGENTS.md : dossier `site/` et décision de mise en ligne (§6).

**À faire**
- Jules : créer les formulaires Tally, coller les liens ; acheter le domaine ; projet Vercel avec **Root Directory = `site`**.
- Image d'aperçu de lien (Open Graph, 1200×630) : la page n'en a pas, les posts LinkedIn et X seront sans visuel.
- Page de l'écrin pour la semaine 2.

**Fragile**
- Sans liens Tally, les boutons affichent « Les inscriptions ouvrent très bientôt ».

---

## 2026-10-08 (suite) · Jules · Claude Code · branche `jules/duo-gadget`

Périmètre du premier jeu App Store (« gadget » Duo), sans code.

**Fait**
- `docs/duo-gadget.md` : app SwiftUI native appelée **Pearl Inc.**, réduite au geste d'ouverture (huître, 8 perles, carte, collection, stock, partage, perle de bienvenue), qui grandira par mises à jour. Calée sur la page d'inscription et le plan de campagne X / LinkedIn (12 – 25 oct., décision huître / écrin le 25). Règles Apple à respecter, questions sur l'API de la charnière, architecture `ios/` (Core Swift pur, réglages partagés en JSON, tests de parité avec le TypeScript), indicateurs de traction, calendrier proposé (sortie vers mi-novembre plutôt que le 23 octobre).
- Lien vers ce document dans AGENTS.md §1.

**À faire**
- Valider le périmètre entre associés, puis inscrire les décisions en §6 (SwiftUI, une seule app, date de sortie, perle de bienvenue).
- Installer Xcode, ouvrir le compte Apple Developer, réserver le nom.

**Fragile**
- Tout repose sur l'API de la charnière, encore inconnue (§7 du document) : la vérifier avant de promettre une date.

---

## 2026-10-08 · Jules · Claude Code · branche `jules/pearl-inc`

La Maison redessinée en maison de poupée (choix de Jules), qui grandit jusqu'à Pearl Inc.

**Fait**
- `art/house.ts` réécrit : vue en coupe de trois quarts (projection oblique : un pas vers le fond décale à droite et vers le haut), sur pilotis au bout du ponton, la nuit. Pièces avec mur du fond, mur de gauche et sol (papier peint, lambris, parquet ou marbre), meubles en volume (faces avant, dessus, côté), coupes des murs et planchers, côté droit en bardage, toit à pignon avec l'enseigne, cheminée qui fume, lanterne qui vacille et se reflète dans l'eau.
- Lettres → pièces : la porte (mur de gauche de la boutique, clouée de planches avant), la lanterne, l'enseigne (« R SE » délavée → Maison Rose → Pearl Inc.), la fenêtre et le carnet (bureau de Rose, avec son portrait et une bougie), l'établi (atelier, panneau à outils), la vitrine (avec ta plus belle pièce sous verre), la boîte (grenier, elle pulse). Avant sa lettre, une pièce dort : pénombre, draps sur les meubles, toiles d'araignée.
- `houseStage(level)` (Core) = rang du joueur. Étapes : 0 cabane délavée, toit troué ; 1 l'étage ; 2 la boutique repeinte, jardinières, le chat ; 3 Pearl Inc. (façade claire et dorée, salon avec lustre et présentoirs, fanion, voiliers au mouillage) ; 4 l'aile du musée (socles, cloches de verre, tableaux, toit-terrasse) ; 5 la tour au dôme doré.
- Le décor fixe est dessiné une fois (cache par taille et par état) ; seuls les étoiles, l'eau, la fumée et les lumières s'animent.
- Écran : la scène occupe toute la largeur sous le titre.

**À faire ensuite**
- Toucher une pièce pour l'afficher en grand, avec son histoire (et plus tard ce qu'elle débloque).
- Décider du sort de la carte des marées (Codex) ; fonte des trouvailles en double ; fonctions à débloquer (Lagon, commandes, vitrine qui vend).

**Fragile / à surveiller**
- Les pièces des étapes 3 à 5 (salon, musée, tour) sont du décor : rien à y faire pour l'instant.
- Lisibilité des petits détails sur iPhone SE (la Maison est dessinée à environ 110 px par pièce).

**Vérification**
- `npm test` : 17 fichiers, 148 tests passés (`houseStage`). `npm run build` : OK.
- Les six étapes rendues à part dans le navigateur, et l'écran Maison au format 375 × 812 sur la partie de Jules (lecture seule : le calendrier du jour a été masqué le temps de la capture, puis la page rechargée, rien n'a été récupéré).

## 2026-10-06 (suite) · Jules · Claude Code · branche `jules/pearl-inc`

Perles uniques, bijoux variés, puis chasse aux bugs d'affichage et de mécanique (demande de Jules : « tout ce qui rend le jeu cheap »).

**Perles et bijoux**
- `core/pearlTraits.ts` : forme, reflet, marque rare (4 %), tirés avec la perle et sauvegardés ; facteurs de valeur. Anciennes cartes : traits par défaut (`traitsOf`). Perles marquées protégées de la fonte en lot. L'atelier teinte les perles de leur reflet.
- `core/jewels.ts` : types pendentif et broche (diadème dès le rubis), 22 modèles, métaux par rareté, 8 tailles de pierre (pendentif goutte = poire, cœur = cœur). Noms générés (« Bague trilogie aux émeraudes », « Gourmette en or jaune »…).
- Dessins : `art/pearl.ts` (formes, reflets, jumelle, étoile, lune, cœur, cerclée), `art/jewel.ts` (un dessin par modèle, griffes qui suivent la taille). `jewelYOffset()` centre chaque modèle (cartes, story, écrin).
- Collection : carnet des variantes quand on touche une case (formes / reflets / marques ; types / tailles). 6 succès.

**Bugs corrigés**
- Écrin : griffes et arêtes des pierres dessinées géantes (disque blanc sur tout le plateau) — épaisseurs minimales en pixels ajoutées par Codex, alors que l'écrin dessine dans un repère où 1 = la largeur du coffret.
- Transitions : glissement latéral sur toute la largeur au lieu du fondu (qui superposait deux écrans) ; atelier et expertise montent depuis le bas au lieu d'apparaître en fondu.
- Pêche : la coquille passait sous la consigne sur petit écran (le pied changeait de hauteur après le calcul) ; jauge de réglage masquée par défaut (`showGauge`) ; la « main fantôme » était un disque blanc qui ressemblait à une perle → un doigt dessiné.
- Haut de l'écran : l'aide d'installation et le cap du jour se recouvraient ; les bannières de succès les recouvraient aussi → un seul panneau à la fois, effacé pendant une bannière.
- Récompenses : la montée de niveau (plein écran) passait après la file de bannières et pouvait surgir en plein geste → elle passe en premier, au moment calme.
- Stock au-delà du maximum affiché « 16/10 » → « 16 » en or.
- Cartes de bijoux étroites : la ligne de stats débordait (n° coupé) → deux lignes.
- Collection : bloc « Carnet de la Crique » de Codex retiré (doublon de l'en-tête) ; barre vide sous « Mes pièces ».
- Maison : le titre recouvrait le toit, le toit sortait du cadre → la scène est dessinée sous le titre.
- Carte des marées : onglet Maison allumé, plus de perles non trouvées dévoilées, note de développeur retirée.
- Textes : « 0 jour d'affilée », comptoir de poussière d'or, bulle du premier écrin, écusson de l'écrin.

**iPhone : barre d'état, Dynamic Island, barre d'accueil** (demande de Jules, pour la version installée)
- Marges de sécurité centralisées dans `--safe-top/bottom/left/right` (sur `:root`, avec `--hud-h` et `--tab-h`, désormais visibles aussi des fenêtres ajoutées hors de `#app`).
- Ajoutées là où elles manquaient : carte agrandie de la collection, fiches (hauteur max sous la barre d'état), montée de niveau et calendrier, lettre de Rose, probabilités de l'écrin.
- Paysage sur téléphone : message « Pearl Inc. se joue en tenant le téléphone droit » (iOS ne bloque pas toujours la rotation d'une app installée).
- Vérifié avec une Dynamic Island simulée (393 × 852, 59 px / 34 px) : Pêche, fiche de progression, carte agrandie, montée de niveau, lettre, atelier.
- Au passage : la recette « Broche Baroque » était une bague et le « Pendentif Soleil » un collier (types ajoutés depuis) ; les créations suivent le type de leur recette (`craftedType`), la broche de l'atelier porte ses perles au cœur, et les icônes de l'atelier sont centrées.

**À faire ensuite**
- La Maison en maison de poupée 3/4 et le passage à Pearl Inc.
- Doublons de trouvailles (fonte) ; décider du sort de la carte des marées.
- Fonctions à débloquer (Lagon, commandes, vitrine qui vend, outils).

**Fragile / à surveiller**
- Le réglage `showHud` est abandonné au profit de `showGauge` (faux par défaut) : ceux qui voulaient la jauge doivent la rallumer.
- Vérifier le glissement entre onglets sur un vrai iPhone (fluidité des canvas animés pendant 320 ms).

**Vérification**
- `npm test` : 17 fichiers, 147 tests passés. `npm run build` : OK.
- Parcours complet dans le navigateur sur une partie neuve, en 375 × 667 (iPhone SE) puis 375 × 812 : tutoriel, premier écrin, collection, Maison, lettre, atelier, carte, quêtes, comptoir, réglages, expertise. Sauvegarde de Jules remise ensuite.

## 2026-10-06 · Jules · Claude Code · branche `jules/pearl-inc`

Revue des passes de Codex avec Jules, puis : le jeu s'appelle **Pearl Inc.**, et les **trouvailles** arrivent dans les huîtres. Branche partie de `jules/codex-retention-maison` (les changements de Codex y sont encore, à retravailler).

**Retours de Jules sur la passe Codex**
- « Trop plat partout » : ce sont surtout les **dessins** (relief, lumière, matière). La Maison ne lui plaît pas : à refaire en **maison de poupée en 3/4** (vue en coupe, pièces visibles, qui grandit jusqu'à Pearl Inc.).
- Veut plus de contenu : objets plus variés (perles, bijoux, objets), des easter eggs dans les huîtres, des fonctions à débloquer.
- iPhone Duo : conseillé de ne pas attendre la fin du jeu ; petit test natif de la charnière dès qu'un Duo est disponible.

**Fait**
- **Pearl Inc.** : nom de l'app (manifeste, titre, icône), textes d'installation, partage, image story, dorures de l'écrin. La Maison garde l'enseigne « Maison Rose » jusqu'au rang de Joaillier (niveau 20), puis devient « Pearl Inc. — Joailliers » (`houseBrand()` dans `core/house.ts`). Clés de sauvegarde inchangées.
- **Trouvailles** (`core/finds.ts`) : 25 objets, 3 albums, 5 % des huîtres à la place de la perle. Effets : pièce d'or → 15 ✦, clé d'épave → 1 écrin, bouteille → un message (8 messages, choisis par le n° de série). Réputation comme une perle de même rareté (+ découverte). 5 succès (première trouvaille, 3 albums avec titre + 1 écrin, 1 secret). Les succès peuvent maintenant donner des écrins (`album: true`).
- **Dessins en relief** (`art/finds.ts`) : les 25 objets dessinés en code avec la même lumière (dégradé de matière, liseré, reflet, ombre de contact) ; quelques détails animés (compte à rebours du jeton, diode de la clé USB, aiguille de la boussole, inscription de l'anneau, éclats du diamant).
- Pêche : l'objet est dessiné dans la coquille, la lumière prend sa couleur et vacille ; carte « Ce n'est pas une perle… », son dédié, bouton Partager. Collection : volet « Trouvailles » (apparaît après la première), rangé par album avec avancement.

**À faire ensuite** (choix de Jules)
1. Perles uniques (forme, reflet, marques) et bijoux plus variés (types, métaux, tailles de pierre).
2. Dessins plus riches partout (coquille, perles, bijoux, décors).
3. La Maison en maison de poupée 3/4, et le passage à Pearl Inc.
4. Fonctions à débloquer (Le Lagon niv. 8, commandes clients, vitrine qui vend, outils de pêche).
5. Décider du sort de la carte des marées et de l'atlas de Codex (ses 15 « rumeurs » font doublon avec les trouvailles).

**Fragile / à surveiller**
- Les doublons de trouvailles ne se fondent pas encore en poussière d'or, et la poussière n'achète pas de trouvaille manquante.
- Le volet « Trouvailles » fait 4 onglets dans la collection : vérifier la largeur sur iPhone SE.
- Probabilités des perles changées (vide 9 %, blanche 38 %) : écart au cahier, à valider avec Mathys.

**Vérification**
- `npm test` : 16 fichiers, 138 tests passés. `npm run build` : OK.
- Dans le navigateur (375 × 812), sur une copie de la sauvegarde : ouverture d'une huître à trouvaille (jeton), carte, montée de niveau, volet Trouvailles, carte de la bouteille avec son message. Sauvegarde de Jules remise ensuite.

## 2026-10-06 · Codex · branche `jules/codex-retention-maison`

Atlas des trouvailles filtrable et projection enrichie des destinations, dans la DA « lagon lumineux + luxe ».

**Fait**
- Remplacement du cabinet de curiosités par l’Atlas : filtres synchronisés avec les destinations sur la carte, cartes en grille et compteurs de découverte.
- La Crique reprend les perles du catalogue V1 et leur état réel dans la collection : les perles inconnues restent anonymes, les découvertes affichent leur nombre d’exemplaires.
- Ajout de 15 trouvailles illustrées en SVG (cinq pour le Jardin d’algues, l’Épave des échos et la Faille d’azur), entre perles, bijoux et objets insolites.
- Les destinations futures restent verrouillées et leurs objets sont signalés comme des rumeurs. Aucun tirage, taux, valeur, récompense ou règle n’a changé.

**À faire ensuite**
- Choisir séparément les rumeurs qui méritent de devenir du contenu jouable, puis décider de leur découverte, leur économie et leur progression.

**Fragile / à surveiller**
- Noms et objets futurs sont une proposition de contenu ; ils ne font pas partie du catalogue de jeu.
- Confirmer les illustrations et la lisibilité sur iPhone réel avant d’intégrer de nouvelles destinations au gameplay.

**Vérification**
- `npm test` : 15 fichiers, 127 tests passés.
- `npm run build` : TypeScript et build Vite réussis.
- `git diff --check` : aucun problème d’espacement.
- Vérification visuelle et interactive de la Crique et des trois destinations dans le navigateur, au format par défaut et à 375 × 812.

## 2026-10-06 · Codex · branche `jules/codex-retention-maison`

Refonte de la Maison et concept de progression du monde, dans la DA « lagon lumineux + luxe ».

**Fait**
- Maison : remplacement de la façade rectangulaire par une boutique maritime sur pilotis, à pignon et toit dissymétrique, avec fenêtres et porte cintrées, cheminée, jardinières, enseigne émaillée, lanterne et vitrine. Les restaurations du carnet continuent de piloter l'apparition des éléments.
- Carte des marées : nouvel écran accessible depuis la Maison, avec La Crique et trois destinations annoncées (Jardin d’algues, Épave des échos, Faille d’azur), une progression d'encyclopédie de la crique, et un aperçu d'objets insolites (coquillage-radio, jeton « Continue ? », bouton de scaphandre).
- Ces lieux et trouvailles sont des pistes visuelles uniquement : aucune zone n'est déblocable, aucun objet n'est tiré, aucun taux ni règle de jeu ne change.
- Événements `map_viewed` et `map_destination_previewed` pour mesurer l'intérêt pour cette projection du monde.

**À faire ensuite**
- Valider le style et le niveau de détail de la Maison et de la carte avec Jules ; décider séparément quelles destinations et quels objets entrent dans le jeu.

**Fragile / à surveiller**
- Vérifier la lisibilité des détails dessinés en Canvas sur petit écran et les performances sur iPhone réel.
- La carte a volontairement quatre destinations de démonstration, sans calendrier, conditions de déblocage ni nouveaux objets de catalogue.

**Vérification**
- `npm test` : 15 fichiers, 127 tests passés.
- `npm run build` : TypeScript et build Vite réussis.
- `git diff --check` : aucun problème d'espacement.
- Vérification visuelle dans le navigateur sur le format par défaut et à 375 × 812 : parcours Maison → carte → sélection de l’Épave, retour lisible vers la Maison.

## 2026-10-06 · Codex · branche `jules/codex-retention-maison`

Passe UX / rétention et rendu procédural des objets, en conservant la direction « lagon lumineux + luxe ».

**Fait**
- Pêche : aperçu de la prochaine quête du jour sous la barre de ressources, avec son avancement et un accès direct à la fiche des quêtes. L’aperçu se masque pendant le tutoriel, un geste ou une révélation.
- Collection : progression unique Perles / Bijoux / Créations, atlas séparé des cartes possédées, et raccourci vers l’action correspondante.
- Maison : prochaine lettre ou prochain niveau mis en avant, vitrine UI de la pièce maîtresse quand elle est restaurée ; façade enrichie en bois flotté, bardeaux irréguliers, reflets et détails plus doux.
- Objets : formes et irisations plus différenciées pour les perles ; saphir, émeraude et rubis ont maintenant des tailles distinctes, avec un serti plus détaillé.
- Nouveaux événements analytics pour mesurer l’usage des nouveaux raccourcis. Aucun changement aux règles, probabilités ou valeurs.

**Fragile / à reprendre**
- Rendu procédural à valider sur iPhone réel (notamment les performances du Canvas en continu et la lisibilité aux petites tailles).
- Le contenu de la table de tirage reste celui de la V1 ; toute extension de catalogue demandera son équilibrage et une décision distincte.

**Vérification**
- `npm test` : 15 fichiers, 127 tests passés.
- `npm run build` : TypeScript et build Vite réussis.

## 2026-10-05 (22) · Jules · Claude Code · branche `jules/refonte-visuelle`

Refonte visuelle, 1re passe : décors détaillés et design général. Direction choisie par Jules : tout en code animé, « lagon lumineux + luxe ».

**Fait**
- `art/lagoon.ts` (Pêche) : eau turquoise claire vers la surface, ondulation de la surface, 6 rayons de soleil qui ondulent, récif et coraux au loin dans la brume, sable avec rides en perspective, galets et étoiles de mer, caustiques (motif généré, sans couture, deux nappes qui glissent), algues qui ondulent, bulles, plancton, banc de poissons toutes les 22 s, ombre de l'huître, vignette. Le fixe est calculé une fois par taille d'écran (≈ 0,5 ms par image mesuré sur Mac).
- `art/shell.ts` : coquille en relief (lumière du dessus, ombres portées entre les bandes, liserés), stries rayonnantes, taches, algues, balanes ; dessinée une fois puis gardée en cache.
- **Écrin plat de joaillier en cuir, en 3D** (piste D choisie par Jules sur une planche de 4 pistes, après trois versions refusées : monogramme « É », coffret plat, coffret de velours) : `art/ecrin3d.ts` modélise un étui plat aux coins à peine arrondis, vu d'assez haut (46°), en vraie 3D dessinée au Canvas 2D (projection perspective, faces cachées). Cuir lisse éclairé face par face (diffus + reflet satiné) avec un léger grain ; dorures poussées au fer tracées en vraie perspective (double filet, fleurons d'angle, cartouche à la perle, « MAISON ROSE ») ; filet d'or sur les tranches ; fermoir à poussoir. Le couvercle s'ouvre comme un livre avec le geste (`LID_RATIO` : 180° de geste ≈ 115° de couvercle) et découvre un plateau de velours bleu nuit ; l'intérieur du couvercle est capitonné de velours (coutures en losanges, boutons) avec un écusson de satin « Maison Rose – Perles fines ». Le bijou est **couché à plat sur le plateau**, en perspective (dessiné dans le repère du plateau), et reste dans le coin ouvert entre le bord de la base et le dessous du couvercle ; lumière et étincelles restent à l'écran. Cuirs : bleu nuit, bordeaux, vert anglais, cognac (`art/ecrin.ts`).
  - Retours de Jules sur cette version : « on voit le couvercle à travers » et « les bijoux flottent ». Causes : les faces étaient cachées selon leur orientation « vue de très loin » ; en perspective, un couvercle presque de profil perdait ses deux faces (on voyait à travers). Visibilité maintenant calculée depuis la vraie position de l'œil (`facing`). Le cuir ivoire et ses filets d'or ressemblaient à l'intérieur clair : remplacé par du cognac, et l'intérieur du couvercle est devenu du velours capitonné.
- **Transition entre écrans en fondu enchaîné** (retour de Jules : « une bande de pixels qui bug à gauche ») : le glissement de 24 px découvrait une bande vide sur un bord, maintenant que les écrans couvrent tout l'écran. L'ancien écran reste dessous pendant le fondu (`main.ts`).
- `art/salon.ts` (Écrins) : mur de soie prune à motif losangé, lumières floues (bokeh), plinthe et filet doré, table de velours sombre, faisceau chaud, flaque de lumière, ombre de l'écrin, poussières dorées qui scintillent, vignette.
- `art/house.ts` : cratères de la lune, nuages, phare au loin dont le feu tourne, reflet de la lune et de la lanterne sur l'eau, lucioles.
- `style.css` (section « Refonte visuelle ») : fond « galerie » bleu nuit + motif d'écailles dorées ; barres en verre fumé à filet doré, onglet actif doré ; boutons principaux en or, secondaires en nacre ; cartes avec liseré intérieur et relief ; fenêtres en velours nuit ; vitrines de verre pour les listes.

**Prochaines passes possibles**
- Perles plus réalistes (irisation, reflets), effets de révélation (particules, rayons), cartes « foil », icônes, atelier et expertise, images story dans le nouveau style.

**Fragile**
- `ctx.filter` n'existe pas sur Safari : ne pas l'utiliser pour les flous (dégradés à la place).

---

## 2026-10-05 (21) · Jules · Claude Code · branche `jules/affichage`

Défauts d'affichage, passés en revue sur 375×812, 375×667 (iPhone SE) et 320×568.

**Fait**
- **Fond plein écran** : les écrans occupent tout l'écran, sous la barre du haut et sous les onglets (plus de bande vide). Barre du haut et onglets flottent par-dessus ; `--hud-h` et `--tab-h` (sur `#app`) décalent le contenu. La barre du haut a un voile dégradé pour rester lisible quand le contenu défile dessous.
- **Scènes huître et écrin** : centrées dans la bande libre entre la barre du haut et le pied (message + jauge) grâce à `features/nav/insets.ts` (`visibleBand`). Avant, l'huître touchait le message sur petit écran.
- **Cartes** : la carte révélée ou agrandie rapetisse selon la hauteur disponible (et plus encore avec la bulle du tutoriel ou la bannière « Écrin gagné ») ; l'illustration et le texte suivent la taille de la carte (requêtes de conteneur) ; si rien ne tient, la fenêtre défile au lieu d'écraser la carte. Jauge et message masqués sous la carte révélée.
- **Petites cartes** : taille et valeur (métal et estimation pour les bijoux) au lieu de deux mesures coupées.
- **Écrans étroits** (320 pt) : barre du haut resserrée (elle débordait), grilles de 2 cartes et 3 cases d'encyclopédie (au lieu d'une carte géante par ligne).
- Barres de défilement masquées (comme sur iPhone) ; « aucune création pour l'instant » au lieu de « 0 création ».

**Fragile**
- Les scènes mesurent la barre du haut et le pied au redimensionnement : si on change leur hauteur, vérifier que l'huître reste centrée.
- `:has()` et les requêtes de conteneur demandent iOS 16.4 ou plus récent.

---

## 2026-10-05 (20) · Jules · Claude Code · branche `jules/finitions`

Finitions : partage des créations, et parcours d'un nouveau joueur rejoué de bout en bout.

**Fait**
- Les créations de l'atelier se partagent comme les perles et les bijoux : image story (`renderCraftedStoryImage`), bouton Partager sur la carte agrandie et sur l'écran de résultat. `craftedJewel` est passé dans `art/atelier.ts` (utilisé par le dessin et par l'image).
- Parcours rejoué (4 huîtres du tutoriel → fin) : à la fin du tutoriel, le calendrier s'ouvrait avant les succès, le niveau 3 et les lettres, juste quand le joueur doit aller vers son premier écrin guidé (cahier §15). Le calendrier ne s'ouvre plus tout seul pendant la séance où l'on découvre le jeu (il reste dans la fiche des quêtes, et s'ouvrira à la prochaine visite).
- Ordre constaté ensuite : « Première perle » → « Geste parfait » → niveau 3 (rappel des 2 lettres de la Maison) → onglet Écrin avec la bulle du premier écrin. Pastille 2 sur la Maison.

---

## 2026-10-05 (19) · Jules · Claude Code · branche `jules/atelier`

L'Atelier (cahier §6), première version jouable.

**Fait**
- Core (tests : `tests/atelier.test.ts`) :
  - `setting.ts` : `SettingEngine` (fermeture 0…1 → durée, régularité mesurée sur une fenêtre de temps, verdict parfait / bien / brusque / hésitant) ; lâcher avant la fin recommence sans pénalité ;
  - `atelier.ts` : 8 recettes (niveaux 5 à 12), 4 montures, `pickPearls` (meilleures perles, garde un exemplaire), `craft`, `craftStars` ; `CraftedCard`, `PlayerState.craftedCards`, statistiques et 4 succès d'atelier.
- `input/pinch.ts` : pincement à deux doigts (ou un doigt vers le bas). Sur Duo, une source « charnière » donnera les mêmes `SettingSample`.
- `art/atelier.ts` : l'établi (bois, feutre, pliure) ; perles à gauche, monture à droite, qui se rejoignent ; le bijou serti qui brille. `art/jewel.ts` : perles en couleur (`Jewel.pearlColors`) et bagues à perle.
- `features/atelier/` : carnet de recettes (ingrédients, ce qui manque, avertissement « dernier exemplaire »), établi, résultat (étoiles, carte « Fait main »). Entrée dans la Maison ; volet « Créations » dans la collection ; la vitrine de la Maison peut montrer une création.
- Le déblocage « Atelier » du niveau 5 est marqué disponible ; les lettres 4 et 5 renvoient à l'atelier.

**À régler sur iPhone**
- Le confort du pincement (écart de 140 pt, durée idéale 350–1000 ms) ; un doigt qui glisse vers le bas marche aussi.

**À décider avec Mathys**
- Recettes, montures payées en poussière d'or (provisoire), étoiles et valeurs ; création libre, parures et autres mini-jeux plus tard.

---

## 2026-10-05 (18) · Jules · Claude Code · branche `jules/calendrier`

Rendez-vous quotidiens (cahier §15) : calendrier de connexion et série de jours.

**Fait**
- `src/core/daily.ts` (tests : `tests/daily.test.ts`) : `CALENDAR` (7 cases), `claimDaily`, `canClaimDaily`, série et joker (`streakIfClaimed`, `jokerAvailable`). `PlayerState.login`. Deux succès de fidélité (7 et 30 jours).
- `src/features/progress/dailyCalendar.ts` : le calendrier (7 cases, la case du jour en or, la série avec sa flamme, l'état du joker).
- Il s'ouvre tout seul une fois par jour, en premier dans la file des célébrations (`shell.showRewards()`, appelée aussi au lancement et au retour dans l'app) ; ligne « jours d'affilée » en haut de la fiche des quêtes ; la case à récupérer compte dans la pastille du bouton Quêtes.

**Fragile**
- Comme les quêtes : le jour suit l'heure du téléphone.

---

## 2026-10-05 (17) · Jules · Claude Code · branche `jules/maison`

La Maison, début du fil narratif, en 4e onglet (choix de Jules).

**Fait**
- `src/core/house.ts` (tests : `tests/house.test.ts`) : 7 lettres de grand-mère Rose (niveaux 1, 3, 4, 5, 6, 8, 10), chacune restaure un élément ; `readChapter` (récompense une seule fois), `unreadChapters`, `restoredFeatures`, `houseStageName` (la cabane du ponton → … selon le rang). `PlayerState.chaptersRead`.
- `src/art/house.ts` : la cabane au crépuscule (ciel, lune, mer animée, ponton) et ses éléments restaurés : porte décondamnée, lanterne allumée, enseigne « Maison Rose », fenêtre éclairée avec le carnet, établi, vitrine avec la plus belle pièce du joueur, boîte qui luit (mystère de la perle maudite). Éclat quand un élément apparaît.
- `src/features/house/houseScreen.ts` : la scène, le nom de la Maison, le carnet (lettres nouvelles, lues, scellées, « La suite… niveau 15 ») et la lecture sur papier ; ranger une lettre restaure l'élément sous les yeux du joueur.
- Onglet Maison (verrouillé pendant le tutoriel, pastille des lettres à lire) ; la célébration de niveau rappelle les lettres qui attendent.

**À décider avec Mathys**
- Le prénom de la grand-mère, le nom de la Maison, les textes, le rythme des lettres, la suite de l'histoire (chapitre 8 au niveau 15).

---

## 2026-10-05 (16) · Jules · Claude Code · branche `jules/succes-quetes`

Succès, titres et quêtes du jour.

**Fait**
- Core (tests : `tests/progression.test.ts`) :
  - `achievements.ts` : 24 succès (pêche, geste, écrins, expertise, poussière), paliers bronze / argent / or, 2 secrets, titres, `wearTitle` ;
  - `quests.ts` : quêtes du jour tirées par date (graine = AAAA-MM-JJ local), sans quête d'écrin tant que les écrins ne sont pas débloqués, série « sans fêlure » qui repart à zéro ;
  - `progression.ts` : `afterEvent` (statistiques + quêtes + succès), appelé par `recordOpening`, `recordEcrin`, `recordExpertise`, `meltCard` ; `claimQuest` (récompense, écrin bonus au 3e) ; `unlockAchievements`.
  - `PlayerState` : `stats`, `achievements`, `title`, `quests`.
- Interface :
  - bannières « Succès débloqué » / « Quête terminée » en haut, une à une, puis la montée de niveau (`ctx.showRewards()`, ex-`showLevelUps`) ; toucher une bannière ouvre les succès ou les quêtes ;
  - bouton Quêtes dans la barre du haut (badge et lueur dorée quand une récompense attend) et fiche des quêtes ;
  - « Ma progression » en deux volets : Progression (plus de statistiques) et Succès (avancement, secrets, titres à porter) ; lien « Réglages du prototype » (la roue dentée a quitté la barre du haut).
- Tests existants : récompenses de succès coupées dans `dust.test.ts` et `levels.test.ts` pour garder leurs comptes.

**À décider avec Mathys**
- Liste des succès, titres, barèmes ; quêtes hebdomadaires et série de jours (cahier §15) plus tard.

**Fragile**
- Les quêtes changent à minuit selon l'heure du téléphone : changer l'heure à la main permet de les renouveler (à verrouiller côté serveur plus tard).

---

## 2026-10-05 (15) · Jules · Claude Code · branche `jules/niveaux`

Niveaux, réputation et rangs (cahier §8-9), pour sentir l'évolution dans la bêta.

**Fait**
- `src/core/levels.ts` (pur, testé dans `tests/levels.test.ts`) : courbe de niveau, rangs et déblocages du cahier, récompenses, barème de réputation, `gainReputation`. `PlayerState.reputation` et `rewardedLevel`. `pearlTier` est passé dans `catalog.ts` (réexporté par `dust.ts`).
- La réputation est donnée dans le Core : `recordOpening`, `recordEcrin`, `recordExpertise`. Les vues n'ont rien à calculer.
- Barre du haut : anneau de niveau qui se remplit, « +N » doré à chaque gain ; huîtres au-delà du maximum en doré.
- `src/features/progress/` : célébration de montée de niveau (rayons, médaille, récompenses, prochain déblocage et rang suivant) et fiche « Ma progression ». La célébration attend un moment calme (`ctx.showLevelUps()` quand une carte se ferme, en fin d'expertise, en changeant d'onglet) et jamais pendant le tutoriel : à la fin du tutoriel, on arrive niveau 3 avec 6 huîtres, 30 ✦ et un écrin en plus.
- Réglages : 3 curseurs (réputation de base et croissance par niveau, écrin tous les N niveaux).
- Tests existants : ceux qui comptent huîtres et écrins coupent les montées de niveau (`levelBaseXp: 1e9`).

**À décider avec Mathys**
- Barème de réputation, courbe et récompenses.
- Rien ne se débloque vraiment aux rangs pour l'instant (atelier, commandes… sont « à venir ») : il faudra brancher les vrais déblocages au fur et à mesure.

**Corrigé en passant**
- Carte agrandie de la collection affichée en haut de la page (sous la barre) quand on avait défilé : l'animation d'entrée d'écran restait appliquée (`animation-fill-mode: both` sur un `transform`), ce qui faisait de l'écran le repère des éléments `position: fixed`. Passée en `backwards`.

**Fragile**
- Les joueurs existants repartent du niveau 1 (pas de rattrapage de la réputation passée).
- Ne pas laisser d'animation de `transform` appliquée sur un écran : les surcouches `position: fixed` à l'intérieur se décaleraient.

---

## 2026-10-05 (14) · Jules · Claude Code · branche `jules/navigation`

Retour de Jules : l'UI/UX des onglets ne montrait pas d'évolution dans le jeu.

**Fait**
- `src/features/nav/` : coquille de l'app (`shell.ts`) et icônes SVG (`icons.ts`). `main.ts` ne fait plus que monter les écrans.
- Onglets en bas (Pêche, Écrins, Collection) : icônes, pilule qui glisse vers l'onglet actif, pastilles (écrins à ouvrir, nouvelles cartes), transition d'écran dans le sens des onglets. Réglages : roue dentée en haut à droite.
- Écrins verrouillé (cadenas + message) jusqu'au premier écrin, puis l'icône pulse en doré jusqu'à la première visite (`isEcrinUnlocked` dans `core/tutorial.ts`).
- Barre de ressources : huîtres x/10 + minuteur (cachée pendant le tutoriel, rouge à 0), poussière d'or ; rebond quand la valeur monte. Le compteur sous la coquille a été retiré (doublon).
- Collection : cartes « Nouveau » (contour lumineux) et point sur le volet Perles / Bijoux qui en contient ; `Settings.seenSerial` (les cartes déjà là lors de la mise à jour ne sont pas comptées comme nouvelles) ; `newCardsSince` dans `core/collection.ts`.
- Tests : `tests/navigation.test.ts`.

**Fragile / à revoir**
- Sur iPhone : vérifier que la barre du bas ne gêne pas le geste d'ouverture (le pouce part juste au-dessus) et la marge de la barre de geste iOS.
- Les icônes sont provisoires (phase 2).

---

## 2026-10-05 (13) · Jules · Claude Code · branche `jules/poussiere-or`

Poussière d'or (cahier §7), qui achète aussi des écrins (demande de Jules).

**Fait**
- `src/core/dust.ts` (pur, testé dans `tests/dust.test.ts`) : fonte d'un doublon, fonte en lot des doublons ordinaires, pièces manquantes, achat d'une pièce, achat d'un écrin. `PlayerState.dust` (0 par défaut : les anciennes sauvegardes se chargent sans migration) ; `fromDust` sur les cartes achetées.
- `jewels.ts` : la fabrication d'un bijou d'une rareté donnée est sortie de `rollJewel` (`jewelOfRarity`), sans changer le tirage (mêmes nombres aléatoires, mêmes résultats).
- Réglages : barème par rareté (`dustTier0…5`), `dustBuyMultiplier`, `dustEcrinPrice` (curseurs pour les deux derniers) ; bouton debug « Ajouter 200 ✦ ».
- Collection : barre « poussière d'or » qui ouvre le comptoir (fondre en lot, acheter un écrin, pièces manquantes avec leur prix). Carte agrandie : bouton « Fondre » sur les doublons, à confirmer d'un second toucher. Une pièce achetée s'ouvre aussitôt en grand, marquée « Obtenue avec la poussière d'or ».
- Écrin vide : bouton « Acheter un écrin · 60 ✦ » (hors tutoriel).
- Analytics : `dust_shop_viewed`, `dust_melted`, `dust_piece_bought`, `dust_ecrin_bought`.
- Vérifié dans le navigateur (375×812) : fonte en lot (garde le meilleur exemplaire et le bijou parfait), fonte d'une carte, achat d'un bijou manquant, achat d'un écrin qui s'ouvre aussitôt.

**À décider avec Mathys**
- Le barème et les prix (§6) ; s'il faut aussi pouvoir racheter une pièce déjà obtenue (aujourd'hui : non, seulement les manquantes).

---

## 2026-10-05 (12) · Jules · Claude Code · branche `jules/correctifs-iphone`

Retours du premier test sur iPhone.

**Fait**
- **Coins carrés du reflet holographique** sur des cartes arrondies : Safari iOS ne découpe pas toujours les calques animés selon les coins de la carte. Les calques holo et « variante » héritent désormais des coins arrondis (`border-radius: inherit`) et les cartes isolent leur contenu (`isolation: isolate`).
- **Ouverture à une main** :
  - course du pouce raccourcie : pop à 70 pt, révélation à 267 pt (avant : 378 pt) ;
  - ouverture automatique : lâcher au-delà de 115° laisse le couvercle finir seul en 240 ms (`src/input/thumb.ts`, réglage « Ouverture automatique à partir de ») ; pour l'écrin, jamais avant la fin de la zone de l'angle d'éclat (121°) ;
  - vitesses rapportées à la nouvelle course (fêlure 380 °/s, « immobile » 45 °/s) ; angle d'éclat resserré à 55–115° ;
  - lustre mesuré dans la zone fragile seulement, pour que l'ouverture automatique ne le fausse pas ;
  - réglages sauvegardés sous `perle.tuning.v2` : les anciens réglages enregistrés sur le téléphone sont ignorés.
- Vérifié dans le navigateur : un seul geste de 235 pt ouvre l'huître jusqu'à la carte (lustre S) ; lâcher à 98° laisse la coquille entrouverte ; écrin lâché à 115° reste ouvert, repris et lâché après 121° finit seul.

**À revérifier sur iPhone**
- Les coins des cartes holo (le défaut n'apparaît pas dans le navigateur du Mac, la correction n'a donc pas pu y être constatée).
- Le confort d'une main, et si la fêlure est trop facile ou trop rare avec le nouveau seuil.

---

## 2026-10-05 (11) · Jules · Claude Code · branche `jules/expertise`

**Fait**
- Expertise à la loupe (cahier §7) :
  - Core `src/core/expertise.ts` : bijoux éligibles, inclusions déterministes par carte (3 / 4 ★ / 5 légende), détection sous le viseur, note (Excellent / Bon / Non concluant), `recordExpertise` qui revalorise la carte une seule fois.
  - Mini-jeu `src/features/expertise/` : intro, loupe cerclée de laiton au-dessus du doigt avec vue ×2,2, inclusions (point, plume, aiguille) visibles seulement dans la loupe, viseur qui se remplit, marques dorées sur les inclusions trouvées, barre de temps (alerte sonore les 5 dernières secondes), certificat à la fin.
  - Bouton « Expertiser à la loupe » sous la carte révélée de l'écrin et dans la carte agrandie (volet Bijoux) ; certificat affiché sur la carte et sur l'image story (plusieurs mentions possibles).
- Nouveaux réglages (durée, tolérance, temps sur une inclusion) et événements `expertise_started`, `expertise_finished`. 7 tests de plus (76 au total).
- Corrigé pendant les tests :
  - position du doigt calculée depuis l'écran plutôt que `offsetX`/`offsetY` (les marques tombaient à côté des inclusions visées) ;
  - un échec de `setPointerCapture` empêchait d'enregistrer le doigt ;
  - la barre du haut garde sa place pour que la pierre ne saute pas au début et à la fin ;
  - accords « 1 huître ouverte » / « 1 écrin ouvert » dans la collection ;
  - délai d'apparition inutile sur le bouton « Commencer ».
- Vérifié dans le navigateur : rubis (4 inclusions) → 3 trouvées puis fermeture = « Non concluant » sur une carte, puis sur une autre carte 4/4 = « Excellent », 4 000 € → 5 000 € ; certificat sur la carte et l'image story ; bouton présent dans l'écrin, fermeture avant de commencer sans consommer la tentative.

**Fragile / à surveiller**
- À tester au doigt sur iPhone : décalage de la loupe (96 px au-dessus du doigt), taille du viseur, durée de 20 s.
- Pendant les tests, une 1re expertise lancée avant la correction de la position du doigt s'est terminée en arrière-plan. Pas d'impact sur le code final, mais cela montre que l'expertise continue tant que la fenêtre est ouverte (normal).

---

## 2026-10-05 (10) · Jules · Claude Code · branche `jules/variante-rare`

**Fait**
- Variante rare de l'éclat parfait (cahier §7) : `JEWEL_VARIANTS` (Aurore, Nuit, Givre), `rollRareVariant`, `withVariant` dans `src/core/jewels.ts` ; tirée à l'ouverture de l'écrin (`variantIfPerfect`), appliquée seulement sur éclat parfait, valeur ×2 (`recordEcrin`). La carte garde le bijou de base + `variant`, l'affichage applique la variante.
- Écrin : au moment de l'éclat parfait, le bijou se transforme (couleurs de la variante, double gerbe d'étoiles, triple tintement, « Variante rare : Aurore ! »), suspense maximal à la révélation.
- Carte, image story, texte de partage et collection (« N variantes rares », plus belle pièce avec sa variante) ; liseré irisé animé sur les cartes de variante ; panneau « Probabilités » complété.
- Corrigé : pendant le suspense de révélation, le bijou disparaissait de l'écrin (il était lu dans l'écrin en cours, vidé à l'enregistrement de la carte).
- Corrigé : la mention dorée (« Éclat parfait », « Variante rare ») s'affichait en rouge, écrasée par une règle CSS plus loin.
- Nouvel événement : `ecrin_variant`. 5 tests de plus (69 au total).
- Vérifié dans le navigateur : écrin préparé (solitaire diamant, angle 90°, variante Aurore promise) → transformation à l'éclat parfait → carte « Solitaire diamant · Aurore » à 37 870 € → collection et image story.

**Fragile / à surveiller**
- La correction du bijou qui disparaissait pendant le suspense est vérifiée par lecture du code, pas par capture d'écran (le suspense est passé trop vite pour la capture).
- Les variantes et leurs 12 % sont une proposition à valider avec Mathys (AGENTS.md §6).

---

## 2026-10-05 (9) · Jules · Claude Code · branche `jules/partage-bijoux`

**Fait**
- Partage des cartes de bijoux : bouton « Partager » sous la carte révélée de l'écrin et sous la carte agrandie (volet Bijoux).
- `src/art/storyImage.ts` refait autour d'une mise en page unique (`StorySpec`) : perles sur fond « eau profonde » et nacre, bijoux sur fond « nuit chaude » et velours, avec scintillements, reflet holographique (◆◆◆ et plus, ou éclat parfait), mention « Éclat parfait » et « Estimation fictive ». Le titre rétrécit s'il est trop long.
- Cadres des bijoux, format des euros et des carats déplacés dans `src/art/cardStyle.ts` (partagés entre la carte à l'écran et l'image).
- `shareButton.ts` : `pearlShareButton` et `jewelShareButton` ; l'événement `card_shared` indique `kind` (pearl / jewel).
- Vérifié dans le navigateur : images générées pour une bague bonbon, un solitaire diamant (éclat parfait) et le diadème des Abysses ; image de perle inchangée ; bouton présent dans l'écrin et dans la collection.

**Fragile / à surveiller**
- La légende vaut des centaines de milliers d'euros fictifs (formule du prototype : estimation × carats, et elle fait 40 à 45 ct). Cohérent avec le prototype, à rééquilibrer peut-être.

---

## 2026-10-05 (8) · Jules · Claude Code

**Fait**
- **Écrin** (cahier §7), inspiré du prototype Duo :
  - Core : `src/core/jewels.ts` (10 raretés, tirage, garantie ★ après 20), `src/core/glint.ts` (ouverture sans fêlure + angle d'éclat ; `tick()` à chaque image car un pouce immobile n'envoie plus de mesures), écrins dans `player.ts` (gain, écrin en cours sauvegardé, cartes de bijoux).
  - Dessin : `src/art/jewel.ts` (bague, collier, bracelet, boucles, diadème, pierres taillées, scintillements), `src/art/ecrin.ts` (velours, satin capitonné, filets d'or, monogramme « É »).
  - Écran `src/features/ecrin/` : vue de dessus, couvercle qui se relève (extérieur velours puis satin « Maison · Écrin »), scintillement selon la proximité de l'angle, éclat parfait (étoiles, tintement), jauge d'éclat dorée, suspense selon la rareté, « pouet » pour le toc, panneau « Probabilités », écran « Pas d'écrin » avec la progression.
  - Premier écrin guidé : bulles d'aide et jauge d'éclat toujours visible.
  - Onglet « Écrin » avec pastille (écrins à ouvrir), annonce « Écrin gagné ! » sous la carte de perle.
  - Collection en deux volets Perles / Bijoux (encyclopédie des 10 raretés avec la plus belle pièce, tri, filtre, carte agrandie).
- Réglages : tolérance, temps à tenir, vitesse « immobile », huîtres par écrin. Icône ⚙︎ pour l'onglet Réglages (place pour 4 onglets).
- Nouveaux événements : `ecrin_earned`, `ecrin_shown`, `ecrin_perfect`, `ecrin_reveal`, `ecrin_odds_viewed`. 17 tests de plus (64 au total).
- Vérifié dans le navigateur : 1er écrin guidé (bracelet à l'émeraude, angle 90°) → arrêt sur l'angle → éclat parfait → carte à 6 071 € avec mention ; 2e écrin ouvert d'un trait → collier en argent sans bonus ; écran « Pas d'écrin » ; volet Bijoux ; annonce « Écrin gagné ! » à la 8e huître.

**À faire ensuite**
- Partage des cartes de bijoux (l'image story ne gère que les perles).
- Variante rare en cas d'éclat parfait (cahier §7), expertise à la loupe, poussière d'or.

**Fragile / à surveiller**
- À 90°, le couvercle est vu par la tranche (vue de dessus) : il disparaît un instant. Logique, mais à juger sur téléphone.
- L'éclat parfait demande de tenir le pouce immobile ; le tremblement naturel du doigt sur iPhone est à vérifier (curseurs « tolérance » et « vitesse immobile » dans Réglages).

---

## 2026-10-05 (7) · Jules · Claude Code

**Fait**
- Stock d'huîtres (`src/core/stock.ts`) : 10 maximum, 1 qui revient toutes les 20 minutes (choix bêta, voir AGENTS.md §6). Le minuteur ne tourne que quand le stock n'est pas plein ; une horloge reculée ne fait rien gagner.
- Les 4 huîtres du tutoriel sont offertes ; une huître déjà tirée (page rechargée) n'est jamais payée deux fois.
- Indicateur de stock sous l'huître (pastilles + « +1 dans mm:ss »), masqué pendant le tutoriel.
- Stock vide : écran « La marée remonte… » avec compte à rebours et bouton vers la collection ; l'huître revient automatiquement à zéro (avec un carillon).
- Réglages : curseurs « Stock maximum » et « Recharge » ; boutons « Remplir » / « Vider le stock » pour tester.
- Nouvel événement : `stock_empty`. 8 tests de plus (47 au total).
- Huître remontée un peu à l'écran pour laisser la place à l'indicateur.
- Vérifié dans le navigateur : stock 2 → 2 ouvertures → écran de marée (14:41) ; recharge réglée à 1 min → l'huître revient seule à 0:00.

**Fragile / à surveiller**
- Avancer l'heure du téléphone remplit le stock (pas de serveur pour vérifier l'heure). Acceptable pour la bêta.
- Pas encore de notification « tes huîtres sont revenues » : demandera la mise en ligne (HTTPS) et l'accord du joueur.

---

## 2026-10-05 (6) · Jules · Claude Code

**Fait**
- Icône provisoire générée par script (`scripts/make-icons.py`, `npm run icons`) avec la même formule de coquille que le jeu : SVG + PNG 512, 192, 180 (iPhone), 32 (favicon). Déclarée dans le manifeste et `index.html`.
- Mode hors ligne : service worker `public/sw.js` (actif seulement dans le build de production). Page en « réseau d'abord », fichiers de build en « cache d'abord », polices Google mises en cache. Les fichiers chargés avant l'activation sont envoyés au service worker pour être mis en cache dès la 1re visite.
- Aide à l'installation : bandeau sur iPhone (Safari, hors écran d'accueil), après le tutoriel, fermable définitivement ; instructions aussi dans Réglages.
- `npm start` : build + version de production (port 4173).
- Nouveaux événements : `install_hint_shown`, `install_hint_dismissed`.
- Vérifié : version de production chargée, serveur coupé, page rechargée → le jeu s'affiche entièrement depuis le cache (polices comprises). Aide à l'installation testée en simulant un iPhone.
- Corrigé pendant le test : le serveur répond `Vary: Origin`, ce qui empêchait le cache de servir le JS et le CSS hors ligne (page blanche). Le service worker ignore désormais cet en-tête (`CACHE_VERSION` passé à `perle-v2`).

**Fragile / à surveiller**
- Mode hors ligne et partage exigent HTTPS sur iPhone (voir AGENTS.md §7) : non testables via l'adresse Wi-Fi en http.
- Safari (iOS) peut effacer les données d'un site non installé après environ 7 jours sans visite : le cache **et la collection sauvegardée** (localStorage). Installée sur l'écran d'accueil, l'app n'est pas concernée. D'où l'intérêt de pousser l'installation, et plus tard une sauvegarde serveur (liée au portail de connexion bêta).

---

## 2026-10-05 (5) · Jules · Claude Code

**Fait**
- Premières minutes (cahier §15) : les 4 premières huîtres sont écrites à l'avance (`src/core/tutorial.ts`) : rosée garantie, blanche, vide, baroque. Ensuite, tirage normal.
- La 1re perle ne peut pas se fêler ; la zone fragile est expliquée avant la 2e huître, puis commentée sur la carte (fêlée ou intacte).
- Bulles d'accompagnement (`src/features/oyster/coach.ts`) et main fantôme qui montre le geste (1re huître, ou après 6 s sans geste).
- Partage : bouton « Partager » sous la carte révélée et sous la carte agrandie. Image story 1080×1920 (`src/art/storyImage.ts`), feuille de partage iOS, téléchargement sinon.
- Nouveaux événements : `tutorial_step`, `tutorial_completed`, `card_shared`.
- 3 tests de plus (39 au total).
- Corrigé : ordre d'affichage explicite (z-index) sur l'écran huître ; sans lui, la bulle et la main fantôme pouvaient passer sous la toile.
- Vérifié dans le navigateur : tutoriel complet joué (rosée intacte malgré une ouverture rapide, blanche fêlée avec l'explication, vide, baroque, puis tirage libre), images story générées pour une dorée et une noire fêlée.

**À faire ensuite**
- Tester le partage sur un vrai iPhone : la feuille de partage doit s'ouvrir directement (l'image est préparée à l'avance pour ça).
- Ajouter l'URL du jeu sur l'image story quand on aura une adresse publique.

**Fragile / à surveiller**
- Le partage iOS refuse de s'ouvrir si l'image n'est pas prête au moment du toucher. Elle est générée dès l’affichage de la carte, donc normalement prête avant le toucher (durée de génération non mesurée sur iPhone).

---

## 2026-10-05 (4) · Jules · Claude Code

**Fait**
- Collection : tri des cartes par **rareté** (par défaut : la plus rare d'abord, puis la plus précieuse), **récentes** ou **valeur**. Le choix est mémorisé.
- Toucher une perle de l'encyclopédie filtre les cartes sur cette perle (« Tout afficher » pour revenir) ; l'encyclopédie est rangée de la plus rare à la plus commune.
- Toucher une carte l'affiche en grand avec tous ses détails.
- Tri et filtre en fonctions pures (`src/core/collection.ts`) + 6 tests (36 au total).
- Nouveaux événements de mesure : `collection_sorted`, `collection_filtered`, `card_zoomed`.
- Corrigé : la navigation du haut réinitialisait les boutons de tri (sélecteur trop large dans `main.ts`).

---

## 2026-10-05 (3) · Jules · Claude Code

**Fait**
- Refonte visuelle d'après le prototype Duo de Jules (copié dans `docs/reference/prototype-duo.html`) : fond « eau profonde », typos Young Serif + Figtree, coquille dentelée, nacre irisée, chair et perle dessinées par code (`src/art/`).
- Vue de dessus : le couvercle se soulève vers le haut de l'écran, dans le sens du pouce ; la lumière filtre au bord du couvercle puis le halo de la perle éclaire l'intérieur.
- Messages du proto sous l'huître (« Ouvre doucement… », « Zone fragile », « Trop vite ! », « Crac. La perle est fêlée. », « Elle tremble… »).
- Jauge façon proto (angle, état, barre de vitesse), activable dans Réglages.
- Sons générés (`src/platform/audio.ts`) : craquements de résistance, pop, fêlure, carillon selon la rareté. Interrupteur dans Réglages.
- Cartes refaites façon proto : cadre selon la rareté, texte d'ambiance, reflet holographique pour ◆◆◆ et mieux (non fêlées).
- Catalogue : couleurs, halos, tailles, valeurs et textes repris du proto ; la perle dorée tremble aussi.
- Vérifié dans le navigateur (format iPhone) : huître fermée, ouverture à 76°, carte blanche, suspense et carte dorée, collection.

**À faire ensuite**
- Test sur un vrai iPhone : sensation du geste, sons, haptique.
- Les décisions en attente de l'entrée précédente (perle à 0,1 %, analytics, connexion, mise en ligne, icône).

**Fragile / à surveiller**
- Garantie : le proto Duo garantit la 25e huître, notre Core la 26e (« après 25 sans »). À trancher.
- Le rendu Canvas tourne en continu (reflets qui bougent) : surveiller la batterie et la fluidité sur les vieux iPhone.
- Les polices viennent de Google Fonts : sans réseau, retour aux polices système.

---

## 2026-10-05 (2) · Jules · Claude Code

**Fait**
- Bascule vers un prototype **webapp** (TypeScript + Vite), voir AGENTS.md §6.
- Core complet et testé (29 tests) : catalogue des 8 perles, tirage + garantie à 25, moteur d'ouverture (résistance, pop, zone fragile, révélation), lustre S/A/B/C, état du joueur avec numéros de série.
- Geste pouce vers le haut (`src/input/thumb.ts`) : résistance, puis saut au pop.
- Écrans jouables : Huître (avec mesures en direct), Collection (encyclopédie + cartes), Réglages (curseurs du geste, forcer une perle pour tester, effacer la collection).
- Révélation graduée selon la rareté (note de Mathys sur FUT / Clash Royale).
- Mesure d'usage : `track()` en place (stockage local pour l'instant).
- Cahier des charges mis à jour avec les notes de Mathys ; leur suivi est dans AGENTS.md §8.
- Vérifié dans le navigateur : ouverture lente → perle blanche, lustre S ; ouverture rapide d'une perle dorée forcée → fêlée, suspense ★, carte dorée.

**À faire ensuite**
- Tester sur un vrai iPhone (`npm run dev`, puis ouvrir l'adresse « Network » affichée, en Wi-Fi) et régler le geste.
- Mettre en ligne (Vercel ou équivalent) pour Mathys et la bêta X.
- Décider : perle à 0,1 %, outil d'analytics + consentement, connexion / bonus bêta, icône mascotte.

**Fragile / à surveiller**
- Haptique iOS : l'astuce du `<input switch>` n'est pas vérifiée sur appareil. Les vibrations différées (suspense, fêlure) risquent d'être ignorées par iOS hors geste.
- Le lustre récompense un geste régulier, même rapide : une perle fêlée peut avoir un lustre S. À rediscuter si ça paraît incohérent en jeu.
- Pas encore d'icône : l'écran d'accueil iPhone affichera une capture de la page.

---

## 2026-10-05 · Jules · Claude Code

**Fait**
- Cahier des charges converti en Markdown (`docs/cahier-des-charges.md`).
- Création de `AGENTS.md` (règles communes), `CLAUDE.md` (renvoie vers AGENTS.md) et de ce journal.
- Décisions V1 actées (voir AGENTS.md §6).
