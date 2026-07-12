class ProfileModel {
  final String id;
  final String? fullName;
  final String? avatarUrl;
  final String targetLang;
  final String themePref;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProfileModel({
    required this.id,
    this.fullName,
    this.avatarUrl,
    this.targetLang = 'english',
    this.themePref = 'system',
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as String,
      fullName: map['full_name'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      targetLang: (map['target_lang'] as String?) ?? 'english',
      themePref: (map['theme_pref'] as String?) ?? 'system',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) =>
      ProfileModel.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'target_lang': targetLang,
      'theme_pref': themePref,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  ProfileModel copyWith({
    String? fullName,
    String? avatarUrl,
    String? targetLang,
    String? themePref,
  }) {
    return ProfileModel(
      id: id,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      targetLang: targetLang ?? this.targetLang,
      themePref: themePref ?? this.themePref,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
