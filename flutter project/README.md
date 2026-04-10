# TodoList — Application mobile multiplateforme (Flutter)

Projet réalisé dans le cadre du cours **Développement d’application Web et Mobile** : application Todo List en Flutter avec Firebase (Authentication, Firestore), consommation de données JSON et navigation sécurisée.

---

## Prérequis

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable)
- Compte [Firebase](https://console.firebase.google.com/)
- Android Studio / Xcode (pour émulateurs) ou appareil physique

---

## Configuration Firebase

1. **Créer un projet Firebase**  
   - Aller sur [Firebase Console](https://console.firebase.google.com/) → Créer un projet (ou utiliser un existant).

2. **Activer Authentication et Firestore**  
   - **Authentication** → Méthode de connexion → Activer **E-mail/Mot de passe**.  
   - **Firestore Database** → Créer une base en mode **Test** (ou Production avec règles adaptées).

3. **Rattacher l’app à Firebase**  
   - **Android** : dans le projet, ajouter une application Android avec le package `com.todolist.todolist_app`, télécharger `google-services.json` et le placer dans `android/app/`.  
   - **iOS** : ajouter une app iOS, télécharger `GoogleService-Info.plist` et l’intégrer dans Xcode (dossier `ios/Runner`).  
   - **Web** : ajouter une app Web et noter les clés de config pour `firebase_options` si vous utilisez Flutter Web.

4. **(Recommandé) FlutterFire CLI**  
   - Installer : `dart pub global activate flutterfire_cli`  
   - À la racine du projet : `flutterfire configure`  
   - Cela génère `lib/firebase_options.dart` et configure les plateformes.  
   - Si vous utilisez ce fichier, dans `lib/main.dart` remplacer `await Firebase.initializeApp();` par :  
     `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);`  
     (et ajouter l’import `import 'firebase_options.dart';`)

5. **Règles Firestore (exemple)**  
   - Dans Firestore → Règles, vous pouvez utiliser des règles qui autorisent lecture/écriture aux utilisateurs authentifiés pour leurs propres documents (exemple fourni dans `docs/FIRESTORE_RULES.md` si présent).

---

## Installation et lancement

```bash
# Cloner ou ouvrir le projet
cd "flutter project"

# Récupérer les dépendances
flutter pub get

# Lancer l’app (remplacer <device> par chrome, android, ios, etc.)
flutter run
```

---

## Fonctionnalités implémentées

- **Niveau 1 (basique)**  
  - Inscription et connexion (Firebase Authentication).  
  - Profil utilisateur (nom, email) stocké dans Firestore.  
  - Liste de tâches issue de Firestore (données utilisateur).  
  - Catégories chargées depuis un fichier JSON (`assets/data/categories.json`).  
  - Navigation entre écrans (login, inscription, accueil, profil, ajout/édition de tâche).

- **Niveau 2 (intermédiaire)**  
  - Gestion de session automatique (écoute `authStateChanges`).  
  - Gestion des erreurs (connexion, champs invalides, messages Firebase).  
  - Filtrage et recherche dans les tâches (par statut et catégorie).  
  - Interface responsive (listes, formulaires, thème Material).  
  - Déconnexion depuis l’écran profil.

- **Niveau 3 (avancé)**  
  - Rôles utilisateur (admin / user) stockés dans le document Firestore du profil.  
  - Mise en cache des données JSON (catégories) via SharedPreferences.  
  - Chargement progressif des todos (limite + stream Firestore).  
  - Synchronisation temps réel des tâches avec Firestore (stream).  
  - Thème clair / sombre (choix dans le profil, persistance).

---

## Rôle administrateur

Par défaut, chaque utilisateur a le rôle `user`. Pour donner le rôle **admin** à un compte :

1. Ouvrir la console Firebase → Firestore.  
2. Collection `users` → document dont l’ID est l’**UID** de l’utilisateur (visible dans Authentication ou dans le profil après connexion).  
3. Ajouter ou modifier le champ `role` et mettre la valeur `admin`.  
4. Après rechargement du profil (ou reconnexion), l’app affichera « Administrateur » sur l’écran profil.

---

## Structure du projet (résumé)

- `lib/main.dart` — Point d’entrée, initialisation Firebase, providers, routeur.  
- `lib/core/` — Thème, constantes, routeur (go_router).  
- `lib/features/` — Auth (login, register), home (liste des todos), profile, todos (ajout/édition).  
- `lib/models/` — UserProfile, TodoItem, CategoryJson.  
- `lib/providers/` — AuthProvider, ThemeProvider.  
- `lib/services/` — AuthService, FirestoreService, JsonCategoriesService.  
- `assets/data/categories.json` — Données JSON des catégories (consommation + cache).

Le détail de l’architecture et des choix techniques est décrit dans le **Rapport technique** (`RAPPORT_TECHNIQUE.md`).

---

## Livrables

1. **Code source Flutter** — Ce dépôt (documentation dans les fichiers et ce README).  
2. **Base Firebase** — À configurer par l’étudiant (voir section « Configuration Firebase »).  
3. **Rapport technique** — `RAPPORT_TECHNIQUE.md`.  
4. **Démonstration** — À réaliser par l’étudiant (captures / vidéo / soutenance).

---

## Licence

Projet à usage pédagogique.
