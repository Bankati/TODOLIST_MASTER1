/// Navigation sécurisée : redirection vers login si non connecté (pages protégées).
/// Utilise go_router pour les routes déclaratives.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/todos/screens/add_edit_todo_screen.dart';

class AppRouter {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String profile = '/profile';
  static const String addTodo = '/todos/add';
  static const String editTodo = '/todos/edit/:id';

  static String editTodoPath(String id) => '/todos/edit/$id';

  static GoRouter createRouter(GlobalKey<NavigatorState> navigatorKey) {
    return GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: home,
      redirect: (BuildContext context, GoRouterState state) {
        // On vérifie l'auth via InheritedWidget / Provider dans le build.
        // Ici on ne peut pas accéder au provider facilement, donc la garde
        // est faite dans les écrans protégés et dans MainApp.
        return null;
      },
      routes: <RouteBase>[
        GoRoute(
          path: login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: register,
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: home,
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: profile,
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: addTodo,
          builder: (context, state) => const AddEditTodoScreen(),
        ),
        GoRoute(
          path: '/todos/edit/:id',
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return AddEditTodoScreen(todoId: id.isNotEmpty ? id : null);
          },
        ),
      ],
    );
  }
}
