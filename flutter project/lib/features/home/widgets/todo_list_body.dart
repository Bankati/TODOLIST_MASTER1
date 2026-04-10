/// Corps de la liste des todos — design premium avec recherche, filtres et confettis.
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/celebration_overlay.dart';
import '../../../core/widgets/empty_state_illustration.dart';
import '../../../core/widgets/stats_card.dart';
import '../../../models/todo_item.dart';
import '../../../models/category_json.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/firestore_service.dart';
import '../../../services/json_categories_service.dart';
import '../../todos/widgets/todo_tile.dart';
import '../widgets/welcome_card.dart';

class TodoListBody extends StatefulWidget {
  final String userId;

  const TodoListBody({super.key, required this.userId});

  @override
  State<TodoListBody> createState() => _TodoListBodyState();
}

class _TodoListBodyState extends State<TodoListBody> {
  final FirestoreService _firestore = FirestoreService();
  final JsonCategoriesService _jsonService = JsonCategoriesService();
  final TextEditingController _searchController = TextEditingController();
  List<CategoryJson> _categories = [];
  String? _filterCategoryId;
  bool? _filterCompleted;
  String _searchQuery = '';
  bool _showCelebration = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final list = await _jsonService.getCategories();
    if (mounted) setState(() => _categories = list);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesSearch(TodoItem t) {
    if (_searchQuery.isEmpty) return true;
    final q = _searchQuery.toLowerCase();
    return t.title.toLowerCase().contains(q) ||
        (t.description?.toLowerCase().contains(q) ?? false);
  }

  bool _matchesFilters(TodoItem t) {
    if (_filterCompleted != null && t.completed != _filterCompleted!) return false;
    if (_filterCategoryId != null &&
        _filterCategoryId!.isNotEmpty &&
        t.categoryId != _filterCategoryId) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    return Stack(
      children: [
        Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Barre de recherche
              Container(
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.cardDark : AppColors.cardLight).withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: (isDark ? Colors.white : Colors.black).withOpacity(0.06),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : AppColors.primary).withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher une tâche...',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white54 : const Color(0xFF94A3B8),
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: isDark ? Colors.white54 : const Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),
              const SizedBox(height: 12),
              // Filtres
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipCustom(
                      label: 'Toutes',
                      isSelected: _filterCompleted == null && _filterCategoryId == null,
                      onTap: () => setState(() {
                        _filterCompleted = null;
                        _filterCategoryId = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipCustom(
                      label: 'À faire',
                      isSelected: _filterCompleted == false,
                      onTap: () => setState(() {
                        _filterCompleted = false;
                        _filterCategoryId = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipCustom(
                      label: 'Terminées',
                      isSelected: _filterCompleted == true,
                      onTap: () => setState(() {
                        _filterCompleted = true;
                        _filterCategoryId = null;
                      }),
                    ),
                    ..._categories.map((c) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _FilterChipCustom(
                            label: c.label,
                            isSelected: _filterCategoryId == c.id,
                            onTap: () => setState(() {
                              _filterCategoryId =
                                  _filterCategoryId == c.id ? null : c.id;
                              _filterCompleted = null;
                            }),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream: _firestore.todosStream(
              userId: widget.userId,
              limit: AppConstants.defaultPageSize,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _ErrorState(
                  errorText: snapshot.error.toString(),
                );
              }
              if (!snapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              }
              final docs = snapshot.data!.docs;
              final allTodos = docs.map((d) => TodoItem.fromFirestore(d)).toList();
              final todos = allTodos
                  .where(_matchesFilters)
                  .where(_matchesSearch)
                  .toList();
              final completedCount = allTodos.where((t) => t.completed).length;

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                children: [
                  if (allTodos.isNotEmpty) ...[
                    WelcomeCard(
                      displayName: auth.profile?.displayName,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: StatsCard(
                        total: allTodos.length,
                        completed: completedCount,
                      ),
                    ),
                  ],
                  if (todos.isEmpty)
                    _EmptyState(
                      hasFilters: _searchQuery.isNotEmpty ||
                          _filterCompleted != null ||
                          _filterCategoryId != null,
                    )
                  else
                    ...List.generate(todos.length, (index) {
                      final todo = todos[index];
                      return Dismissible(
                        key: ValueKey(todo.id ?? '${todo.title}-$index'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: AppColors.honeyOrange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.delete_rounded,
                            color: AppColors.honeyOrange,
                            size: 32,
                          ),
                        ),
                        onDismissed: (_) => _deleteTodo(todo),
                        child: TodoTile(
                          todo: todo,
                          categories: _categories,
                          onTap: () =>
                              context.push(AppRouter.editTodoPath(todo.id!)),
                          onToggle: () => _toggleTodo(todo),
                          onDelete: () => _deleteTodo(todo),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: (index * 30).ms, duration: 300.ms)
                          .slideY(begin: 0.05, end: 0, curve: Curves.easeOut);
                    }),
                ],
              );
            },
          ),
        ),
        ],
        ),
        if (_showCelebration)
          Positioned.fill(
            child: IgnorePointer(
              child: CelebrationOverlay(
                onComplete: () => setState(() => _showCelebration = false),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _toggleTodo(TodoItem todo) async {
    final wasCompleted = todo.completed;
    await _firestore.updateTodo(todo.copyWith(completed: !todo.completed));
    if (mounted && !wasCompleted) {
      setState(() => _showCelebration = true);
    }
  }

  Future<void> _deleteTodo(TodoItem todo) async {
    if (todo.id == null) return;
    await _firestore.deleteTodo(todo.id!);
  }
}

class _FilterChipCustom extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipCustom({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(isDark ? 0.4 : 0.15)
              : (isDark ? Colors.white : Colors.black).withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? Colors.white : Colors.black).withOpacity(0.08),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? AppColors.primary
                : (isDark ? Colors.white70 : AppColors.textSecondaryLight),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasFilters;

  const _EmptyState({required this.hasFilters});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyStateIllustration(hasFilters: hasFilters, size: 180),
          const SizedBox(height: 32),
          Text(
            hasFilters ? 'Aucun résultat' : 'Aucune tâche',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Essayez d\'autres filtres ou mots-clés'
                : 'Appuyez sur + pour ajouter votre première tâche',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String errorText;

  const _ErrorState({required this.errorText});

  /// Extrait l'URL Firebase du message d'erreur (ex. index).
  String? _extractUrl(String text) {
    final uriMatch = RegExp(r'https://[^\s]+').firstMatch(text);
    return uriMatch?.group(0);
  }

  String _extractMessage(String text) {
    if (text.contains('index')) {
      return 'Index Firestore requis. Cliquez sur le bouton ci-dessous pour créer l\'index dans la console Firebase.';
    }
    return text;
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final indexUrl = _extractUrl(errorText);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Erreur',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _extractMessage(errorText),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
            ),
            if (indexUrl != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _openUrl(indexUrl),
                icon: const Icon(Icons.open_in_new_rounded, size: 20),
                label: const Text('Créer l\'index Firestore'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
