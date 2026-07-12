import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'repositories/chat_repository.dart';

/// Provider singleton untuk ChatRepository
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});
