/// Modèle d'une catégorie issue du fichier JSON (assets/data/categories.json).
/// Utilisé pour la consommation de données JSON et le filtrage des todos.
class CategoryJson {
  final String id;
  final String label;
  final String icon;
  final String color;

  const CategoryJson({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  factory CategoryJson.fromJson(Map<String, dynamic> json) {
    return CategoryJson(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      icon: json['icon'] as String? ?? 'folder',
      color: json['color'] as String? ?? '#607D8B',
    );
  }

  static List<CategoryJson> listFromJson(List<dynamic>? list) {
    if (list == null) return [];
    return list
        .map((e) => CategoryJson.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
