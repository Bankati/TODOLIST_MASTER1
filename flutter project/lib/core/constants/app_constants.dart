/// Constantes globales : collections Firestore, clés de stockage, messages.
/// Évite les chaînes en dur et centralise la configuration.
class AppConstants {
  AppConstants._();

  // Firestore
  static const String usersCollection = 'users';
  static const String todosCollection = 'todos';
  static const String userRoleField = 'role';

  // Rôles (niveau 3)
  static const String roleUser = 'user';
  static const String roleAdmin = 'admin';

  // SharedPreferences / cache
  static const String keyThemeMode = 'theme_mode';
  static const String keyJsonCategoriesCache = 'json_categories_cache';
  static const String keyJsonCategoriesCacheTime = 'json_categories_cache_time';
  static const int cacheMaxAgeMinutes = 60;

  // Pagination
  static const int defaultPageSize = 20;
}
