/// Modèle du profil utilisateur stocké dans Firestore.
/// Correspond au document dans la collection 'users' (nom, email, rôle).
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String role;

  const UserProfile({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.role = 'user',
  });

  factory UserProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserProfile(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      role: data['role'] as String? ?? 'user',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role,
    };
  }

  bool get isAdmin => role == 'admin';
}
