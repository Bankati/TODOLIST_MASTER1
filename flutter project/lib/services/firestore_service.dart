/// Service Firestore : profil utilisateur et todos avec synchronisation temps réel.
/// Respecte les contraintes : stockage profil (nom, email) et données utilisateur.
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/todo_item.dart';
import '../models/user_profile.dart';
import '../core/constants/app_constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ---------- Profil utilisateur ----------

  Future<void> setUserProfile(UserProfile profile) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true));
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();
    if (doc.exists && doc.data() != null) {
      return UserProfile.fromFirestore(doc);
    }
    return null;
  }

  Stream<UserProfile?> userProfileStream(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromFirestore(doc);
      }
      return null;
    });
  }

  // ---------- Todos (sync temps réel, pagination) ----------

  CollectionReference<Map<String, dynamic>> _todosRef() =>
      _firestore.collection(AppConstants.todosCollection);

  Future<void> addTodo(TodoItem todo) async {
    await _todosRef().add(todo.toMap());
  }

  Future<void> updateTodo(TodoItem todo) async {
    if (todo.id == null) return;
    await _todosRef().doc(todo.id).update({
      ...todo.toMap(),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> deleteTodo(String todoId) async {
    await _todosRef().doc(todoId).delete();
  }

  /// Récupère une tâche par son ID (pour l'édition).
  Future<TodoItem?> getTodoById(String todoId) async {
    final doc = await _todosRef().doc(todoId).get();
    if (doc.exists && doc.data() != null) {
      return TodoItem.fromFirestore(doc);
    }
    return null;
  }

  /// Stream des todos de l'utilisateur (synchronisation temps réel).
  /// Le filtrage (completed, categoryId) est fait côté client pour éviter les index composites.
  Stream<QuerySnapshot<Map<String, dynamic>>> todosStream({
    required String userId,
    int limit = AppConstants.defaultPageSize,
  }) {
    return _todosRef()
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Chargement progressif : page suivante pour pagination.
  Future<QuerySnapshot<Map<String, dynamic>>> getTodosNextPage({
    required String userId,
    int limit = AppConstants.defaultPageSize,
    required DocumentSnapshot<Map<String, dynamic>> startAfter,
  }) async {
    return _todosRef()
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .startAfterDocument(startAfter)
        .limit(limit)
        .get();
  }
}
