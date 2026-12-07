# Connexion avec Google (app iOS) : les réglages à faire

L'app ouvre la page de connexion de Google **dans l'app** (fenêtre web du système, `ASWebAuthenticationSession`), Supabase reçoit la réponse et revient dans l'app par `app.pearlinc://login-callback`. Aucune dépendance en plus. Code : `ios/PearlInc/Platform/AuthViewModel.swift` (`signInWithGoogle`).

État au 2026-12-07 : étapes 1 et 2 **faites** (projet Google Cloud `pearl-inc-517014`, en production ; Supabase réglé), connexion essayée sur le Mac. Étape 3 faite (« Nom » publié le 7 décembre). Tout est réglé.

## 1. Google Cloud Console (console.cloud.google.com → « Google Auth Platform »)

1. Projet : « Pearl Inc. » (en créer un si besoin).
2. **Branding** : nom « Pearl Inc. », e-mail d'assistance, page d'accueil `https://pearl-inc.app`, confidentialité `https://pearl-inc.app/confidentialite/`, conditions `https://pearl-inc.app/conditions/`. Domaines autorisés : `pearl-inc.app` et `ywyiidsldgfkguivuvox.supabase.co`.
3. **Audience** : « Externe », puis **« Publier l'application »** (en mode test, seuls les testeurs listés peuvent se connecter). Avec les seuls accès de base (e-mail, profil), Google ne demande pas de vérification.
4. **Accès aux données** : `openid`, `.../auth/userinfo.email`, `.../auth/userinfo.profile` (rien d'autre).
5. **Clients → Créer un client** : type **« Application Web »** (pas iOS : c'est Supabase qui parle à Google). URI de redirection autorisée :
   `https://ywyiidsldgfkguivuvox.supabase.co/auth/v1/callback`
   Garder l'**ID client** et le **code secret** (jamais dans le dépôt).

## 2. Supabase (projet `ywyiidsldgfkguivuvox`)

1. **Authentication → Sign In / Providers → Google** : coller l'ID client et le code secret, enregistrer.
2. **Authentication → URL Configuration → Redirect URLs** : ajouter `app.pearlinc://login-callback`.
3. Vérifier que **« Allow manual linking »** est activé (même écran que les fournisseurs) : c'est ce qui permet à un joueur sans compte de lier Google dans les Réglages sans perdre sa partie.

## 3. App Store Connect

**Confidentialité de l'app** : ajouter **« Nom »** (lié à l'utilisateur, fonctionnement de l'app, pas de pistage). Google transmet le nom et la photo de profil ; Supabase les garde avec le compte. Le manifeste `PrivacyInfo.xcprivacy` et les politiques du site (FR / EN) sont déjà à jour.

## 4. Essayer

`scripts/mac-run.sh -NoSound` (sans `-NoLogin`) : « Continuer avec Google » sur l'écran de connexion ; dans Réglages, une partie sans compte montre aussi le bouton Google pour se lier.

## À savoir

- iOS affiche d'abord « Pearl Inc. souhaite utiliser supabase.co pour se connecter », et Google montre « continuer vers ywyiidsldgfkguivuvox.supabase.co ». Pour afficher `pearl-inc.app` à la place, il faudrait un domaine personnalisé Supabase (option payante). Pas indispensable.
- Un compte Google déjà utilisé par une autre partie ne peut pas être lié à une partie sans compte : l'app le dit (se déconnecter, puis se connecter avec Google).
- Apple impose Sign in with Apple dès qu'on propose Google (règle 4.8) : c'est déjà le cas.
