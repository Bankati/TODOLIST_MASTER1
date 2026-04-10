/// Point d'entrée de l'application TodoList.
/// Initialise Firebase, les providers (auth, thème) et la navigation (go_router).
/// Respect des contraintes : Firebase Auth, Firestore, navigation sécurisée.
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/todos/screens/add_edit_todo_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, st) {
    runApp(_ErrorApp(message: e.toString()));
    return;
  }
  runApp(const TodoListApp());
}

/// Affichage d'erreur si Firebase échoue (ex. Web sans config).
class _ErrorApp extends StatelessWidget {
  final String message;

  const _ErrorApp({required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Erreur d\'initialisation Firebase',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Expanded(child: SingleChildScrollView(child: Text(message))),
                const SizedBox(height: 16),
                const Text(
                  'Sur Chrome (Web), Firebase doit être configuré. Exécute dans le terminal :\n'
                  '  dart pub global activate flutterfire_cli\n'
                  '  flutterfire configure\n'
                  'Puis relance l\'app.\n\n'
                  'Alternative : teste sur Android (émulateur ou appareil) avec "flutter run".',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TodoListApp extends StatelessWidget {
  const TodoListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadSavedTheme()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const _AppWithRouter(),
    );
  }
}

class _AppWithRouter extends StatefulWidget {
  const _AppWithRouter();

  @override
  State<_AppWithRouter> createState() => _AppWithRouterState();
}

class _AppWithRouterState extends State<_AppWithRouter> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      navigatorKey: _navigatorKey,
      initialLocation: AppRouter.home,
      refreshListenable: context.read<AuthProvider>(),
      redirect: (BuildContext ctx, GoRouterState state) {
        final isLoggedIn = context.read<AuthProvider>().isAuthenticated;
        final isAuthRoute = state.matchedLocation == AppRouter.login ||
            state.matchedLocation == AppRouter.register;
        if (!isLoggedIn && !isAuthRoute) {
          return AppRouter.login;
        }
        if (isLoggedIn && isAuthRoute) {
          return AppRouter.home;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRouter.login,
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRouter.register,
          builder: (_, __) => const RegisterScreen(),
        ),
        GoRoute(
          path: AppRouter.home,
          builder: (_, __) => const HomeScreen(),
        ),
        GoRoute(
          path: AppRouter.profile,
          builder: (_, __) => const ProfileScreen(),
        ),
        GoRoute(
          path: AppRouter.addTodo,
          builder: (_, __) => const AddEditTodoScreen(),
        ),
        GoRoute(
          path: '/todos/edit/:id',
          builder: (ctx, state) {
            final id = state.pathParameters['id'] ?? '';
            return AddEditTodoScreen(todoId: id.isNotEmpty ? id : null);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp.router(
      title: 'TodoList',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      routerConfig: _router,
    );
  }
}
