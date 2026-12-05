# App iOS : feuille de route des mises à jour

> Cahier des charges des mises à jour de Pearl Inc. sur l'App Store, après la 1.0 (envoyée le 2026-10-20, tag `v1.0-build4`).
> But : amener **petit à petit** dans l'app iOS tout ce que la webapp sait faire (écrins, niveaux, missions, Maison, atelier, collection), **dans la direction artistique de l'app** (lagon lumineux, verre clair, cartes aux couleurs des perles), puis des contenus nouveaux (les lagons).
> Une mise à jour = un lot. Un lot n'est envoyé à Apple qu'une fois testé sur iPhone classique **et** sur iPhone Duo.

## 1. Principes

1. **Petit et complet.** Chaque lot est jouable seul, sans écran « à venir » ni bouton mort (règle Apple 2.1, `duo-gadget.md` §5). On ne montre pas ce qui n'existe pas encore : pas de déblocages « à venir », pas de destinations grisées sur la carte.
2. **La webapp est la référence des règles, pas du rendu.** On reprend la logique de `src/core/` (déjà testée), on redessine les écrans en SwiftUI avec la DA de l'app. Les écrans de la webapp servent de maquette fonctionnelle, pas visuelle.
3. **Une seule source de vérité.** Catalogues, réglages et barèmes restent dans `src/` (TypeScript) ; `npm run ios:export` les envoie vers `PearlCore`. Les montants **propres à l'app** (économie lente) vont dans `src/core/appEconomy.ts`, jamais copiés tels quels de la webapp.
4. **Les fonctions arrivent une à une pour le joueur aussi** (cahier §15) : à partir du lot 1.1, chaque nouveauté se débloque à un niveau. Un joueur de la 1.0 qui met à jour découvre les nouveautés dans l'ordre, pas toutes d'un coup.
5. **Aucune partie perdue.** Chaque lot charge une sauvegarde des versions précédentes (champs nouveaux avec une valeur par défaut au décodage). Test obligatoire avec une sauvegarde 1.0.
6. **Le Duo n'est pas une option.** Chaque nouveau geste se demande : « et avec la charnière ? ». Chaque nouvel écran se demande : « et coupé par le pli ? ».

## 2. Les lots, dans l'ordre

> **Revu le 2026-10-21 après l'audit** (`docs/audit-app-ios.md`) : l'économie faisait boule de neige (≈ 205 huîtres à la première séance, les 7 perles en 2 à 3 jours, puis la falaise vers J3). On rééquilibre avant d'envoyer quoi que ce soit, et les lots déjà faits (niveaux, collection, succès) partent **ensemble** dans la 1.1 : une seule revue Apple, un seul équilibrage. Le « une fonction à la fois » se fait dans l'app (déblocage par niveau), pas par version.

Une seule version peut être en revue à la fois : on ne prépare l'envoi du lot suivant qu'une fois le précédent accepté.

| Version | Lot | Ce que le joueur voit | État |
|---|---|---|---|
| **1.1** | Niveaux, collection, succès + **Confiance et équilibrage** | Ce qui est fait (anneau, fête de niveau, « Ma progression », encyclopédie et carnet, albums, succès et titres) ; plus d'huîtres en cascade (vérifié par une simulation dans `swift test`) ; le poisson vole sur toutes les perles, avec plus de temps sous VoiceOver ; la garantie se voit ; probabilités complètes avant tout achat ; consentement à la première pub ; une ligne d'objectif à la Pêche ; fenêtres une à la fois ; mesure d'usage ; sauvegarde sur le compte (lot à part) | lots 1.1 à 1.3 faits ; équilibrage fait (branche `claude/ios-1-1-equilibrage-7f4d0a`) |
| **1.2** | Écrins et bijoux | Onglet Écrins, écrin en cuir au pouce ou **à la charnière (vu de profil sur le Duo)**, angle d'éclat, variantes, garantie ★, volet Bijoux ; sources recalées sur l'économie corrigée | fait (branche `claude/ios-1-4-ecrins-20174f`), à recaler après la 1.1 |
| **1.3** | La Maison de Rose | 4e onglet, maison de poupée **en 3D**, lettres de Rose par niveau, **toucher une pièce s'en approche**, maison qui grandit avec le rang : le moteur J7–J30 | fait (branche `claude/ios-maison-de-rose-6d27d9`), à relire |
| **1.4** | L'Atelier | Carnet de Rose (8 recettes), **on glisse ses perles et la monture sur une presse en 3D, puis « Fusionner » (sur le Duo : refermer le téléphone)**, étoiles d'après les perles, créations en photo, volet Créations, vitrine de la Maison : le puits à doublons et à poussière | fait (branche `claude/ios-atelier-b9415b`), à relire ; montants à valider avec Mathys |
| **1.5** | Compte utile | Sauvegarde en ligne, Game Center (classement), coquille Première marée par lien à code | — |
| **1.6** | Lagon 2 : le Jardin d'algues | Carte des marées, nouvelles perles et trouvailles à chasser quand la Crique est complète | — |
| **1.7** | Expertise à la loupe | Mini-jeu des pierres précieuses (peut rejoindre un lot « Écrins 2 ») | — |
| **1.8+** | Lagons 3 et 4, nouvelles coquilles | Contenu régulier | — |

