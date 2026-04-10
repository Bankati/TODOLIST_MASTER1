/// Modèle d'une tâche (todo) stockée dans Firestore.
/// Supporte la synchronisation temps réel et les métadonnées (catégorie, dates).
import 'package:cloud_firestore/cloud_firestore.dart';

class TodoItem {
  final String? id;
  final String userId;
  final String title;
  final String? description;
  final bool completed;
  final String? categoryId;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? updatedAt;

  const TodoItem({
    this.id,
    required this.userId,
    required this.title,
    this.description,
    this.completed = false,
    this.categoryId,
    required this.createdAt,
    this.dueDate,
    this.updatedAt,
  });

  factory TodoItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return TodoItem(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String?,
      completed: data['completed'] as bool? ?? false,
      categoryId: data['categoryId'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'completed': completed,
      'categoryId': categoryId,
      'createdAt': Timestamp.fromDate(createdAt),
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  TodoItem copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    bool? completed,
    String? categoryId,
    DateTime? createdAt,
    DateTime? dueDate,
    DateTime? updatedAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
