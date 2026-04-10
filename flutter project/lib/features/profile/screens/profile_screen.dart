/// Écran profil — design premium avec avatar et thème.
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Utiliser auth.user si le profil Firestore n'est pas encore chargé
    final displayName = auth.profile?.displayName ?? auth.user?.displayName ?? '';
    final email = auth.profile?.email ?? auth.user?.email ?? '';

    if (auth.user == null) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark ? AppColors.gradientHeroDark : AppColors.gradientHero,
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.gradientHeroDark : AppColors.gradientHero,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: (isDark ? Colors.white : Colors.black)
                            .withOpacity(0.08),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Mon profil',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    const SizedBox(height: 16),
                    // Carte profil
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: (isDark ? Colors.white : Colors.black)
                            .withOpacity(0.06),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (isDark ? Colors.white : Colors.black)
                              .withOpacity(0.08),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF6366F1),
                                  Color(0xFF8B5CF6),
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6366F1).withOpacity(0.4),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                (auth.profile!.displayName.isNotEmpty
                                        ? auth.profile!.displayName[0]
                                        : auth.profile!.email.isNotEmpty
                                            ? auth.profile!.email[0]
                                            : '?')
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          )
                              .animate()
                              .scale(duration: 500.ms)
                              .fadeIn(),
                          const SizedBox(height: 20),
                          Text(
                            displayName.isNotEmpty ? displayName : 'Utilisateur',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email.isNotEmpty ? email : '—',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                ),
                          ),
                          if (auth.isAdmin) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Administrateur',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6366F1),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 100.ms)
                        .slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 20),
                    // Thème
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: (isDark ? Colors.white : Colors.black)
                            .withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: (isDark ? Colors.white : Colors.black)
                              .withOpacity(0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.palette_rounded,
                              color: Color(0xFF6366F1),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Thème',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  themeProvider.themeMode == ThemeMode.dark
                                      ? 'Sombre'
                                      : themeProvider.themeMode == ThemeMode.light
                                          ? 'Clair'
                                          : 'Système',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          DropdownButton<ThemeMode>(
                            value: themeProvider.themeMode,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(value: ThemeMode.light, child: Text('Clair')),
                              DropdownMenuItem(value: ThemeMode.dark, child: Text('Sombre')),
                              DropdownMenuItem(value: ThemeMode.system, child: Text('Système')),
                            ],
                            onChanged: (v) {
                              if (v != null) themeProvider.setThemeMode(v);
                            },
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 200.ms)
                        .slideX(begin: 0.05, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 24),
                    // Déconnexion
                    FilledButton.icon(
                      onPressed: () async {
                        await auth.signOut();
                        if (context.mounted) context.go(AppRouter.login);
                      },
                      icon: const Icon(Icons.logout_rounded, size: 20),
                      label: const Text('Déconnexion'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 300.ms)
                        .slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
