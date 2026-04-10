/// Gestion de l'état d'authentification et du profil (session, rôles).
/// Écoute authStateChanges pour une session automatique (niveau 2).
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../core/constants/app_constants.dart';

class AuthProvider with ChangeNotifier {
  AuthProvider({
    AuthService? authService,
    FirestoreService? firestoreService,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService() {
    _init();
  }

  final AuthService _authService;
  final FirestoreService _firestoreService;

  User? _user;
  UserProfile? _profile;
  bool _isLoading = true;
  String? _error;

  User? get user => _user;
  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _profile?.isAdmin ?? false;

  void _init() {
    _authService.authStateChanges.listen((User? u) async {
      _user = u;
      if (u != null) {
        _profile = await _firestoreService.getUserProfile(u.uid);
        if (_profile == null) {
          _profile = UserProfile(
            uid: u.uid,
            email: u.email ?? '',
            displayName: u.displayName ?? '',
            role: AppConstants.roleUser,
          );
          await _firestoreService.setUserProfile(_profile!);
        }
      } else {
        _profile = null;
      }
      _isLoading = false;
      _error = null;
      notifyListeners();
    });
  }

  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _setLoadingAndClearError();
    try {
      final u = await _authService.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      if (u != null) {
        final p = UserProfile(
          uid: u.uid,
          email: u.email ?? email,
          displayName: displayName ?? u.displayName ?? '',
          role: AppConstants.roleUser,
        );
        await _firestoreService.setUserProfile(p);
        _profile = p;
      }
    } on FirebaseAuthException catch (e) {
      _error = _messageForAuthException(e);
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    _setLoadingAndClearError();
    try {
      await _authService.signIn(email: email, password: password);
      _error = null;
    } on FirebaseAuthException catch (e) {
      _error = _messageForAuthException(e);
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _profile = null;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    if (_user == null) return;
    _profile = await _firestoreService.getUserProfile(_user!.uid);
    notifyListeners();
  }

  void _setLoadingAndClearError() {
    _isLoading = true;
    _error = null;
    notifyListeners();
  }

  static String _messageForAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Le mot de passe est trop faible.';
      case 'email-already-in-use':
        return 'Un compte existe déjà pour cet email.';
      case 'invalid-email':
        return 'Adresse email invalide.';
      case 'user-disabled':
        return 'Ce compte a été désactivé.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ou mot de passe incorrect.';
      case 'network-request-failed':
        return 'Erreur réseau. Vérifiez votre connexion.';
      default:
        return e.message ?? 'Erreur d\'authentification.';
    }
  }
}
