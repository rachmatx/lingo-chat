import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = Supabase.instance.client.auth.currentUser;
    final themeMode = ref.watch(themeControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Avatar & info
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  backgroundImage: user?.userMetadata?['avatar_url'] != null
                      ? NetworkImage(user!.userMetadata!['avatar_url'])
                      : null,
                  child: user?.userMetadata?['avatar_url'] == null
                      ? Text(
                          (user?.email?.isNotEmpty == true
                                  ? user!.email!
                                  : 'U')[0]
                              .toUpperCase(),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  user?.userMetadata?['full_name'] ?? 'Pengguna',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  user?.email ?? '',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Streak card
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.local_fire_department,
                    color: Colors.orange),
              ),
              title: const Text('Streak'),
              subtitle: const Text('0 hari berturut-turut'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: Detail streak
              },
            ),
          ),
          const SizedBox(height: 8),

          // Theme setting
          Card(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tema Aplikasi',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                RadioListTile<ThemeModeOption>(
                  title: const Text('Terang'),
                  subtitle: const Text('Latar belakang putih'),
                  value: ThemeModeOption.light,
                  groupValue: themeMode,
                  onChanged: (v) => ref
                      .read(themeControllerProvider.notifier)
                      .setTheme(v ?? ThemeModeOption.light),
                ),
                RadioListTile<ThemeModeOption>(
                  title: const Text('Gelap'),
                  subtitle: const Text('Latar belakang gelap'),
                  value: ThemeModeOption.dark,
                  groupValue: themeMode,
                  onChanged: (v) => ref
                      .read(themeControllerProvider.notifier)
                      .setTheme(v ?? ThemeModeOption.dark),
                ),
                RadioListTile<ThemeModeOption>(
                  title: const Text('Ikut sistem'),
                  subtitle: const Text('Sesuaikan dengan pengaturan perangkat'),
                  value: ThemeModeOption.system,
                  groupValue: themeMode,
                  onChanged: (v) => ref
                      .read(themeControllerProvider.notifier)
                      .setTheme(v ?? ThemeModeOption.system),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Logout
          OutlinedButton.icon(
            onPressed: () => _showLogoutConfirm(context),
            icon: const Icon(Icons.logout, color: AppTheme.errorColor),
            label: const Text('Keluar',
                style: TextStyle(color: AppTheme.errorColor)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppTheme.errorColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showLogoutConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Kamu akan keluar dari akun.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Supabase.instance.client.auth.signOut();
            },
            child: const Text('Keluar',
                style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }
}
