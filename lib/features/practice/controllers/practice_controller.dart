import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Flashcard {
  final String id;
  final String word;
  final String? translation;
  final String? context;

  Flashcard({
    required this.id,
    required this.word,
    this.translation,
    this.context,
  });

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'],
      word: map['word'],
      translation: map['translation'],
      context: map['context'],
    );
  }
}

class FlashcardsNotifier extends AsyncNotifier<List<Flashcard>> {
  final _client = Supabase.instance.client;

  @override
  Future<List<Flashcard>> build() async {
    final response = await _client
        .from('flashcards')
        .select()
        .order('created_at', ascending: false);
    
    return (response as List).map((e) => Flashcard.fromMap(e)).toList();
  }

  Future<void> addWord(String word, {String? contextStr, String? translation}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('flashcards').insert({
      'user_id': userId,
      'word': word,
      'context': contextStr,
      'translation': translation,
    });

    ref.invalidateSelf();
  }

  Future<void> deleteWord(String id) async {
    await _client.from('flashcards').delete().eq('id', id);
    ref.invalidateSelf();
  }
}

final flashcardsProvider = AsyncNotifierProvider<FlashcardsNotifier, List<Flashcard>>(() {
  return FlashcardsNotifier();
});
