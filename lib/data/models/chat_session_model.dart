class ChatSessionModel {
  final String id;
  final String userId;
  final String personalityId;
  final String? personalityName;
  final String? personalityEmoji;
  final String? title;
  final Map<String, dynamic>? context;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? lastMessage;

  const ChatSessionModel({
    required this.id,
    required this.userId,
    required this.personalityId,
    this.personalityName,
    this.personalityEmoji,
    this.title,
    this.context,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
  });

  factory ChatSessionModel.fromMap(Map<String, dynamic> map) {
    return ChatSessionModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      personalityId: map['personality_id'] as String,
      personalityName: map['personalities']?['name'] as String?,
      personalityEmoji: map['personalities']?['emoji'] as String?,
      title: map['title'] as String?,
      context: map['context'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      lastMessage: map['last_message'] as String?,
    );
  }

  factory ChatSessionModel.fromJson(Map<String, dynamic> json) =>
      ChatSessionModel.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'personality_id': personalityId,
      'title': title,
      'context': context,
      'last_message': lastMessage,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  ChatSessionModel copyWith({
    String? title,
    Map<String, dynamic>? context,
    String? lastMessage,
  }) {
    return ChatSessionModel(
      id: id,
      userId: userId,
      personalityId: personalityId,
      personalityName: personalityName,
      personalityEmoji: personalityEmoji,
      title: title ?? this.title,
      context: context ?? this.context,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}
