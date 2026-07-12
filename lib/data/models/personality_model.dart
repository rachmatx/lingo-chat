class PersonalityModel {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final String systemPrompt;
  final int sortOrder;
  final bool isActive;
  final String category;
  final String? userId;

  const PersonalityModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.systemPrompt,
    this.sortOrder = 0,
    this.isActive = true,
    this.category = 'general',
    this.userId,
  });

  factory PersonalityModel.fromMap(Map<String, dynamic> map) {
    return PersonalityModel(
      id: map['id'] as String,
      name: map['name'] as String,
      emoji: map['emoji'] as String,
      description: map['description'] as String,
      systemPrompt: map['system_prompt'] as String,
      sortOrder: (map['sort_order'] as int?) ?? 0,
      isActive: (map['is_active'] as bool?) ?? true,
      category: (map['category'] as String?) ?? 'general',
      userId: map['user_id'] as String?,
    );
  }

  factory PersonalityModel.fromJson(Map<String, dynamic> json) =>
      PersonalityModel.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'description': description,
      'system_prompt': systemPrompt,
      'sort_order': sortOrder,
      'is_active': isActive,
      'category': category,
      'user_id': userId,
    };
  }
}
