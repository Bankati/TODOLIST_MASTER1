/// Écran d'ajout / édition — design premium aligné avec le reste de l'app.
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../models/todo_item.dart';
import '../../../models/category_json.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/firestore_service.dart';
import '../../../services/json_categories_service.dart';

class AddEditTodoScreen extends StatefulWidget {
  final String? todoId;

  const AddEditTodoScreen({super.key, this.todoId});

  @override
  State<AddEditTodoScreen> createState() => _AddEditTodoScreenState();
}

class _AddEditTodoScreenState extends State<AddEditTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final FirestoreService _firestore = FirestoreService();
  final JsonCategoriesService _jsonService = JsonCategoriesService();

  List<CategoryJson> _categories = [];
  String? _selectedCategoryId;
  DateTime? _dueDate;
  TodoItem? _existing;
  bool _loading = true;
  String? _error;

  bool get _isEdit => widget.todoId != null && widget.todoId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (_isEdit) {
      _loadTodo();
    } else {
      _loading = false;
    }
  }

  Future<void> _loadCategories() async {
    final list = await _jsonService.getCategories();
    if (mounted) setState(() => _categories = list);
  }

  Future<void> _loadTodo() async {
    if (widget.todoId == null) return;
    final todo = await _firestore.getTodoById(widget.todoId!);
    if (!mounted) return;
    setState(() {
      _existing = todo;
      if (todo != null) {
        _titleController.text = todo.title;
        _descriptionController.text = todo.description ?? '';
        _selectedCategoryId = todo.categoryId;
        _dueDate = todo.dueDate;
      }
      _loading = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = context.read<AuthProvider>().user?.uid;
    if (userId == null) return;

    setState(() => _error = null);

    try {
      if (_isEdit && _existing != null) {
        await _firestore.updateTodo(_existing!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          categoryId: _selectedCategoryId,
          dueDate: _dueDate,
          updatedAt: DateTime.now(),
        ));
      } else {
        await _firestore.addTodo(TodoItem(
          userId: userId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          categoryId: _selectedCategoryId,
          createdAt: DateTime.now(),
          dueDate: _dueDate,
        ));
      }
      if (mounted) context.pop();
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_loading && _isEdit) {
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
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => context.pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: (isDark ? Colors.white : Colors.black)
                            .withOpacity(0.08),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _isEdit ? 'Modifier la tâche' : 'Nouvelle tâche',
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Titre',
                            prefixIcon: Icon(Icons.edit_note_rounded),
                            prefixIconColor: AppColors.accent,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Saisissez un titre.';
                            return null;
                          },
                        ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.03, end: 0),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Description (optionnel)',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.description_outlined),
                            prefixIconColor: AppColors.accent,
                          ),
                        ).animate().fadeIn(delay: 150.ms).slideX(begin: -0.03, end: 0),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedCategoryId,
                          decoration: const InputDecoration(
                            labelText: 'Catégorie',
                            prefixIcon: Icon(Icons.category_rounded),
                            prefixIconColor: AppColors.accent,
                          ),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('Aucune')),
                            ..._categories.map((c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.label),
                                )),
                          ],
                          onChanged: (v) => setState(() => _selectedCategoryId = v),
                        ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.03, end: 0),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _dueDate ?? DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                            );
                            if (date != null) setState(() => _dueDate = date);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: (isDark ? Colors.white : Colors.black)
                                  .withOpacity(0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: (isDark ? Colors.white : Colors.black)
                                    .withOpacity(0.08),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  color: AppColors.accent,
                                  size: 24,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Date d\'échéance',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _dueDate == null
                                            ? 'Aucune date'
                                            : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              color: isDark ? Colors.white : const Color(0xFF1E293B),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
                                ),
                              ],
                            ),
                          ),
                        ).animate().fadeIn(delay: 250.ms).slideX(begin: -0.03, end: 0),
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onErrorContainer,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 32),
                        FilledButton(
                          onPressed: _submit,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            backgroundColor: AppColors.accent,
                          ),
                          child: Text(_isEdit ? 'Enregistrer' : 'Ajouter la tâche'),
                        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
