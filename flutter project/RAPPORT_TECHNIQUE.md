# Rapport technique — Application TodoList (Flutter + Firebase)

**Projet :** Conception et réalisation d’une application mobile multiplateforme en Flutter, avec authentification Firebase, stockage Firestore et consommation de données JSON.  
**Domaine choisi :** Gestion de tâches (Todo List).  
**Date :** Février 2026.

---

## 1. Architecture de l’application

### 1.1 Organisation du code

L’application suit une structure par **fonctionnalités** et **couches** :

- **`lib/main.dart`**  
  Point d’entrée : initialisation de Firebase, enregistrement des providers (Provider), configuration du routeur (go_router) et du thème (clair/sombre).

- **`lib/core/`**  
  Éléments transverses :
  - **`theme/app_theme.dart`** : thèmes Material (clair et sombre).
  - **`constants/app_constants.dart`** : noms de collections Firestore, rôles, clés de cache, taille de pagination.
  - **`router/app_router.dart`** : constantes de routes (chemins) utilisées par go_router.

- **`lib/features/`**  
  Découpage par écran / domaine métier :
  - **auth** : écrans de connexion et d’inscription.
  - **home** : écran d’accueil avec liste des todos et barre de recherche/filtres.
  - **profile** : profil utilisateur (données Firestore), thème, déconnexion.
  - **todos** : écran d’ajout/édition d’une tâche, widget d’affichage d’une ligne (TodoTile).

- **`lib/models/`**  
  Modèles de données :
  - **UserProfile** : profil Firestore (uid, email, displayName, role).
  - **TodoItem** : tâche (titre, description, complétée, catégorie, dates).
  - **CategoryJson** : catégorie issue du JSON (id, label, icon, color).

- **`lib/providers/`**  
  État global (Provider) :
  - **AuthProvider** : utilisateur courant, profil, inscription/connexion/déconnexion, gestion des erreurs Firebase.
  - **ThemeProvider** : thème clair/sombre/system, persistance (SharedPreferences).

- **`lib/services/`**  
  Logique métier et accès données :
  - **AuthService** : Firebase Authentication (signUp, signIn, signOut).
  - **FirestoreService** : Firestore (profil utilisateur, CRUD todos, stream temps réel, pagination).
  - **JsonCategoriesService** : chargement des catégories (asset + optionnel URL), mise en cache (SharedPreferences).

Cette séparation permet de faire évoluer chaque fonctionnalité et de tester les services indépendamment.

### 1.2 Flux de navigation et sécurité

- **go_router** gère toutes les routes (login, register, home, profile, add todo, edit todo).
- **Redirect** : selon l’état d’authentification (AuthProvider), redirection automatique :
  - non connecté et route protégée → `/login` ;
  - connecté et sur login/register → `/` (accueil).
- **RefreshListenable** : le routeur réagit aux changements d’état d’auth (connexion/déconnexion) pour mettre à jour la redirection.
- Les écrans protégés (ex. HomeScreen) vérifient aussi l’auth et redirigent vers login si nécessaire (double garde).

---

## 2. Choix techniques

### 2.1 Firebase Authentication

- **Méthode** : e-mail / mot de passe (inscription et connexion).
- **Session** : persistance gérée par le SDK Firebase ; écoute de `authStateChanges` dans AuthProvider pour mettre à jour l’état (session automatique).
- **Erreurs** : les codes Firebase (email déjà utilisé, mot de passe incorrect, réseau, etc.) sont convertis en messages en français dans AuthProvider.

### 2.2 Firestore

- **Collections** :
  - **`users`** : un document par UID Firebase ; champs `email`, `displayName`, `role` (profil utilisateur).
  - **`todos`** : un document par tâche ; champs `userId`, `title`, `description`, `completed`, `categoryId`, `createdAt`, `dueDate`, `updatedAt`.
- **Synchronisation temps réel** : la liste des todos est affichée via un **stream** Firestore (`todosStream`), ce qui donne la mise à jour en temps réel (niveau 3).
- **Pagination** : requêtes limitées (ex. 20 documents), avec possibilité de « page suivante » (`getTodosNextPage`) pour un chargement progressif.
- **Rôles** : le champ `role` dans `users` permet de distinguer `user` et `admin` ; l’écran profil affiche un badge « Administrateur » si `role == "admin"`. L’attribution admin se fait manuellement dans la console Firestore.

