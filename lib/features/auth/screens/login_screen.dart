import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
        scopes: ['email', 'profile'],
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        // User membatalkan login
        setState(() => _isLoading = false);
        return;
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null || idToken == null) {
        throw Exception('Gagal mendapatkan token dari Google');
      }

      await Supabase.instance.client.auth.signInWithIdToken(
        idToken: idToken,
        accessToken: accessToken,
        provider: OAuthProvider.google,
      );

      // Sukses — router akan auto-redirect ke home
    } on Exception catch (e) {
      setState(() {
        _errorMessage = 'Login gagal: ${_friendlyError(e)}';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signInDevelopment() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Coba Anonymous Sign In dahulu
      try {
        await Supabase.instance.client.auth.signInAnonymously();
        return; // Sukses, router akan redirect
      } catch (anonError) {
        debugPrint('Anonymous sign in not enabled or failed: $anonError');
      }

      // 2. Fallback: Email/Password login dengan akun dummy development
      const email = 'lingochat.test@gmail.com';
      const password = 'password123';

      try {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
      } catch (signInError) {
        // Jika belum ada akun, daftarkan akun test secara otomatis
        if (signInError.toString().contains('Invalid login credentials')) {
          await Supabase.instance.client.auth.signUp(
            email: email,
            password: password,
          );
        } else {
          rethrow;
        }
      }
    } on Exception catch (e) {
      setState(() {
        _errorMessage = 'Bypass login gagal: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _friendlyError(dynamic e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('network') || msg.contains('socket')) {
      return 'Tidak ada koneksi internet';
    }
    if (msg.contains('cancelled') || msg.contains('canceled')) {
      return 'Login dibatalkan';
    }
    return e.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo / Illustration
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline,
                    size: 56,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),

                // Judul
                Text(
                  'Lingo Chat',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Belajar bahasa Inggris dengan AI\nPersiapkan IELTS-mu!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 48),

                // Error message
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppTheme.errorColor, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: AppTheme.errorColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Google Sign-In Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _signInWithGoogle,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Image.asset(
                            'assets/icons/google_logo.png',
                            height: 20,
                            errorBuilder: (_, a, b) => const Icon(
                              Icons.g_mobiledata,
                              size: 20,
                            ),
                          ),
                    label: Text(_isLoading
                        ? 'Memproses...'
                        : 'Masuk dengan Google'),
                  ),
                ),
                const SizedBox(height: 12),

                // Bypass Developer Login Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _signInDevelopment,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                    ),
                    icon: const Icon(Icons.developer_mode),
                    label: const Text('Bypass Login (Dev Mode)'),
                  ),
                ),
                const SizedBox(height: 16),

                // Terms
                Text(
                  'Dengan masuk, kamu menyetujui Syarat & Ketentuan\nyang berlaku.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
