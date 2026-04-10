# Document de présentation du projet
## Application TodoList — Gestion de tâches professionnelle

---

**Projet :** Application mobile et web de gestion de tâches (TodoList)  
**Version :** 1.0.0  
**Contexte :** Développement d'application web et mobile  
**Date :** 2026

---

## 1. Introduction

Ce document présente l'application **TodoList**, une solution de gestion de tâches moderne et professionnelle, développée avec le framework **Flutter**. L'application permet aux utilisateurs de créer, organiser et suivre leurs tâches quotidiennes avec une interface intuitive et un design soigné.

L'application s'appuie sur **Firebase** pour l'authentification et le stockage des données, garantissant une synchronisation en temps réel et une expérience utilisateur fluide sur plusieurs appareils.

---

## 2. Objectifs du projet

- **Gestion des tâches** : Création, modification, suppression et suivi des tâches
- **Authentification sécurisée** : Connexion par email/mot de passe et Google Sign-In
- **Organisation** : Catégories, filtres, recherche et dates d'échéance
- **Expérience utilisateur** : Interface responsive, thème clair/sombre, animations
- **Synchronisation** : Données stockées dans le cloud (Firestore) avec mise à jour en temps réel

---

## 3. Technologies utilisées

| Technologie | Rôle |
|-------------|------|
| **Flutter** | Framework de développement cross-platform (Android, iOS, Web) |
| **Dart** | Langage de programmation (SDK ^3.8.1) |
| **Firebase Auth** | Authentification (email, Google) |
| **Cloud Firestore** | Base de données NoSQL temps réel |
| **Provider** | Gestion d'état |
| **GoRouter** | Navigation et routage |
| **Google Sign-In** | Connexion avec compte Google |
| **Google Fonts** | Typographie (DM Sans) |
| **Flutter Animate** | Animations |
| **Confetti** | Célébrations visuelles |

---

## 4. Architecture de l'application

### 4.1 Structure des dossiers

```
lib/
├── main.dart                 # Point d'entrée, Firebase, providers, router
├── firebase_options.dart     # Configuration Firebase (généré)
├── core/
│   ├── config/              # Configuration (OAuth, etc.)
│   ├── constants/           # Constantes (collections, rôles)
│   ├── router/              # Routes et navigation
│   ├── theme/               # Thème, couleurs, typographie
│   └── widgets/             # Widgets réutilisables
├── features/
│   ├── auth/                # Écrans Login, Register
│   ├── home/                # Accueil, liste des tâches
│   ├── profile/             # Profil utilisateur
│   └── todos/               # Ajout, édition des tâches
├── models/                   # Modèles de données
├── providers/                # AuthProvider, ThemeProvider
└── services/                 # AuthService, FirestoreService
```

### 4.2 Modèle de données

**TodoItem** (tâche) :
- `id`, `userId`, `title`, `description`
- `completed` (booléen)
- `categoryId`, `createdAt`, `dueDate`, `updatedAt`

**UserProfile** (profil utilisateur) :
- `uid`, `email`, `displayName`, `role`

**Collections Firestore** :
- `users` : profils utilisateurs
- `todos` : tâches (index composite : userId + createdAt)

---

## 5. Fonctionnalités principales

### 5.1 Authentification
- Inscription avec email et mot de passe
- Connexion avec email et mot de passe
- **Connexion avec Google** (Continuer avec Google)
- Déconnexion
- Navigation sécurisée (redirection si non authentifié)

### 5.2 Gestion des tâches
- Création de tâches (titre, description, catégorie, date d'échéance)
- Modification et suppression
- Marquer comme terminée (avec animation de célébration)
- **Swipe pour supprimer** (glisser vers la gauche)
- Filtres : Toutes / À faire / Terminées / Par catégorie
- Recherche par texte

### 5.3 Interface utilisateur
- **Thème clair et sombre** (paramétrable dans le profil)
- **Palette « Honey & Blue »** : #FB8500, #FFB703, #023047, #219EBC, #8ECAE6
- Carte de bienvenue avec citation motivante
- Statistiques (total, terminées, barre de progression)
- Illustrations pour les états vides
- Animations (confettis à la complétion, transitions)
- Design responsive et moderne

### 5.4 Catégories
- Catégories chargées depuis un fichier JSON
- Badges colorés par catégorie sur les tâches
- Filtrage par catégorie

---

## 6. Configuration et déploiement

### 6.1 Prérequis
- Flutter SDK ^3.8.1
- Compte Firebase
- (Web) Client ID OAuth Google pour Google Sign-In

### 6.2 Étapes de configuration
1. Activer **Email/Password** et **Google** dans Firebase Authentication
2. Créer la base Firestore
3. Ajouter l'application Android (package : `com.todolist.todolist_app`)
4. Placer `google-services.json` dans `android/app/`
5. Exécuter `flutterfire configure` pour générer `firebase_options.dart`
6. (Web) Configurer le Client ID dans `lib/core/config/auth_config.dart`

### 6.3 Lancement
```bash
cd "c:\Users\BK\Documents\flutter project"
flutter pub get
flutter run
```

---

## 7. Évolutions prévues (Roadmap)

| Priorité | Fonctionnalité | Effort |
|----------|----------------|--------|
| 1 | Récupération mot de passe, Rappels | Faible |
| 2 | Sous-tâches, Priorités | Moyen |
| 3 | Vue calendrier, Widget | Moyen |
| 4 | Partage de listes | Élevé |
| 5 | Offline-first, Sync | Élevé |

---

## 8. Annexes

### 8.1 Documents associés
- `CONFIGURATION_FIREBASE.md` : Guide de configuration Firebase
- `ROADMAP_IDEES.md` : Liste détaillée des idées d'évolution

### 8.2 Dépendances principales (pubspec.yaml)
- firebase_core, firebase_auth, cloud_firestore
- google_sign_in
- provider, go_router
- google_fonts, flutter_animate, confetti

---

*Document généré pour le projet TodoList — Version 1.0.0*