> **2026-12-02, demande de Jules : les lagons passent juste après l'Atelier** (avant « Compte utile » et l'Expertise). Premier lot : la carte des marées, le bateau et le Jardin d'algues, décrit dans `docs/lagons.md` §12.

**Pourquoi cet ordre** : d'abord une base saine (équité, rythme) ; puis le contenu qui fait revenir longtemps (écrins, Maison) et le puits qui donne un sens aux doublons (Atelier) ; l'Expertise, un raffinement, après.

**Missions** : chaque lot ajoute ses sortes de missions dans `MissionKind`, sans en changer le nombre, et seulement si elles sont faisables chaque jour.

## 3. Ce que chaque lot doit cocher (définition de « fini »)

**Logique**
- [ ] Règles portées de `src/core/` vers `PearlCore` (Swift pur, aucun SwiftUI), données exportées par `npm run ios:export`.
- [ ] Cas de référence ajoutés dans `parity.json` : le Swift donne les mêmes résultats que le TypeScript.
- [ ] Aucun nombre magique : tout dans `src/tuning.ts`, les catalogues ou `appEconomy.ts`.
- [ ] Hasard et temps injectés ; tout tirage décidé avant le geste et sauvegardé.

**Économie**
- [ ] Montants de l'app relus pour l'économie lente (`duo-gadget.md` §6 quater) : combien de ✦ et de réputation par jour avec ce lot ?
- [ ] Rien d'aléatoire n'est vendu contre de l'argent réel sans décision en §6 de `AGENTS.md`.
- [ ] Probabilités affichées pour chaque nouveau tirage (écrins, lagons), dans l'écran concerné et dans Réglages → Probabilités.

**Sauvegarde**
- [ ] Une sauvegarde de la version précédente se charge sans rien perdre (test dans `PearlCore`).

