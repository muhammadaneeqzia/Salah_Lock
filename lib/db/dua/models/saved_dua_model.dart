class SavedDuaModel {
  const SavedDuaModel({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.category,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String category;
  final DateTime createdAt;

  factory SavedDuaModel.fromJson(Map<String, dynamic> json) {
    return SavedDuaModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      arabic: json['arabic'] as String? ?? '',
      transliteration: json['transliteration'] as String? ?? '',
      translation: json['translation'] as String? ?? '',
      category: json['category'] as String? ?? 'general',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
