import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';

class LingoChatApp extends ConsumerWidget {
  const LingoChatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch provider to rebuild when theme changes
    ref.watch(themeControllerProvider);
    final themeCtrl = ref.read(themeControllerProvider.notifier);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Lingo Chat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeCtrl.toFlutterThemeMode(),
      routerConfig: router,
    );
  }
}