**Langues et accessibilité**
- [ ] Français et anglais : `Localizable.xcstrings` et `catalogEnglish.ts` (un test échoue s'il manque un texte).
- [ ] Chaque nouveau geste a une action VoiceOver ; Dynamic Type ; « Réduire les animations » respecté.

**iPhone Duo**
- [ ] Rien sur le pli ; cartes et fenêtres sur une moitié quand le téléphone est à moitié ouvert ; grilles en nombre pair de colonnes.
- [ ] Si le lot ajoute un geste d'ouverture ou de fermeture : il marche aussi à la charnière, avec la même règle d'armement que l'huître (`Hinge.swift`).
- [ ] Écran extérieur rempli (pas de bandes), caméra du coin évitée.

**Tests**
- [ ] `npm test`, `npm run build`, `swift test` (dans `ios/PearlCore`) verts.
- [ ] Simulateur : iPhone 17 Pro, petit iPhone (17e), Duo simulé (`-SimulatedHinge -SimulatedFold`) fermé, à moitié ouvert, grand ouvert.
- [ ] Parcours complet du lot, et un parcours 1.0 (tutoriel, huître, carte, collection, boutique, pub) pour vérifier qu'on n'a rien cassé.
- [ ] Sur l'iPhone de Jules (build Xcode), puis TestFlight pour les inscrits équipés d'un Duo.

**Envoi**
- [ ] Numéro de version et de build montés ; texte « Nouveautés » FR / EN ; notes de revue mises à jour si un nouveau geste, achat ou tirage apparaît.
- [ ] Entrée dans `docs/JOURNAL.md`, décisions dans `AGENTS.md` §6, graphe graphify mis à jour.
- [ ] Fusion dans `main` quand tout est vert, tag `v1.x` sur le commit envoyé à Apple.

## 4. Décisions à prendre avant certains lots

| Avant | Question | Proposition |
|---|---|---|
| 1.1 | Barème de réputation de l'app : le même que la webapp ? | **Tranché (Jules, 2026-10-20) : plus rapide au début.** Les 10 premiers niveaux vont plus vite pour accrocher, puis la courbe rejoint celle de la webapp (niveau 50 en 4 à 6 mois). Récompenses de niveau en économie lente (surtout des huîtres, peu de ✦) |
| 1.1 | Joueurs de la 1.0 : repartent du niveau 1, ou réputation rétroactive d'après leur collection ? | **Tranché (Jules, 2026-10-20) : rétroactive**, calculée d'après la collection, avec une seule fenêtre « Tu es niveau N » (pas de célébrations en rafale) |
| 1.4 | D'où viennent les écrins dans l'app ? | **Tranché (Jules, 2026-10-21) : deux sources pour commencer**, les montées de niveau (tous les 3 niveaux et à chaque rang) et la poussière d'or au comptoir (prix à caler sur l'économie lente, §6 quater). Calendrier, missions ou « 1 toutes les X huîtres » seulement si les chiffres montrent que les joueurs en manquent : trop d'écrins, et l'écrin perd sa valeur. **Achats intégrés ajoutés le 2026-10-27 (Jules)** : 1 écrin 0,99 $, 5 écrins 3,99 $, comme les huîtres (Belgique exclue). **Prix (lot 1.4) : 200 ✦** (10 huîtres de poussière) ; ≈ 4 écrins la 1re semaine, puis ≈ 1 par semaine par les niveaux |
| 1.4 | La charnière ouvre l'écrin comme l'huître ? | Oui : tenir le téléphone immobile dans l'angle d'éclat, c'est le geste le plus naturel du Duo |
| 1.6 | Textes des lettres de Rose en anglais | Traduction relue par un anglophone |
| 1.7 | Sertissage sur le Duo | Refermer le téléphone = refermer l'établi (`SettingSample` est déjà prêt pour ça) |
| 1.8 | Les lagons : tables de tirage propres, ou mêmes perles avec d'autres trouvailles ? | **Tranché (Jules, 2026-11-27)** : chaque lagon est une série de 7 perles à lui, sur la même table de chances que la Crique, avec son album de trouvailles ; garantie commune ; déblocage par niveau et lettre de Rose. Détail : `docs/lagons.md` |
| 1.8 | Coût en huîtres d'un lagon lointain ? | **Tranché (Jules, 2026-11-27) : non.** Même huître partout, voyage gratuit et sans limite |

Les montants et textes restent **provisoires, à valider avec Mathys**, comme dans la webapp.

## 5. Comment on travaille un lot

1. **Ici, dans la session « pilote »** : on choisit le lot, on tranche ses questions du §4, et on lance **une session dédiée** au lot, avec un brief court. Le contexte de la session pilote reste léger.
2. **La session du lot** travaille sur sa branche (`jules/ios-1.x-…`) :
   - lit `AGENTS.md`, ce document (son lot et le §3), la dernière entrée du journal ;
   - cherche dans le code **par graphify** (`graphify query "…"`) plutôt qu'en lisant des dossiers entiers ; si le graphe est plus ancien que le dernier commit, `/graphify . --update` d'abord ;
   - fait le lot, coche le §3, lance les tests et le simulateur (iPhone et Duo) ;
   - finit par le journal, `/graphify . --update`, commit et push.
3. **Retour à la session pilote** : on relit le résultat, Jules teste sur son iPhone, TestFlight pour le Duo, puis envoi à Apple (Xcode → Archive, App Store Connect), fait par Jules.
4. Si un lot est trop gros pour une session, on le coupe (ex. 1.4a écrin et bijoux, 1.4b variantes et garantie).