### 2.3 Consommation de données JSON

- **Source principale** : fichier local `assets/data/categories.json` (liste de catégories avec id, label, icon, color).
- **Service** : `JsonCategoriesService` :
  - charge les catégories depuis l’asset (ou une URL optionnelle) ;
  - met en **cache** le résultat dans SharedPreferences avec une durée de validité (ex. 60 minutes) pour limiter les relectures (niveau 3) ;
  - les catégories servent au filtrage sur l’écran d’accueil et au choix de catégorie à l’ajout/édition d’une tâche.

### 2.4 Thème clair / sombre

- **AppTheme** : deux `ThemeData` (light / dark) avec palette cohérente (Material 3).
- **ThemeProvider** : expose `themeMode` (light / dark / system) et persiste le choix dans SharedPreferences.
- L’écran profil propose un sélecteur (dropdown) pour changer le thème.

### 2.5 Gestion des erreurs et du réseau

- **Auth** : messages d’erreur Firebase affichés sous les formulaires (login/register).
- **Firestore** : en cas d’erreur sur le stream des todos, un message d’erreur est affiché dans l’interface.
- Les validations de formulaires (champs requis, format email, mot de passe) sont faites côté client avant l’appel Firebase.

---

## 3. Fonctionnalités par niveau

| Niveau | Exigence | Implémentation |
|--------|----------|-----------------|
| 1 | Inscription / connexion Firebase | AuthService + écrans Login / Register |
| 1 | Profil (nom, email) dans Firestore | Collection `users`, AuthProvider + FirestoreService |
| 1 | Liste de données issues d’un JSON | Catégories depuis `categories.json` + liste des todos Firestore |
| 1 | Navigation simple | go_router (login, register, home, profile, add/edit todo) |
| 2 | Gestion de session automatique | authStateChanges dans AuthProvider |
| 2 | Gestion des erreurs (connexion, réseau) | Messages Firebase + affichage dans les écrans |
| 2 | Filtrage / recherche | Barre de recherche + filtres (toutes, à faire, terminées, par catégorie) |
| 2 | Interface responsive | Layouts adaptatifs (ListView, SingleChildScrollView, champs) |
| 2 | Déconnexion | Bouton dans l’écran Profil, AuthProvider.signOut |
| 3 | Rôles (admin / user) | Champ `role` dans `users`, affiché dans Profil |
| 3 | Mise en cache des données JSON | JsonCategoriesService + SharedPreferences |
| 3 | Pagination / chargement progressif | Limite Firestore + getTodosNextPage |
| 3 | Sync temps réel Firestore | Stream sur la collection `todos` |
| 3 | Thème clair / sombre | AppTheme + ThemeProvider + sélecteur dans Profil |

---

## 4. Sécurité de l’authentification

- Les mots de passe ne sont jamais stockés en clair ; Firebase Authentication gère le hachage et la vérification.
- La navigation protège les écrans après connexion (redirect + vérification dans HomeScreen).
- Les requêtes Firestore sont construites avec le `userId` de l’utilisateur connecté pour limiter l’accès aux données à ses propres todos et à son propre profil. La sécurisation complète doit être assurée par les **règles de sécurité Firestore** (ex. : lecture/écriture autorisées seulement si `request.auth.uid == resource.data.userId` pour les todos, et `request.auth.uid == resource.id` pour les users).

---

## 5. Exploitation des données JSON

- **Chargement** : `rootBundle.loadString` pour l’asset ; optionnellement `http.get` pour une URL.
- **Parsing** : `jsonDecode` puis mapping vers le modèle `CategoryJson`.
- **Cache** : stockage du JSON (ou de la liste sérialisée) dans SharedPreferences avec horodatage ; rechargement depuis l’asset ou l’URL si le cache est expiré.
- **Usage** : affichage des filtres par catégorie, liste déroulante dans le formulaire d’ajout/édition de tâche.

---

## 6. Conclusion

L’application respecte les contraintes du sujet (Firebase Auth, Firestore, JSON, navigation sécurisée) et couvre les trois niveaux de complexité demandés. L’architecture en features/services/providers permet une maintenance et des évolutions futures (nouveaux écrans, nouvelles sources JSON, règles Firestore plus fines) sans modifier tout le projet.
