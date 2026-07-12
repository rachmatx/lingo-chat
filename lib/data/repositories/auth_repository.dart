import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository untuk menangani autentikasi
class AuthRepository {
  final SupabaseClient _client;

  AuthRepository() : _client = Supabase.instance.client;

  /// Stream auth state changes
  Stream<User?> get authStateChanges => _client.auth.onAuthStateChange
      .map((event) => event.session?.user);

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Get current session
  Session? get currentSession => _client.auth.currentSession;

  /// Sign in with Google (id token + access token dari Google Sign-In)
  Future<void> signInWithGoogle({
    required String idToken,
    required String accessToken,
  }) async {
    await _client.auth.signInWithIdToken(
      idToken: idToken,
      accessToken: accessToken,
      provider: OAuthProvider.google,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
