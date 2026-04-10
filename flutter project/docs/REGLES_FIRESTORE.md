# Règles de sécurité Firestore recommandées

À coller dans la console Firebase (Firestore Database → Règles), après avoir adapté si besoin.

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Profils : chaque utilisateur peut lire/écrire uniquement son propre document
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    // Todos : chaque utilisateur peut lire/écrire uniquement ses propres tâches
    match /todos/{todoId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
  }
}
```

**Note :** En mode **Test**, Firebase autorise temporairement tout accès. Pour la production, utilisez des règles strictes comme ci-dessus.
