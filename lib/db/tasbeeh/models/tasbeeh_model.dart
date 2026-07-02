class TasbeehModel {
  const TasbeehModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.arabicLabel,
    required this.count,
    required this.totalLifetime,
    required this.isPinned,
    this.targetCount,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String arabicLabel;
  final int count;
  final int? targetCount;
  final int totalLifetime;
  final bool isPinned;
  final DateTime updatedAt;

  double? get progress {
    final target = targetCount;
    if (target == null || target <= 0) return null;
    return (count / target).clamp(0.0, 1.0);
  }

  bool get targetReached {
    final target = targetCount;
    if (target == null) return false;
    return count >= target;
  }

  factory TasbeehModel.fromJson(Map<String, dynamic> json) {
    return TasbeehModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      arabicLabel: json['arabic_label'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      targetCount: (json['target_count'] as num?)?.toInt(),
      totalLifetime: (json['total_lifetime'] as num?)?.toInt() ?? 0,
      isPinned: json['is_pinned'] as bool? ?? false,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  TasbeehModel copyWith({
    String? title,
    String? arabicLabel,
    int? count,
    int? totalLifetime,
    int? targetCount,
    bool? isPinned,
    DateTime? updatedAt,
  }) {
    return TasbeehModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      arabicLabel: arabicLabel ?? this.arabicLabel,
      count: count ?? this.count,
      targetCount: targetCount ?? this.targetCount,
      totalLifetime: totalLifetime ?? this.totalLifetime,
      isPinned: isPinned ?? this.isPinned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'arabic_label': arabicLabel,
        'count': count,
        'target_count': targetCount,
        'total_lifetime': totalLifetime,
        'is_pinned': isPinned,
      };
}
