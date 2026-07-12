enum MessageRole { user, assistant }

class CorrectionData {
  final String original;
  final String corrected;
  final String explanation;
  final String type; // 'grammar', 'vocabulary', 'spelling', 'punctuation'

  const CorrectionData({
    required this.original,
    required this.corrected,
    required this.explanation,
    required this.type,
  });

  factory CorrectionData.fromJson(Map<String, dynamic> json) {
    return CorrectionData(
      original: json['original'] as String,
      corrected: json['corrected'] as String,
      explanation: json['explanation'] as String,
      type: (json['type'] as String?) ?? 'grammar',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'original': original,
      'corrected': corrected,
      'explanation': explanation,
      'type': type,
    };
  }
}

class MessageModel {
  final String id;
  final String sessionId;
  final MessageRole role;
  final String content;
  final String? audioUrl;
  final CorrectionData? correction;
  final DateTime createdAt;

  const MessageModel({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    this.audioUrl,
    this.correction,
    required this.createdAt,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      role: map['role'] == 'assistant'
          ? MessageRole.assistant
          : MessageRole.user,
      content: map['content'] as String,
      audioUrl: map['audio_url'] as String?,
      correction: map['correction'] != null
          ? CorrectionData.fromJson(map['correction'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      MessageModel.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      'session_id': sessionId,
      'role': role.name,
      'content': content,
      'audio_url': audioUrl,
      'correction': correction?.toJson(),
    };
  }
}
