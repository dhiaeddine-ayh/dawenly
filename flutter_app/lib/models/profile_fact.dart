class ProfileCategoryMeta {
  final String key;
  final String label;
  final String emoji;

  const ProfileCategoryMeta({
    required this.key,
    required this.label,
    required this.emoji,
  });
}

class ProfileFact {
  final int id;
  final String category;
  final String key;
  final String value;
  final DateTime createdAt;

  ProfileFact({
    required this.id,
    required this.category,
    required this.key,
    required this.value,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  static const Map<String, ProfileCategoryMeta> categories = {
    'هوية': ProfileCategoryMeta(key: 'هوية', label: 'الهوية الشخصية', emoji: '🪪'),
    'دراسة_وشغل': ProfileCategoryMeta(key: 'دراسة_وشغل', label: 'دراسة وعمل', emoji: '🎓'),
    'صحة': ProfileCategoryMeta(key: 'صحة', label: 'الصحة والجسد', emoji: '🩺'),
    'تفضيلات': ProfileCategoryMeta(key: 'تفضيلات', label: 'تفضيلات وروتين', emoji: '⭐'),
    'علاقات': ProfileCategoryMeta(key: 'علاقات', label: 'علاقات ومقربون', emoji: '👥'),
    'أخرى': ProfileCategoryMeta(key: 'أخرى', label: 'معلومات أخرى', emoji: '📌'),
  };

  static ProfileCategoryMeta getCategoryMeta(String cat) {
    return categories[cat] ?? categories['أخرى']!;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'fact_key': key,
      'value': value,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ProfileFact.fromJson(Map<String, dynamic> json) {
    return ProfileFact(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '') ?? DateTime.now().millisecondsSinceEpoch % 1000000),
      category: json['category']?.toString() ?? 'أخرى',
      key: (json['fact_key'] ?? json['key'])?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
